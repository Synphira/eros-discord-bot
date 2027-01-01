# frozen_string_literal: true

module Commands
  module Combat
    extend Discordrb::EventContainer
    extend Discordrb::Commands::CommandContainer

    module_function

    def drink_potion(event)
      player = ErosHelpers.require_player(event) or return
      stamp = event.custom_id.to_s[/\Aeros:potion:(\d+):\d+\z/, 1]
      if stamp && player.tracker('combat_stamp').to_i != stamp.to_i
        ErosUI.reply_v2(event, ephemeral: true, with_actions: :combat) do |c|
          c.text_display(content: 'That fight has moved on. This is the current fight.')
        end
        return
      end

      enc = Eros.encounter_for(player)
      unless enc
        ErosUI.reply_v2(event, ephemeral: true, with_actions: :explore) do |c|
          c.text_display(content: 'You are not in combat.')
        end
        return
      end
      if player.tracker('defiance_potion') <= 0
        ErosUI.reply_v2(event, ephemeral: true, with_actions: :combat) do |c|
          c.text_display(content: 'You have no Defiance Potion.')
        end
        return
      end
      if enc[:potion_used] || enc['potion_used']
        ErosUI.reply_v2(event, ephemeral: true, with_actions: :combat) do |c|
          c.text_display(content: 'You already drank a Defiance Potion in this fight.')
        end
        return
      end
      if player.defiance >= player.max_defiance
        ErosUI.reply_v2(event, ephemeral: true, with_actions: :combat) do |c|
          c.text_display(content: 'Your defiance is already full.')
        end
        return
      end

      player.bump_tracker!('defiance_potion', -1)
      gained = player.heal_defiance!((player.max_defiance * 0.3).round)
      enc[:potion_used] = true
      Eros.set_encounter!(player, enc)
      ErosUI.reply_v2(event, colour: 0x4a7c59, with_actions: :combat) do |c|
        c.text_display(content: "You drink a Defiance Potion. **+#{gained} Defiance** (now `#{player.defiance}/#{player.max_defiance}`). Carried **#{player.tracker('defiance_potion')}/3**.")
      end
    end

    def run_action(event, action)

      player = ErosHelpers.require_player(event) or return
      stamp = event.respond_to?(:custom_id) ? event.custom_id.to_s[/\Aeros:(?:fight|flee|submit)(?::(?:titania|oberon))?:(\d+):\d+\z/, 1] : nil
      if stamp && player.tracker('combat_stamp').to_i != stamp.to_i
        enc = Eros.encounter_for(player)
        if enc
          ErosUI.reply_v2(event, ephemeral: true, with_actions: :combat) do |c|
            c.text_display(content: 'That fight has moved on. This is the current fight.')
            hp_line = if Engine::Minibosses.court?(enc)
                        Engine::Minibosses.court_status_line(enc)
                      else
                        "HP `#{enc[:hp]}/#{enc[:max_hp]}`"
                      end
            c.text_display(content: "**#{enc[:name]}** · #{hp_line}")
          end
        else
          ErosUI.reply_v2(event, ephemeral: true, with_actions: :explore) do |c|
            c.text_display(content: 'That fight has moved on. You are not in combat now.')
          end
        end
        return
      end

      if player.tracker('eros_intro_pending').positive?
        ErosUI.reply_v2(event, ephemeral: true) do |c|
          c.text_display(content: 'Eros is speaking. Hear her first — `/explore`, then **Continue**.')
        end
        return
      end

      enc = Eros.encounter_for(player)
      unless enc
        ErosUI.reply_v2(event, ephemeral: true, with_actions: :explore) do |c|
          c.text_display(content: 'That fight has moved on. You are not in combat now.')
        end
        return
      end

      player.set_tracker!('last_combat_action', action.to_s)
      result = Engine::CombatEngine.act!(player, action, enc)

      unless result[:ok]
        Engine::HybridScenes.annotate_log!(player, result[:log])
        actions = result[:phase] ? { phase: result[:phase] } : nil
        ErosUI.reply_v2(event, ephemeral: true, with_actions: actions) do |c|
          ErosUI.append_action_log(c, result[:log])
        end
        return
      end

      result[:log].concat(player.check_progress!)
      Engine::ContentOptions.scrub!(player, result[:log])
      Engine::HybridScenes.annotate_log!(player, result[:log])

      if result[:tower_cleared]
        Eros.clear_encounter!(player)
        player.set_tracker!('post_encounter', 1)
        throne = player.event_data
        actions = throne && throne[:type].to_s == 'aurelle_throne' ? { event_continue: true } : :explore
        ErosUI.reply_v2(event, colour: 0xd4af37, with_actions: actions) do |c|
          c.text_display(content: '## The Tower Is Conquered')
          ErosUI.append_action_log(c, result[:log])
          dress_ask_button(c, player, result[:encounter], event.user.id)
          victory_talk_button(c, result[:encounter], event.user.id)
          saint_button(c, player, result[:encounter], event.user.id, allow_pull: false)
          sin_offer_buttons(c, player, event.user.id)
        end
        return
      end

      if result[:fled] || result[:satisfied]
        Eros.clear_encounter!(player)
        player.set_tracker!('post_encounter', 1)
        ErosUI.reply_v2(event, colour: 0x4a7c59, with_actions: :explore) do |c|
          ErosUI.append_action_log(c, result[:log])
          dress_ask_button(c, player, result[:encounter], event.user.id)
          pin_button(c, event.user.id)
          # Boss satisfy finishes as :victory; this :satisfied path is non-boss. No clergy Talk.
        end
        return
      end

      if result[:victory]
        Eros.clear_encounter!(player)
        player.set_tracker!('post_encounter', 1)
        ErosUI.reply_v2(event, colour: 0x4a7c59, with_actions: :explore) do |c|
          ErosUI.append_action_log(c, result[:log])
          dress_ask_button(c, player, result[:encounter], event.user.id)
          victory_talk_button(c, result[:encounter], event.user.id)
          pin_button(c, event.user.id) if result[:satisfied] || result.dig(:encounter, :satisfied)
          saint_button(c, player, result[:encounter], event.user.id, allow_pull: true)
        end
        return
      end

      if result[:defeated] || result[:broken]
        Eros.clear_encounter!(player)
        player.set_tracker!('post_encounter', 0)
        ErosUI.reply_v2(event, colour: 0x444444, with_actions: :defeat) do |c|
          ErosUI.append_action_log(c, result[:log])
        end
        return
      end

      Eros.set_encounter!(player, result[:encounter])
      enc = result[:encounter]
      colour = enc[:color] || 0x8b1a1a
      actions = result[:phase] ? { phase: result[:phase] } : :combat
      ErosUI.reply_v2(event, colour: colour, with_actions: actions) do |c|
        ErosUI.append_action_log(c, result[:log])
        c.separator(divider: true, spacing: :small)
        hp_line = if Engine::Minibosses.court?(enc)
                    Engine::Minibosses.court_status_line(enc)
                  else
                    "HP `#{enc[:hp]}/#{enc[:max_hp]}` · STR `#{enc[:strength]}`"
                  end
        c.text_display(
          content: "**#{enc[:name]}** _(#{enc[:type_name]})_ #{hp_line} · " \
                   "Your Defiance `#{player.defiance}/#{player.max_defiance}` · " \
                   "Lust `#{player.lust}`\n" \
                   "#{Engine::CombatEngine.new(player).combat_readout(enc)}"
        )
      end
    end

    # While Vex is exiled, two of the clergy can be asked about the
    # dress — but only here, on the screen where they have just been
    # defeated or satisfied.
    def pin_button(container, owner_id)
      container.row do |row|
        row.button(label: 'Pin this scene', style: :secondary, custom_id: "eros:pin:#{owner_id}")
      end
    end

    def dress_ask_button(container, player, enc, owner_id)
      return unless enc && Engine::Residents.dress_counsel_available?(player, enc[:name].to_s)

      who = enc[:name].to_s == 'Succubus Queen' ? 'queen' : 'lich'
      container.row do |row|
        row.button(label: "🪡 Ask the #{enc[:name]} about the dress", style: :danger,
                   custom_id: "eros:dress:ask:#{who}:#{owner_id}")
      end
    end

    # Victory / satisfy Talk with domain lords + Eros (no mid-combat hub).
    def victory_talk_button(container, enc, owner_id)
      return unless enc

      person = Engine::Conversations.boss_person_for(enc[:name].to_s)
      return unless person

      spec = Engine::Conversations.person(person)
      container.row do |row|
        row.button(label: "#{spec[:emoji]} Talk", style: :secondary,
                   custom_id: "eros:talk:#{person}:#{owner_id}")
      end
    end

    def sin_offer_buttons(container, player, owner_id)
      return unless defined?(Engine::SinQuest) && Engine::SinQuest.offer_due?(player)

      container.row do |row|
        row.button(label: 'Accept the sins', style: :primary, custom_id: "eros:sins:accept:#{owner_id}")
        row.button(label: 'Not this climb', style: :secondary, custom_id: "eros:sins:decline:#{owner_id}")
      end
    end

    def saint_button(container, player, enc, owner_id, allow_pull:)
      return unless enc

      offer = Engine::SaintQuest.offer(player, enc, allow_pull: allow_pull)
      return unless offer

      container.row do |row|
        row.button(label: offer[:label], style: :secondary,
                   custom_id: "eros:saint:#{offer[:action]}:#{owner_id}")
      end
    end

    button(custom_id: /^eros:dress:ask:(queen|lich):\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      who = event.custom_id[/\Aeros:dress:ask:(queen|lich):\d+\z/, 1]
      result = Engine::Residents.dress_counsel!(player, who)
      player.refresh
      ErosUI.reply_v2(event, ephemeral: true) do |c|
        c.text_display(content: result[:ok] ? "_#{result[:message]}_" : result[:message])
        c.text_display(content: '-# Covar will want to hear this. The work continues at his counter (`/cursedshop` → **Restore the Dress**).') if result[:ok]
      end
    end

    button(custom_id: /^eros:phase:(resist|give_in):\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      choice = event.custom_id[/\Aeros:phase:(resist|give_in):\d+\z/, 1]
      Commands::Combat.run_action(event, choice.to_sym)
    end

    button(custom_id: /^eros:sins:(accept|decline):\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      action = event.custom_id[/\Aeros:sins:(accept|decline):\d+\z/, 1]
      text = action == 'accept' ? Engine::SinQuest.accept!(player) : Engine::SinQuest.decline!(player)
      ErosUI.reply_v2(event, ephemeral: true) do |c|
        c.text_display(content: text)
      end
    end

    button(custom_id: /^eros:saint:(glass|taking|pull):\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      action = event.custom_id[/\Aeros:saint:(glass|taking|pull):\d+\z/, 1]
      text = Engine::SaintQuest.press!(player, action)
      news = player.check_progress!
      text = ([text] + news).join("\n") if news.any?
      ErosUI.reply_v2(event, ephemeral: true) do |c|
        c.text_display(content: text)
      end
    end

    application_command(:fight) { |event| Commands::Combat.run_action(event, :fight) }
    application_command(:flee) { |event| Commands::Combat.run_action(event, :flee) }
    application_command(:submit) { |event| Commands::Combat.run_action(event, :submit) }

    command(:fight, aliases: [:f], description: 'Attack the current monster') do |event|
      Commands::Combat.run_action(event, :fight)
      nil
    end

    command(:flee, description: 'Try to escape combat') do |event|
      Commands::Combat.run_action(event, :flee)
      nil
    end

    command(:submit, aliases: [:sub], description: 'Submit to the monster') do |event|
      Commands::Combat.run_action(event, :submit)
      nil
    end
  end
end
