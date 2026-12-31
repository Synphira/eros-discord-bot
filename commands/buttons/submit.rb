# frozen_string_literal: true

module Commands
  module Buttons
    module Submit
      extend Discordrb::EventContainer

      button(custom_id: /^eros:submit:(?:\d+:)?\d+$/) do |event|
        next unless ErosHelpers.assert_button_owner!(event)

        Commands::Combat.run_action(event, :submit)
      end

      button(custom_id: /^eros:submit:(titania|oberon):\d+:\d+$/) do |event|
        next unless ErosHelpers.assert_button_owner!(event)

        who = event.custom_id[/\Aeros:submit:(titania|oberon):\d+:\d+\z/, 1]
        Commands::Combat.run_action(event, :"submit_#{who}")
      end
    end
  end
end
