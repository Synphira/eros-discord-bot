# frozen_string_literal: true

module Commands
  module Rest
    extend Discordrb::EventContainer
    extend Discordrb::Commands::CommandContainer

    ROOM_COOLDOWN = 5

    module_function

    def rooms_left(player)
      return 0 if player.tracker('last_rest_at').zero?
      return 0 if player.tracker('rooms_since_rest') >= ROOM_COOLDOWN

      ROOM_COOLDOWN - player.tracker('rooms_since_rest')
    end

    def ready_at(player)
      rooms_left(player).zero? ? 0 : Time.now.to_i + 1
    end

    def run(event)
      player = ErosHelpers.require_player(event) or return

      if Eros.encounter_for(player)
        ErosUI.reply_v2(event, ephemeral: true, with_actions: :combat) do |c|
          c.text_display(content: 'You cannot rest mid-combat. Fight, flee, or submit.')
        end
        return
      end

      if player.active_event?
        ErosUI.reply_v2(event, ephemeral: true) do |c|
          c.text_display(content: 'Something still has hold of you — finish the event before resting.')
        end
        return
      end

      now = Time.now.to_i
      left = rooms_left(player)
      if left.positive? && !Engine::Dev.debug?(player)
        ErosUI.reply_v2(event, ephemeral: true) do |c|
          c.text_display(content: "You're too restless to sleep yet. Explore **#{left}** more room#{left == 1 ? '' : 's'} before you can rest again.")
        end
        return
      end

      old_lust = player.lust
      old_def = player.defiance
      missing = player.max_defiance - player.defiance
      restored = defined?(Engine::Burdens) ? Engine::Burdens.rest_restore(player, missing) : missing
      player.update(lust: 0, defiance: player.defiance + restored)
      bonus = defined?(Engine::LoreLife) ? Engine::LoreLife.rest_bonus(player) : 0
      player.heal_defiance!(bonus) if bonus.positive?
      pour = defined?(Engine::Legendaries) ? Engine::Legendaries.rest_bonus(player) : 0
      player.gain_lp!(pour) if pour.positive?
      player.set_tracker!('last_rest_at', now)
      player.set_tracker!('rooms_since_rest', 0)
      player.bump_tracker!('run_rests')
      Engine::TowerLife.note_rest!(player) if defined?(Engine::TowerLife)
      threat = Engine::ThreatCalculator.calculate(player)

      ErosUI.reply_v2(event, colour: ErosUI.threat_color(threat.category), with_actions: true) do |c|
        c.text_display(
          content: "You curl up in a quiet corner and sleep until the ache fades.\n" \
                   "**−#{old_lust - player.lust} Lust** (now `#{player.lust}`) · " \
                   "**+#{player.defiance - old_def} Defiance** (now `#{player.defiance}/#{player.max_defiance}`)" \
                   "#{bonus.positive? ? " · apiary blessing **+#{bonus}**" : ''}\n" \
                   "Threat **#{ErosUI.threat_label(threat.category)}** #{ErosUI.threat_bar(threat.percent)}\n" \
                   '-# Rest again after 5 explored rooms.'
        )
      end
    end

    button(custom_id: /^eros:rest:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Rest.run(event)
    end

    application_command(:rest) { |event| Commands::Rest.run(event) }

    command(:rest, description: 'Rest: clear all lust and fully restore defiance (5 explored rooms)') do |event|
      Commands::Rest.run(event)
      nil
    end
  end
end
