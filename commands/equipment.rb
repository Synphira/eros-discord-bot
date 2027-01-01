# frozen_string_literal: true

module Commands
  module Equipment
    extend Discordrb::EventContainer
    extend Discordrb::Commands::CommandContainer

    COLOUR = 0x6b5b95
    SLOTS = %w[weapon head chest legs groin feet accessory trophy].freeze
    PAGE_SIZE = 3

    module_function

    def refresh_npc_gear!
      Engine::NPCSystem::NPC_GEAR.each do |name, tpl|
        item = ::Equipment.first(name: name)
        next unless item

        Engine::Treasure.apply_template!(item, tpl)
        item.save_changes if item.modified?
      end
    end

    def run(event, view: :equipped, slot: nil, page: 0, notice: nil)
      player = ErosHelpers.require_player(event) or return
      Engine::ItemRarity.note_owned!(player)
      player.enforce_one_legendary!
      refresh_npc_gear!
      news = player.check_progress!
      notice = ([notice].compact + news).join("\n")
      notice = nil if notice.to_s.empty?

      equipped_ids = player.equipped_items.map(&:id)
      by_slot = player.equipment.group_by(&:slot)

      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: '## Endless Ruins of Sin — Equipment')
        c.row do |row|
          row.button(label: 'Equipped', style: view == :equipped ? :primary : :secondary,
                     custom_id: "eros:equip:view:equipped:#{event.user.id}")
          row.button(label: "Inventory (#{player.equipment.size})", style: view == :inventory ? :primary : :secondary,
                     custom_id: "eros:equip:view:inventory:#{event.user.id}")
          row.button(label: 'Outfits', style: view == :outfits ? :primary : :secondary,
                     custom_id: "eros:equip:outfits:#{event.user.id}")
          mail_n = Engine::Mail.unclaimed_count(player)
          mail_label = mail_n.positive? ? "Mail (#{mail_n})" : 'Mail'
          row.button(label: mail_label, style: view == :mail ? :primary : :secondary,
                     custom_id: "eros:equip:view:mail:#{event.user.id}")
        end
        c.text_display(content: notice) if notice
        c.separator(divider: true, spacing: :small)

        if view == :inventory
          render_inventory(c, player, by_slot, equipped_ids, slot, page, event.user.id)
        elsif view == :outfits
          render_outfits(c, player, event.user.id)
        elsif view == :mail
          render_mail(c, player, page, event.user.id)
        else
          c.text_display(content: Engine::ThreatCalculator.appearance_line(player))
          c.separator(divider: true, spacing: :small)
          render_equipped(c, player, by_slot)
        end

        c.separator(divider: false, spacing: :small)
        footer =
          if view == :mail
            '-# Mail pages hold 3 parcels. Claim takes one. Claim all takes every parcel that fits right now. ' \
            'Treats that do not fit stay in the mail until you eat some.'
          else
            '-# Inventory pages hold 3 pieces. Equip and Unequip are on each piece. ' \
            '`e,remove [name]` destroys living gear for LP · one trophy at a time · one legendary at a time; trophies are lost on defeat.'
          end
        c.text_display(content: footer)
      end
    end

    def render_outfits(container, player, owner_id)
      container.text_display(content: Engine::ThreatCalculator.appearance_line(player))
      container.text_display(
        content: '**Saved outfits** — save what you are wearing into a slot, then load it back whenever ' \
                 'you like. Loading swaps the covered slots to the saved pieces. If living gear is in the ' \
                 'way, loading tears it off and destroys it at its usual removal price — the cost is ' \
                 'listed on the slot before you commit. Your trophy is never part of an outfit.'
      )
      container.row do |row|
        row.button(label: 'Save look', style: :secondary, custom_id: "eros:look:save:#{owner_id}")
        row.button(label: 'Wear look', style: :primary, custom_id: "eros:look:wear:#{owner_id}")
      end
      (1..Player::OUTFIT_SLOT_COUNT).each do |slot|
        items = player.saved_outfit(slot)
        cost = items ? player.outfit_swap_cost(slot) : 0
        lines = ["**Outfit #{slot}** — #{items ? items.map(&:name).join(', ') : '_empty_'}"]
        if items && cost.positive?
          names = player.outfit_swap_conflicts(slot).map { |i| i.name }.join(', ')
          lines << "⚠️ Loading tears off **#{names}** — **#{cost} LP** in cursed removal."
        end
        container.text_display(content: lines.join("\n"))
        container.row do |row|
          row.button(label: "Save into #{slot}", style: :primary,
                     custom_id: "eros:equip:outfit:save:#{slot}:#{owner_id}")
          row.button(label: cost.positive? ? "Load #{slot} (#{cost} LP removal)"[0, 80] : "Load #{slot}",
                     style: :success,
                     custom_id: "eros:equip:outfit:load:#{slot}:#{owner_id}",
                     disabled: items.nil?)
          row.button(label: "Delete #{slot}", style: :danger,
                     custom_id: "eros:equip:outfit:delete:#{slot}:#{owner_id}",
                     disabled: items.nil?)
        end
      end
    end

    def render_equipped(container, player, by_slot)
      lines = (SLOTS - [Player::TROPHY_SLOT]).filter_map do |slot|
        next if slot == 'groin' && by_slot['groin'].nil?

        item = player.equipment_for_slot(slot)
        label = item ? "#{item.name}#{item.cursed ? ' _(cursed)_' : ''} · #{Engine::ItemRarity.label(item)}" : 'None'
        "**#{slot.capitalize}:** #{label}"
      end

      trophy = player.equipment_for_slot(Player::TROPHY_SLOT)
      spare = (by_slot[Player::TROPHY_SLOT] || []).reject { |t| trophy && t.id == trophy.id }
      spare_note = spare.empty? ? '' : " _(#{spare.size} more in your pack — `/equip` to swap)_"
      lines << "**Trophy:** #{trophy ? "#{trophy.name} · #{Engine::ItemRarity.label(trophy)}" : 'None'}#{spare_note}"
      if trophy&.stat_modifiers&.dig('cheat_death')
        left = player.phylactery_charges_left
        max = player.phylactery_max_uses
        status =
          if left <= 0
            "spent this run (#{max}/#{max})"
          elsif left == max
            "ready (#{left}/#{max})"
          else
            "#{left}/#{max} left"
          end
        lines << "_Lich's Phylactery: **#{status}**_"
      end
      tokens = player.purity_token_count
      if tokens.positive?
        lines << "_Purity Token#{tokens == 1 ? '' : 's'}: **#{tokens}** — the next loss restores full defiance and clears lust._"
      end
      container.text_display(content: lines.join("\n"))

      sets = Engine::Wardrobe.active_sets(player)
      return if sets.empty?

      container.text_display(
        content: (["**Something about the whole outfit…**"] +
                  sets.map { |key, spec| Engine::Wardrobe.describe_set(key, spec) }).join("\n")
      )
    end

    def render_mail(container, player, page, owner_id)
      unless Engine::Mail.supported?
        container.text_display(content: '_Mail is not ready yet. The tower still needs its latest migration._')
        return
      end

      parcels = Engine::Mail.unclaimed(player)
      if parcels.empty?
        container.text_display(content: '_Nothing is waiting. The tower will leave a parcel when it owes you one._')
        return
      end

      pages = [(parcels.size.to_f / Engine::Mail::PAGE_SIZE).ceil, 1].max
      page = page.to_i.clamp(0, pages - 1)
      slice = parcels.slice(page * Engine::Mail::PAGE_SIZE, Engine::Mail::PAGE_SIZE) || []

      container.text_display(content: "### Mail — page #{page + 1}/#{pages}")
      slice.each do |row|
        container.section do |section|
          section.text_display(content: Engine::Mail.describe(row))
          section.button(
            label: 'Claim',
            style: :success,
            custom_id: "eros:equip:mailclaim:#{row[:id]}:#{page}:#{owner_id}"
          )
        end
      end

      container.row do |row|
        row.button(label: 'Claim all', style: :primary,
                   custom_id: "eros:equip:mailall:#{page}:#{owner_id}")
      end

      return if pages <= 1

      container.row do |row|
        row.button(label: '◀ Prev', style: :secondary,
                   custom_id: "eros:equip:mail:#{page - 1}:#{owner_id}",
                   disabled: page <= 0)
        row.button(label: "Page #{page + 1}/#{pages}", style: :secondary,
                   custom_id: "eros:equip:mailpage:#{page}:#{owner_id}",
                   disabled: true)
        row.button(label: 'Next ▶', style: :secondary,
                   custom_id: "eros:equip:mail:#{page + 1}:#{owner_id}",
                   disabled: page >= pages - 1)
      end
    end

    def render_inventory(container, player, by_slot, equipped_ids, slot, page, owner_id)
      if player.equipment.empty?
        container.text_display(content: '_Your pack is empty — seek chests or the shop._')
        return
      end

      slots = SLOTS | by_slot.keys
      slot = slot.to_s
      slot = slots.find { |s| by_slot[s]&.any? } unless slots.include?(slot)
      rarity = player.tracker_hash['inv_rarity'].to_s
      sort = player.tracker_hash['inv_sort'].to_s
      items = (by_slot[slot] || []).select do |item|
        rarity.empty? || rarity == 'all' || Engine::ItemRarity.label(item).downcase == rarity
      end
      items = if sort == 'build'
                items.sort_by { |item| -Engine::TowerLife.build_score(item) }
              else
                items.sort_by { |item| [-Engine::ItemRarity.rank(item), item.name.to_s] }
              end
      container.text_display(content: '-# Slot, rarity, and sort menus filter this page.')
      container.row do |row|
        row.string_select(custom_id: "eros:equip:rarity:#{owner_id}", placeholder: 'Rarity…', min_values: 1, max_values: 1) do |menu|
          %w[all common uncommon rare legendary].each do |key|
            menu.option(label: key.capitalize, value: key, default: (rarity.empty? ? 'all' : rarity) == key)
          end
        end
      end
      container.row do |row|
        row.string_select(custom_id: "eros:equip:sort:#{owner_id}", placeholder: 'Sort…', min_values: 1, max_values: 1) do |menu|
          menu.option(label: 'Rarity', value: 'rarity', default: sort != 'build')
          menu.option(label: 'Fits this build', value: 'build', default: sort == 'build')
        end
      end
      pages = [(items.size.to_f / PAGE_SIZE).ceil, 1].max
      page = page.to_i.clamp(0, pages - 1)
      slice = items.slice(page * PAGE_SIZE, PAGE_SIZE) || []

      container.row do |row|
        row.string_select(custom_id: "eros:equip:slot:#{owner_id}", placeholder: 'Choose a slot…',
                          min_values: 1, max_values: 1) do |menu|
          slots.each do |s|
            count = (by_slot[s] || []).size
            menu.option(label: "#{s.capitalize} (#{count})", value: s, default: s == slot)
          end
        end
      end

      if items.empty?
        container.text_display(content: "_Nothing in your **#{slot}** slot yet._")
        return
      end

      container.text_display(content: "### #{slot.capitalize} — page #{page + 1}/#{pages}")
      slice.each do |item|
        equipped = equipped_ids.include?(item.id)
        bits = []
        bits << 'equipped' if equipped
        bits << 'living gear' if item.cursed
        bits << "remove #{player.cursed_removal_cost(item)} LP" if item.cursed
        status = bits.empty? ? '' : " _(#{bits.join(' · ')})_"
        effects = item.stat_modifiers.empty? ? '' : "\n#{Engine::Treasure.format_stat_changes(item.stat_modifiers)}"
        label, style, disabled, action =
          if equipped && item.cursed
            ['Living gear', :secondary, true, 'wear']
          elsif equipped
            ['Unequip', :danger, false, 'unwear']
          else
            ['Equip', :success, false, 'wear']
          end

        container.section do |section|
          section.text_display(
            content: "**#{item.name}**#{status} · #{Engine::ItemRarity.label(item)}\n_#{item.description}_#{effects}"
          )
          section.button(
            label: label,
            style: style,
            custom_id: "eros:equip:#{action}:#{item.id}:#{slot}:#{page}:#{owner_id}",
            disabled: disabled
          )
        end
      end

      return if pages <= 1

      container.row do |row|
        row.button(label: '◀ Prev', style: :secondary,
                   custom_id: "eros:equip:page:#{slot}:#{page - 1}:#{owner_id}",
                   disabled: page <= 0)
        row.button(label: "Page #{page + 1}/#{pages}", style: :secondary,
                   custom_id: "eros:equip:page:#{slot}:#{page}:#{owner_id}",
                   disabled: true)
        row.button(label: 'Next ▶', style: :secondary,
                   custom_id: "eros:equip:page:#{slot}:#{page + 1}:#{owner_id}",
                   disabled: page >= pages - 1)
      end
    end

    button(custom_id: /^eros:equip:view:(equipped|inventory|mail):\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      view = event.custom_id[/\Aeros:equip:view:(\w+):\d+\z/, 1].to_sym
      Commands::Equipment.run(event, view: view)
    end

    button(custom_id: /^eros:equip:page:[a-z]+:-?\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      slot, page = event.custom_id.match(/\Aeros:equip:page:([a-z]+):(-?\d+):\d+\z/).captures
      Commands::Equipment.run(event, view: :inventory, slot: slot, page: page.to_i)
    end

    button(custom_id: /^eros:equip:(wear|unwear):\d+:[a-z]+:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      action, item_id, slot, page = event.custom_id.match(
        /\Aeros:equip:(wear|unwear):(\d+):([a-z]+):(\d+):\d+\z/
      ).captures
      result = action == 'wear' ? player.equip_item(item_id.to_i) : player.unequip_item(item_id.to_i)
      player.refresh
      notice = "#{result[:ok] ? '✅' : '❌'} #{result[:message]}"
      Commands::Equipment.run(event, view: :inventory, slot: slot, page: page.to_i, notice: notice)
    end

    button(custom_id: /^eros:equip:outfits:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Equipment.run(event, view: :outfits)
    end

    button(custom_id: /^eros:equip:mail:-?\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      page = event.custom_id[/\Aeros:equip:mail:(-?\d+):\d+\z/, 1].to_i
      Commands::Equipment.run(event, view: :mail, page: page)
    end

    button(custom_id: /^eros:equip:mailclaim:\d+:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      mail_id, page = event.custom_id.match(/\Aeros:equip:mailclaim:(\d+):(\d+):\d+\z/).captures
      result = Engine::Mail.claim!(player, mail_id.to_i)
      player.refresh
      notice = "#{result[:ok] ? '✅' : '❌'} #{result[:message]}"
      Commands::Equipment.run(event, view: :mail, page: page.to_i, notice: notice)
    end

    button(custom_id: /^eros:equip:mailall:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      page = event.custom_id[/\Aeros:equip:mailall:(\d+):\d+\z/, 1].to_i
      result = Engine::Mail.claim_all!(player)
      player.refresh
      lines = result[:messages].first(6)
      extra = result[:messages].size - lines.size
      lines << "_#{extra} more parcels settled._" if extra.positive?
      if result[:left].to_i.positive?
        lines << "_#{result[:left]} parcel#{result[:left] == 1 ? '' : 's'} still waiting._"
      end
      notice = lines.join("\n")
      notice = 'Nothing in the mail could be claimed right now.' if notice.to_s.empty?
      Commands::Equipment.run(event, view: :mail, page: page, notice: notice)
    end

    button(custom_id: /^eros:equip:outfit:(save|load|delete):[123]:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      action, slot = event.custom_id.match(/\Aeros:equip:outfit:(save|load|delete):([123]):\d+\z/).captures
      result =
        case action
        when 'save' then player.save_outfit!(slot.to_i)
        when 'delete' then player.delete_outfit!(slot.to_i)
        else player.load_outfit!(slot.to_i)
        end
      player.refresh
      notice = "#{result[:ok] ? '✅' : '❌'} #{result[:message]}"
      Commands::Equipment.run(event, view: :outfits, notice: notice)
    end

    string_select(custom_id: /^eros:equip:slot:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Equipment.run(event, view: :inventory, slot: Array(event.values).first, page: 0)
    end

    string_select(custom_id: /^eros:equip:rarity:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      player.set_tracker!('inv_rarity', Array(event.values).first.to_s)
      Commands::Equipment.run(event, view: :inventory, page: 0)
    end

    string_select(custom_id: /^eros:equip:sort:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      player.set_tracker!('inv_sort', Array(event.values).first.to_s)
      Commands::Equipment.run(event, view: :inventory, page: 0)
    end

    def equip(event, item_name)
      player = ErosHelpers.require_player(event) or return
      return missing_name(event, 'equip') if item_name.nil? || item_name.strip.empty?

      player_items = find_owned(player, item_name)
      if player_items.empty?
        ErosUI.reply_v2(event, ephemeral: true) do |c|
          c.text_display(content: "You don't own any item matching '#{item_name}'.")
        end
        return
      end

      result = player.equip_item(player_items.first[:id])
      colour = result[:ok] ? 0x4a7c59 : 0x8b1a1a
      ErosUI.reply_v2(event, colour: colour) do |c|
        c.text_display(content: result[:message])
      end
    end

    def unequip(event, item_name)
      player = ErosHelpers.require_player(event) or return
      return missing_name(event, 'unequip') if item_name.nil? || item_name.strip.empty?

      player_items = find_owned(player, item_name, equipped_only: true)
      if player_items.empty?
        ErosUI.reply_v2(event, ephemeral: true) do |c|
          c.text_display(content: "You don't have any equipped item matching '#{item_name}'.")
        end
        return
      end

      result = player.unequip_item(player_items.first[:id])
      colour = result[:ok] ? 0x4a7c59 : 0x8b1a1a
      ErosUI.reply_v2(event, colour: colour) do |c|
        c.text_display(content: result[:message])
      end
    end

    def remove_cursed(event, item_name)
      player = ErosHelpers.require_player(event) or return
      if item_name.nil? || item_name.strip.empty?
        ErosUI.reply_v2(event, ephemeral: true) do |c|
          c.text_display(content: 'Specify which cursed item to remove. Use `e,equipment` to list gear.')
        end
        return
      end

      player_items = find_owned(player, item_name).select { |row| row[:cursed] }
      if player_items.empty?
        ErosUI.reply_v2(event, ephemeral: true) do |c|
          c.text_display(content: "You're not wearing any cursed item matching '#{item_name}'.")
        end
        return
      end

      result = player.remove_cursed_equipment!(player_items.first[:id])
      colour = result[:ok] ? 0x4a7c59 : 0x8b1a1a
      ErosUI.reply_v2(event, colour: colour) do |c|
        c.text_display(content: result[:message])
      end
    end

    def find_owned(player, item_name, equipped_only: false)
      ds = DB[:player_equipment]
           .join(:equipment, id: :equipment_id)
           .where(player_id: player.discord_id)
           .where(Sequel.ilike(Sequel[:equipment][:name], "%#{item_name}%"))
           .select(
             Sequel[:equipment][:id],
             Sequel[:equipment][:name],
             Sequel[:equipment][:cursed],
             Sequel[:player_equipment][:is_equipped]
           )
      ds = ds.where(is_equipped: true) if equipped_only
      ds.all
    end

    def missing_name(event, verb)
      ErosUI.reply_v2(event, ephemeral: true) do |c|
        c.text_display(content: "Usage: `e,#{verb} [item name]`")
      end
    end

    application_command(:equipment) { |event| Commands::Equipment.run(event) }
    application_command(:equip) { |event| Commands::Equipment.equip(event, event.options['item']) }
    application_command(:unequip) { |event| Commands::Equipment.unequip(event, event.options['item']) }
    application_command(:remove) { |event| Commands::Equipment.remove_cursed(event, event.options['item']) }

    command(:equipment, aliases: %i[bag inv], description: 'View your equipment') do |event|
      Commands::Equipment.run(event)
      nil
    end

    command(:equip, aliases: [:eq], description: 'Equip an item') do |event, *parts|
      Commands::Equipment.equip(event, parts.join(' '))
      nil
    end

    command(:unequip, description: 'Unequip an item') do |event, *parts|
      Commands::Equipment.unequip(event, parts.join(' '))
      nil
    end

    command(:remove, description: 'Destroy cursed mimic gear for LP') do |event, *parts|
      Commands::Equipment.remove_cursed(event, parts.join(' '))
      nil
    end
  end
end
