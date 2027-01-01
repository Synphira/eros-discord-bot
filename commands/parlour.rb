# frozen_string_literal: true

module Commands
  module Parlour
    extend Discordrb::EventContainer
    extend Discordrb::Commands::CommandContainer

    COLOUR = 0x9b2d6f
    MARKS_PER_PAGE = 5

    INTRO = "## Syn & Berry's\n" \
            "_One half gleams — clean steel, bottled light, **Berry** already writing your name like a claim. " \
            "The other half is velvet, ink, and candle smoke: **Syn** lounges over the parlour bench, " \
            "heavy-lidded, platinum hair down her back, sleepless shadows under violet eyes, wearing almost " \
            "nothing but black lace scraps because her own inked, pierced skin *is* the catalogue — belly " \
            "sigil, nipple rings, the works. \"Something permanent, darling?\" she purrs, not looking up. " \
            "\"My work never fades. Not after defeat. Not after a cycle. Not ever.\" Berry's wings flick. " \
            "\"Quests are `/quests`, sugar. She's mine — the marks are yours.\"_"

    module_function

    def show(event, notice: nil)
      player = ErosHelpers.require_player(event) or return

      if Eros.encounter_for(player)
        ErosUI.reply_v2(event, ephemeral: true, with_actions: :combat) do |c|
          c.text_display(
            content: Engine::SaintQuest.syn_gone?(player) ?
              'The bench is empty. Deal with the monster first.' :
              'Syn will not ink a delver mid-fight. Deal with the monster first — Berry is taking bets.'
          )
        end
        return
      end

      owned = Engine::Marks.owned(player)
      offers = Engine::Marks.available(player)
      intro = Engine::SaintQuest.parlour_intro(player) || INTRO
      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: intro)
        c.text_display(content: notice) if notice
        Commands::LoreLife.attach(c, player, 'parlour', event.user.id)
        unless Engine::SaintQuest.syn_gone?(player)
          if (regard = Engine::Regard.line(player, :parlour))
            c.text_display(content: regard)
          end
        end
        bare = Engine::SaintQuest.syn_gone?(player) ? '_Your skin is still bare. The bench is empty._' : '_Your skin is still bare. Syn is already sketching on it in her head._'
        worn = owned.map { |k| Engine::Marks::MARKS[k][:name] }
        c.text_display(
          content: "**Your marks** #{owned.size}/#{Engine::Marks.max_marks(player)} · **LP** #{player.lp}\n" \
                   "#{worn.empty? ? bare : worn.join(' · ')}"
        )
        if owned.any?
          c.row do |row|
            row.string_select(custom_id: "eros:parlour:worn:#{event.user.id}", placeholder: 'Read a worn mark…',
                              min_values: 1, max_values: 1) do |menu|
              owned.each do |key|
                menu.option(label: Engine::Marks::MARKS[key][:name][0, 100], value: key)
              end
            end
          end
        end
        c.separator(divider: true, spacing: :small)

        if Engine::SaintQuest.syn_gone?(player)
          c.text_display(content: Engine::SaintQuest.marks_closed_line)
        elsif offers.any? && owned.size < Engine::Marks.max_marks(player)
          c.row do |row|
            row.string_select(custom_id: "eros:parlour:buy:#{event.user.id}", placeholder: "Choose a design from Syn…",
                              min_values: 1, max_values: 1) do |menu|
              offers.first(25).each do |key, m|
                kind = m[:kind] == :tattoo ? 'Tattoo' : 'Piercing'
                menu.option(label: "#{m[:name]} — #{Engine::Tower.price(m[:cost])} LP"[0, 100], value: key,
                            description: "#{kind} · #{m[:place]}"[0, 100])
              end
            end
          end
        elsif owned.size >= Engine::Marks.max_marks(player)
          c.text_display(content: '-# You have no room for more marks. Remove one to make space.')
        else
          c.text_display(content: '-# Syn has nothing new for you right now. More designs unlock with themes in `/options`.')
        end

        if owned.any? && !Engine::SaintQuest.syn_gone?(player)
          c.row do |row|
            row.string_select(custom_id: "eros:parlour:remove:#{event.user.id}", placeholder: 'Remove a mark (free)…',
                              min_values: 1, max_values: 1) do |menu|
              owned.each do |key|
                menu.option(label: Engine::Marks::MARKS[key][:name], value: key)
              end
            end
          end
        end

        c.text_display(content: '_Legendary pieces are sold by the Nerys, on her legendary tab, once the story that earned them is finished._')

        c.row do |row|
          row.button(label: 'Talk to Berry', style: :secondary, custom_id: "eros:talk:berry:#{event.user.id}")
          if Engine::SaintQuest.syn_gone?(player)
            row.button(label: 'Empty stool', style: :secondary, custom_id: "eros:saint:stool:#{event.user.id}")
          else
            row.button(label: 'Talk to Syn', style: :primary, custom_id: "eros:talk:syn:#{event.user.id}")
          end
          row.button(label: 'Quests', style: :secondary, custom_id: "eros:parlour:quests:#{event.user.id}")
          unless Engine::SaintQuest.syn_gone?(player)
            row.button(label: 'Marks', style: :secondary, custom_id: "eros:parlour:marks:0:#{event.user.id}")
          end
          row.button(label: 'All Shops', style: :secondary, custom_id: "eros:shop:menu:#{event.user.id}")
        end
        if Engine::SaintQuest.needle_ready?(player)
          c.row do |row|
            row.button(label: 'Ask Berry for the needle', style: :danger, custom_id: "eros:saint:needle:#{event.user.id}")
          end
        end
      end
    end

    def design_page(player, page)
      offers = Engine::Marks.available(player).to_a
      pages = [(offers.size.to_f / MARKS_PER_PAGE).ceil, 1].max
      page = page.to_i.clamp(0, pages - 1)
      [offers.slice(page * MARKS_PER_PAGE, MARKS_PER_PAGE) || [], page, pages]
    end

    def show_marks(event, page = 0)
      player = ErosHelpers.require_player(event) or return

      if Eros.encounter_for(player)
        show(event)
        return
      end
      if Engine::SaintQuest.syn_gone?(player)
        show(event, notice: Engine::SaintQuest.marks_closed_line)
        return
      end

      slice, page, pages = design_page(player, page)
      owner = event.user.id
      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: "## Syn's marks")
        if slice.empty?
          c.text_display(content: '_Syn has nothing new for you right now. More designs unlock with themes in `/options`._')
        else
          lines = slice.map do |_key, mark|
            kind = mark[:kind] == :tattoo ? 'Tattoo' : 'Piercing'
            price = Engine::Tower.price(mark[:cost])
            "**#{mark[:name]}** — #{kind}, #{mark[:place]} · #{price} LP\n#{mark[:perk]}"
          end
          c.text_display(content: lines.join("\n\n"))
        end
        c.row do |row|
          row.button(label: '◀ Prev', style: :secondary, custom_id: "eros:parlour:marks:#{page - 1}:#{owner}",
                     disabled: page.zero?)
          row.button(label: "Page #{page + 1}/#{pages}", style: :secondary,
                     custom_id: "eros:parlour:marks:info:#{owner}", disabled: true)
          row.button(label: 'Next ▶', style: :secondary, custom_id: "eros:parlour:marks:#{page + 1}:#{owner}",
                     disabled: page >= pages - 1)
        end
        c.row do |row|
          row.button(label: 'Return', style: :primary, custom_id: "eros:parlour:view:#{owner}")
        end
      end
    end

    def show_worn(event, key)
      player = ErosHelpers.require_player(event) or return
      mark = Engine::Marks::MARKS[key.to_s]
      unless mark && Engine::Marks.owns?(player, key)
        show(event, notice: 'That mark is not on your skin.')
        return
      end

      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: "#{Engine::Marks.label(key)}\n#{mark[:perk]}")
        c.row do |row|
          row.button(label: 'Return', style: :primary, custom_id: "eros:parlour:view:#{event.user.id}")
        end
      end
    end

    def quests(event, notice: nil)
      player = ErosHelpers.require_player(event) or return
      owner = event.user.id
      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: '## Syn — Quests')
        c.text_display(content: notice) if notice
        lore = Commands::LoreLife.attach_quests(c, player, 'parlour', owner)
        attach_story(c, player, owner)
        story_open = Engine::Quests.story_offered?(player) || Engine::Quests.story_current(player)
        unless lore || story_open
          c.text_display(content: '_No errands from Syn right now._')
        end
        c.row do |row|
          row.button(label: 'Parlour', style: :primary, custom_id: "eros:parlour:view:#{owner}")
          row.button(label: 'All Shops', style: :secondary, custom_id: "eros:shop:menu:#{owner}")
        end
      end
    end

    # Syn's secret only exists here, at her bench: hidden until a delver
    # wears five of her marks, gone again once the wedding is done.
    def attach_story(container, player, owner_id)
      if Engine::Quests.story_offered?(player)
        container.separator(divider: true, spacing: :small)
        container.text_display(
          content: "### 🖤 Syn Has a Secret\n" \
                   "_Syn has been watching you over her ledger for a while — five of her marks will do that " \
                   "to a fairy. She crooks one ink-stained finger at you. \"Closer, darling. This one's not " \
                   "for the board, and it's certainly not for my wife's ears. Yet.\"_"
        )
        container.row do |row|
          row.button(label: "Hear Syn's secret", style: :danger, custom_id: "eros:parlour:story_accept:#{owner_id}")
        end
      elsif (spec = Engine::Quests.story_current(player))
        done, target = Engine::Quests.story_progress(player)
        container.separator(divider: true, spacing: :small)
        container.text_display(
          content: "### 🖤 Syn's Secret — #{spec[:name]} (#{done}/#{target})\n_#{spec[:text]}_\n" \
                   "-# Reward **#{spec[:reward]} LP** · Step #{Engine::Quests.story_step(player) + 1}/#{Engine::Quests::STORY.size} · Berry suspects nothing"
        )
        if Engine::Quests.story_complete?(player)
          container.row do |row|
            row.button(label: "Report to Syn: #{spec[:name]} (#{spec[:reward]} LP)", style: :success,
                       custom_id: "eros:parlour:story_claim:#{owner_id}")
          end
        end
      end
    end

    def handle(event, action, key)
      player = ErosHelpers.require_player(event) or return
      if Eros.encounter_for(player)
        show(event)
        return
      end

      if Engine::SaintQuest.syn_gone?(player)
        show(event, notice: Engine::SaintQuest.marks_closed_line)
        return
      end

      result = action == 'buy' ? Engine::Marks.buy!(player, key) : Engine::Marks.remove!(player, key)
      news = result[:ok] ? player.check_progress! : []
      show(event, notice: ([result[:message]] + news).join("\n"))
    end

    string_select(custom_id: /^eros:parlour:(buy|remove):\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      action = event.custom_id[/\Aeros:parlour:(buy|remove):\d+\z/, 1]
      Commands::Parlour.handle(event, action, Array(event.values).first.to_s)
    end

    button(custom_id: /^eros:parlour:story_accept:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      result = Engine::Quests.accept_story!(player)
      Commands::Parlour.quests(event, notice: result[:message])
    end

    button(custom_id: /^eros:parlour:story_claim:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      result = Engine::Quests.claim_story!(player)
      lines = [result[:message]] + Array(result[:news])
      Commands::Parlour.quests(event, notice: lines.join("\n"))
    end

    button(custom_id: /^eros:parlour:legend:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      item_id = event.custom_id[/\Aeros:parlour:legend:(\d+):\d+\z/, 1]
      item = ::Equipment[item_id.to_i]
      Commands::Parlour.show(event, notice: 'Legendary pieces are sold by the Nerys, on her legendary tab.')
    end

    button(custom_id: /^eros:parlour:quests:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Parlour.quests(event)
    end

    button(custom_id: /^eros:parlour:view:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Parlour.show(event)
    end

    button(custom_id: /^eros:parlour:marks:-?\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      page = event.custom_id[/\Aeros:parlour:marks:(-?\d+):\d+\z/, 1].to_i
      Commands::Parlour.show_marks(event, page)
    end

    string_select(custom_id: /^eros:parlour:worn:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Parlour.show_worn(event, Array(event.values).first)
    end

    button(custom_id: /^eros:saint:(needle|stool):\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      action = event.custom_id[/\Aeros:saint:(needle|stool):\d+\z/, 1]
      notice = Engine::SaintQuest.press!(player, action)
      Commands::Parlour.show(event, notice: notice)
    end

    application_command(:parlour) { |event| Commands::Parlour.show(event) }

    command(:parlour, aliases: [:par], description: "Visit Syn's parlour bench at Syn & Berry's: tattoos and piercings") do |event|
      Commands::Parlour.show(event)
      nil
    end
  end
end
