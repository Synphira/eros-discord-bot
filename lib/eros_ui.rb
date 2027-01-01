# frozen_string_literal: true

module ErosUI
  module_function

  ACCENT = 0x8b1a1a

  def threat_bar(percent)
    clamped = [[percent, 0].max, 100].min
    filled = (clamped / 10).floor
    empty = 10 - filled
    "`[#{'█' * filled}#{'░' * empty}]` #{clamped.round(1)}%"
  end

  def threat_label(category)
    case category
    when :low    then 'LOW'
    when :medium then 'MEDIUM'
    when :high   then 'HIGH'
    else category.to_s.upcase
    end
  end

  def threat_color(category)
    case category
    when :low    then 0x4a7c59
    when :medium then 0xb8860b
    when :high   then 0x8b1a1a
    else 0x444444
    end
  end

  def interaction_event?(event)
    event.is_a?(Discordrb::Events::InteractionCreateEvent)
  end

  def component_event?(event)
    event.is_a?(Discordrb::Events::ComponentEvent)
  end

  def reply_v2(event, ephemeral: false, colour: ACCENT, with_actions: false, attachments: nil, &block)
    owner_id = event.user.id
    panel = {
      colour: colour,
      with_actions: with_actions,
      owner_id: owner_id,
      attachments: attachments
    }

    if ephemeral
      return respond_v2(event, ephemeral: true, **panel, &block) if interaction_event?(event)

      send_v2(event.channel, **panel, &block)
      return
    end

    if component_event?(event)
      begin
        update_v2(event, **panel, &block)
      rescue StandardError => e
        # discordrb logs the API rejection, then this rescue swallows it, so
        # the event handler never reaches ErrorReporter unless we report here.
        ErrorReporter.report(e) if defined?(ErrorReporter)
        warn "[panel] Editing the message failed (#{e.message.to_s.lines.map(&:strip).reject(&:empty?).join(' — ')}); " \
             'sending a new message instead.'
        respond_or_send(event, **panel, &block)
      end
      return
    end

    if interaction_event?(event)
      respond_or_send(event, **panel, &block)
    else
      send_v2(event.channel, **panel, &block)
    end
  end

  UNKNOWN_INTERACTION = 10_062

  def interaction_expired?(error)
    error.respond_to?(:code) && error.code == UNKNOWN_INTERACTION
  end

  # Discord only accepts an interaction reply within 3 seconds; after that the
  # token is dead, so the panel is posted as a normal channel message instead.
  def respond_or_send(event, colour:, with_actions:, owner_id:, attachments: nil, &block)
    respond_v2(event, ephemeral: false, colour: colour, with_actions: with_actions, owner_id: owner_id,
               attachments: attachments, &block)
  rescue StandardError => e
    raise unless interaction_expired?(e) && event.channel

    warn '[panel] Interaction expired before the bot replied (slow response); posting to the channel instead.'
    send_v2(event.channel, colour: colour, with_actions: with_actions, owner_id: owner_id,
            attachments: attachments, &block)
  end

  def update_v2(event, owner_id:, colour: ACCENT, with_actions: false, attachments: nil)
    view = Discordrb::Webhooks::View.new
    view.container(colour: colour) do |container|
      yield container
      attach_action_buttons(container, with_actions, owner_id)
    end

    wanted = Array(attachments).select { |path| path.is_a?(String) && File.file?(path) }
    if wanted.empty?
      event.update_message(has_components: true, components: view)
      return
    end

    keep, upload = attachment_plan(event, wanted)
    begin
      send_attachment_update(event, view.to_a, keep, upload)
    rescue StandardError => e
      raise unless keep.any? && upload.empty? && referenced_attachment_missing?(e)

      # The keep list did not satisfy Discord. Re-upload the portrait on the
      # same interaction; a failed callback does not acknowledge it.
      send_attachment_update(event, view.to_a, [], wanted)
    end
  end

  # Keep a portrait that is already on the message. Re-uploading through
  # discordrb's update_message omits the attachments list Discord needs on
  # an edit, so the thumbnail's attachment:// URL is rejected.
  def attachment_plan(event, paths)
    existing = Array(event.respond_to?(:message) ? event.message&.attachments : nil)
    keep = []
    upload = []
    paths.each do |path|
      name = File.basename(path)
      found = existing.find { |attachment| attachment.filename.to_s == name }
      if found
        keep << { id: found.id.to_s }
      else
        upload << path
      end
    end
    [keep, upload]
  end

  def upload_attachment_meta(paths)
    paths.each_with_index.map { |path, index| { id: index, filename: File.basename(path) } }
  end

  def referenced_attachment_missing?(error)
    details = error.respond_to?(:errors) ? Array(error.errors).join(' ') : ''
    "#{error.message} #{details}".match?(/referenced attachment/i)
  end

  def send_attachment_update(event, components, keep, upload_paths)
    files = upload_paths.map { |path| File.open(path, 'rb') }
    begin
      send_component_update(event, components, keep + upload_attachment_meta(upload_paths), files)
    ensure
      files.each { |file| file.close unless file.closed? }
    end
  end

  # Discord binds a new upload to attachments[].id through the files[n] field.
  # Numeric keys work on a first reply; an edit that names attachments needs files[n].
  def component_update_request(components, attachments, files)
    data = { flags: (1 << 15), components: components, attachments: attachments }
    payload = { type: 7, data: data }
    if files.empty?
      [payload.to_json, { content_type: :json }]
    else
      file_fields = files.each_with_index.to_h { |file, index| ["files[#{index}]", file] }
      [file_fields.merge(payload_json: payload.to_json), {}]
    end
  end

  def send_component_update(event, components, attachments, files)
    interaction = event.interaction
    body, headers = component_update_request(components, attachments, files)
    Discordrb::API.request(
      :interactions_iid_token_callback,
      interaction.id,
      :post,
      "#{Discordrb::API.api_base}/interactions/#{interaction.id}/#{interaction.token}/callback",
      body,
      headers
    )
  end

  def respond_v2(event, owner_id:, ephemeral: false, colour: ACCENT, with_actions: false, wait: false, attachments: nil)
    with_attachment_files(attachments) do |files|
      event.respond(has_components: true, ephemeral: ephemeral, wait: wait, attachments: files) do |_builder, view|
        view.container(colour: colour) do |container|
          yield container
          attach_action_buttons(container, with_actions, owner_id)
        end
      end
    end
  end

  def send_v2(channel, owner_id:, colour: ACCENT, with_actions: false, attachments: nil)
    with_attachment_files(attachments) do |files|
      view = Discordrb::Webhooks::View.new
      view.container(colour: colour) do |container|
        yield container
        attach_action_buttons(container, with_actions, owner_id)
      end
      channel.send_message!(has_components: true, components: view, attachments: files)
    end
  end

  # Opens portrait files for one Discord upload, then closes them.
  # `attachments` is a path or a list of paths. Missing files are skipped.
  def with_attachment_files(attachments)
    files = Array(attachments).filter_map do |path|
      next unless path.is_a?(String) && File.file?(path)

      File.open(path, 'rb')
    end
    yield(files.empty? ? nil : files)
  ensure
    Array(files).each { |file| file.close unless file.closed? }
  end

  def attach_action_buttons(container, with_actions, owner_id)
    case with_actions
    when true, :explore then attach_explore_buttons(container, owner_id)
    when :combat then attach_combat_buttons(container, owner_id)
    when :levelup then attach_levelup_buttons(container, owner_id)
    when :defeat then attach_defeat_button(container, owner_id)
    when :submission then attach_try_again_button(container, owner_id)
    when Hash
      if with_actions[:shop]
        attach_shop_buttons(container, with_actions[:shop], owner_id)
      end
      if with_actions[:event_choices]
        attach_event_choice_buttons(container, with_actions[:event_choices], owner_id)
      elsif with_actions[:event_continue]
        attach_event_continue_button(container, owner_id)
      end
      attach_phase_buttons(container, with_actions[:phase], owner_id) if with_actions[:phase]
      if with_actions[:removecurse]
        attach_removecurse_buttons(container, with_actions[:removecurse], owner_id)
      end
      attach_explore_buttons(container, owner_id) if with_actions[:explore]
    end
  end

  # One shop item as a Discord section: the item's text with its own Buy
  # button sitting beside it as the section accessory.
  def attach_shop_item_section(container, item, player:, category:, page:, owner_id:, form: false)
    owned = player.owns_equipment?(item.id) && item.type != 'special'
    tag = owned ? ' _(owned)_' : ''
    price = Engine::Shop.price_for(player, item)
    price_tag = price < item.cost.to_i ? "#{price} LP _(was #{item.cost})_" : "#{item.cost} LP"
    mods = Engine::Treasure.format_stat_changes(item.stat_modifiers)
    worn = player.equipment_for_slot(item.slot)
    replace = worn && worn.id != item.id ? "\nReplaces **#{worn.name}**." : ''
    content = "**#{item.name}** (#{price_tag})#{tag} — _#{Engine::ItemRarity.label(item)}_\n_#{item.description}_"
    content += "\n#{mods}" unless mods.to_s.empty? || mods == '_none_'
    content += replace
    content += stat_delta_line(player, item)

    buy_id = "eros:shop:buy:#{item.id}:#{category}:#{page}:#{owner_id}"
    buy_id = "#{buy_id}:form" if form

    container.section do |section|
      section.text_display(content: content)
      section.button(
        label: owned ? 'Owned' : 'Buy',
        style: owned ? :secondary : :success,
        custom_id: buy_id,
        disabled: owned || player.lp < price
      )
    end
  end

  # One Cursed Shop item as a section, mirroring the normal shop: the
  # piece's text with its own state button beside it. Living gear is free
  # to call back once unlocked; the button says why when it cannot be.
  def attach_cursed_item_section(container, item, player:, category:, page:, owner_id:)
    tpl = Engine::Treasure.template_for(item.name)
    owned = player.owns_equipment?(item.id)
    unlocked = player.cursed_shop_unlocked?(item.name)
    block_reason = unlocked && !owned ? Engine::Treasure.template_block_reason(player, tpl) : nil
    mods = Engine::Treasure.format_stat_changes(item.stat_modifiers)

    label, style, disabled =
      if owned
        ['Bound', :secondary, true]
      elsif !unlocked
        ['Locked', :secondary, true]
      elsif block_reason
        ['Sealed', :secondary, true]
      else
        ['Take', :danger, false]
      end

    content =
      if unlocked || owned
        "**#{item.name}** (Free)#{owned ? ' _(already bound)_' : ''} — _#{Engine::ItemRarity.label(item)}_\n" \
          "_#{item.description}_\n" \
          "#{mods} · removal #{player.cursed_removal_cost(item)} LP" \
          "#{worn_replace_line(player, item)}" \
          "#{block_reason ? "\n_Sealed: #{block_reason}._" : ''}"
      else
        "**???** (#{item.slot}) — _find it in a chest, wear it, and tear it free to unlock it_"
      end

    container.section do |section|
      section.text_display(content: content)
      section.button(
        label: label,
        style: style,
        custom_id: "eros:cshop:take:#{item.id}:#{category}:#{page}:#{owner_id}",
        disabled: disabled
      )
    end
  end

  def attach_shop_buttons(container, shop, owner_id)
    category = Engine::Shop.normalize_category(shop[:category] || shop['category'])
    page = (shop[:page] || shop['page']).to_i
    pages = [(shop[:pages] || shop['pages']).to_i, 1].max
    potions = category == 'special'

    # Each shopfront shows only its own shelves: Gear gets the gear
    # categories, Potions gets its themed shelves as page tabs.
    container.row do |row|
      if potions
        Engine::Shop::POTION_PAGE_LABELS.each_with_index do |theme, i|
          row.button(
            label: theme,
            style: i == page ? :primary : :secondary,
            custom_id: "eros:shop:page:special:#{i}:#{owner_id}"
          )
        end
      else
        %w[weapon armor accessory].each do |cat|
          row.button(
            label: Engine::Shop::CATEGORY_LABELS[cat],
            style: cat == category ? :primary : :secondary,
            custom_id: "eros:shop:cat:#{cat}:#{owner_id}"
          )
        end
      end
    end

    container.row do |row|
      row.button(label: 'All Shops', style: :primary, custom_id: "eros:shop:menu:#{owner_id}")
      unless potions
        row.button(
          label: '◀ Prev',
          style: :secondary,
          custom_id: "eros:shop:page:#{category}:#{[page - 1, 0].max}:#{owner_id}"
        ) if page.positive?

        row.button(
          label: 'Next ▶',
          style: :secondary,
          custom_id: "eros:shop:page:#{category}:#{[page + 1, pages - 1].min}:#{owner_id}"
        ) if page < pages - 1
      end
      row.button(label: 'Explore', style: :secondary, custom_id: "eros:explore_path:#{owner_id}")
    end
  end

  def attach_event_choice_buttons(container, choices, owner_id)
    Array(choices).each_slice(5) do |slice|
      container.row do |row|
        slice.each do |choice|
          row.button(
            label: choice[:label] || choice['label'] || choice[:key],
            style: choice[:style] || (choice[:key].to_s == 'ignore' ? :secondary : :primary),
            custom_id: "eros:event_choice:#{choice[:key] || choice['key']}:#{owner_id}",
            disabled: choice[:disabled] || choice['disabled'] || false
          )
        end
      end
    end
  end

  def attach_event_continue_button(container, owner_id)
    container.row do |row|
      row.button(
        label: 'Continue',
        style: :primary,
        custom_id: "eros:event_continue:#{owner_id}"
      )
    end
  end

  # Return to the halls from a shop or the curse ledger. This Explore
  # button is not the one on the post-fight screen, so a fight that just
  # ended still gets the continue screen first.
  def attach_explore_return(container, owner_id)
    container.row do |row|
      row.button(label: 'Explore', style: :primary, custom_id: "eros:explore_path:#{owner_id}")
    end
  end

  def attach_explore_buttons(container, owner_id)
    container.row do |row|
      row.button(label: 'Explore', style: :primary, custom_id: "eros:explore_now:#{owner_id}")
      row.button(label: 'Rest', style: :secondary, custom_id: "eros:rest:#{owner_id}")
      row.button(label: 'Status', style: :secondary, custom_id: "eros:status_path:#{owner_id}")
      row.button(label: 'Shop', style: :secondary, custom_id: "eros:shop_path:#{owner_id}")
      row.button(label: 'Climb', style: :success, custom_id: "eros:climb:#{owner_id}")
    end
    container.row do |row|
      row.button(label: 'Level Up', style: :success, custom_id: "eros:levelup_menu:#{owner_id}")
      row.button(label: 'Curses', style: :secondary, custom_id: "eros:curses:#{owner_id}")
    end
  end

  def attach_defeat_button(container, owner_id)
    container.row do |row|
      row.button(label: 'Continue', style: :secondary, custom_id: "eros:defeat_continue:#{owner_id}")
    end
  end

  def attach_try_again_button(container, owner_id)
    container.row do |row|
      row.button(label: 'Try again', style: :primary, custom_id: "eros:try_again:#{owner_id}")
    end
  end

  def attach_phase_buttons(container, labels, owner_id)
    container.row do |row|
      row.button(label: labels[:resist], style: :danger, custom_id: "eros:phase:resist:#{owner_id}")
      row.button(label: labels[:give_in], style: :primary, custom_id: "eros:phase:give_in:#{owner_id}")
    end
  end

  def attach_combat_buttons(container, owner_id)
    player = Player[owner_id]
    stamp = player&.tracker('combat_stamp').to_i
    encounter = player&.encounter_data
    if encounter && Engine::Minibosses.court?(encounter)
      attach_court_buttons(container, owner_id, stamp, player, encounter)
      return
    end

    container.row do |row|
      row.button(label: 'Fight', style: :danger, custom_id: "eros:fight:#{stamp}:#{owner_id}")
      row.button(label: 'Flee', style: :secondary, custom_id: "eros:flee:#{stamp}:#{owner_id}")
      row.button(label: 'Submit', style: :primary, custom_id: "eros:submit:#{stamp}:#{owner_id}")
      if player && player.tracker('defiance_potion').positive?
        row.button(label: "Potion (#{player.tracker('defiance_potion')})", style: :success,
                   custom_id: "eros:potion:#{stamp}:#{owner_id}")
      end
    end
  end

  def attach_court_buttons(container, owner_id, stamp, player, encounter)
    living = Engine::Minibosses.active_partners(encounter)
    container.row do |row|
      living.each_key do |key|
        name = key.capitalize
        row.button(label: "Fight #{name}", style: :danger,
                   custom_id: "eros:fight:#{key}:#{stamp}:#{owner_id}")
      end
    end
    container.row do |row|
      living.each_key do |key|
        name = key.capitalize
        row.button(label: "Submit to #{name}", style: :primary,
                   custom_id: "eros:submit:#{key}:#{stamp}:#{owner_id}")
      end
    end
    container.row do |row|
      row.button(label: 'Flee', style: :secondary, custom_id: "eros:flee:#{stamp}:#{owner_id}")
      if player && player.tracker('defiance_potion').positive?
        row.button(label: "Potion (#{player.tracker('defiance_potion')})", style: :success,
                   custom_id: "eros:potion:#{stamp}:#{owner_id}")
      end
    end
  end

  def worn_replace_line(player, item)
    worn = player.equipment_for_slot(item.slot)
    return '' unless worn && worn.id != item.id

    "\nReplaces **#{worn.name}**.#{stat_delta_line(player, item)}"
  end

  def stat_delta_line(player, item)
    worn = player.equipment_for_slot(item.slot)
    return '' unless worn && worn.id != item.id

    keys = (Hash(worn.stat_modifiers).keys + Hash(item.stat_modifiers).keys).map(&:to_s).uniq
    bits = keys.filter_map do |key|
      before = Hash(worn.stat_modifiers)[key]
      after = Hash(item.stat_modifiers)[key]
      next if before == after
      next unless before.is_a?(Numeric) || after.is_a?(Numeric)

      delta = after.to_f - before.to_f
      next if delta.zero?

      "#{key.tr('_', ' ')} #{delta.positive? ? '+' : ''}#{delta.round(2)}"
    end
    bits.empty? ? '' : "\nChange vs **#{worn.name}**: #{bits.join(', ')}"
  end

  def attach_levelup_buttons(container, owner_id)
    player = Player[owner_id]
    cost = ->(stat) { player ? " (#{player.stat_upgrade_cost(stat)} LP)" : '' }
    level_cost = player ? " (#{player.level_upgrade_cost} LP)" : ''
    container.row do |row|
      row.button(label: "STR#{cost.call(:strength)}", style: :primary, custom_id: "eros:levelup:strength:#{owner_id}")
      row.button(label: "AGI#{cost.call(:agility)}", style: :primary, custom_id: "eros:levelup:agility:#{owner_id}")
      row.button(label: "RES#{cost.call(:resistance)}", style: :primary, custom_id: "eros:levelup:resistance:#{owner_id}")
      row.button(label: "Level#{level_cost}", style: :success, custom_id: "eros:levelup:level:#{owner_id}")
    end
    container.row do |row|
      row.button(label: 'Explore', style: :secondary, custom_id: "eros:explore_path:#{owner_id}")
    end
  end

  def attach_removecurse_buttons(container, entries, owner_id)
    {
      'remove' => "Remove a curse permanently (#{Player::CURSE_REMOVE_COST} LP)",
      'suppress' => "Suppress a curse until defeat (#{Player::CURSE_SUPPRESS_COST} LP)"
    }.each do |action, placeholder|
      container.row do |row|
        row.string_select(custom_id: "eros:curseact:#{action}:#{owner_id}", placeholder: placeholder,
                          min_values: 1, max_values: 1) do |menu|
          entries.first(25).each do |entry|
            menu.option(label: "#{entry[:index] + 1}. #{entry[:curse].name}"[0, 100], value: entry[:index].to_s,
                        description: entry[:curse].description.to_s[0, 100])
          end
        end
      end
    end
    player = Player[owner_id]
    if player&.active_curse_count&.positive?
      total = player.active_curse_count
      cost = player.remove_all_curses_cost
      container.row do |row|
        row.button(label: "Remove ALL #{total} curses (#{cost} LP)", style: :danger,
                   custom_id: "eros:curseact:remove_all:#{owner_id}",
                   disabled: player.lp < cost)
      end
    end
  end

  def build_curses_text(player, with_cost: false)
    grouped = player.curses_grouped_by_type
    suppressed = player.suppressed_curses
    return 'You don\'t have any curses!' if grouped.empty? && suppressed.empty?

    lines = [with_cost ? 'Your curses:' : 'Your current curses:']
    grouped.each do |type, entries|
      type_name = Engine::CurseCatalog.type_label(type)
      lines << ''
      lines << "**#{type_name} Curses:**"
      entries.each do |entry|
        curse = entry[:curse]
        lines << "#{entry[:index] + 1}. **#{curse.name}**: #{curse.description}"
      end
    end
    if suppressed.any?
      lines << ''
      lines << '**Suppressed** _(no effect until you are defeated)_:'
      suppressed.sort_by(&:name).each { |curse| lines << "• ~~#{curse.name}~~" }
    end
    lines << ''
    if with_cost
      lines << "_**Remove** (#{Player::CURSE_REMOVE_COST} LP) deletes a curse for good. " \
               "**Suppress** (#{Player::CURSE_SUPPRESS_COST} LP) silences it until your next defeat._"
      lines << '_Use the menus, or `e,removecurse [number]` / `e,suppresscurse [number]`._'
      lines << "-# LP: `#{player.lp}`"
    end
    lines.join("\n")
  end

  CURSES_PER_PAGE = 8

  # Paginated curse list for Discord's component limits: returns
  # [text, total_pages]. Numbering stays global across pages so it always
  # matches the numbers used by `e,removecurse N` and the purge menus.
  def build_curses_page(player, page: 0, with_cost: false)
    flat = player.curses_grouped_by_type.flat_map do |type, entries|
      entries.map { |entry| entry.merge(type: type) }
    end
    suppressed = player.suppressed_curses
    return ["You don't have any curses!", 1] if flat.empty? && suppressed.empty?

    pages = [(flat.size.to_f / CURSES_PER_PAGE).ceil, 1].max
    page = page.to_i.clamp(0, pages - 1)
    slice = flat.slice(page * CURSES_PER_PAGE, CURSES_PER_PAGE) || []

    lines = [with_cost ? 'Your curses:' : 'Your current curses:']
    last_type = nil
    slice.each do |entry|
      if entry[:type] != last_type
        lines << ''
        lines << "**#{Engine::CurseCatalog.type_label(entry[:type])} Curses:**"
        last_type = entry[:type]
      end
      curse = entry[:curse]
      lines << "#{entry[:index] + 1}. **#{curse.name}**: #{curse.description.to_s[0, 220]}"
    end
    lines << "_Page #{page + 1} of #{pages} — curse numbers are the same on every page._" if pages > 1
    if page == pages - 1 && suppressed.any?
      lines << ''
      lines << '**Suppressed** _(no effect until you are defeated)_:'
      suppressed.sort_by(&:name).each { |curse| lines << "• ~~#{curse.name}~~" }
    end
    if with_cost
      lines << ''
      lines << "_**Remove** (#{Player::CURSE_REMOVE_COST} LP) deletes a curse for good. " \
               "**Suppress** (#{Player::CURSE_SUPPRESS_COST} LP) silences it until your next defeat._"
      if flat.size > 1
        lines << "_Or purge everything at once: **Remove ALL #{flat.size} curses (#{player.remove_all_curses_cost} LP)**._"
      end
      lines << '_Use the menus, or `e,removecurse [number]` / `e,suppresscurse [number]`._'
      lines << "-# LP: `#{player.lp}`"
    end
    [lines.join("\n"), pages]
  end

  def attach_create_buttons(container, owner_id)
    container.row do |row|
      CharacterArchetypes::ALL.each do |id, archetype|
        row.button(
          label: "#{id}. #{archetype[:label]}",
          style: :secondary,
          custom_id: "eros:create:#{id}:#{owner_id}"
        )
      end
    end
  end

  def show_name_modal(event, custom_id, current: nil)
    event.show_modal(title: 'Name Your Delver', custom_id: custom_id) do |modal|
      modal.label(
        label: 'Character name',
        description: 'Shown on your profile and the leaderboard instead of your Discord name.'
      ) do |label|
        label.text_input(
          style: :short,
          custom_id: 'character_name',
          min_length: Player::CHARACTER_NAME_LENGTH.min,
          max_length: Player::CHARACTER_NAME_LENGTH.max,
          required: true,
          value: current,
          placeholder: 'e.g. Lyra Ashvale'
        )
      end
    end
  end

  def attach_submission_buttons(container, owner_id)
    container.row do |row|
      CharacterArchetypes::SUBMISSION_CHOICES.each do |key, entry|
        row.button(
          label: entry[:label],
          style: :secondary,
          custom_id: "eros:submission:#{key}:#{owner_id}"
        )
      end
    end
  end

  LOG_COMPONENT_BUDGET = 22
  LOG_CHAR_BUDGET = 3300

  # Scene lines are wrapped in _italics_. A second _pair_ inside the line
  # makes Discord print the underscores instead of italicizing. Inner emphasis
  # becomes bold so the wrap stays one clean pair.
  def scene_text(text)
    body = text.to_s.gsub(/(?<![[:alnum:]\\])_([^_\n]+?)_(?![[:alnum:]])/, '**\1**')
    body = body.delete('_')
    "_#{body}_"
  end

  def dedupe_article(text)
    @proper_name_article ||= /\b[Tt]he (?=(?:#{Engine::BossFights::PROPER_NAMES.join('|')})\b)/
    text.gsub(/\b([Tt]he) the\b/i, '\1').gsub(@proper_name_article, '')
  end

  def append_action_log(container, log)
    segments = []
    Array(log).each do |entry|
      scene = entry.is_a?(Hash) ? (entry[:scene] || entry['scene']) : nil
      scene = dedupe_article(scene) if scene
      entry = dedupe_article(entry.to_s) unless scene
      if scene
        segments << [:scene, scene_text(scene)]
      elsif segments.last&.first == :text
        segments.last[1] = "#{segments.last[1]}\n#{entry}"
      else
        segments << [:text, entry.to_s]
      end
    end

    cost = -> { segments.sum { |type, _| type == :scene ? 3 : 1 } }
    while cost.call > LOG_COMPONENT_BUDGET && segments.size > 1
      i = (0...(segments.size - 1)).min_by { |j| segments[j][1].size + segments[j + 1][1].size }
      segments[i] = [:text, "#{segments[i][1]}\n#{segments[i + 1][1]}"]
      segments.delete_at(i + 1)
    end

    total = segments.sum { |_, text| text.size }
    if total > LOG_CHAR_BUDGET
      segments.map! do |type, text|
        limit = [(text.size * LOG_CHAR_BUDGET / total.to_f).floor, 40].max
        [type, text.size > limit ? "#{text[0, limit - 1]}…" : text]
      end
    end

    segments.each_with_index do |(type, text), i|
      if type == :scene
        container.separator(divider: true, spacing: :small)
        container.text_display(content: text)
        container.separator(divider: true, spacing: :small) if segments[i + 1]&.first == :text
      else
        container.text_display(content: text)
      end
    end
  end

  def body_sizes_line(player)
    sizes = Engine::ContentOptions.applicable_sizes(player)
    return '' if sizes.empty?

    parts = sizes.map do |part, spec|
      "#{spec[:label]} **#{Engine::ContentOptions.size_label(part, Engine::ContentOptions.size_of(player, part))}**"
    end
    "**Body** #{parts.join(' · ')}\n"
  end

  def build_status_container(container, player)
    threat = Engine::ThreatCalculator.calculate(player)
    title = player.active_title_name
    hybrid = player.active_transformation_name

    # Header + identity
    name_line = "### #{player.display_name}"
    name_line += " — _#{title}_" if title
    identity = [
      '## Delver Status',
      '_Descend. Endure. Desire._',
      '',
      name_line,
      "**#{player.gender}**#{hybrid ? " · Hybrid: **#{hybrid}**" : ''}",
      "Lv **#{player.level}** · Cycle **#{player.current_cycle}** · " \
      "Floor **#{player.current_floor}**/#{Engine::Tower::FINAL_BOSS_FLOOR}"
    ]
    if player.character_name.to_s.empty?
      identity << '-# No character name yet — `/profile` → **Rename**, or `e,name Your Name`.'
    end
    container.text_display(content: identity.join("\n"))

    # Body
    container.separator(divider: true, spacing: :small)
    body = body_sizes_line(player).to_s.strip.sub(/\A\*\*Body\*\*\s*/, '')
    body_bits = []
    body_bits << body unless body.empty?
    body_bits << "**Submission** `#{player.effective_submission}` " \
                 "_(#{player.submission_display}, base #{player.submission})_"
    container.text_display(content: "### Body\n#{body_bits.join("\n")}")

    # Stats
    container.separator(divider: true, spacing: :small)
    container.text_display(
      content: "### Stats\n" \
               "**Defiance** `#{player.defiance}/#{player.max_defiance}` · " \
               "**Lust** `#{player.lust}` · **LP** `#{player.lp}`\n" \
               "**STR** #{player.effective_strength} _(#{player.strength})_ · " \
               "**AGI** #{player.effective_agility} _(#{player.agility})_ · " \
               "**RES** #{player.effective_resistance} _(#{player.resistance})_"
    )
    left = Commands::Rest.rooms_left(player)
    potions = player.tracker('defiance_potion')
    container.text_display(content: left.positive? ? "-# Rest ready after #{left} more room#{left == 1 ? '' : 's'}." : '-# Rest is ready.')
    container.text_display(content: "-# Defiance Potions carried: **#{potions}/3**.") if potions.positive?
    tokens = player.purity_token_count
    if tokens.positive?
      container.text_display(
        content: "-# Purity Token#{tokens == 1 ? '' : 's'}: **#{tokens}**. The next loss spends one, restores full defiance, and clears lust."
      )
    end
    if (form = Engine::TransformationSystem.active(player))
      key = player.active_transformation_key
      weak = Engine::TransformationSystem.weakness_for(key)
      weak_label = Engine::TransformationSystem::MONSTER_LABELS[weak.to_s.to_sym] || weak
      weak_mult = Engine::TransformationSystem.weakness_lust_mult(player, weak)
      bond = Engine::TransformationSystem.deepen_stage(player, key)
      container.text_display(
        content: "**Form** #{form[:name]} — #{form[:buff_description]}\n" \
                 "Weak to **#{weak_label}** ×#{weak_mult} lust · Bond **#{bond}**/10" \
                 "#{Engine::TowerLife.bond_cosmetic(player) ? " · #{Engine::TowerLife.bond_cosmetic(player)}" : ''}"
      )
    end
    container.text_display(content: Engine::TowerLife.floor_mod_line(player))
    unlocks = Engine::TowerLife.next_unlocks(player)
    container.text_display(content: "### Next unlocks\n#{unlocks.join("\n")}") if unlocks.any?
    if defined?(Engine::HardMode) && (hard = Engine::HardMode.status_line(player))
      container.text_display(content: hard)
    end

    # Threat
    container.separator(divider: true, spacing: :small)
    threat_bits = [
      '### Threat',
      "**#{threat_label(threat.category)}** #{threat_bar(threat.percent)}"
    ]
    if defined?(Engine::SaintQuest) && Engine::SaintQuest.syn_gone?(player)
      threat_bits << "-# Eros's wrath. She is not finished with what you did."
    else
      threat_bits << "-# LP #{threat.lp_component}% · Curses +#{threat.curse_component} · " \
                      "Appearance +#{threat.appearance_component}"
    end
    threat_bits << 'Chastity Locked' if Engine::ChastitySystem.in_chastity?(player)
    if Engine::Corruption.enabled?(player) && Engine::Corruption.level(player).positive?
      value = Engine::Corruption.level(player)
      name = Engine::Corruption.stage(value)&.at(1) || 'Touched'
      threat_bits << "Corruption #{name} `#{value}/#{Engine::Corruption::MAX}`"
    end
    container.text_display(content: threat_bits.join("\n"))

    # Company — admirers only; weekly / season / candy → Events panel.
    admirer_types = Engine::Admirers.types(player)
    if admirer_types.any? || Engine::Admirers.total(player).positive?
      container.separator(divider: true, spacing: :small)
      company = [
        '### Company',
        "**Admirers** **#{admirer_types.size}** current · **#{Engine::Admirers.total(player)}** all time"
      ]
      if admirer_types.any?
        soonest = admirer_types.sort_by { |type| Engine::Admirers.rooms_left(player, type) }.first(3)
        following = soonest.map do |type|
          name = Engine::Admirers.name_for(player, type) || type
          "#{name} _(#{Engine::Admirers.rooms_left(player, type)} left)_"
        end
        following << "+#{admirer_types.size - 3} more" if admirer_types.size > 3
        company << "-# Soonest: #{following.join(' · ')}"
      end
      container.text_display(content: company.join("\n"))
    end

    player.reconcile_encounter!
  end

  def build_events_container(container, player)
    container.text_display(content: "## Events — #{player.display_name}")
    container.separator(divider: true, spacing: :small)

    mod = Engine::Weekly.current
    seasonal = Engine::Seasons.active
    label = seasonal && mod[:key].to_s == seasonal.key.to_s ? 'Season' : 'This week'
    ends = Engine::Weekly.ends_at
    container.text_display(
      content: "### #{label} — #{mod[:name]}\n#{mod[:description]}\n-# Changes <t:#{ends}:R>."
    )
    if defined?(Engine::WeeklyGoal) && (goal_line = Engine::WeeklyGoal.status_line)
      container.separator(divider: true, spacing: :small)
      container.text_display(content: goal_line)
    end
    if defined?(Engine::TowerLife) && (season_line = Engine::TowerLife.season_goal_line)
      container.separator(divider: true, spacing: :small)
      container.text_display(content: season_line)
    end

    if Engine::Seasons.friday_13?
      container.separator(divider: true, spacing: :small)
      container.text_display(
        content: "### Also — Friday the 13th\n" \
                 'The temple is feeling unlucky today: elites, random events, and mimics lean harder.'
      )
    end

    consumables = Engine::Seasons.status_consumables(player)
    if consumables.any?
      container.separator(divider: true, spacing: :small)
      lines = consumables.map do |item|
        max = item[:max] ? "/#{item[:max]}" : ''
        "🍬 **#{item[:label]}** `#{item[:count]}#{max}` — earned in-season, kept forever."
      end
      container.text_display(
        content: "### Stash\n#{lines.join("\n")}\n-# Eat or drink from the menu below when your stash has anything."
      )
    end

    container.text_display(
      content: '-# Weeklies rotate Mondays. Seasons replace the weekly while they run; rewards you earn stay.'
    )
  end

  CONDITIONS_PAGE_SIZE = 6
  # Body-altering keys that may not carry parts/remove_parts on the entry.
  BODY_CONDITION_KEYS = %w[
    mirror_changed futa_blessing towering pocket_sized
  ].freeze

  def condition_body_change?(cond)
    return true if Array(cond['parts']).any? || Array(cond['remove_parts']).any?

    BODY_CONDITION_KEYS.include?(cond['key'].to_s)
  end

  def condition_chastity?(cond)
    fx = Hash(cond['effects'])
    return true if fx['deny_climax'] || fx[:deny_climax]

    cond['key'].to_s.match?(/chast|locked|caged|denied/)
  end

  def condition_pinned?(cond)
    condition_chastity?(cond) || condition_body_change?(cond)
  end

  def sorted_conditions(player)
    list = player.condition_list
    pinned, rest = list.partition { |c| condition_pinned?(c) }
    # Chastity before body changes within the pinned block.
    chastity, body = pinned.partition { |c| condition_chastity?(c) }
    chastity + body + rest
  end

  def format_condition_line(cond)
    floors = cond['floors'].to_i
    duration = cond['key'] == Engine::Corruption::KEY ? 'until defeat' : "#{floors} floor#{'s' unless floors == 1}"
    summary = cond['effects'] ? Engine::FetishEvents.describe_effects(cond['effects']) : cond['summary']
    mark =
      if condition_chastity?(cond) then '🔒'
      elsif condition_body_change?(cond) then '🪞'
      else '•'
      end
    "#{mark} **#{cond['name']}** — #{summary} _(#{duration})_"
  end

  # Returns [slice, pages, page] so callers can attach a pager.
  def build_conditions_container(container, player, page: 0)
    all = sorted_conditions(player)
    total = all.size
    pages = [(total.to_f / CONDITIONS_PAGE_SIZE).ceil, 1].max
    page = page.to_i.clamp(0, pages - 1)
    slice = all.slice(page * CONDITIONS_PAGE_SIZE, CONDITIONS_PAGE_SIZE) || []

    header = "## Conditions — #{player.display_name}"
    header += "\n-# Page **#{page + 1}/#{pages}** · **#{total}** active" if total.positive?
    container.text_display(content: header)
    container.separator(divider: true, spacing: :small)

    # Chastity from gear / denial flag — always surface on page 1.
    if page.zero? && (chastity = Engine::ChastitySystem.description(player))
      container.text_display(content: "🔒 #{chastity}")
    end

    if total.zero?
      container.text_display(content: '_No active conditions._') unless Engine::ChastitySystem.in_chastity?(player)
    else
      if page.zero? && all.any? { |c| condition_pinned?(c) }
        pinned_n = all.count { |c| condition_pinned?(c) }
        container.text_display(
          content: "-# 🔒 chastity · 🪞 body change pin to page 1 (#{pinned_n} pinned)."
        )
      end
      container.text_display(content: slice.map { |c| format_condition_line(c) }.join("\n"))
    end

    container.separator(divider: false, spacing: :small)
    container.text_display(content: '-# Conditions tick down each floor and are cleared on defeat.')
    [slice, pages, page]
  end
end
