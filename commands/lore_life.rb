# frozen_string_literal: true

module Commands
  module LoreLife
    extend Discordrb::EventContainer

    module_function

    def attach(c, player, place, owner, quests: false)
      return unless defined?(Engine::LoreLife)

      if (line = Engine::LoreLife.maybe_cameo!(player, place))
        c.text_display(content: line)
      end
      attach_quests(c, player, place, owner) if quests
    end

    def attach_quests(c, player, place, owner)
      return unless defined?(Engine::LoreLife)

      shown = false
      Engine::LoreLife.quests_for(place).each_key do |id|
        next unless Engine::LoreLife.quest_available?(player, id) || Engine::LoreLife.quest_done?(player, id)

        shown = true
        spec = Engine::LoreLife::QUESTS[id]
        if Engine::LoreLife.quest_done?(player, id)
          ending = Engine::LoreLife::ENDINGS.dig(id, player.tracker_hash["lore_#{id}_ending"].to_s)
          c.text_display(content: "**#{spec[:name]}** — finished.#{ending ? " _#{ending[:label]}._" : ''}")
          next
        end

        if spec[:choice] && Engine::LoreLife.quest_step(player, id) >= spec[:steps].size
          c.text_display(content: "**#{spec[:name]}**\n#{Engine::LoreLife::QUESTS[id][:steps].last[:text]}")
          c.row do |row|
            Engine::LoreLife::ENDINGS[id].each do |key, ending|
              row.button(label: ending[:label], style: :danger,
                         custom_id: "eros:lore:choose:#{id}:#{key}:#{owner}")
            end
          end
          next
        end

        step = Engine::LoreLife.quest_current(player, id)
        next unless step

        done, target = Engine::LoreLife.quest_progress(player, id)
        progress = step[:action] ? '' : " — **#{done}/#{target}**"
        c.text_display(content: "**#{spec[:name]}: #{step[:name]}**#{progress}\n#{step[:text]}")
        ready = Engine::LoreLife.quest_complete?(player, id)
        c.row do |row|
          row.button(label: step[:action] ? 'Do it' : 'Claim', style: :primary,
                     custom_id: "eros:lore:claim:#{id}:#{owner}", disabled: !ready)
        end
      end
      shown
    end

    def refresh(event, player, place, notice)
      case place.to_s
      when 'covar' then Commands::CursedShop.quests(event, player, notice: notice)
      when 'parlour' then Commands::Parlour.quests(event, notice: notice)
      when 'residents' then Commands::Residents.quests(event, notice: notice)
      when 'nectar', 'pip', 'alraune' then Commands::Residents.show(event, place, notice: notice, view: 'quests')
      else Commands::Shop.menu(event, notice: notice)
      end
    end

    button(custom_id: /^eros:lore:claim:[a-z_]+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      id = event.custom_id[/\Aeros:lore:claim:([a-z_]+):\d+\z/, 1]
      result = Engine::LoreLife.claim_quest!(player, id)
      player.refresh
      place = Engine::LoreLife::QUESTS.dig(id, :place)
      Commands::LoreLife.refresh(event, player, place, "#{result[:ok] ? '✅' : '❌'} #{result[:message]}")
    end

    button(custom_id: /^eros:lore:choose:[a-z_]+:[a-z_]+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      id, ending = event.custom_id.match(/\Aeros:lore:choose:([a-z_]+):([a-z_]+):\d+\z/).captures
      result = Engine::LoreLife.choose_quest!(player, id, ending)
      player.refresh
      place = Engine::LoreLife::QUESTS.dig(id, :place)
      Commands::LoreLife.refresh(event, player, place, "#{result[:ok] ? '' : '❌ '}#{result[:message]}")
    end
  end
end
