# frozen_string_literal: true

module Engine
  # Inbox for delayed rewards. Weekly and season goal LP waits here, season
  # treats that do not fit a full stash wait here, and the owner can post
  # LP or other grants to claim.
  module Mail
    module_function

    PAGE_SIZE = 3
    KINDS = %w[lp treat equipment title achievement curse hybrid tracker purity].freeze

    TREATS = {
      'valentines' => {
        label: 'Chocolate Hearts', aliases: %w[hearts heart],
        grant: ->(player, n) { Engine::Valentines.grant_hearts!(player, n) },
        count: ->(player) { Engine::Valentines.hearts_count(player) },
        max: -> { Engine::Valentines::HEARTS_MAX }
      },
      'mardi_gras' => {
        label: 'King Cake', aliases: %w[cake],
        grant: ->(player, n) { Engine::MardiGras.grant_cake!(player, n) },
        count: ->(player) { Engine::MardiGras.cake_count(player) },
        max: -> { Engine::MardiGras::CAKE_MAX }
      },
      'easter' => {
        label: 'Chocolate Eggs', aliases: %w[eggs egg],
        grant: ->(player, n) { Engine::Easter.grant_eggs!(player, n) },
        count: ->(player) { Engine::Easter.eggs_count(player) },
        max: -> { Engine::Easter::EGGS_MAX }
      },
      'april_fools' => {
        label: "Fool's Sweets", aliases: %w[sweets sweet],
        grant: ->(player, n) { Engine::AprilFools.grant_sweets!(player, n) },
        count: ->(player) { Engine::AprilFools.sweets_count(player) },
        max: -> { Engine::AprilFools::SWEETS_MAX }
      },
      'may_day' => {
        label: 'May Wine', aliases: %w[wine],
        grant: ->(player, n) { Engine::MayDay.grant_wine!(player, n) },
        count: ->(player) { Engine::MayDay.wine_count(player) },
        max: -> { Engine::MayDay::WINE_MAX }
      },
      'midsummer' => {
        label: 'Sun Honey', aliases: %w[honey],
        grant: ->(player, n) { Engine::Midsummer.grant_honey!(player, n) },
        count: ->(player) { Engine::Midsummer.honey_count(player) },
        max: -> { Engine::Midsummer::HONEY_MAX }
      },
      'pride' => {
        label: 'Pride Glitter', aliases: %w[glitter],
        grant: ->(player, n) { Engine::Pride.grant_glitter!(player, n) },
        count: ->(player) { Engine::Pride.glitter_count(player) },
        max: -> { Engine::Pride::GLITTER_MAX }
      },
      'halloween' => {
        label: 'Halloween Candy', aliases: %w[halloween_candy],
        grant: ->(player, n) { Engine::Halloween.grant_candy!(player, n) },
        count: ->(player) { Engine::Halloween.candy_count(player) },
        max: -> { Engine::Halloween::CANDY_MAX }
      },
      'thanksgiving' => {
        label: 'Leftovers', aliases: %w[leftovers leftover],
        grant: ->(player, n) { Engine::Thanksgiving.grant_leftovers!(player, n) },
        count: ->(player) { Engine::Thanksgiving.leftovers_count(player) },
        max: -> { Engine::Thanksgiving::LEFTOVERS_MAX }
      },
      'christmas' => {
        label: 'Stocking Candy', aliases: %w[christmas_candy stocking],
        grant: ->(player, n) { Engine::Christmas.grant_candy!(player, n) },
        count: ->(player) { Engine::Christmas.candy_count(player) },
        max: -> { Engine::Christmas::CANDY_MAX }
      },
      'new_year' => {
        label: 'Champagne Bubbles', aliases: %w[bubbles bubble champagne],
        grant: ->(player, n) { Engine::NewYear.grant_bubbles!(player, n) },
        count: ->(player) { Engine::NewYear.bubbles_count(player) },
        max: -> { Engine::NewYear::BUBBLES_MAX }
      }
    }.freeze

    def supported?
      DB.table_exists?(:player_mail)
    end

    def unclaimed(player)
      return [] unless supported? && player

      DB[:player_mail].where(player_id: player.discord_id, claimed_at: nil).order(:id).all
    end

    def unclaimed_count(player)
      return 0 unless supported? && player

      DB[:player_mail].where(player_id: player.discord_id, claimed_at: nil).count
    end

    def deliver!(player, kind:, amount: 1, item_key: nil, subject: nil, note: nil, source: nil)
      return nil unless supported? && player

      kind = kind.to_s
      return nil unless KINDS.include?(kind)

      amount = amount.to_i
      return nil if amount <= 0 && kind != 'tracker'

      DB[:player_mail].insert(
        player_id: player.discord_id,
        kind: kind,
        item_key: item_key&.to_s,
        amount: amount,
        subject: subject,
        note: note,
        source: source,
        created_at: Time.now
      )
    end

    def deliver_lp!(player, amount, subject:, note: nil, source: nil)
      amount = amount.to_i
      return if amount <= 0 || player.nil?

      if supported?
        deliver!(player, kind: 'lp', amount: amount, subject: subject, note: note, source: source)
      else
        player.grant_weekly_goal_lp!(amount)
      end
    end

    def deliver_treat_overflow!(player, season_key, leftover, source: 'season_goal')
      leftover = leftover.to_i
      return nil if leftover <= 0

      spec = treat_spec(season_key)
      return nil unless spec

      deliver!(
        player,
        kind: 'treat',
        item_key: treat_key(season_key),
        amount: leftover,
        subject: 'Season goal treats',
        note: "These #{spec[:label].downcase} did not fit when the season goal paid.",
        source: source
      )
    end

    def send_to!(players, parcel)
      sent = 0
      Array(players).each do |player|
        next unless player
        next if deliver!(player, **parcel).nil?

        sent += 1
      end
      sent
    end

    def parse_parcel(kind, args)
      kind = kind.to_s.downcase
      kind = 'achievement' if kind == 'ach'
      kind = 'equipment' if kind == 'item'
      kind = 'hybrid' if kind == 'transformation'
      kind = 'purity' if %w[token purity_token purity_tokens].include?(kind)
      return { error: "Unknown mail kind `#{kind}`. Use: #{KINDS.join(', ')}." } unless KINDS.include?(kind)

      case kind
      when 'lp'
        amount = args[0].to_i
        return { error: 'Give an LP amount greater than 0.' } unless amount.positive?

        { kind: 'lp', amount: amount, note: args[1..]&.join(' ').to_s.strip.then { |t| t.empty? ? nil : t },
          subject: 'A parcel from the tower' }
      when 'treat'
        key = treat_key(args[0])
        amount = args[1].to_i
        return { error: "Unknown treat. Use a season key or name: #{treat_help}." } unless key
        return { error: 'Give a treat amount greater than 0.' } unless amount.positive?

        { kind: 'treat', item_key: key, amount: amount,
          note: args[2..]&.join(' ').to_s.strip.then { |t| t.empty? ? nil : t },
          subject: 'A parcel from the tower' }
      when 'equipment'
        name, note = split_note(args)
        return { error: 'Name the equipment to mail.' } if name.empty?

        sync_gear!
        item = ::Equipment.where(Sequel.ilike(:name, "%#{name}%")).first
        return { error: "No item matching `#{name}`." } unless item

        { kind: 'equipment', item_key: item.id.to_s, amount: 1, subject: item.name, note: note }
      when 'title'
        key = args[0].to_s
        return { error: 'Name the title key to mail.' } if key.empty?
        return { error: "Unknown title `#{key}`." } unless Engine::TitleSystem::TITLES.key?(key)

        { kind: 'title', item_key: key, amount: 1, subject: Engine::TitleSystem::TITLES[key][:name],
          note: note_from(args[1..]) }
      when 'achievement'
        id = args[0].to_s
        entry = Engine::TitleSystem.achievement(id)
        return { error: 'Name the achievement id to mail.' } if id.empty?
        return { error: "Unknown achievement `#{id}`." } unless entry

        { kind: 'achievement', item_key: id, amount: 1, subject: entry[:name], note: note_from(args[1..]) }
      when 'curse'
        name, note = split_note(args)
        return { error: 'Name the curse to mail.' } if name.empty?

        Engine::CurseCatalog.sync_to_db!
        curse = Curse.where(Sequel.ilike(:name, "%#{name}%")).first
        return { error: "No curse matching `#{name}`." } unless curse

        { kind: 'curse', item_key: curse.id.to_s, amount: 1, subject: curse.name, note: note }
      when 'hybrid'
        key = args[0].to_s.downcase
        return { error: 'Name the hybrid form key to mail.' } if key.empty?
        return { error: "Unknown form `#{key}`." } unless Engine::TransformationSystem::TRANSFORMATIONS.key?(key)

        spec = Engine::TransformationSystem::TRANSFORMATIONS[key]
        { kind: 'hybrid', item_key: key, amount: 1, subject: spec[:name] || key, note: note_from(args[1..]) }
      when 'tracker'
        key = args[0].to_s
        return { error: 'Name the tracker key and a number.' } if key.empty? || args[1].nil?
        return { error: 'Give a tracker number.' } unless args[1].to_s.match?(/\A-?\d+\z/)

        { kind: 'tracker', item_key: key, amount: args[1].to_i, subject: "Tracker #{key}",
          note: note_from(args[2..]) }
      when 'purity'
        amount = args[0].to_s.match?(/\A\d+\z/) ? args[0].to_i : 1
        return { error: 'Give a purity token amount greater than 0.' } unless amount.positive?

        note_from = args[0].to_s.match?(/\A\d+\z/) ? 1 : 0
        { kind: 'purity', item_key: 'purity_token', amount: amount,
          note: args[note_from..]&.join(' ').to_s.strip.then { |t| t.empty? ? nil : t },
          subject: 'Purity Token' }
      end
    end

    def claim!(player, mail_id)
      return { ok: false, message: 'Mail needs `bundle exec rake db:migrate`.' } unless supported?

      row = DB[:player_mail].where(id: mail_id.to_i, player_id: player.discord_id).first
      return { ok: false, message: 'That parcel is gone.' } unless row
      return { ok: false, message: 'That parcel is already claimed.' } if row[:claimed_at]

      apply_claim!(player, row)
    end

    def claim_all!(player)
      return { ok: false, claimed: 0, left: 0, messages: ['Mail needs `bundle exec rake db:migrate`.'] } unless supported?

      messages = []
      claimed = 0
      unclaimed(player).each do |row|
        result = apply_claim!(player, row)
        messages << result[:message]
        claimed += 1 if result[:claimed]
      end
      left = unclaimed_count(player)
      { ok: claimed.positive? || left.zero?, claimed: claimed, left: left, messages: messages }
    end

    def describe(row)
      kind = row[:kind].to_s
      amount = row[:amount].to_i
      key = row[:item_key].to_s
      title =
        case kind
        when 'lp' then "**#{amount} LP**"
        when 'treat'
          spec = treat_spec(key)
          label = spec ? spec[:label] : key
          "**#{amount} #{label}**"
        when 'equipment'
          item = ::Equipment[key.to_i]
          "**#{item ? item.name : "Equipment ##{key}"}**"
        when 'title'
          spec = Engine::TitleSystem::TITLES[key]
          "**Title: #{spec ? spec[:name] : key}**"
        when 'achievement'
          spec = Engine::TitleSystem.achievement(key)
          "**Achievement: #{spec ? spec[:name] : key}**"
        when 'curse'
          curse = Curse[key.to_i]
          "**Curse: #{curse ? curse.name : key}**"
        when 'hybrid'
          spec = Engine::TransformationSystem::TRANSFORMATIONS[key]
          "**Form: #{spec ? spec[:name] : key}**"
        when 'tracker'
          "**Tracker `#{key}` → #{amount}**"
        when 'purity'
          amount == 1 ? '**Purity Token**' : "**#{amount} Purity Tokens**"
        else
          "**#{kind}**"
        end
      bits = [title]
      bits << row[:subject].to_s unless row[:subject].to_s.empty? || title.include?(row[:subject].to_s)
      bits << "_#{row[:note]}_" unless row[:note].to_s.empty?
      bits.join("\n")
    end

    def note_from(args)
      text = Array(args).join(' ').strip
      text.empty? ? nil : text
    end

    def split_note(args)
      parts = Array(args)
      idx = parts.index('--')
      return [parts.join(' ').strip, nil] unless idx

      [parts[0...idx].join(' ').strip, note_from(parts[(idx + 1)..])]
    end

    def treat_key(token)
      raw = token.to_s.downcase.strip
      return nil if raw.empty?
      return raw if TREATS.key?(raw)

      TREATS.each do |key, spec|
        return key if spec[:aliases].include?(raw)
        return key if spec[:label].downcase == raw
      end
      nil
    end

    def treat_spec(token)
      key = treat_key(token) || token.to_s
      TREATS[key]
    end

    def treat_help
      TREATS.map { |key, spec| "#{key} (#{spec[:label]})" }.join(', ')
    end

    def apply_claim!(player, row)
      kind = row[:kind].to_s
      result =
        case kind
        when 'lp' then claim_lp!(player, row)
        when 'treat' then claim_treat!(player, row)
        when 'equipment' then claim_equipment!(player, row)
        when 'title' then claim_title!(player, row)
        when 'achievement' then claim_achievement!(player, row)
        when 'curse' then claim_curse!(player, row)
        when 'hybrid' then claim_hybrid!(player, row)
        when 'tracker' then claim_tracker!(player, row)
        when 'purity' then claim_purity!(player, row)
        else { ok: false, claimed: false, message: 'That parcel cannot be claimed.' }
        end
      result
    end

    def claim_lp!(player, row)
      amount = row[:amount].to_i
      player.grant_weekly_goal_lp!(amount)
      mark_claimed!(row)
      player.refresh
      { ok: true, claimed: true, message: "Claimed **#{amount} LP** (now `#{player.lp}`)." }
    end

    def claim_treat!(player, row)
      spec = treat_spec(row[:item_key])
      return { ok: false, claimed: false, message: 'That treat parcel is unknown.' } unless spec

      want = row[:amount].to_i
      added = spec[:grant].call(player, want).to_i
      if added <= 0
        have = spec[:count].call(player)
        max = spec[:max].call
        return { ok: false, claimed: false,
                 message: "Your #{spec[:label].downcase} stash is full (**#{have}/#{max}**). Eat some, then claim again." }
      end

      left = want - added
      if left.positive?
        DB[:player_mail].where(id: row[:id], claimed_at: nil).update(amount: left)
        { ok: true, claimed: true,
          message: "Claimed **#{added} #{spec[:label]}**. **#{left}** still wait in the mail — the stash is full." }
      else
        mark_claimed!(row)
        { ok: true, claimed: true, message: "Claimed **#{added} #{spec[:label]}**." }
      end
    end

    def claim_equipment!(player, row)
      sync_gear!
      item = ::Equipment[row[:item_key].to_i]
      return finish_missing!(row, 'That gear is no longer in the tower.') unless item

      grant = player.grant_equipment!(item, auto_equip: false)
      if grant[:ok]
        mark_claimed!(row)
        return { ok: true, claimed: true, message: grant[:message] }
      end
      if grant[:error] == :duplicate
        mark_claimed!(row)
        return { ok: true, claimed: true, message: "You already own **#{item.name}**. The parcel is closed." }
      end

      { ok: false, claimed: false, message: grant[:message] }
    end

    def claim_title!(player, row)
      key = row[:item_key].to_s
      spec = Engine::TitleSystem::TITLES[key]
      return finish_missing!(row, 'That title is no longer in the tower.') unless spec
      if key == 'original_syn' && !Engine::Dev.owner?(player.discord_id)
        return { ok: false, claimed: false, message: '**The Original Syn** recognises one maker.' }
      end

      unless player.earned_titles.include?(key)
        player.update(titles: player.earned_titles | [key])
      end
      mark_claimed!(row)
      { ok: true, claimed: true, message: "Claimed title **#{spec[:name]}**." }
    end

    def claim_achievement!(player, row)
      id = row[:item_key].to_s
      spec = Engine::TitleSystem.achievement(id)
      return finish_missing!(row, 'That achievement is no longer in the tower.') unless spec

      unless player.earned_achievements.include?(id)
        player.update(achievements: player.earned_achievements | [id])
      end
      mark_claimed!(row)
      { ok: true, claimed: true, message: "Claimed achievement **#{spec[:name]}**." }
    end

    def claim_curse!(player, row)
      curse = Curse[row[:item_key].to_i]
      return finish_missing!(row, 'That curse is no longer in the tower.') unless curse

      player.afflict!(curse)
      mark_claimed!(row)
      { ok: true, claimed: true, message: "Claimed curse **#{curse.name}**." }
    end

    def claim_hybrid!(player, row)
      key = row[:item_key].to_s
      spec = Engine::TransformationSystem::TRANSFORMATIONS[key]
      return finish_missing!(row, 'That form is no longer in the tower.') unless spec
      return { ok: false, claimed: false, message: 'Forms need `bundle exec rake db:migrate`.' } unless player.transformations_supported?
      if key == 'syn_fae' && !Engine::Dev.owner?(player.discord_id)
        return { ok: false, claimed: false, message: '**Syn Fae** recognises one maker.' }
      end

      player.update(transformations: player.unlocked_transformations | [key])
      mark_claimed!(row)
      { ok: true, claimed: true, message: "Unlocked **#{spec[:name] || key}**." }
    end

    def claim_tracker!(player, row)
      key = row[:item_key].to_s
      player.set_tracker!(key, row[:amount].to_i)
      mark_claimed!(row)
      { ok: true, claimed: true, message: "Tracker `#{key}` = #{player.tracker(key)}." }
    end

    def claim_purity!(player, row)
      amount = [row[:amount].to_i, 1].max
      have = player.grant_purity_tokens!(amount)
      mark_claimed!(row)
      label = amount == 1 ? 'Purity Token' : "#{amount} Purity Tokens"
      { ok: true, claimed: true, message: "Claimed **#{label}** (now **#{have}**)." }
    end

    def mark_claimed!(row)
      DB[:player_mail].where(id: row[:id], claimed_at: nil).update(claimed_at: Time.now)
    end

    def finish_missing!(row, message)
      mark_claimed!(row)
      { ok: false, claimed: true, message: message }
    end

    def sync_gear!
      Engine::Shop.sync_to_db!
      Engine::Treasure.sync_to_db!
      Engine::Legendaries.sync_to_db!
      Engine::BossFights.sync_trophies!
      Engine::Wardrobe.sync_dev_gear!
    end
  end
end
