# frozen_string_literal: true

module Commands
  module Climb
    extend Discordrb::EventContainer
    extend Discordrb::Commands::CommandContainer

    module_function

    def combat_repeat?(action)
      %w[fight flee submit fight_titania fight_oberon submit_titania submit_oberon].include?(action.to_s)
    end

    button(custom_id: /^eros:status_path:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Status.run(event)
    end

    button(custom_id: /^eros:shop_path:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Shop.run(event)
    end

    button(custom_id: /^eros:climb:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      last = player.tracker_hash['last_combat_action'].to_s
      if Eros.encounter_for(player) && Commands::Climb.combat_repeat?(last)
        Commands::Combat.run_action(event, last)
      else
        Commands::Explore.run(event)
      end
    end

    button(custom_id: /^eros:camp:begin:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      Engine::TowerLife.leave_camp!(player)
      Commands::Explore.run(event)
    end

    button(custom_id: /^eros:camp:talk:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Conversations.show(event)
    end

    button(custom_id: /^eros:look:(save|wear):\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      result = event.custom_id.include?(':save:') ? Engine::TowerLife.save_look!(player) : Engine::TowerLife.wear_look!(player)
      Commands::Equipment.run(event, view: :outfits, notice: result[:message])
    end

    button(custom_id: /^eros:pin:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      scene = player.tracker_hash['last_admirer_scene'].to_s
      if scene.empty?
        ErosUI.reply_v2(event, ephemeral: true) { |c| c.text_display(content: 'No scene is waiting to be pinned.') }
      else
        Engine::TowerLife.pin_scene!(player, scene)
        ErosUI.reply_v2(event, ephemeral: true) { |c| c.text_display(content: 'Pinned to your journal.') }
      end
    end

    command(:pin, description: 'Pin the last admirer scene to the journal') do |event|
      player = ErosHelpers.require_player(event)
      next unless player

      scene = player.tracker_hash['last_admirer_scene'].to_s
      if scene.empty?
        ErosUI.reply_v2(event, ephemeral: true) { |c| c.text_display(content: 'No scene is waiting to be pinned.') }
      else
        Engine::TowerLife.pin_scene!(player, scene)
        ErosUI.reply_v2(event) { |c| c.text_display(content: 'Pinned to your journal.') }
      end
      nil
    end

    command(:e, description: 'Explore') do |event|
      Commands::Explore.run(event)
      nil
    end

    command(:s, description: 'Status') do |event|
      Commands::Status.run(event)
      nil
    end

    command(:climb, description: 'Explore, or repeat your last combat choice') do |event|
      player = ErosHelpers.require_player(event)
      next unless player

      last = player.tracker_hash['last_combat_action'].to_s
      if Eros.encounter_for(player) && Commands::Climb.combat_repeat?(last)
        Commands::Combat.run_action(event, last)
      else
        Commands::Explore.run(event)
      end
      nil
    end

    command(:practice, description: 'Practice a boss you have faced. No rewards.') do |event, name|
      player = ErosHelpers.require_player(event)
      next unless player

      result = Engine::TowerLife.start_practice!(player, name.to_s)
      unless result[:ok]
        ErosUI.reply_v2(event, ephemeral: true) { |c| c.text_display(content: result[:message]) }
        next
      end
      ErosUI.reply_v2(event, colour: 0x8b1a1a, with_actions: :combat) do |c|
        c.text_display(content: result[:message])
      end
      nil
    end

    command(:contract, description: 'Take or drop a Berry climb contract') do |event, key|
      player = ErosHelpers.require_player(event)
      next unless player

      result = if key.to_s == 'drop'
                 Engine::TowerLife.drop_contract!(player)
               elsif key.to_s.empty?
                 spec = Engine::TowerLife.contract(player)
                 text = spec ? "**#{spec[:name]}** — #{player.tracker('climb_contract_progress')}/#{spec[:need]}" : 'No contract. `e,contract demon_kneel`, `deep_twenty`, `eight_falls`, or `three_chests`.'
                 ErosUI.reply_v2(event) { |c| c.text_display(content: text) }
                 next
               else
                 Engine::TowerLife.offer_contract!(player, key)
               end
      ErosUI.reply_v2(event) { |c| c.text_display(content: result[:message]) }
      nil
    end
  end
end
