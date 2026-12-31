# frozen_string_literal: true

module Commands
  module Buttons
    module Potion
      extend Discordrb::EventContainer

      button(custom_id: /^eros:potion:(?:\d+:)?\d+$/) do |event|
        next unless ErosHelpers.assert_button_owner!(event)

        Commands::Combat.drink_potion(event)
      end
    end
  end
end
