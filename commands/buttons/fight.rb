# frozen_string_literal: true

module Commands
  module Buttons
    module Fight
      extend Discordrb::EventContainer

      button(custom_id: /^eros:fight:(?:\d+:)?\d+$/) do |event|
        next unless ErosHelpers.assert_button_owner!(event)

        Commands::Combat.run_action(event, :fight)
      end

      button(custom_id: /^eros:fight:(titania|oberon):\d+:\d+$/) do |event|
        next unless ErosHelpers.assert_button_owner!(event)

        who = event.custom_id[/\Aeros:fight:(titania|oberon):\d+:\d+\z/, 1]
        Commands::Combat.run_action(event, :"fight_#{who}")
      end
    end
  end
end
