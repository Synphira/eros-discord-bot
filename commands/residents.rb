# frozen_string_literal: true

module Commands
  module Residents
    extend Discordrb::EventContainer
    extend Discordrb::Commands::CommandContainer

    COLOUR = 0x8a6d6b
    # Discord caps a message at 40 components. Vex's rack used to be one
    # button per outfit, and her bench one row per worn living piece — a
    # restored delver with holiday souvenirs crossed the cap and the panel
    # failed to send. Six pieces a page, and the bench is two menus.
    RACK_PAGE_SIZE = 6

    module_function

    def hub(event, notice: nil)
      player = ErosHelpers.require_player(event) or return

      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: '## The Residents')
        c.text_display(content: notice) if notice
        if (taint = Engine::Corruption.resident_line(player))
          c.text_display(content: taint)
        end
        Commands::LoreLife.attach(c, player, 'residents', event.user.id) unless defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
        c.text_display(
          content: if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
                     Engine::SaintQuest.shop_closed_line
                   else
                     '_Not every soul is hunting you. Some settled, took a trade, and keep hours — Vex, Pip, ' \
                     'Nectar, Fang, and Nerys. Berry points them out the way she points out her counters: proudly, with ' \
                     'opinions, and a *good girl* if you treat them right._'
                   end
        )
        Engine::Residents::RESIDENTS.each do |id, spec|
          exiled = id.to_s == 'vex' && Engine::Residents.vex_exiled?(player)
          c.section do |section|
            section.text_display(content: "**#{spec[:name]}** — _#{spec[:title]}_")
            section.button(label: exiled ? 'Gone' : 'Visit', style: :primary,
                           custom_id: "eros:resident:show:#{id}:#{event.user.id}", disabled: exiled)
          end
        end
        c.row do |row|
          unless defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
            row.button(label: 'Quests', style: :primary, custom_id: "eros:residents:quests:#{event.user.id}")
          end
          row.button(label: 'All Shops', style: :secondary, custom_id: "eros:shop:menu:#{event.user.id}")
        end
      end
    end

    def quests(event, notice: nil)
      player = ErosHelpers.require_player(event) or return
      if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
        return hub(event, notice: notice || Engine::SaintQuest.shop_closed_line)
      end

      owner = event.user.id
      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: '## Resident Quests')
        c.text_display(content: notice) if notice
        shown = Commands::LoreLife.attach_quests(c, player, 'residents', owner)
        c.text_display(content: '_No shared resident errands are open right now._') unless shown
        c.row do |row|
          row.button(label: 'Residents', style: :primary, custom_id: "eros:residents:view:#{owner}")
          row.button(label: 'All Shops', style: :secondary, custom_id: "eros:shop:menu:#{owner}")
        end
      end
    end

    def show(event, id, notice: nil, rack_page: 0, tab: 'spells', stock_page: 0, view: 'visit')
      player = ErosHelpers.require_player(event) or return
      spec = Engine::Residents.resident(id)
      return hub(event, notice: 'That resident has wandered off.') unless spec

      if id.to_s == 'vex' && Engine::Residents.vex_exiled?(player)
        ErosUI.reply_v2(event, colour: COLOUR) do |c|
          c.text_display(content: '## Madame Vex — the Listener')
          c.text_display(content: notice) if notice
          c.text_display(
            content: '_The back room at the Cursed Shop is empty. Her bench stands under a sheet, her ' \
                     'chair is pushed in with terrible neatness, and there is a Covar-shaped silence where ' \
                     'the listening used to be. He threw her out the day the Original went onto the ' \
                     'mannequin — salvaged the dress himself and refuses, point blank, to let anyone near ' \
                     'her until it is whole again._'
          )
          c.text_display(
            content: '_If anyone is going to fix this, it is apparently you. Covar is behind his counter, ' \
                     'charging double and daring the tower to comment._'
          )
          c.row do |row|
            row.button(label: 'Cursed Shop', style: :primary, custom_id: "eros:cshop:open:#{event.user.id}")
            row.button(label: 'Residents', style: :secondary, custom_id: "eros:residents:view:#{event.user.id}")
          end
        end
        return
      end

      if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
        vex_talk = id.to_s == 'vex' && Engine::SaintQuest.errands_open?(player)
        return refusal_visit(event, player, id, spec, notice: notice) unless vex_talk
      end

      Engine::Residents.mark_met!(player, id)
      owner = event.user.id
      shut = defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
      return show_quests(event, player, id, spec, notice: notice) if view.to_s == 'quests' && !shut

      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: "## #{spec[:name]} — #{spec[:title]}")
        c.text_display(content: notice) if notice
        Commands::LoreLife.attach(c, player, id, event.user.id) unless shut
        unless shut
          blurb = spec[:blurb]
          if id.to_s == 'vex' && Engine::Residents.vex_restored?(player)
            blurb = 'Back in business in a rundown room with a kettle and strong opinions. Her fees have ' \
                    'doubled — rent, she says, and she will itemise it.'
          end
          c.text_display(content: blurb) if blurb
        end
        c.text_display(content: shut ? Engine::SaintQuest.refusal(player, id) : Engine::Residents.resident_intro(id, player))
        unless shut
          case Engine::ThreatCalculator.calculate(player).category
          when :high
            c.text_display(
              content: '_The greeting dies on its way out. What you are wearing has already introduced ' \
                       'you — thoroughly, and at volume._'
            )
          when :medium
            c.text_display(
              content: '_You are looked over once, with professional interest. The outfit registers. ' \
                       'So does its intent._'
            )
          end
          if id.to_s == 'vex' && Engine::Residents.vex_restored?(player)
            c.text_display(
              content: '_The new room is rundown and entirely hers: a kettle, a worktable, a sign in her own ' \
                       'hand. The Original is gone from her — worn now, gloriously, by her landlord — and she ' \
                       'has opinions about the arrangement that she delivers like weather. Her fees have ' \
                       'doubled. Rent, she says. Kettle. Standards._'
            )
          end
        end

        c.row do |row|
          row.button(label: '💬 Talk', style: :primary, custom_id: "eros:talk:#{id}:#{owner}")
          row.button(label: 'Quests', style: :secondary, custom_id: "eros:resident:quests:#{id}:#{owner}") unless shut
        end
        if shut && Engine::SaintQuest.thread_ready?(player) && id.to_s == 'vex'
          c.row do |row|
            row.button(label: 'Ask for the thread', style: :danger,
                       custom_id: "eros:saint:thread:#{owner}")
          end
        end

        unless shut
          case id.to_s
          when 'vex'
            if view.to_s == 'bench'
              vex_services(c, player, owner, rack_page: rack_page)
            elsif view.to_s == 'rack'
              vex_outfit_counter(c, player, owner, page: rack_page)
            else
              c.row do |row|
                row.button(label: 'Bench', style: :primary, custom_id: "eros:resident:vex:bench:#{owner}")
                row.button(label: 'Rack', style: :secondary, custom_id: "eros:resident:vex:rack:0:#{owner}")
              end
            end
          when 'pip' then pip_services(c, player, owner)
          when 'nectar' then nectar_services(c, player, owner)
          when 'cartographer' then cartographer_services(c, player, owner)
          when 'alraune'
            if view.to_s == 'counter'
              alraune_counter(c, player, owner, tab: tab, page: stock_page)
            else
              c.row do |row|
                row.button(label: 'Counter', style: :primary, custom_id: "eros:resident:alraune:counter:#{owner}")
              end
            end
          end
        end
        if view.to_s != 'visit' && %w[vex alraune].include?(id.to_s)
          c.row do |row|
            row.button(label: spec[:name], style: :secondary, custom_id: "eros:resident:show:#{id}:#{owner}")
          end
        end

        c.row do |row|
          row.button(label: 'Residents', style: :primary, custom_id: "eros:residents:view:#{owner}")
          row.button(label: 'All Shops', style: :secondary, custom_id: "eros:shop:menu:#{owner}")
        end
      end
    end

    def show_quests(event, player, id, spec, notice: nil)
      owner = event.user.id
      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: "## #{spec[:name]} — Quests")
        c.text_display(content: notice) if notice
        lore = Commands::LoreLife.attach_quests(c, player, id, owner)
        story_block(c, player, id, owner)
        has_story = Engine::Residents.chain(id) || Engine::Residents.followup(id)
        unless lore || has_story
          c.text_display(content: '_No errands from this resident right now._')
        end
        c.row do |row|
          row.button(label: spec[:name], style: :primary, custom_id: "eros:resident:show:#{id}:#{owner}")
          row.button(label: 'Residents', style: :secondary, custom_id: "eros:residents:view:#{owner}")
        end
      end
    end

    def refusal_visit(event, player, id, spec, notice: nil)
      owner = event.user.id
      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: "## #{spec[:name]} — #{spec[:title]}")
        c.text_display(content: notice) if notice
        c.text_display(content: Engine::SaintQuest.refusal(player, id))
        c.row do |row|
          row.button(label: '💬 Talk', style: :primary, custom_id: "eros:talk:#{id}:#{owner}")
          row.button(label: 'Residents', style: :secondary, custom_id: "eros:residents:view:#{owner}")
          row.button(label: 'All Shops', style: :secondary, custom_id: "eros:shop:menu:#{owner}")
        end
      end
    end

    def vex_services(c, player, owner, rack_page: 0)
      c.separator(divider: true, spacing: :small)
      worn = player.equipped_mimics
      if worn.empty?
        c.text_display(
          content: '**Her bench** — _"Nothing worn, nothing to translate. Bring me a living piece on your ' \
                   'body, delver, and I will tell you what it has been saying."_'
        )
        return
      end

      restored = Engine::Residents.vex_restored?(player)
      refitted = Engine::Residents.refitted_names(player)
      c.text_display(
        content: '**Her bench** — negotiate a worn piece off intact ' \
                 "(**from #{Engine::Residents::NEGOTIATE_MIN * (restored ? 2 : 1)} LP** — " \
                 "#{restored ? 'four times' : 'twice'} its tear-free price, so the piece " \
                 'survives), or refit its ' \
                 "temperament (**#{Engine::Residents::REFIT_COST} LP**, once per piece)." \
                 "#{restored ? ' _Her fees doubled with the new room — rent, she says._' : ''}"
      )
      c.row do |row|
        row.string_select(custom_id: "eros:resident:vex:offsel:#{rack_page}:#{owner}",
                          placeholder: 'Negotiate a piece off intact…',
                          min_values: 1, max_values: 1) do |menu|
          worn.first(25).each do |item|
            cost = Engine::Residents.negotiate_cost(player, item)
            menu.option(label: "#{item.name} (#{cost} LP)"[0, 100], value: item.id.to_s,
                        description: (player.lp < cost ? 'Not enough LP' : 'Comes off intact, still yours')[0, 100])
          end
        end
      end
      open = worn.reject { |item| refitted.include?(item.name) }
      return if open.empty?

      c.row do |row|
        row.string_select(custom_id: "eros:resident:vex:refitsel:#{rack_page}:#{owner}",
                          placeholder: 'Refit a piece\'s temperament…',
                          min_values: 1, max_values: 1) do |menu|
          open.first(25).each do |item|
            menu.option(label: item.name[0, 100], value: item.id.to_s,
                        description: "#{Engine::Residents::REFIT_COST} LP, once"[0, 100])
          end
        end
      end
    end

    def alraune_tab_page_for(item)
      tab = item.slot.to_s == 'weapon' ? 'spells' : 'vestments'
      stock = Engine::Alraune.stock(tab)
      index = stock.index { |spec| spec[:name] == item.name }
      page = index ? index / Engine::Alraune::PAGE_SIZE : 0
      [tab, page]
    end

    def rack_page_for(player, item_id)
      stock = Engine::Residents.vex_outfit_stock(player)
      index = stock.index { |spec| Engine::Residents.vex_outfit_record(spec)&.id.to_s == item_id.to_s }
      index ? index / RACK_PAGE_SIZE : 0
    end

    def vex_outfit_counter(c, player, owner, page: 0)
      c.separator(divider: true, spacing: :small)
      Engine::Residents.sync_vex_outfits!
      expanded = Engine::Residents.vex_expanded_rack?(player)
      restored = Engine::Residents.vex_restored?(player)
      stock = Engine::Residents.vex_outfit_stock(player)
      entries = stock.filter_map do |spec|
        record = Engine::Residents.vex_outfit_record(spec)
        next unless record

        owned = player.owns_equipment?(record.id)
        price = Engine::Residents.vex_outfit_price(player, spec)
        mods = Engine::Treasure.format_stat_changes(spec[:stat_modifiers])
        price_label = price.zero? ? 'free' : "#{price} LP"
        tag =
          if owned then ' _(owned)_'
          elsif price.zero? then ' _(holiday — free forever)_'
          else ''
          end
        { spec: spec, record: record, owned: owned, price: price,
          line: "**#{spec[:name]}** (#{price_label})#{tag} — _#{Engine::ItemRarity.label(record)}_\n_#{spec[:description]}_\n-# #{mods}" }
      end
      pages = [(entries.size.to_f / RACK_PAGE_SIZE).ceil, 1].max
      page = page.to_i.clamp(0, pages - 1)
      slice = entries.slice(page * RACK_PAGE_SIZE, RACK_PAGE_SIZE) || []
      intro = '**Her rack** — clothes, not living gear: cut by her own hand to be *read* in. Every ' \
              'piece raises your **Appearance** (and so your threat), makes monsters easier to ' \
              'satisfy, and pays better when you submit. The tower rewards being looked at.' \
              "#{expanded ? (restored ? ' _The new room has a proper rack — the stock has doubled. Rent has its privileges._' : ' _The story is finished, and the fuller rack is open._') : ''}"
      parts = [intro]
      parts << "-# Rack **#{page + 1}/#{pages}**" if pages > 1
      parts << slice.map { |e| e[:line] }.join("\n\n") if slice.any?
      c.text_display(content: parts.join("\n\n"))
      slice.each_slice(3) do |group|
        c.row do |row|
          group.each do |e|
            label =
              if e[:owned] then "Owned: #{e[:spec][:name]}"
              elsif e[:price].zero? then "Reclaim: #{e[:spec][:name]}"
              else "Buy: #{e[:spec][:name]}"
              end
            row.button(label: label[0, 80],
                       style: e[:owned] ? :secondary : :success,
                       custom_id: "eros:resident:vex:buy:#{e[:record].id}:#{owner}",
                       disabled: e[:owned] || (e[:price].positive? && player.lp < e[:price]))
          end
        end
      end
      return if pages <= 1

      c.row do |row|
        if page.positive?
          row.button(label: '◀ Rack', style: :secondary,
                     custom_id: "eros:resident:vex:rack:#{page - 1}:#{owner}")
        end
        if page < pages - 1
          row.button(label: 'Rack ▶', style: :secondary,
                     custom_id: "eros:resident:vex:rack:#{page + 1}:#{owner}")
        end
      end
    end

    def pip_services(c, player, owner)
      if (review = Engine::Residents.review_line(player))
        c.text_display(content: review)
        player.set_tracker!('pip_reviewed', player.tracker_hash['last_trap_name'].to_s)
      end
      c.separator(divider: true, spacing: :small)
      price = Engine::Residents.spotting_price(player)
      wedge_cost = Engine::Residents.wedge_cost(player)
      wedges = player.tracker('pip_wedges')
      watch_label = price.zero? ? 'Queen-watching (free)' : "Queen-watching (#{price} LP)"
      free_note = if Engine::Residents.free_watch_limit(player).positive?
                    " Free watches left this floor: #{[Engine::Residents.free_watch_limit(player) - Engine::Residents.free_watch_used(player), 0].max}."
                  else
                    ''
                  end
      c.text_display(
        content: "**Her services** — **Queen-watching** (#{price.zero? ? 'free' : "#{price} LP"}): Pip reads the floor's pattern and " \
                 'your next trap is spotted in time. **A scavenged wedge** ' \
                 "(#{wedge_cost} LP, after 10 catches): jams your next sprung trap " \
                 "harmless. _Wedges carried: #{wedges}_ · _Traps sprung on you: #{player.tracker('traps_triggered')}_#{free_note}"
      )
      c.row do |row|
        row.button(label: watch_label, style: :primary,
                   custom_id: "eros:resident:pip:spotting:#{owner}",
                   disabled: player.tracker('pip_spotting').positive? || (price.positive? && player.lp < price))
        row.button(label: "Wedge (#{wedge_cost} LP)", style: :secondary,
                   custom_id: "eros:resident:pip:wedge:#{owner}",
                   disabled: player.tracker('traps_triggered') < 10 || wedges >= Engine::Residents::MAX_WEDGES ||
                             player.lp < wedge_cost)
        if Engine::Residents.pip_beat_available?(player, 50) && !player.tracker('pip_note_delivered').positive?
          row.button(label: "Deliver Pip's note", style: :danger, custom_id: "eros:resident:pip:note:#{owner}")
        end
      end

      beats = Engine::Residents::PIP_MILESTONES.select { |t, _| Engine::Residents.pip_beat_available?(player, t) }
      return if beats.empty?

      c.row do |row|
        beats.each do |threshold, beat|
          row.button(label: beat[:label], style: :secondary, custom_id: "eros:resident:pipbeat:#{threshold}:#{owner}")
        end
      end
    end

    def nectar_services(c, player, owner)
      c.separator(divider: true, spacing: :small)
      milkings = player.tracker('nectar_milkings')
      rite = Engine::Residents.shrine_rite(player)
      limit = Engine::Residents.shrine_visit_limit(player)
      used = Engine::Residents.shrine_visits_used(player)
      visits = limit > 1 ? "Twice per floor (#{used}/#{limit} used)." : 'Once per floor.'
      station = Engine::Residents.station_rite(player)
      c.text_display(
        content: "**The shrine provides** — be milked by Sister Nectar herself: LP, defiance back, " \
                 "and **Milked Dry** for #{rite[:floors]} floors. #{visits} _Sessions kept by her: #{milkings}_" \
                 "#{rite[:note] ? "\n_#{rite[:note]}_" : ''}" \
                 "#{station ? "\n_#{station[:note]}_" : ''}"
      )
      c.row do |row|
        row.button(label: 'Be milked at the shrine', style: :primary,
                   custom_id: "eros:resident:nectar:shrine:#{owner}")
      end
    end

    def alraune_counter(c, player, owner, tab: 'spells', page: 0)
      tab = %w[spells vestments legendaries].include?(tab.to_s) ? tab.to_s : 'spells'
      Engine::Alraune.sync_to_db!
      Engine::Legendaries.sync_to_db!
      Engine::Treasure.sync_to_db!
      c.separator(divider: true, spacing: :small)
      counter_note = if player.tracker_hash['alraune_ending'].to_s == 'counter'
                       ' The counter ending keeps her prices from climbing as fast on later cycles.'
                     elsif player.tracker_hash['alraune_ending'].to_s == 'grove'
                       ' The grove ending softens plant lust on floors 16–20.'
                     else
                       ''
                     end
      c.text_display(
        content: '**Her counter** — spell books cast instead of wounding. Each Fight stacks a willingness to be satisfied. ' \
                 'Vestments soften lust, ease a kneel, and pay a submit. Legendaries sit on their own tab, and only after the story that earned them.' \
                 "#{counter_note}"
      )
      c.row do |row|
        { 'spells' => 'Spell books', 'vestments' => 'Vestments', 'legendaries' => 'Legendaries' }.each do |key, label|
          row.button(label: label, style: tab == key ? :primary : :secondary,
                     custom_id: "eros:resident:alraune:tab:#{key}:#{owner}")
        end
      end

      if tab == 'legendaries'
        alraune_legendaries(c, player, owner)
        return
      end

      stock = Engine::Alraune.stock(tab)
      pages = [(stock.size.to_f / Engine::Alraune::PAGE_SIZE).ceil, 1].max
      page = [[page.to_i, 0].max, pages - 1].min
      stock.slice(page * Engine::Alraune::PAGE_SIZE, Engine::Alraune::PAGE_SIZE).to_a.each do |spec|
        item = ::Equipment.first(name: spec[:name])
        next unless item

        owned = player.owns_equipment?(item.id)
        cost = Engine::Alraune.price(player, spec)
        mods = Engine::Treasure.format_stat_changes(item.stat_modifiers)
        state = owned ? ' _(already owned)_' : " _(#{cost} LP)_"
        c.section do |section|
          section.text_display(
            content: "**#{item.name}**#{state} — _#{Engine::ItemRarity.label(item)}_\n_#{item.description}_\n#{mods}"
          )
          section.button(
            label: owned ? 'Owned' : "Buy #{cost} LP",
            style: owned ? :secondary : :success,
            custom_id: "eros:resident:alraune:buy:#{item.id}:#{owner}",
            disabled: owned || player.lp < cost
          )
        end
      end
      return unless pages > 1

      c.row do |row|
        if page.positive?
          row.button(label: '◀ Prev', style: :secondary,
                     custom_id: "eros:resident:alraune:page:#{tab}:#{page - 1}:#{owner}")
        end
        row.button(label: "Pg #{page + 1}/#{pages}", style: :secondary,
                   custom_id: "eros:resident:alraune:page:#{tab}:#{page}:#{owner}", disabled: true)
        if page < pages - 1
          row.button(label: 'Next ▶', style: :secondary,
                     custom_id: "eros:resident:alraune:page:#{tab}:#{page + 1}:#{owner}")
        end
      end
    end

    def alraune_legendaries(c, player, owner)
      Engine::Legendaries.for_vendor(:alraune).each do |spec|
        item = ::Equipment.first(name: spec[:name])
        next unless item

        owned = player.owns_equipment?(item.id)
        cost = Engine::Legendaries.price(player, spec)
        effects = if item.name.to_s == 'Angel Feather' && defined?(Engine::Aurelle)
                    Engine::Aurelle.feather_effects(player)
                  else
                    item.stat_modifiers
                  end
        mods = Engine::Treasure.format_stat_changes(effects)
        unlocked = Engine::Legendaries.unlocked?(player, spec)
        state = if owned
                  ' _(already owned)_'
                elsif unlocked
                  " _(#{cost} LP)_"
                else
                  " _(locked — #{Engine::Legendaries.locked_line(spec)})_"
                end
        c.section do |section|
          section.text_display(
            content: "**#{item.name}**#{state} — _Legendary_\n_#{item.description}_\n#{mods}\n-# One legendary worn at a time."
          )
          section.button(
            label: owned ? 'Owned' : (unlocked ? "Buy #{cost} LP" : 'Locked'),
            style: owned || !unlocked ? :secondary : :success,
            custom_id: "eros:resident:alraune:legend:#{item.id}:#{owner}",
            disabled: owned || !unlocked || player.lp < cost
          )
        end
      end

      item = ::Equipment.first(name: Engine::Treasure::COVAR_SEAM_RIPPER[:name])
      return unless item

      owned = player.owns_equipment?(item.id)
      reclaimed = player.cursed_shop_unlocked?(item.name)
      unlocked = Engine::Residents.vex_restored?(player) || owned || reclaimed
      price = Engine::Treasure.covar_exclusive_price(player)
      mods = Engine::Treasure.format_stat_changes(item.stat_modifiers)
      state = if owned
                ' _(already bound)_'
              elsif reclaimed
                ' _(call it back at Covar for free)_'
              elsif unlocked
                " _(#{price} LP)_"
              else
                ' _(locked — only after the dress is restored onto Covar)_'
              end
      c.section do |section|
        section.text_display(
          content: "**#{item.name}**#{state} — _Legendary_\n_#{item.description}_\n#{mods}\n-# One legendary worn at a time."
        )
        section.button(
          label: owned || reclaimed ? 'Owned' : (unlocked ? "Buy #{price} LP" : 'Locked'),
          style: owned || reclaimed || !unlocked ? :secondary : :success,
          custom_id: "eros:resident:alraune:seam:#{owner}",
          disabled: owned || reclaimed || !unlocked || player.lp < price
        )
      end
    end

    def cartographer_services(c, player, owner)
      c.text_display(content: Engine::Residents.rapport_line(player))
      warning = Engine::Residents.boss_warning(player)
      c.text_display(content: warning) if warning
      c.separator(divider: true, spacing: :small)
      queue = Engine::Residents.active_sketch(player)
      sketch_line =
        if queue
          "Current sketch: #{queue.map { |k| "#{Engine::Residents::SKETCH_ICONS[k]} #{Engine::Residents::SKETCH_LABELS[k]}" }.join(' · ')} " \
          '— served exactly, room by room.'
        else
          'No sketch in hand.'
        end
      price = Engine::Residents.sketch_price(player)
      rooms = Engine::Residents.sketch_rooms(player)
      hold = player.tracker_hash['cartographer_ending'].to_s == 'knock' ?
               'descending keeps the next sketch once' : 'descending voids it'
      c.text_display(
        content: "**His dictation** — a sketch of the next #{rooms} rooms the land is dreaming " \
                 "(**#{price} LP** at this depth). What he draws is the room you get; only a boss floor, " \
                 "a bottled sanctuary, or the tower's own guaranteed stairs override it without " \
                 "consuming it, and #{hold}. _#{sketch_line}_"
      )
      c.row do |row|
        row.button(label: "Buy a sketch (#{price} LP)", style: :primary,
                   custom_id: "eros:resident:carto:buy:#{owner}", disabled: player.lp < price)
      end
    end

    def story_block(c, player, id, owner)
      return unless Engine::Residents.chain(id) || Engine::Residents.followup(id)

      c.separator(divider: true, spacing: :small)
      if Engine::Residents.followup_available?(player, id)
        spec = Engine::Residents.followup_current(player, id)
        done, target = Engine::Residents.followup_progress(player, id)
        progress = spec[:action] || spec[:choice] ? '' : " — **#{done}/#{target}**"
        c.text_display(content: "**#{spec[:name]}**#{progress}\n#{spec[:text]}")
        ready = Engine::Residents.followup_complete?(player, id)
        c.row do |row|
          row.button(label: spec[:action] ? 'Do it' : 'Claim', style: :primary,
                     custom_id: "eros:resident:claim:#{id}:#{owner}", disabled: !ready)
        end
        return
      end

      if Engine::Residents.chain(id) && !Engine::Residents.story_unlocked?(player, id)
        hint = Engine::Residents::STORY_UNLOCKS[id.to_s]
        c.text_display(content: "_A later story is still closed. #{hint}_") if hint
        return
      end

      if Engine::Residents.story_done?(player, id)
        ending = Engine::Residents::ENDINGS.dig(id.to_s, player.tracker_hash["#{id}_ending"].to_s)
        finished = Engine::Residents.followup(id) && Engine::Residents.followup_done?(player, id)
        extra = finished ? ' _Lacta\'s station keeps the same blessing._' : ''
        c.text_display(content: "**Story finished.**#{ending ? " _You chose: #{ending[:label]}._" : ''}#{extra}")
        return
      end

      spec = Engine::Residents.story_current(player, id)
      return unless spec

      done, target = Engine::Residents.story_progress(player, id)
      progress = spec[:action] || spec[:choice] ? '' : " — **#{done}/#{target}**"
      who = %w[cartographer covar].include?(id.to_s) ? 'His' : 'Her'
      c.text_display(content: "**#{who} story: #{spec[:name]}**#{progress}\n#{spec[:text]}")
      if spec[:choice]
        c.row do |row|
          Engine::Residents::ENDINGS[id.to_s].each do |key, ending|
            row.button(label: ending[:label], style: :danger,
                       custom_id: "eros:resident:ending:#{id}:#{key}:#{owner}")
          end
        end
      else
        ready = Engine::Residents.story_complete?(player, id)
        c.row do |row|
          row.button(label: spec[:action] ? 'Do it' : 'Claim', style: :primary,
                     custom_id: "eros:resident:claim:#{id}:#{owner}", disabled: !ready)
        end
      end
    end

    button(custom_id: /^eros:residents:view:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Residents.hub(event)
    end

    button(custom_id: /^eros:resident:show:[a-z_]+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Residents.show(event, event.custom_id[/\Aeros:resident:show:([a-z_]+):\d+\z/, 1])
    end

    button(custom_id: /^eros:resident:pipbeat:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      threshold = event.custom_id[/\Aeros:resident:pipbeat:(\d+):\d+\z/, 1]
      result = Engine::Residents.read_pip_beat!(player, threshold)
      Commands::Residents.show(event, 'pip', notice: "#{result[:ok] ? '' : '❌ '}#{result[:message]}")
    end

    button(custom_id: /^eros:resident:vex:(off|refit):\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      action, item_id = event.custom_id.match(/\Aeros:resident:vex:(off|refit):(\d+):\d+\z/).captures
      result = action == 'off' ? Engine::Residents.negotiate_off!(player, item_id) : Engine::Residents.refit!(player, item_id)
      player.refresh
      Commands::Residents.show(event, 'vex', notice: "#{result[:ok] ? '✅' : '❌'} #{result[:message]}")
    end

    button(custom_id: /^eros:resident:vex:legend:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      Commands::Residents.show(event, 'vex', notice: 'Legendary pieces are sold by Nerys, on her legendary tab.')
    end

    button(custom_id: /^eros:resident:vex:buy:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      item_id = event.custom_id[/\Aeros:resident:vex:buy:(\d+):\d+\z/, 1]
      result = Engine::Residents.buy_vex_outfit!(player, item_id)
      player.refresh
      Commands::Residents.show(event, 'vex', rack_page: Commands::Residents.rack_page_for(player, item_id),
                                      view: 'rack',
                                      notice: "#{result[:ok] ? '✅' : '❌'} #{result[:message]}")
    end

    string_select(custom_id: /^eros:resident:vex:(offsel|refitsel):\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      action, page = event.custom_id.match(/\Aeros:resident:vex:(offsel|refitsel):(\d+):\d+\z/).captures
      item_id = Array(event.values).first.to_s
      result = action == 'offsel' ? Engine::Residents.negotiate_off!(player, item_id) : Engine::Residents.refit!(player, item_id)
      player.refresh
      Commands::Residents.show(event, 'vex', rack_page: page.to_i, view: 'bench',
                                      notice: "#{result[:ok] ? '✅' : '❌'} #{result[:message]}")
    end

    button(custom_id: /^eros:resident:vex:bench:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Residents.show(event, 'vex', view: 'bench')
    end

    button(custom_id: /^eros:resident:alraune:counter:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Residents.show(event, 'alraune', view: 'counter')
    end

    button(custom_id: /^eros:resident:vex:rack:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      page = event.custom_id[/\Aeros:resident:vex:rack:(\d+):\d+\z/, 1]
      Commands::Residents.show(event, 'vex', rack_page: page.to_i, view: 'rack')
    end

    button(custom_id: /^eros:resident:pip:(spotting|wedge|note):\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      action = event.custom_id[/\Aeros:resident:pip:(spotting|wedge|note):\d+\z/, 1]
      result =
        case action
        when 'spotting' then Engine::Residents.buy_spotting!(player)
        when 'wedge' then Engine::Residents.buy_wedge!(player)
        else Engine::Residents.deliver_pip_note!(player)
        end
      player.refresh
      Commands::Residents.show(event, 'pip', notice: "#{result[:ok] ? '✅' : '❌'} #{result[:message]}")
    end

    button(custom_id: /^eros:resident:nectar:shrine:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      result = Engine::Residents.shrine_visit!(player)
      player.refresh
      notice = "#{result[:ok] ? '' : '❌ '}#{result[:message]}"
      notice = Engine::HybridScenes.annotate(player, notice, sex: true) if result[:ok]
      Commands::Residents.show(event, 'nectar', notice: notice)
    end

    button(custom_id: /^eros:resident:alraune:tab:(spells|vestments|legendaries):\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      tab = event.custom_id[/\Aeros:resident:alraune:tab:(spells|vestments|legendaries):\d+\z/, 1]
      Commands::Residents.show(event, 'alraune', tab: tab, view: 'counter')
    end

    button(custom_id: /^eros:resident:alraune:page:(spells|vestments):\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      tab, page = event.custom_id.match(/\Aeros:resident:alraune:page:(spells|vestments):(\d+):\d+\z/).captures
      Commands::Residents.show(event, 'alraune', tab: tab, stock_page: page.to_i, view: 'counter')
    end

    button(custom_id: /^eros:resident:alraune:buy:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      item_id = event.custom_id[/\Aeros:resident:alraune:buy:(\d+):\d+\z/, 1]
      item = ::Equipment[item_id.to_i]
      unless item && Engine::Alraune.template_for(item.name)
        Commands::Residents.show(event, 'alraune', view: 'counter', notice: 'That piece is not on her counter.')
        next
      end

      result = Engine::Alraune.buy!(player, item.name)
      player.refresh
      tab, page = Commands::Residents.alraune_tab_page_for(item)
      Commands::Residents.show(event, 'alraune', tab: tab, stock_page: page, view: 'counter',
                                      notice: "#{result[:ok] ? '✅' : '❌'} #{result[:message]}")
    end

    button(custom_id: /^eros:resident:alraune:legend:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      item_id = event.custom_id[/\Aeros:resident:alraune:legend:(\d+):\d+\z/, 1]
      item = ::Equipment[item_id.to_i]
      spec = item && Engine::Legendaries.template_for(item.name)
      unless spec && spec[:vendor] == :alraune
        Commands::Residents.show(event, 'alraune', tab: 'legendaries', view: 'counter', notice: 'That piece is not on her shelf.')
        next
      end

      result = Engine::Legendaries.buy!(player, item.name)
      player.refresh
      Commands::Residents.show(event, 'alraune', tab: 'legendaries', view: 'counter',
                                      notice: "#{result[:ok] ? '✅' : '❌'} #{result[:message]}")
    end

    button(custom_id: /^eros:resident:alraune:seam:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      result = Engine::Treasure.buy_covar_exclusive!(player)
      player.refresh
      Commands::Residents.show(event, 'alraune', tab: 'legendaries', view: 'counter',
                                      notice: "#{result[:ok] ? '✅' : '❌'} #{result[:message]}")
    end

    button(custom_id: /^eros:resident:carto:buy:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      result = Engine::Residents.buy_sketch!(player)
      player.refresh
      Commands::Residents.show(event, 'cartographer', notice: "#{result[:ok] ? '🗺️' : '❌'} #{result[:message]}")
    end

    button(custom_id: /^eros:resident:claim:[a-z_]+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      id = event.custom_id[/\Aeros:resident:claim:([a-z_]+):\d+\z/, 1]
      result = Engine::Residents.claim_story!(player, id)
      player.refresh
      notice = "#{result[:ok] ? '✅' : '❌'} #{result[:message]}"
      if id.to_s == 'covar'
        Commands::CursedShop.quests(event, player, notice: notice)
      else
        Commands::Residents.show(event, id, notice: notice, view: 'quests')
      end
    end

    button(custom_id: /^eros:resident:ending:[a-z_]+:[a-z_]+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      id, ending = event.custom_id.match(/\Aeros:resident:ending:([a-z_]+):([a-z_]+):\d+\z/).captures
      result = Engine::Residents.choose_ending!(player, id, ending)
      player.refresh
      Commands::Residents.show(event, id, notice: "#{result[:ok] ? '' : '❌ '}#{result[:message]}", view: 'quests')
    end

    button(custom_id: /^eros:residents:quests:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Residents.quests(event)
    end

    button(custom_id: /^eros:resident:quests:[a-z_]+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Residents.show(event, event.custom_id[/\Aeros:resident:quests:([a-z_]+):\d+\z/, 1], view: 'quests')
    end

    command(:residents, aliases: [:res], description: "The tower's settled residents: Vex, Pip, Sister Nectar, the Cartographer, Nerys") do |event|
      Commands::Residents.hub(event)
    end
  end
end
