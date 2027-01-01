# frozen_string_literal: true

require 'json'

module Engine
  # Discord support-server perks. Tag (User primary_guild) and Server
  # Booster (member role in the support guild) are detected even when the
  # delver is in DMs or another server — as long as they belong to the
  # support guild and wear the tag and/or boost. Playing inside the
  # support server adds its own LP cut, and the server's boost count
  # raises that cut and the booster cut at fixed milestones. Web never
  # observes these.
  module SupportBonuses
    DEFAULT_GUILD_ID = 1_552_733_580_067_872_798
    DEFAULT_BOOSTER_ROLE_ID = 1_562_618_450_730_553_354
    INVITE_URL = 'https://discord.gg/fXWCsyCUyU'
    DEFAULT_TAG_MULT = 1.05
    DEFAULT_BOOSTER_MULT = 1.05
    DEFAULT_PRICE_MULT = 0.9
    DEFAULT_PLAY_MULT = 1.05
    CACHE_TTL = 300
    BOOST_CACHE_TTL = 60

    # Highest reached tier is the ongoing bonus. Each tier still pays its
    # mail reward the first time the server reaches it, and again if the
    # count falls back below that tier and later returns.
    MILESTONES = [
      { boosts: 3, reward: 3_000, server_mult: 1.03, boost_mult: 1.02 },
      { boosts: 5, reward: 5_000, server_mult: 1.05, boost_mult: 1.03 },
      { boosts: 10, reward: 10_000, server_mult: 1.08, boost_mult: 1.05 },
      { boosts: 13, reward: 13_000, server_mult: 1.10, boost_mult: 1.07 },
      { boosts: 20, reward: 20_000, server_mult: 1.15, boost_mult: 1.10 }
    ].freeze

    SUPPORT_TITLE_KEYS = %w[support_tag support_boost support_beloved].freeze

    @bot = nil
    @lock = Mutex.new
    @state = {}
    @boost_count = nil
    @boost_fetched_at = nil

    module_function

    def install!(bot)
      @bot = bot
      bot.ready { Thread.new { refresh_milestones!(force: true) } }
      bot.server_update do |event|
        next unless event.respond_to?(:server) && event.server&.id.to_i == guild_id

        Thread.new { refresh_milestones!(force: true) }
      end
    end

    def guild_id
      raw = ENV['SUPPORT_GUILD_ID'].to_s.strip
      raw = ENV['ERROR_GUILD_ID'].to_s.strip if raw.empty?
      id = raw.empty? ? DEFAULT_GUILD_ID : raw.to_i
      id.positive? ? id : DEFAULT_GUILD_ID
    end

    def booster_role_id
      raw = ENV['SUPPORT_BOOSTER_ROLE_ID'].to_s.strip
      id = raw.empty? ? DEFAULT_BOOSTER_ROLE_ID : raw.to_i
      id.positive? ? id : DEFAULT_BOOSTER_ROLE_ID
    end

    def tag_multiplier_value
      mult_from_env('SUPPORT_TAG_LP_MULT', DEFAULT_TAG_MULT)
    end

    def booster_multiplier_value
      mult_from_env('SUPPORT_BOOSTER_LP_MULT', DEFAULT_BOOSTER_MULT)
    end

    def purchase_multiplier_value
      mult_from_env('SUPPORT_BOOSTER_PRICE_MULT', DEFAULT_PRICE_MULT)
    end

    def play_multiplier_value
      mult_from_env('SUPPORT_PLAY_LP_MULT', DEFAULT_PLAY_MULT)
    end

    def tag_bonus_percent
      percent_of(tag_multiplier_value)
    end

    def booster_bonus_percent
      percent_of(booster_multiplier_value)
    end

    def play_bonus_percent
      percent_of(play_multiplier_value)
    end

    def price_discount_percent
      ((1.0 - purchase_multiplier_value) * 100).round
    end

    def milestones_supported?
      defined?(DB) && DB.table_exists?(:support_boost_state)
    end

    # Final LP cost after the booster purchase discount (floored at 1 when base > 0).
    def lp_price(player, base)
      raw = base.to_i
      return raw if raw <= 0

      mult = boosting?(discord_id_of(player)) ? purchase_multiplier_value : 1.0
      [(raw * mult).round, 1].max
    end

    def phylactery_max_uses(player)
      1 + (boosting?(discord_id_of(player)) ? 1 : 0)
    end

    def note_play!(event)
      server_id = event.respond_to?(:server) ? event.server&.id : nil
      Thread.current[:eros_support_play] = !server_id.nil? && server_id.to_i == guild_id
      refresh_milestones! if @bot
    rescue StandardError => e
      warn "[support_bonuses] play location failed: #{e.class}: #{e.message}"
    end

    def playing_in_support?
      Thread.current[:eros_support_play] == true
    end

    # Refresh tag from the interaction user; refresh booster (and optionally
    # tag via User.resolve) from the support guild when stale or forced.
    # Returns optional title sync lines when a player row is provided.
    def observe!(user, bot: nil, force: false, player: nil)
      return [] unless user

      id = user.respond_to?(:id) ? user.id.to_i : nil
      return [] unless id&.positive?

      bot ||= @bot
      now = Time.now
      entry = @lock.synchronize { @state[id]&.dup }

      # Keep cache across partial interaction payloads (primary_guild is not
      # always present). Interaction can only *confirm* a worn tag; clearing
      # it waits on User.resolve / TTL. Booster always comes from the guild.
      tag = entry ? !!entry[:tag] : false
      booster = entry ? !!entry[:booster] : false
      fetched_at = entry&.dig(:at)
      tag = true if tagged_from_user?(user)

      needs_fetch = force || fetched_at.nil? || (now - fetched_at) >= CACHE_TTL
      if needs_fetch && bot
        remote = fetch_support_state(bot, id)
        if remote
          tag = remote[:tag] if remote.key?(:tag)
          # Re-apply interaction confirmation after a fetch that may have raced.
          tag = true if tagged_from_user?(user)
          booster = remote[:booster]
          fetched_at = now
        elsif entry.nil?
          fetched_at = now
        end
      end

      write_state!(id, tag: tag, booster: booster, at: fetched_at || now)
      refresh_milestones!(bot: bot) if bot

      player ||= Player[id] if defined?(Player)
      player ? sync_titles!(player) : []
    end

    def tagged?(discord_id)
      !!state_for(discord_id)[:tag]
    end

    def boosting?(discord_id)
      !!state_for(discord_id)[:booster]
    end

    def active_count(player)
      id = discord_id_of(player)
      n = 0
      n += 1 if tagged?(id)
      n += 1 if boosting?(id)
      n += 1 if playing_in_support?
      n += 1 if playing_in_support? && current_milestone
      n += 1 if boosting?(id) && current_milestone
      n
    end

    def lp_multiplier(player)
      id = discord_id_of(player)
      mult = 1.0
      mult *= tag_multiplier_value if tagged?(id)
      mult *= booster_multiplier_value if boosting?(id)
      if playing_in_support?
        mult *= play_multiplier_value
        tier = current_milestone
        mult *= tier[:server_mult] if tier
      end
      if boosting?(id) && (tier = current_milestone)
        mult *= tier[:boost_mult]
      end
      mult
    end

    def boost_count
      refresh_milestones!
      @lock.synchronize { @boost_count.to_i }
    end

    def current_milestone(count = nil)
      count = boost_count if count.nil?
      MILESTONES.reverse.find { |tier| count.to_i >= tier[:boosts] }
    end

    # Apply a known boost count. Used by the Discord refresh and by tests.
    def note_boost_count!(count)
      count = count.to_i
      count = 0 if count.negative?
      @lock.synchronize do
        @boost_count = count
        @boost_fetched_at = Time.now
      end
      settle_milestones!(count)
      count
    end

    def refresh_milestones!(bot: nil, force: false)
      return @boost_count.to_i unless milestones_supported?

      bot ||= @bot
      now = Time.now
      cached_at = @lock.synchronize { @boost_fetched_at }
      unless force || cached_at.nil? || (now - cached_at) >= BOOST_CACHE_TTL
        return @lock.synchronize { @boost_count.to_i }
      end
      return @lock.synchronize { @boost_count.to_i } unless bot

      count = fetch_boost_count(bot)
      return @lock.synchronize { @boost_count.to_i } if count.nil?

      note_boost_count!(count)
    rescue StandardError => e
      warn "[support_bonuses] boost refresh failed: #{e.class}: #{e.message}"
      @lock.synchronize { @boost_count.to_i }
    end

    def desired_support_title(discord_id)
      id = discord_id.to_i
      tag = tagged?(id)
      boost = boosting?(id)
      return 'support_beloved' if tag && boost
      return 'support_tag' if tag
      return 'support_boost' if boost

      nil
    end

    # Grant/revoke the three support titles to match current tag/boost state.
    def sync_titles!(player)
      return [] unless player

      id = discord_id_of(player)
      desired = desired_support_title(id)
      have = player.earned_titles & SUPPORT_TITLE_KEYS
      want = desired ? [desired] : []

      to_add = want - have
      to_drop = have - want
      return [] if to_add.empty? && to_drop.empty?

      lines = []
      titles = player.earned_titles.dup
      to_drop.each do |key|
        titles.delete(key)
        entry = Engine::TitleSystem.title(key)
        next unless entry

        reason =
          case key
          when 'support_beloved' then 'tag or boost lapsed'
          when 'support_boost' then 'no longer boosting'
          else 'no longer wearing the support tag'
          end
        lines << "**Title removed:** #{entry[:name]} — _#{reason}._"
      end
      to_add.each do |key|
        titles << key unless titles.include?(key)
        entry = Engine::TitleSystem.title(key)
        lines << "**New title unlocked:** #{entry[:name]} — _#{entry[:description]}_ (equip with `/titles`)" if entry
      end

      attrs = { titles: titles }
      if player.selected_title && to_drop.include?(player.selected_title.to_s)
        attrs[:selected_title] = nil
      end
      player.update(attrs)
      lines
    end

    def bonus_lines(player)
      id = discord_id_of(player)
      lines = []
      count = boost_count
      tier = current_milestone(count)

      if tagged?(id)
        lines << "✅ **Support server tag** — **+#{tag_bonus_percent}% LP** from all sources."
      else
        lines << '▫️ **Support server tag** — not equipped.'
      end

      if boosting?(id)
        lines << "✅ **Server booster** — **+#{booster_bonus_percent}% LP** from all sources; " \
                 "**#{price_discount_percent}% off** all LP prices; " \
                 "**+1 Lich's Phylactery** use per run."
      else
        lines << '▫️ **Server booster** — not boosting the support server.'
      end

      if playing_in_support?
        lines << "✅ **Playing in the support server** — **+#{play_bonus_percent}% LP** from all sources."
      else
        lines << "▫️ **Playing in the support server** — **+#{play_bonus_percent}% LP** while you play there."
      end

      lines << "Support server boosts: **#{count}**."
      MILESTONES.each do |step|
        reached = count >= step[:boosts]
        mark = reached ? '✅' : '▫️'
        server_pct = percent_of(step[:server_mult])
        boost_pct = percent_of(step[:boost_mult])
        active = tier && tier[:boosts] == step[:boosts]
        now = active ? ' Current tier.' : ''
        lines << "#{mark} **#{step[:boosts]} boosts** — in the support server **+#{server_pct}% LP**; " \
                 "boosters **+#{boost_pct}% LP**; mail **#{comma(step[:reward])} LP** when the tier is reached.#{now}"
      end

      lines
    end

    def promo_text
      "You can **wear the support server tag** (+#{tag_bonus_percent}% LP) and/or **boost the support server** " \
        "(+#{booster_bonus_percent}% LP, #{price_discount_percent}% off LP prices, extra Phylactery charge). " \
        "Both apply even in DMs or other servers while you're in the support server. " \
        "Playing inside the support server adds **+#{play_bonus_percent}% LP**. " \
        'Boost milestones at 3, 5, 10, 13, and 20 raise the in-server bonus and the booster bonus, ' \
        'and each tier mails LP to every delver. ' \
        'Stack tag and boost for **Beloved of the Tower**.'
    end

    def milestone_mail_note(tier)
      "The support server reached **#{tier[:boosts]} boosts**. This parcel is **#{comma(tier[:reward])} LP**."
    end

    def tagged_from_user?(user)
      return false unless user

      target = guild_id

      if user.respond_to?(:primary_server)
        ps = user.primary_server
        return false unless ps
        return ps.server_id.to_i == target if ps.respond_to?(:server_id)
      end

      raw =
        if user.respond_to?(:primary_guild)
          user.primary_guild
        elsif user.is_a?(Hash)
          user['primary_guild'] || user[:primary_guild]
        end
      tagged_from_primary_guild?(raw)
    end

    def tagged_from_primary_guild?(raw)
      return false unless raw.is_a?(Hash)

      enabled = raw.key?('identity_enabled') ? raw['identity_enabled'] : raw[:identity_enabled]
      return false unless enabled

      gid = (raw['identity_guild_id'] || raw[:identity_guild_id]).to_i
      gid == guild_id
    end

    def fetch_support_state(bot, user_id)
      result = { booster: false }

      begin
        member = bot.member(guild_id, user_id)
        if member
          role_ids = member.roles.map(&:id)
          # Prefer the configured booster role; premium_since is Discord's
          # native boost flag if the role id ever drifts.
          result[:booster] = role_ids.include?(booster_role_id) ||
                             (member.respond_to?(:boosting?) && member.boosting?)
        else
          result[:booster] = false
        end
      rescue Discordrb::Errors::UnknownUser, Discordrb::Errors::UnknownMember
        result[:booster] = false
      rescue StandardError => e
        warn "[support_bonuses] member lookup failed for #{user_id}: #{e.class}: #{e.message}"
        return nil
      end

      begin
        user_data = JSON.parse(Discordrb::API::User.resolve(bot.token, user_id))
        result[:tag] = tagged_from_primary_guild?(user_data['primary_guild'])
      rescue StandardError => e
        warn "[support_bonuses] user lookup failed for #{user_id}: #{e.class}: #{e.message}"
      end

      result
    end

    def fetch_boost_count(bot)
      server = bot.server(guild_id) if bot.respond_to?(:server)
      if server && server.respond_to?(:booster_count) && !server.booster_count.nil?
        return server.booster_count.to_i
      end

      return nil unless bot.respond_to?(:token) && bot.token

      raw = Discordrb::API::Server.resolve(bot.token, guild_id)
      JSON.parse(raw.to_s)['premium_subscription_count'].to_i
    rescue StandardError => e
      warn "[support_bonuses] boost count lookup failed: #{e.class}: #{e.message}"
      nil
    end

    def settle_milestones!(count)
      return [] unless milestones_supported?

      newly = []
      DB.transaction do
        row = DB[:support_boost_state].where(id: 1).first
        paid = parse_paid(row && row[:paid_milestones])
        held = MILESTONES.select { |tier| count >= tier[:boosts] }.map { |tier| tier[:boosts] }
        newly = MILESTONES.select { |tier| held.include?(tier[:boosts]) && !paid.include?(tier[:boosts]) }
        attrs = { boost_count: count, paid_milestones: held.join(','), updated_at: Time.now }
        if row
          DB[:support_boost_state].where(id: 1).update(attrs)
        else
          DB[:support_boost_state].insert(attrs.merge(id: 1))
        end
      end

      newly.each { |tier| pay_milestone!(tier) }
      newly
    end

    def pay_milestone!(tier)
      return unless defined?(Player)

      Player.each do |player|
        Engine::Mail.deliver_lp!(
          player, tier[:reward],
          subject: 'Support boost milestone',
          note: milestone_mail_note(tier),
          source: 'support_boost'
        )
      end
      Engine::MailChannel.announce_boost!(tier) if defined?(Engine::MailChannel)
    rescue StandardError => e
      warn "[support_bonuses] milestone #{tier[:boosts]} payout failed: #{e.class}: #{e.message}"
    end

    def parse_paid(raw)
      raw.to_s.split(',').map(&:to_i).select(&:positive?)
    end

    def state_for(discord_id)
      id = discord_id.to_i
      return { tag: false, booster: false } unless id.positive?

      @lock.synchronize { (@state[id] || { tag: false, booster: false }).dup }
    end

    def write_state!(discord_id, tag:, booster:, at:)
      id = discord_id.to_i
      return unless id.positive?

      @lock.synchronize do
        @state[id] = { tag: !!tag, booster: !!booster, at: at }
      end
    end

    def discord_id_of(player)
      player.respond_to?(:discord_id) ? player.discord_id : player
    end

    def mult_from_env(key, default)
      raw = ENV[key].to_s.strip
      return default if raw.empty?

      mult = raw.to_f
      mult.positive? ? mult : default
    end

    def percent_of(mult)
      ((mult.to_f - 1.0) * 100).round
    end

    def comma(amount)
      amount.to_i.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse
    end

    private_class_method :tagged_from_primary_guild?, :fetch_support_state, :fetch_boost_count,
                         :settle_milestones!, :pay_milestone!, :parse_paid, :state_for,
                         :write_state!, :discord_id_of, :mult_from_env, :percent_of, :comma
  end

  # Back-compat alias for the first tag-only pass.
  SupportTag = SupportBonuses
end
