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
        ["Berry's Gear",
         'Weapons, armour, and accessories in clean steel and soft lies — Berry\'s own counter. ' \
         'No living gear; she has standards.',
         "eros:shop:cat:weapon:#{event.user.id}"],
        ["Berry's Potions",
         'Draughts and elixirs, growth and shrinking tonics, and the Becoming draughts. ' \
         'Everything is drunk on the spot — no takeaway.',
         "eros:shop:cat:special:#{event.user.id}"],
        ['Cursed Gear — Covar',
         "Living gear that remembers being worn. Call back what you have torn free " \
         "(**#{unlocked}/#{total}** pieces unlocked), or talk to the keeper.",
         "eros:cshop:open:#{event.user.id}"],
        ["Berry's Quests",
         'Errands from the quest board. Berry pays in Lust Points and opinions.',
         "eros:quests:view:#{event.user.id}"],
        ["Syn's Parlour",
         'Syn\'s bench behind the curtain: ink, marks, and designs that unlock with your themes.',
         "eros:parlour:view:#{event.user.id}"],
        ['The Residents',
         'The tower\'s settled souls and their trades: Madame Vex, who listens to living gear; Pip, who ' \
         'worships the traps; Sister Nectar of the milking shrine; the Pale Cartographer, who reads ' \
         'the dreaming land; and Nerys, an Alraune who practices as a witch and sells lust magic and legendaries.',
         "eros:residents:view:#{event.user.id}"]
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
        Commands::LoreLife.attach(c, player, 'shop', event.user.id) unless shut
        c.text_display(content: "Your Lust Points: **#{player.lp}**")
        shops.each do |name, blurb, custom_id|
          c.section do |section|
            section.text_display(content: "**#{name}**\n#{blurb}")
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

        if notice
          c.separator(divider: true, spacing: :small)
          c.text_display(content: notice)
        end

        c.separator(divider: false, spacing: :small)
        c.text_display(
          content: potions ? '-# Shelf tabs · each potion is drunk where you stand · All Shops to switch counter'
                           : '-# Category tabs · each item has its own Buy button · Prev/Next · All Shops to switch counter'
        )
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
            content: "**#{item.name}**#{state} — _#{Engine::ItemRarity.label(item)}_\n" \
                     "_#{item.description}_\n#{mods}"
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

    command(:shop, description: 'Browse the shop by category') do |event, category|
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
