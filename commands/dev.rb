# frozen_string_literal: true

module Commands
  module Dev
    extend Discordrb::EventContainer
    extend Discordrb::Commands::CommandContainer

    COLOUR = 0x2f3136

    FIELDS = {
      'level' => :level, 'lvl' => :level,
      'lp' => :lp, 'lust' => :lust, 'defiance' => :defiance, 'hp' => :defiance,
      'str' => :strength, 'strength' => :strength,
      'agi' => :agility, 'agility' => :agility,
      'res' => :resistance, 'resistance' => :resistance,
      'sub' => :submission, 'submission' => :submission,
      'floor' => :current_floor, 'cycle' => :current_cycle
    }.freeze

    STAFF_HELP = [
      [
        '`e,dev [user id] <command>` — target that delver, or yourself',
        '`e,dev help` — this list',
        '`e,dev debug` — one-hit kills, no monster turns, sure flee and satisfy',
        '`e,dev info` — stats, run, combat, and lists',
        '`e,dev set <stat> <n>` — level, lp, lust, defiance, str, agi, res, sub, floor, cycle',
        '`e,dev heal` — full defiance, base lust'
      ],
      [
        '`e,dev curse <name>` · `e,dev uncurse <name|all>`',
        '`e,dev item <name>` · `e,dev unitem <name|all>`',
        '`e,dev tracker <key> <n>`',
        '`e,dev title <key|all>` · `e,dev achievement <id|all>` · `e,dev wipeprogress`',
        '`e,dev hybrid <key|all|none>` — unlock or lock hybrid forms',
        '`e,dev bond <0-10>` — set the worn form\'s bond stage',
        '`e,dev unlockcursed` — unlock every Cursed Shop item',
        '`e,dev conditions [clear]`'
      ],
      [
        '`e,dev win` · `e,dev boss` · `e,dev relic <name>` · `e,dev finalboss`',
        '`e,dev elite [affix]` · `e,dev event <key|list>` · `e,dev npc <id> [stage]`',
        '`e,dev cycle` — finish the cycle now',
        '`e,dev reset` — defeat reset, progression kept',
        '`e,dev week` — show the current weekly or season override',
        '`e,dev weekgoal` · `e,dev seasongoal` — show the shared goals',
        '`e,dev totals` — community totals for the whole tower',
        '`win`, `boss`, `relic`, `finalboss`, `elite`, `event`, and `npc` play on your own screen'
      ]
    ].freeze

    OWNER_HELP = [
      [
        '`e,dev [user id] <command>` — target that delver, or yourself',
        '`e,dev help` — this list',
        '`e,dev debug` — one-hit kills, no monster turns, sure flee and satisfy',
        '`e,dev info` — stats, run, combat, and lists',
        '`e,dev set <stat> <n>` — level, lp, lust, defiance, str, agi, res, sub, floor, cycle',
        '`e,dev heal` — full defiance, base lust'
      ],
      [
        '`e,dev curse <name>` · `e,dev uncurse <name|all>`',
        '`e,dev item <name>` · `e,dev unitem <name|all>`',
        '`e,dev tracker <key> <n>`',
        '`e,dev title <key|all>` · `e,dev achievement <id|all>` · `e,dev wipeprogress`',
        '`e,dev hybrid <key|all|none>` — unlock or lock hybrid forms',
        '`e,dev bond <0-10>` — set the worn form\'s bond stage',
        '`e,dev unchimera` — drop the secondary form from every chimera and leave the primary',
        '`e,dev unlockcursed` — unlock every Cursed Shop item',
        '`e,dev conditions [clear]`'
      ],
      [
        '`e,dev win` · `e,dev boss` · `e,dev relic <name>` · `e,dev finalboss`',
        '`e,dev elite [affix]` · `e,dev event <key|list>` · `e,dev npc <id> [stage]`',
        '`e,dev cycle` — finish the cycle now',
        '`e,dev reset` — defeat reset, progression kept',
        '`e,dev week [key|auto]`',
        '`e,dev weekgoal` · `e,dev weekgoal add <n>` — show or advance the weekly goal',
        '`e,dev seasongoal` · `e,dev seasongoal add <n>` — show or advance the season goal',
        '`e,dev totals` — community totals for the whole tower',
        '`e,dev syn` · `e,dev synlock` · `e,dev mail` · `e,dev resetleaderboard` — owner only',
        '`win`, `boss`, `relic`, `finalboss`, `elite`, `event`, and `npc` play on your own screen'
      ],
      [
        '`e,dev mail help` — this mail list',
        '`e,dev mail` deletes your message. The reply posts in the mail log channel.',
        '`e,dev mail all lp <n> [note]`',
        '`e,dev mail all treat <season|name> <n> [note]`',
        '`e,dev mail all equipment <name> [-- note]` · `item` also works',
        '`e,dev mail all title <key> [note]` · `e,dev mail all achievement <id> [note]`',
        '`e,dev mail all curse <name> [-- note]` · `e,dev mail all hybrid <key> [note]`',
        '`e,dev mail all tracker <key> <n> [note]`',
        '`e,dev mail all purity [n] [note]` · `token` also works',
        '`e,dev mail all title before_the_tower_turned [note]` — pre-2.0 delvers',
        '`e,dev mail <user id> <kind> …` — one delver instead of everyone',
        'Treat keys: valentines/hearts, mardi_gras/cake, easter/eggs, april_fools/sweets, may_day/wine, midsummer/honey, pride/glitter, halloween, thanksgiving/leftovers, christmas, new_year/bubbles',
        'Parcels wait on `/equipment` → Mail until the delver claims them'
      ]
    ].freeze

    OWNER_ONLY = %w[mail syn synlock unchimera resetleaderboard].freeze

    # Owner mail confirmations leave the channel the command was typed in.
    MAIL_LOG_GUILD_ID = Engine::MailChannel::GUILD_ID
    MAIL_LOG_CHANNEL_ID = Engine::MailChannel::CHANNEL_ID

    module_function

    # These open a fight or a scene whose buttons follow the person who typed
    # the command. They cannot safely drive someone else's delver.
    SELF_ONLY = %w[win boss relic finalboss elite event npc].freeze

    def reply(event, text)
      note = Thread.current[:eros_dev_target]
      text = "#{note}\n#{text}" if note
      channel = Thread.current[:eros_mail_reply_channel]
      if channel
        ErosUI.send_v2(channel, colour: COLOUR, owner_id: event.user.id) { |c| c.text_display(content: text[0, 3900]) }
      else
        ErosUI.reply_v2(event, colour: COLOUR) { |c| c.text_display(content: text[0, 3900]) }
      end
    end

    # `e,dev mail` and `e,dev <user id> mail` both count. Only a developer
    # may slip this command past the NSFW channel gate.
    def mail_command?(name, arguments, event = nil)
      return false unless name.to_s == 'dev'
      return false if event && !Engine::Dev.developer?(event.user.id)

      args = Array(arguments)
      return true if args[0].to_s.downcase == 'mail'

      !snowflake(args[0]).nil? && args[1].to_s.downcase == 'mail'
    end

    def prepare_mail_privacy!(event)
      delete_mail_command!(event)
      channel = mail_log_channel(event)
      if channel
        Thread.current[:eros_mail_reply_channel] = channel
      else
        warn '[dev mail] mail log channel is unreachable; replying in the command channel.'
        Thread.current[:eros_mail_reply_channel] = event.channel
      end
    end

    def delete_mail_command!(event)
      message = event.respond_to?(:message) ? event.message : nil
      message&.delete
    rescue StandardError => e
      warn "[dev mail] could not delete the command message: #{e.message}"
    end

    def mail_log_channel(event)
      Engine::MailChannel.install!(event.bot) if event.respond_to?(:bot) && event.bot
      Engine::MailChannel.channel
    rescue StandardError => e
      warn "[dev mail] could not resolve the mail log channel: #{e.message}"
      nil
    end

    def snowflake(token)
      raw = token.to_s[/\A<@!?(\d+)>\z/, 1] || token.to_s
      raw.match?(/\A\d{17,20}\z/) ? raw.to_i : nil
    end

    def find_player(event, discord_id = event.user.id)
      player = Player[discord_id.to_i]
      player&.sync_cycle_attempt!
      return player if player

      if discord_id.to_i == event.user.id.to_i
        reply(event, 'No delver — `e,create` first.')
      else
        reply(event, "No delver for `#{discord_id}`.")
      end
      nil
    end

    def show_help(event, page = 0, notice: nil)
      pages = help_pages(event.user.id)
      page = page.to_i.clamp(0, pages.size - 1)
      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: notice) if notice
        c.text_display(content: pages[page].join("\n"))
        c.row do |row|
          row.button(label: 'Prev', style: :secondary, custom_id: "eros:devhelp:#{page - 1}:#{event.user.id}",
                     disabled: page.zero?)
          row.button(label: 'Next', style: :secondary, custom_id: "eros:devhelp:#{page + 1}:#{event.user.id}",
                     disabled: page >= pages.size - 1)
        end
      end
    end

    button(custom_id: /^eros:devhelp:-?\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)
      next unless Engine::Dev.developer?(event.user.id)

      page = event.custom_id[/\Aeros:devhelp:(-?\d+):\d+\z/, 1].to_i
      Commands::Dev.show_help(event, page)
    end

    def debug_for(event, target_id)
      unless Engine::Dev.developer?(target_id)
        return reply(event, 'Debug mode only applies to a developer, co-developer, or bug tester.')
      end

      on = Engine::Dev.toggle_debug!(target_id)
      whose = target_id.to_i == event.user.id.to_i ? 'you' : "`#{target_id}`"
      reply(event, "Debug mode **#{on ? 'ON' : 'OFF'}** for #{whose}.")
    end

    def dispatch(event, sub, args)
      sub = sub.to_s
      target_id = event.user.id.to_i
      if (id = snowflake(sub))
        target_id = id
        sub = args.shift.to_s
      end
      sub = sub.downcase
      prepare_mail_privacy!(event) if sub == 'mail'
      return show_help(event, args[0]) if sub.empty? || sub == 'help'
      return refuse_owner_only(event, sub) if owner_only_command?(sub, args) && !Engine::Dev.owner?(event.user.id)
      if sub == 'unchimera'
        count = Engine::TransformationSystem.unchimera_all!
        return reply(event, "Collapsed **#{count}** chimera#{count == 1 ? '' : 's'} to the primary form. The secondary form was dropped.")
      end
      return debug_for(event, target_id) if sub == 'debug'
      return set_week(event, args[0].to_s.downcase) if sub == 'week'
      if sub == 'weekgoal'
        return reply(event, 'Weekly goals need `bundle exec rake db:migrate`.') unless Engine::WeeklyGoal.supported?
        if args[0].to_s == 'add'
          row = Engine::WeeklyGoal.add_progress!(args[1].to_i)
          return reply(event, row ? Engine::WeeklyGoal.status_line : 'No weekly goal is active.')
        end
        return reply(event, Engine::WeeklyGoal.status_line || 'No weekly goal is active.')
      end
      if sub == 'seasongoal'
        return reply(event, 'Season goals need `bundle exec rake db:migrate`.') unless Engine::SeasonGoal.supported?
        if args[0].to_s == 'add'
          row = Engine::SeasonGoal.add_progress!(args[1].to_i)
          return reply(event, row ? Engine::SeasonGoal.status_line : 'No season goal is active.')
        end
        return reply(event, Engine::SeasonGoal.status_line || 'No season goal is active.')
      end
      return send_mail(event, args, target_id) if sub == 'mail'
      return reply(event, Engine::ProfileSystem.community_totals_text) if sub == 'totals'
      if sub == 'resetleaderboard'
        count = Engine::ProfileSystem.reset_leaderboards!
        return reply(event, "Leaderboards cleared for **#{count}** delver#{count == 1 ? '' : 's'}. All-time and weekly rankings start from the next climb. Career progress, titles, and community totals are unchanged.")
      end

      if SELF_ONLY.include?(sub) && target_id != event.user.id.to_i
        return reply(event, "`#{sub}` plays out on your own screen. Run it without a user id.")
      end

      player = find_player(event, target_id) or return
      if target_id != event.user.id.to_i
        Thread.current[:eros_dev_target] = "Target **#{player.display_name}** · `#{player.discord_id}`"
      end

      case sub
      when 'info' then info(event, player)
      when 'syn' then grant_syn_set(event, player)
      when 'synlock' then toggle_syn_lock(event, player)
      when 'set' then set_field(event, player, args[0], args[1])
      when 'heal'
        player.update(defiance: player.max_defiance, lust: player.base_lust)
        reply(event, "Healed: defiance #{player.defiance}/#{player.max_defiance}, lust #{player.lust}.")
      when 'curse' then give_curse(event, player, args.join(' '))
      when 'uncurse' then remove_curse(event, player, args.join(' '))
      when 'item' then give_item(event, player, args.join(' '))
      when 'unitem' then remove_item(event, player, args.join(' '))
      when 'tracker'
        player.set_tracker!(args[0].to_s, args[1].to_i)
        reply(event, "Tracker `#{args[0]}` = #{player.tracker(args[0])}.")
      when 'title' then grant_titles(event, player, args[0].to_s)
      when 'achievement', 'ach' then grant_achievements(event, player, args[0].to_s)
      when 'hybrid', 'transformation' then grant_hybrids(event, player, args[0].to_s.downcase)
      when 'bond'
        key = player.active_transformation_key
        return reply(event, 'Wear a hybrid form first.') unless key

        stage = args[0].to_i.clamp(0, 10)
        count = stage.zero? ? 0 : Engine::TransformationSystem::DEEPEN_THRESHOLDS[stage - 1]
        player.set_tracker!("form_deepen_#{key}", count)
        reply(event, "**#{player.active_transformation_name}** bond set to stage **#{stage}**/10.")
      when 'wipeprogress'
        player.update(titles: [], achievements: [], selected_title: nil, trackers: {})
        reply(event, 'Titles, achievements, and trackers wiped.')
      when 'unlockcursed'
        Engine::Treasure.all_mimic_templates.each { |t| player.remember!('mimics_removed', t[:name]) }
        reply(event, 'Every Cursed Shop item unlocked.')
      when 'win' then win(event, player)
      when 'boss' then jump_to_boss(event, player, next_boss_floor(player))
      when 'relic' then force_relic(event, player, args.join(' '))
      when 'finalboss' then jump_to_boss(event, player, Engine::Tower::FINAL_BOSS_FLOOR)
      when 'cycle'
        Eros.clear_encounter!(player)
        player.clear_event!
        clear = player.complete_cycle!
        lines = ["Cycle #{clear[:cleared_cycle]} complete → now Cycle #{clear[:new_cycle]} (+#{clear[:lp]} LP)."]
        reply(event, (lines + player.check_progress!).join("\n"))
      when 'reset'
        Eros.clear_encounter!(player)
        loss = player.reset_run!
        reply(event, "Run reset. Lost: #{loss.inspect}")
      when 'event' then force_event(event, player, args[0].to_s.downcase)
      when 'npc' then force_npc(event, player, args[0].to_s.downcase, args[1])
      when 'elite' then force_elite(event, player, args[0].to_s.downcase)
      when 'conditions', 'condition'
        player.clear_conditions! if args[0].to_s.casecmp?('clear')
        list = player.condition_list.map { |c| "• **#{c['name']}** (#{c['floors']} floors) — #{c['summary']}" }
        reply(event, list.empty? ? 'No active conditions.' : list.join("\n"))
      else
        show_help(event, 0, notice: "Unknown dev command `#{sub}`.")
      end
    ensure
      Thread.current[:eros_dev_target] = nil
      Thread.current[:eros_mail_reply_channel] = nil
    end

    # One text display, kept under Discord's 4000-character component cap.
    INFO_LIMIT = 3400
    INFO_BUCKETS = [
      ['run', 'Run', 'Floors, cycles, LP, traps, climaxes'],
      ['combat', 'Combat', 'Kills, defeats, bosses'],
      ['submissions', 'Submissions', 'Submissions by kind'],
      ['events', 'Events', 'Room and fetish counters'],
      ['lists', 'Lists', 'Bosses, curses, badges, and other stored names'],
      ['other', 'Other', 'Leftover counters']
    ].freeze

    def info(event, player)
      show_info(event, player, 'overview')
    end

    def show_info(event, player, page)
      player.refresh
      pages = info_catalog(player)
      current = pages.find { |entry| entry[:value] == page } || pages.first
      ErosUI.reply_v2(event, colour: COLOUR) do |container|
        container.text_display(content: current[:text])
        container.row do |row|
          row.string_select(
            custom_id: "eros:dev:info:#{player.discord_id}:#{event.user.id}",
            placeholder: 'Jump to a category…',
            min_values: 1, max_values: 1
          ) do |menu|
            pages.each do |entry|
              menu.option(
                label: entry[:label],
                value: entry[:value],
                description: entry[:blurb],
                default: entry[:value] == current[:value]
              )
            end
          end
        end
      end
    end

    def info_catalog(player)
      data = player.tracker_hash.transform_keys(&:to_s)
      grouped = Hash.new { |hash, key| hash[key] = [] }
      data.keys.sort.each { |key| grouped[info_bucket(key, data[key])] << key }

      pages = [{
        value: 'overview',
        label: 'Overview',
        blurb: 'Stats, body, and content options',
        text: info_header(player)
      }]
      INFO_BUCKETS.each do |key, label, blurb|
        keys = grouped[key]
        next if keys.empty?

        chunks = info_bucket_chunks(player, data, label, keys, key == 'lists')
        chunks.each_with_index do |text, index|
          suffix = chunks.size > 1 ? " #{index + 1}" : ''
          range = "#{keys.first} – #{keys.last}"
          pages << {
            value: "#{key}#{suffix.tr(' ', '-')}",
            label: "#{label}#{suffix}",
            blurb: (chunks.size > 1 ? range : blurb)[0, 100],
            text: text
          }
        end
      end
      pages
    end

    def info_bucket(key, value)
      return 'lists' if value.is_a?(Array) || value.is_a?(Hash)
      return 'submissions' if key.end_with?('_submissions') || key == 'submissions'
      return 'run' if key == 'events_escaped' || key.match?(/floor|cycle|depth|lp_earned|trap|treasure|climax|flee|chest|rooms_/)
      return 'combat' if key.end_with?('_defeats') || key.match?(/\A(?:monsters_killed|bosses_|tentacle_pit)/)
      return 'events' if key.include?('event') || key.end_with?('_encounters') || key.end_with?('_transformations')

      'other'
    end

    def info_bucket_chunks(player, data, label, keys, lists)
      heading = "**#{player.display_name}** · `#{player.discord_id}`\n**#{label}**\n"
      lines = lists ? info_list_lines(data, keys) : info_scalar_lines(data, keys)
      budget = INFO_LIMIT - heading.length - (lists ? 1 : 8)
      budget = 200 if budget < 200
      chunk_lines(lines, budget).map do |chunk|
        body = lists ? chunk.join("\n") : "```\n#{chunk.join("\n")}\n```"
        "#{heading}#{body}"[0, INFO_LIMIT]
      end
    end

    def info_scalar_lines(data, keys)
      width = keys.map(&:length).max
      keys.map { |key| "#{key.ljust(width)}  #{grouped_number(data[key])}" }
    end

    def info_list_lines(data, keys)
      lines = []
      keys.each do |key|
        value = data[key]
        items = value.is_a?(Hash) ? value.map { |child, child_value| "#{child}: #{child_value}" } : Array(value).map(&:to_s)
        next if items.empty?

        lines << "**#{key}** (#{items.size})"
        line = +''
        items.each do |item|
          item = item[0, 200]
          piece = line.empty? ? item : ", #{item}"
          if line.length + piece.length > 240 && !line.empty?
            lines << line
            line = item.dup
          else
            line << piece
          end
        end
        lines << line unless line.empty?
        lines << ''
      end
      lines
    end

    def chunk_lines(lines, budget)
      pages = []
      buf = []
      size = 0
      lines.each do |line|
        line = line[0, budget]
        addition = line.length + 1
        if size + addition > budget && buf.any?
          pages << buf
          buf = [line]
          size = addition
        else
          buf << line
          size += addition
        end
      end
      pages << buf unless buf.empty?
      pages.empty? ? [['_none_']] : pages
    end

    def info_header(player)
      [
        "**#{player.display_name}** · `#{player.discord_id}`",
        "Debug **#{Engine::Dev.debug?(player) ? 'on' : 'off'}** · Syn lock **#{player.syn_locked? ? 'on' : 'off'}**",
        '',
        "**Level** #{player.level}",
        "**STR** #{player.strength} → #{player.effective_strength} · " \
          "**AGI** #{player.agility} → #{player.effective_agility} · " \
          "**RES** #{player.resistance} → #{player.effective_resistance} · " \
          "**SUB** #{player.submission}",
        "**Defiance** #{player.defiance}/#{player.max_defiance} · **Lust** #{player.lust} · **LP** #{grouped_number(player.lp)}",
        "**Cycle** #{player.current_cycle} · **Floor** #{player.current_floor} · " \
          "**Highest boss** #{player.highest_boss_defeated}",
        "**Titles** #{player.earned_titles.size} · **Achievements** #{player.earned_achievements.size}",
        info_body(player),
        info_content(player)
      ].join("\n")
    end

    def info_body(player)
      sizes = player.body_sizes.is_a?(Hash) ? player.body_sizes.transform_keys(&:to_s) : {}
      return '**Body:** —' if sizes.empty?

      order = %w[breasts butt penis]
      keys = order.select { |key| sizes.key?(key) } + (sizes.keys.map(&:to_s) - order)
      parts = keys.filter_map do |key|
        next unless sizes.key?(key)

        label = Engine::ContentOptions::BODY_SIZES.dig(key, :label) || key.capitalize
        raw = sizes[key]
        shown = Engine::ContentOptions.size_label(key, raw)
        shown = shown.to_s.capitalize if shown.to_s == raw.to_s
        "#{label} #{shown}"
      end
      "**Body:** #{parts.join(' · ')}"
    end

    def info_content(player)
      catalog = Engine::ContentOptions::PREFERENCES
      off = catalog.filter_map { |key, spec| spec[:label] unless Engine::ContentOptions.enabled?(player, key) }
      stored = player.preferences.is_a?(Hash) ? player.preferences : {}
      extra = stored.keys.map(&:to_s) - catalog.keys
      line = off.empty? ? '**Content:** all on' : "**Content off:** #{off.join(', ')}"
      return line if extra.empty?

      "#{line}\n**Extra prefs:** #{extra.sort.join(', ')}"
    end

    def grouped_number(value)
      return value.to_s unless value.is_a?(Integer)

      sign = value.negative? ? '-' : ''
      digits = value.abs.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse
      "#{sign}#{digits}"
    end

    def set_field(event, player, field, value)
      column = FIELDS[field.to_s.downcase]
      return reply(event, "Unknown field. Use: #{FIELDS.keys.uniq.join(', ')}") unless column
      return reply(event, 'Give a number.') unless value.to_s.match?(/\A-?\d+\z/)

      n = value.to_i
      n = [n, 1].max if %i[level current_floor current_cycle strength agility resistance].include?(column)
      n = [n, 0].max
      if column == :current_floor
        player.note_floor_reached!(n)
        player.update(highest_boss_defeated: [(n - 1) / 5 * 5, 0].max)
      else
        player.update(column => n)
      end
      player.clamp_defiance!
      reply(event, "Set **#{column}** = #{player.refresh[column]}.")
    end

    def give_curse(event, player, name)
      Engine::CurseCatalog.sync_to_db!
      if name.strip.casecmp?('all')
        added = Curse.all.count { |curse| player.afflict!(curse) }
        return reply(event, "Afflicted with **every curse in the catalogue** — #{added} newly applied. (Yes, all of them. Dev tools.)")
      end

      curse = Curse.where(Sequel.ilike(:name, "%#{name}%")).first
      return reply(event, "No curse matching `#{name}`.") if name.empty? || curse.nil?

      added = player.afflict!(curse)
      reply(event, added ? "Afflicted **#{curse.name}**." : "Already has **#{curse.name}**.")
    end

    def remove_curse(event, player, name)
      ds = DB[:player_curses].where(player_id: player.discord_id)
      unless name.casecmp?('all')
        curse = player.curses_dataset.where(Sequel.ilike(Sequel[:curses][:name], "%#{name}%")).first
        return reply(event, "No active curse matching `#{name}`.") unless curse

        ds = ds.where(curse_id: curse.id)
      end
      count = ds.delete
      player.clamp_defiance!
      reply(event, "Removed #{count} curse(s).")
    end

    MAKER_REFUSAL = "**Syn's gear** stirs, recognises that you are not its maker, and will not " \
                    'be worn. Some things have exactly one owner.'

    MAIL_HELP = (['**Dev commands** · mail, owner only'] + OWNER_HELP.last).join("\n")

    def help_pages(user_id)
      source = Engine::Dev.owner?(user_id) ? OWNER_HELP : STAFF_HELP
      total = source.size
      source.each_with_index.map do |lines, index|
        label = Engine::Dev.owner?(user_id) && index == total - 1 ? ' · mail, owner only' : ''
        ["**Dev commands** · page #{index + 1}/#{total}#{label}"] + lines
      end
    end

    def owner_only_command?(sub, args)
      return true if OWNER_ONLY.include?(sub.to_s)
      return true if sub.to_s == 'week' && !args[0].to_s.empty?
      return true if %w[weekgoal seasongoal].include?(sub.to_s) && args[0].to_s == 'add'

      false
    end

    def refuse_owner_only(event, sub)
      reply(event, "`e,dev #{sub}` is owner only.")
    end

    def send_mail(event, args, target_id)
      return reply(event, 'Mail is owner only.') unless Engine::Dev.owner?(event.user.id)
      return reply(event, 'Mail needs `bundle exec rake db:migrate`.') unless Engine::Mail.supported?

      head = args[0].to_s.downcase
      return reply(event, MAIL_HELP) if head.empty? || head == 'help'

      recipient = head
      rest = args[1..] || []
      if target_id.to_i != event.user.id.to_i && Engine::Mail::KINDS.include?(head)
        recipient = target_id.to_s
        rest = args
      end

      players =
        if recipient == 'all'
          Player.all
        elsif (id = snowflake(recipient))
          player = Player[id]
          return reply(event, "No delver for `#{id}`.") unless player

          [player]
        else
          return reply(event, "Name `all` or a user id, then the parcel. `e,dev mail help` lists the kinds.")
        end

      kind = rest[0].to_s
      parcel = Engine::Mail.parse_parcel(kind, rest[1..] || [])
      return reply(event, parcel[:error]) if parcel[:error]

      sent = 0
      skipped = 0
      players.each do |player|
        if mail_blocked?(player, parcel)
          skipped += 1
          next
        end
        next if Engine::Mail.deliver!(player, **parcel).nil?

        sent += 1
      end

      whose = recipient == 'all' ? 'every delver' : "`#{recipient}`"
      skip_note = skipped.positive? ? " Skipped **#{skipped}** who cannot hold that parcel." : ''
      parcel_line = Engine::Mail.describe(
        kind: parcel[:kind], amount: parcel[:amount], item_key: parcel[:item_key],
        subject: parcel[:subject], note: parcel[:note]
      )
      reply(event, "Mailed #{parcel_line} to #{whose} — **#{sent}** inbox#{sent == 1 ? '' : 'es'}.#{skip_note}")
    end

    def mail_blocked?(player, parcel)
      case parcel[:kind]
      when 'equipment'
        item = ::Equipment[parcel[:item_key].to_i]
        item && item.stat_modifiers.is_a?(Hash) && item.stat_modifiers['dev_only'] && !Engine::Dev.owner?(player.discord_id)
      when 'title'
        parcel[:item_key].to_s == 'original_syn' && !Engine::Dev.owner?(player.discord_id)
      when 'hybrid'
        parcel[:item_key].to_s == 'syn_fae' && !Engine::Dev.owner?(player.discord_id)
      else
        false
      end
    end

    def grant_syn_set(event, player)
      return reply(event, MAKER_REFUSAL) unless Engine::Dev.owner?(event.user.id)

      Engine::Wardrobe.sync_dev_gear!
      lines = Engine::Wardrobe::DEV_GEAR.map { |spec| wear_syn_piece(player, spec[:name]) }
      reply(event, lines.join("\n"))
    end

    def wear_syn_piece(player, name)
      item = ::Equipment.where(name: name).first
      return "Missing **#{name}**." unless item

      unless player.owns_equipment?(item.id)
        grant = player.grant_equipment!(item, auto_equip: false)
        return grant[:message] unless grant[:ok]
      end

      current = player.equipment_for_slot(item.slot)
      lifted = nil
      if current && current.cursed && current.id != item.id
        DB[:player_equipment]
          .where(player_id: player.discord_id, equipment_id: current.id)
          .update(is_equipped: false)
        lifted = current.name
      end

      result = player.equip_item(item.id)
      line = result[:ok] ? "Wearing **#{item.name}**." : result[:message]
      lifted ? "#{line} **#{lifted}** is in the pack." : line
    end

    def toggle_syn_lock(event, player)
      return reply(event, MAKER_REFUSAL) unless Engine::Dev.owner?(event.user.id)

      on = !player.tracker('syn_lock').positive?
      player.set_tracker!('syn_lock', on ? 1 : 0)
      reply(event, "Syn lock **#{on ? 'ON' : 'OFF'}**.")
    end

    def give_item(event, player, name)
      Engine::Shop.sync_to_db!
      Engine::Treasure.sync_to_db!
      Engine::BossFights.sync_trophies!
      Engine::Wardrobe.sync_dev_gear!
      item = ::Equipment.where(Sequel.ilike(:name, "%#{name}%")).first
      return reply(event, "No item matching `#{name}`.") if name.empty? || item.nil?

      reply(event, player.grant_equipment!(item)[:message])
    end

    def remove_item(event, player, name)
      ds = DB[:player_equipment].where(player_id: player.discord_id)
      unless name.casecmp?('all')
        item = player.equipment_dataset.where(Sequel.ilike(Sequel[:equipment][:name], "%#{name}%")).first
        return reply(event, "You don't own an item matching `#{name}`.") unless item

        ds = ds.where(equipment_id: item.id)
      end
      count = ds.delete
      player.clamp_defiance!
      reply(event, "Deleted #{count} item(s).")
    end

    def grant_titles(event, player, key)
      keys = key == 'all' ? Engine::TitleSystem::TITLES.keys.dup : [key]
      unless Engine::Dev.owner?(event.user.id)
        if keys.include?('original_syn')
          return reply(event, '**The Original Syn** recognises one maker.') if key != 'all'

          keys -= ['original_syn']
        end
      end
      unknown = keys.reject { |k| Engine::TitleSystem::TITLES.key?(k) }
      return reply(event, "Unknown title `#{key}`. Keys: #{Engine::TitleSystem::TITLES.keys.join(', ')}") if unknown.any?

      player.update(titles: (player.earned_titles | keys))
      note = key == 'all' && !Engine::Dev.owner?(event.user.id) ? ' **The Original Syn** was left out.' : ''
      reply(event, "Granted #{keys.size} title(s).#{note}")
    end

    def grant_hybrids(event, player, key)
      all = Engine::TransformationSystem::TRANSFORMATIONS.keys
      return reply(event, 'Run `bundle exec rake db:migrate` first.') unless player.transformations_supported?

      if key == 'none'
        player.update(transformations: [], active_transformation: nil)
        return reply(event, 'All hybrid forms locked.')
      end

      keys = key == 'all' ? all.dup : [key]
      return reply(event, "Unknown form `#{key}`. Keys: #{all.join(', ')}") unless (keys - all).empty?

      unless Engine::Dev.owner?(event.user.id)
        if keys.include?('syn_fae')
          return reply(event, '**Syn Fae** recognises one maker.') if key != 'all'

          keys -= ['syn_fae']
        end
      end

      player.update(transformations: player.unlocked_transformations | keys)
      note = key == 'all' && !Engine::Dev.owner?(event.user.id) ? ' **Syn Fae** was left out.' : ''
      reply(event, "Unlocked #{keys.size} hybrid form(s).#{note}")
    end

    def grant_achievements(event, player, id)
      ids = id == 'all' ? Engine::TitleSystem::ACHIEVEMENTS.map { |a| a[:id] } : [id]
      unknown = ids.reject { |i| Engine::TitleSystem.achievement(i) }
      if unknown.any?
        return reply(event, "Unknown achievement `#{id}`. IDs: #{Engine::TitleSystem::ACHIEVEMENTS.map { |a| a[:id] }.join(', ')}")
      end

      player.update(achievements: (player.earned_achievements | ids))
      reply(event, "Granted #{ids.size} achievement(s) (no LP rewards).")
    end

    def win(event, player)
      enc = Eros.encounter_for(player)
      return reply(event, 'Not in combat.') unless enc

      debug_was = Engine::Dev.debug?(player)
      Eros.set_encounter!(player, enc.merge(hp: 1))
      Engine::Dev::DEBUG << player.discord_id
      begin
        Commands::Combat.run_action(event, :fight)
      ensure
        Engine::Dev::DEBUG.delete(player.discord_id) unless debug_was
      end
    end

    def force_event(event, player, key)
      keys = Engine::RandomEvents::EVENT_KEYS
      unless keys.include?(key)
        return reply(event, "Event keys:\n#{keys.map { |k| "`#{k}`" }.join(' ')}")
      end

      Eros.clear_encounter!(player)
      player.clear_event!
      result = Engine::RandomEvents.start!(player, key: key)
      Commands::Explore.render_event(event, player, result)
    end

    def force_npc(event, player, id, stage)
      if id == 'reset'
        player.set_tracker!(Engine::NPCSystem::PROGRESS_KEY, {})
        return reply(event, 'NPC progress wiped.')
      end
      if id == 'trainers' || id == 'hibiki' || id == 'ruby'
        reply(event, 'Hibiki & Ruby — wandering trainers.')
        Eros.clear_encounter!(player)
        player.clear_event!
        result = Engine::Trainers.start!(player)
        Commands::Explore.render_event(event, player, result)
        return
      end

      spec = Engine::NPCSystem.npc(id)
      unless spec
        list = Engine::NPCSystem::NPCS.map { |k, s| "`#{k}` (#{s[:stages].size} stage#{'s' unless s[:stages].size == 1})" }
        progress = Engine::NPCSystem.progress(player).map { |k, v| "#{k}: #{v}" }
        finished = Engine::NPCSystem.finished_counts(player).map { |k, v| "#{k} ×#{v}" }
        return reply(event, "NPC ids:\n#{list.join(' ')} `trainers`\n\nYour progress: #{progress.empty? ? 'none' : progress.join(', ')}\n" \
                            "Stories finished: #{finished.empty? ? 'none' : finished.join(', ')}")
      end

      note = nil
      if stage
        index = stage.to_i.clamp(1, spec[:stages].size) - 1
      else
        index = Engine::NPCSystem.next_stage_index(player, id)
        if index.nil?
          Engine::NPCSystem.set_progress!(player, id, nil)
          index = 0
          note = "#{spec[:name]}'s story was finished — restarting from stage 1."
        end
      end
      note ||= "#{spec[:name]}: stage #{index + 1}/#{spec[:stages].size}" \
               " _(progress: #{Engine::NPCSystem.progress(player)[id] || 'none'})_"
      reply(event, note)
      Eros.clear_encounter!(player)
      player.clear_event!
      result = Engine::NPCSystem.start!(player, id, index)
      Commands::Explore.render_event(event, player, result)
    end

    def next_boss_floor(player)
      floor = player.current_floor
      boss = ((floor + 4) / 5) * 5
      boss = [boss, 5].max
      boss += 5 if boss <= player.highest_boss_defeated.to_i
      [boss, Engine::Tower::FINAL_BOSS_FLOOR].min
    end

    def force_elite(event, player, key)
      key = Engine::Elites::AFFIXES.keys.sample if key.empty?
      unless Engine::Elites::AFFIXES.key?(key)
        return reply(event, "Elites: #{Engine::Elites::AFFIXES.keys.map { |k| "`#{k}`" }.join(', ')}")
      end

      Eros.clear_encounter!(player)
      player.clear_event!
      monster = Engine::MonsterTypes.generate_monster(player.current_floor, player: player, elite: false)
      Engine::Elites.apply!(monster, key)
      started = Engine::CombatEngine.start_encounter(player, monster: monster)
      Eros.set_encounter!(player, started[:encounter])
      ErosUI.reply_v2(event, colour: monster[:color], with_actions: :combat) do |c|
        c.text_display(content: started[:message])
        c.separator(divider: true, spacing: :small)
        c.text_display(content: Engine::CombatEngine.player_status_block(player, started[:encounter]))
      end
    end

    def set_week(event, key)
      if key.empty?
        list = Engine::Weekly.override_keys.map { |k| "`#{k}`" }.join(', ')
        return reply(event, "#{Engine::Weekly.status_line}\n\nOverride with `e,dev week <key>` (or `e,dev week auto`): #{list}")
      end

      Engine::Weekly.override!(key == 'auto' ? nil : key)
      reply(event, "#{Engine::Weekly.status_line}\n-# Override lasts until the bot restarts.")
    end

    def resolve_relic(text)
      raw = text.to_s.downcase.strip
      return nil if raw.empty?

      key = raw.gsub(/[^a-z0-9]+/, '_').gsub(/\Athe_/, '').gsub(/_+\z/, '')
      aliases = { 'saint' => 'drowned_saint', 'sin' => 'drowned_sin', 'bride' => 'pale_bride',
                  'mirror' => 'mirror_queen', 'confessional' => 'empty_confessional',
                  'chalice' => 'never_emptying_chalice', 'altar' => 'first_altar_stone',
                  'dragon' => 'hoardheart_dragon' }
      key = aliases[key] || key
      return key if Engine::BossFights::RELICS.key?(key)

      Engine::BossFights::RELICS.each do |relic_key, spec|
        name = spec[:name].to_s.downcase.gsub(/[^a-z0-9]+/, '_').gsub(/\Athe_/, '').gsub(/_+\z/, '')
        return relic_key if name == key
      end
      nil
    end

    def relic_test_floor(player, key)
      spec = Engine::BossFights::RELICS[key]
      legal = [5, 10, 15, 20, 25, 30].reject { |floor| Engine::BossFights.dress_counsel_blocks_relic?(player, floor) }
      affinity = Array(spec[:affinity]).map(&:to_i)
      (affinity & legal).first || legal.first || affinity.first || 25
    end

    def force_relic(event, player, name)
      key = resolve_relic(name)
      unless key
        list = Engine::BossFights::RELICS.map { |relic_key, spec| "`#{relic_key}` — #{spec[:name]}" }
        head = name.to_s.strip.empty? ? 'Name a relic.' : "Unknown relic `#{name}`."
        return reply(event, "#{head}\n#{list.join("\n")}")
      end

      floor = relic_test_floor(player, key)
      raised = player.current_cycle.to_i < 2
      Eros.clear_encounter!(player)
      player.clear_event!
      player.update(current_cycle: 2) if raised
      player.note_floor_reached!(floor)
      player.update(highest_boss_defeated: floor - 5, sanctuary: false, pos_x: 0, pos_y: 0)
      Engine::BossFights.pin_relic!(player, floor, key)

      host = Engine::BossFights.boss_for_floor(floor)
      relic = Engine::BossFights::RELICS[key]
      started = Engine::BossFights.start_relic_encounter(player, floor, host, relic, key)
      enc = started[:encounter]
      enc = Engine::CombatEngine.encounter_snapshot(enc) unless enc.is_a?(Hash)
      Eros.set_encounter!(player, enc.merge(is_boss: true))

      forced = Engine::SaintQuest.forced_relic(player) if defined?(Engine::SaintQuest)
      aside = if raised
                "\n-# Cycle was under 2, so this jump set you to Cycle 2. Relics do not hold a throne before then."
              else
                ''
              end
      aside += "\n-# The story still calls **#{Engine::BossFights::RELICS.dig(forced, :name)}** on the next real boss floor." if forced && forced != key

      ErosUI.reply_v2(event, colour: relic[:color], with_actions: :combat) do |c|
        c.text_display(content: "#{started[:message]}#{aside}")
        c.separator(divider: true, spacing: :small)
        c.text_display(
          content: '**Boss fight!** Choose **Fight**, **Flee**, or **Submit**.' \
                   "\n-# Submitting is a gamble: land #{Engine::CombatEngine.boss_satisfy_needed(player)} successful " \
                   "submits to satisfy the boss for ×#{Engine::CombatEngine::BOSS_SATISFY_LP_MULT} LP — " \
                   "but it keeps attacking and you can't dodge while submitting."
        )
        c.separator(divider: true, spacing: :small)
        c.text_display(content: Engine::CombatEngine.player_status_block(player, enc))
      end
    end

    def jump_to_boss(event, player, floor)
      Eros.clear_encounter!(player)
      player.clear_event!
      player.note_floor_reached!(floor)
      player.update(highest_boss_defeated: floor - 5, sanctuary: false)
      Commands::Explore.run(event)
    end

    string_select(custom_id: /^eros:dev:info:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)
      next unless Engine::Dev.developer?(event.user.id)

      target_id = event.custom_id.split(':')[3].to_i
      player = Player[target_id]
      unless player
        ErosUI.reply_v2(event, ephemeral: true) { |container| container.text_display(content: "No delver for `#{target_id}`.") }
        next
      end

      Commands::Dev.show_info(event, player, Array(event.values).first.to_s)
    end

    command(:dev, help_available: false) do |event, sub, *args|
      next nil unless Engine::Dev.developer?(event.user.id)

      Commands::Dev.dispatch(event, sub, args)
      nil
    end
  end
end
