# frozen_string_literal: true

module Commands
  module Shop
    extend Discordrb::EventContainer
    extend Discordrb::Commands::CommandContainer

    COLOUR = 0x6b5b95

    module_function

    def run(event, category: nil, page: 0, notice: nil)
      return menu(event, notice: notice) if category.nil?

      player = ErosHelpers.require_player(event) or return

      show(event, player, category: category, page: page, notice: notice)
    end

    def shop_closed?(player)
      defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
    end

    def berry_shut(event, player, notice: nil)
      owner = event.user.id
      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: "## Berry's Counter — Shut")
        c.text_display(content: notice) if notice
        c.text_display(content: Engine::SaintQuest.refusal(player, 'berry'))
        c.row do |row|
          row.button(label: 'Talk to Berry', style: :primary, custom_id: "eros:talk:berry:#{owner}")
          row.button(label: 'All Shops', style: :secondary, custom_id: "eros:shop:menu:#{owner}")
          row.button(label: 'Explore', style: :primary, custom_id: "eros:explore_path:#{owner}")
        end
        if Engine::SaintQuest.needle_ready?(player)
          c.row do |row|
            row.button(label: 'Ask Berry for the needle', style: :danger,
                       custom_id: "eros:saint:needle:#{owner}")
          end
        end
      end
    end

    # The storefront menu: each shop is a section with its own Visit
    # button, so new shops join this list instead of Berry's shelves.
    def menu(event, notice: nil)
      player = ErosHelpers.require_player(event) or return
      shut = shop_closed?(player)

      unlocked = (player.cursed_shop_unlocks & Commands::CursedShop.stock_names).size
      total = Commands::CursedShop.stock_names.size

      shops = [
        ["Berry's Gear", 'Weapons, armour, and accessories.', "eros:shop:cat:weapon:#{event.user.id}"],
        ["Berry's Potions", 'Drunk on the spot.', "eros:shop:cat:special:#{event.user.id}"],
        ['Cursed Gear — Covar', "#{unlocked}/#{total} pieces unlocked.", "eros:cshop:open:#{event.user.id}"],
        ["Berry's Quests", 'Errands for Lust Points.', "eros:quests:view:#{event.user.id}"],
        ["Syn's Parlour", 'Tattoos and piercings.', "eros:parlour:view:#{event.user.id}"],
        ['The Residents', 'Vex, Pip, Nectar, Fang, and Nerys.', "eros:residents:view:#{event.user.id}"]
      ]

      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: '## The Shops')
        c.text_display(
          content: if shut
                     Engine::SaintQuest.shop_closed_line
                   else
                     '_**Berry** zips in on iridescent wings — seed-freckles, sunny smile, ledger like a leash. ' \
                     '"Welcome in, sugar. Pick a counter. Mine are the tidy ones. Behave, and I might even call ' \
                     'you a *good girl*."_'
                   end
        )
        c.text_display(content: notice) if notice
        if !shut && (taint = Engine::Corruption.shop_line(player))
          c.text_display(content: taint)
        end
        Commands::LoreLife.attach(c, player, 'shop', event.user.id) unless shut
        c.text_display(content: "Your Lust Points: **#{player.lp}**")
        shops.each do |name, _blurb, custom_id|
          c.section do |section|
            section.text_display(content: "**#{name}**")
            section.button(label: 'Visit', style: :primary, custom_id: custom_id)
          end
        end
        c.text_display(
          content: shut ? '-# The counters are shut. Visit a keeper if you need to hear it from them.'
                        : '-# Or `e,buy` / `e,sell` by name from anywhere.'
        )
        ErosUI.attach_explore_return(c, event.user.id)
      end
    end

    def show(event, player, category: 'weapon', page: 0, notice: nil)
      return berry_shut(event, player, notice: notice) if shop_closed?(player)

      category = Engine::Shop.normalize_category(category)
      pages = Engine::Shop.page_count(category)
      page = [[page.to_i, 0].max, pages - 1].min
      items = Engine::Shop.page_items(category, page)
      label = Engine::Shop::CATEGORY_LABELS[category]
      potions = category == 'special'

      ErosUI.reply_v2(
        event,
        colour: COLOUR,
        with_actions: {
          shop: {
            category: category,
            page: page,
            pages: pages
          }
        }
      ) do |c|
        c.text_display(content: potions ? "## Berry's Potions" : "## Berry's Gear")
        c.text_display(
          content: if potions
                     '_Berry wipes a row of bright bottles. "Potions are drunk on the spot, sugar — no ' \
                       'takeaway. The body tonics do one size at a time, and those Becoming draughts? Pick ' \
                       'the shape you want to keep, darling — those changes are for good."_'
                   else
                     '_Berry pats the counter like she owns the room — because she does. "Clean steel and soft ' \
                       'lies, sugar. No living gear at my counter. That wriggling nonsense is Covar\'s — ' \
                       'Shops menu. Pay attention."_'
                   end
        )
        if (regard = Engine::Regard.line(player, :shop))
          c.text_display(content: regard)
        end
        c.separator(divider: true, spacing: :small)
        aisle = "**#{label}** — page **#{page + 1}/#{pages}** · Your Lust Points: **#{player.lp}**"
        if potions && (theme = Engine::Shop::POTION_PAGE_LABELS[page])
          aisle = "**#{label} · #{theme}** — page **#{page + 1}/#{pages}** · Your Lust Points: **#{player.lp}**"
        end
        c.text_display(content: aisle)
        form_items = Engine::TowerLife.form_stock(player, category)
        form_ids = form_items.map(&:id)
        items = items.reject { |item| form_ids.include?(item.id) }
        if form_items.any?
          c.text_display(content: "**For your #{player.active_transformation_name}** — Berry set these aside.")
          form_items.each do |item|
            ErosUI.attach_shop_item_section(
              c, item,
              player: player, category: category, page: page, owner_id: event.user.id, form: true
            )
          end
        end

        if items.empty? && form_items.empty?
          c.text_display(content: '_Nothing in this aisle._')
        elsif items.any?
          items.each do |item|
            ErosUI.attach_shop_item_section(
              c, item,
              player: player, category: category, page: page, owner_id: event.user.id
            )
          end
        end

        attach_legendaries(c, player, event.user.id) unless potions
        readable = items + form_items
        unless potions
          readable += Engine::Legendaries.for_vendor(:berry).select { |spec| Engine::Legendaries.visible?(player, spec) }.filter_map do |spec|
            ::Equipment.first(name: spec[:name])
          end
        end
        attach_read_select(c, player, category, page, event.user.id, readable)

        if notice
          c.separator(divider: true, spacing: :small)
          c.text_display(content: notice)
        end

        c.separator(divider: false, spacing: :small)
        c.text_display(
          content: potions ? '-# Shelf tabs · Read opens the full potion · drunk where you stand · All Shops to switch counter'
                           : '-# Category tabs · Buy stays on the shelf · Read opens description and stats · Prev/Next · All Shops'
        )
      end
    end

    def item_detail(item, player)
      owned = player.owns_equipment?(item.id) && item.type != 'special'
      tag = owned ? ' _(owned)_' : ''
      spec = Engine::Legendaries.template_for(item.name)
      price = spec&.dig(:vendor) == :berry ? Engine::Legendaries.price(player, spec) : Engine::Shop.price_for(player, item)
      base = spec&.dig(:vendor) == :berry ? spec[:cost].to_i : item.cost.to_i
      price_tag = price < base ? "#{price} LP _(was #{base})_" : "#{price} LP"
      mods = Engine::Treasure.format_stat_changes(item.stat_modifiers)
      content = "**#{item.name}** (#{price_tag})#{tag} — _#{Engine::ItemRarity.label(item)}_\n_#{item.description}_"
      content += "\n#{mods}" unless mods.to_s.empty? || mods == '_none_'
      content + ErosUI.worn_replace_line(player, item).to_s
    end

    def attach_read_select(container, player, category, page, owner_id, items)
      readable = items.compact.uniq
      return if readable.empty?

      container.row do |row|
        row.string_select(custom_id: "eros:shop:read:#{category}:#{page}:#{owner_id}",
                          placeholder: 'Read an item…', min_values: 1, max_values: 1) do |menu|
          readable.first(25).each do |item|
            menu.option(label: item.name[0, 100], value: item.id.to_s,
                        description: Engine::ItemRarity.label(item).to_s[0, 100])
          end
        end
      end
    end

    def show_item(event, item_id, category, page)
      player = ErosHelpers.require_player(event) or return
      item = ::Equipment[item_id.to_i]
      unless item
        show(event, player, category: category, page: page, notice: 'That piece is not on this shelf.')
        return
      end

      legendary = Engine::Legendaries.template_for(item.name)&.dig(:vendor) == :berry
      owned = player.owns_equipment?(item.id) && item.type != 'special'
      price = legendary ? Engine::Legendaries.price(player, Engine::Legendaries.template_for(item.name)) : Engine::Shop.price_for(player, item)
      buy_id = if legendary
                 "eros:shop:legend:#{item.id}:#{event.user.id}"
               else
                 "eros:shop:buy:#{item.id}:#{category}:#{page}:#{event.user.id}"
               end
      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: item_detail(item, player))
        c.row do |row|
          row.button(
            label: owned ? 'Owned' : 'Buy',
            style: owned ? :secondary : :success,
            custom_id: buy_id,
            disabled: owned || player.lp < price
          )
          row.button(label: 'Back to shelf', style: :secondary,
                     custom_id: "eros:shop:shelf:#{category}:#{page}:#{event.user.id}")
        end
      end
    end

    def attach_legendaries(container, player, owner_id)
      Engine::Legendaries.sync_to_db!
      offers = Engine::Legendaries.for_vendor(:berry).select { |spec| Engine::Legendaries.visible?(player, spec) }
      return if offers.empty?

      container.separator(divider: true, spacing: :small)
      container.text_display(
        content: '**Legendary pieces** — one legendary worn at a time. Berry keeps these once the climb that earned them is finished.'
      )
      offers.each do |spec|
        item = ::Equipment.first(name: spec[:name])
        next unless item

        owned = player.owns_equipment?(item.id)
        cost = Engine::Legendaries.price(player, spec)
        mods = Engine::Treasure.format_stat_changes(item.stat_modifiers)
        state = owned ? ' _(already owned)_' : " _(#{cost} LP)_"
        container.section do |section|
          section.text_display(
            content: "**#{item.name}**#{state} — _#{Engine::ItemRarity.label(item)}_"
          )
          section.button(
            label: owned ? 'Owned' : "Buy #{cost} LP",
            style: owned ? :secondary : :success,
            custom_id: "eros:shop:legend:#{item.id}:#{owner_id}",
            disabled: owned || player.lp < cost
          )
        end
      end
    end

    string_select(custom_id: /^eros:shop:read:(weapon|armor|accessory|special):\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      category, page = event.custom_id.match(/\Aeros:shop:read:(weapon|armor|accessory|special):(\d+):\d+\z/).captures
      Commands::Shop.show_item(event, Array(event.values).first, category, page.to_i)
    end

    button(custom_id: /^eros:shop:shelf:(weapon|armor|accessory|special):\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      category, page = event.custom_id.match(/\Aeros:shop:shelf:(weapon|armor|accessory|special):(\d+):\d+\z/).captures
      player = Player[event.user.id]
      next unless player

      Commands::Shop.show(event, player, category: category, page: page.to_i)
    end

    button(custom_id: /^eros:shop:legend:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      player = Player[event.user.id]
      next unless player

      item_id = event.custom_id[/\Aeros:shop:legend:(\d+):\d+\z/, 1]
      item = ::Equipment[item_id.to_i]
      unless item && Engine::Legendaries.template_for(item.name)&.dig(:vendor) == :berry
        Commands::Shop.show(event, notice: 'That piece is not on Berry\'s counter.')
        next
      end

      result = Engine::Legendaries.buy!(player, item.name)
      player.refresh
      Commands::Shop.show(event, notice: "#{result[:ok] ? '✅' : '❌'} #{result[:message]}")
    end

    def buy(event, item_name)
      player = ErosHelpers.require_player(event) or return
      return berry_shut(event, player) if shop_closed?(player)
      return missing_name(event, 'buy') if item_name.nil? || item_name.to_s.strip.empty?

      matches = ::Equipment
                .where(cursed: false)
                .where(Sequel.ilike(:name, "%#{item_name}%"))
                .all
                .select { |e| Engine::Shop.shop_item?(e) }
      item = matches.find { |e| e.name.casecmp?(item_name.to_s.strip) } || matches.first

      unless item
        ErosUI.reply_v2(event, ephemeral: true) do |c|
          c.text_display(content: "Item '#{item_name}' is not sold in the shop.")
        end
        return
      end

      result = Engine::Shop.buy_item(player, item.id)
      colour = result[:ok] ? 0x4a7c59 : 0x8b1a1a
      ErosUI.reply_v2(event, colour: colour) do |c|
        c.text_display(content: result[:message])
      end
    end

    def buy_by_id(event, player, item_id, category:, page:)
      return berry_shut(event, player) if shop_closed?(player)

      result = Engine::Shop.buy_item(player, item_id)
      notice = result[:ok] ? "✅ #{result[:message]}" : "❌ #{result[:message]}"
      player.refresh
      show(event, player, category: category, page: page, notice: notice)
    end

    def sell(event, item_name)
      player = ErosHelpers.require_player(event) or return
      return berry_shut(event, player) if shop_closed?(player)
      return missing_name(event, 'sell') if item_name.nil? || item_name.to_s.strip.empty?

      row = DB[:player_equipment]
            .join(:equipment, id: :equipment_id)
            .where(player_id: player.discord_id)
            .where(Sequel.ilike(Sequel[:equipment][:name], "%#{item_name}%"))
            .select(
              Sequel[:equipment][:id].as(:equipment_id),
              Sequel[:equipment][:name],
              Sequel[:equipment][:cursed]
            )
            .first

      unless row
        ErosUI.reply_v2(event, ephemeral: true) do |c|
          c.text_display(content: "You don't own any item matching '#{item_name}'.")
        end
        return
      end

      result = Engine::Shop.sell_item(player, row[:equipment_id])
      colour = result[:ok] ? 0x4a7c59 : 0x8b1a1a
      ErosUI.reply_v2(event, colour: colour) do |c|
        c.text_display(content: result[:message])
      end
    end

    def missing_name(event, verb)
      ErosUI.reply_v2(event, ephemeral: true) do |c|
        c.text_display(content: "Usage: `e,#{verb} [item name]`")
      end
    end

    application_command(:shop) do |event|
      category = event.options['category']
      category ? Commands::Shop.run(event, category: category) : Commands::Shop.run(event)
    end
    application_command(:buy) { |event| Commands::Shop.buy(event, event.options['item']) }
    application_command(:sell) { |event| Commands::Shop.sell(event, event.options['item']) }

    command(:shop, aliases: [:sh], description: 'Browse the shop by category') do |event, category|
      if category && !category.empty?
        Commands::Shop.run(event, category: category)
      else
        Commands::Shop.run(event)
      end
      nil
    end

    command(:buy, description: 'Buy an item from the shop') do |event, *parts|
      Commands::Shop.buy(event, parts.join(' '))
      nil
    end

    command(:sell, description: 'Sell an item to the shop') do |event, *parts|
      Commands::Shop.sell(event, parts.join(' '))
      nil
    end
  end
end
