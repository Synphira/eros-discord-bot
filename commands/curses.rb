# frozen_string_literal: true

module Commands
  module Curses
    extend Discordrb::EventContainer
    extend Discordrb::Commands::CommandContainer

    COLOUR = 0x9b2d6f
    # Four curses a page. Five, plus a result notice, a smothered list, and
    # the Unsuppress button, crosses Discord's 40-component cap.
    PAGE_SIZE = 4

    module_function

    # [entries on this page, total pages, clamped page]. Entries keep
    # their global index so the numbering always matches the numbers
    # accepted by `e,removecurse N` / `e,suppresscurse N`.
    def page_entries(player, page)
      all = player.curses_grouped_by_type.flat_map do |type, entries|
        entries.map { |entry| entry.merge(type: type) }
      end
      pages = [(all.size.to_f / PAGE_SIZE).ceil, 1].max
      page = page.to_i.clamp(0, pages - 1)
      [all.slice(page * PAGE_SIZE, PAGE_SIZE) || [], pages, page]
    end

    def show(event, page: 0, notice: nil)
      player = ErosHelpers.require_player(event) or return

      if Engine::SaintQuest.syn_gone?(player)
        return show_sealed(event, player, notice)
      end

      if Eros.encounter_for(player)
        ErosUI.reply_v2(event, ephemeral: true, with_actions: :combat) do |c|
          c.text_display(
            content: '_Syn\'s voice drifts from the parlour curtain: "Not while something has its hands ' \
                     'on you, pet. Survive first — then bring me your blessings. And yes, I call them ' \
                     'blessings, whatever you call them."_'
          )
        end
        return
      end

      entries, pages, page = page_entries(player, page)
      suppressed = player.suppressed_curses.sort_by(&:name)

      if entries.empty? && notice.nil?
        if suppressed.empty?
          ErosUI.reply_v2(event, ephemeral: true) do |c|
            c.text_display(
              content: '_Syn looks you over, slow and faintly bereaved. "Clean, unblessed skin, pet. ' \
                       'Nothing here for me to admire. The tower will fix that, I\'m sure."_'
            )
            ErosUI.attach_explore_return(c, event.user.id)
          end
        else
          show_sleeping(event, player, suppressed)
        end
        return
      end

      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: "## 🖤 Syn's Curse Ledger — #{player.display_name}")
        c.text_display(
          content: '_Syn calls these blessings. She will ruin them for Lust Points, and she will not pretend to like it._'
        )
        c.separator(divider: true, spacing: :small)
        summary = "**Active blessings:** #{player.active_curse_count} · **Smothered:** #{suppressed.size} · " \
                  "**Your LP:** #{player.lp}\n" \
                  "-# Remove #{Player::CURSE_REMOVE_COST} LP · Suppress #{Player::CURSE_SUPPRESS_COST} LP · " \
                  "Unsuppress #{Player::CURSE_UNSUPPRESS_COST} LP. Syn's terms are one tap away."
        summary = "#{notice}\n\n#{summary}" if notice
        c.text_display(content: summary)
        entries.each do |entry|
          curse = entry[:curse]
          type_name = Engine::CurseCatalog.type_label(entry[:type])
          c.text_display(
            content: "**#{entry[:index] + 1}. #{curse.name}** · _#{type_name}_\n#{curse.description}"
          )
          c.row do |row|
            row.button(
              label: "Suppress ##{entry[:index] + 1} · #{Player::CURSE_SUPPRESS_COST} LP",
              style: :primary,
              custom_id: "eros:curses:act:suppress:#{curse.id}:#{page}:#{event.user.id}",
              disabled: player.lp < Player::CURSE_SUPPRESS_COST
            )
            row.button(
              label: "Remove ##{entry[:index] + 1} · #{Player::CURSE_REMOVE_COST} LP",
              style: :danger,
              custom_id: "eros:curses:act:remove:#{curse.id}:#{page}:#{event.user.id}",
              disabled: player.lp < Player::CURSE_REMOVE_COST
            )
          end
        end

        if entries.empty?
          c.text_display(content: '_No active blessings remain. Syn mourns all that blank, unadorned skin._')
        end

        if page == pages - 1 && suppressed.any?
          lines = suppressed.map { |curse| "• ~~#{curse.name}~~" }
          c.text_display(
            content: "**Smothered under Syn's ink, under protest** _(they wake when you are defeated)_:\n#{lines.join("\n")}"
          )
        end

        Commands::Profile.attach_pager(c, 'eros:curses:page', page, pages, event.user.id) if pages > 1

        c.row do |row|
          if player.active_curse_count > 1
            suppress_cost = player.suppress_all_curses_cost
            row.button(
              label: "Suppress ALL #{player.active_curse_count} · #{suppress_cost} LP",
              style: :primary,
              custom_id: "eros:curses:suppress_all:#{page}:#{event.user.id}",
              disabled: player.lp < suppress_cost
            )
            cost = player.remove_all_curses_cost
            row.button(
              label: "Remove ALL #{player.active_curse_count} · #{cost} LP",
              style: :danger,
              custom_id: "eros:curses:remove_all:#{page}:#{event.user.id}",
              disabled: player.lp < cost
            )
          end
          if suppressed.any?
            row.button(
              label: "Unsuppress (#{suppressed.size})",
              style: :primary,
              custom_id: "eros:curses:wake:#{event.user.id}"
            )
          end
          row.button(label: "Syn's terms", style: :secondary, custom_id: "eros:curses:terms:#{event.user.id}")
          row.button(label: 'Parlour', style: :secondary, custom_id: "eros:parlour:view:#{event.user.id}")
        end
        ErosUI.attach_explore_return(c, event.user.id)

        c.separator(divider: false, spacing: :small)
        c.text_display(
          content: '-# Curse numbers stay the same on every page · or use `e,removecurse N` / `e,suppresscurse N`'
        )
      end
    end

    def show_terms(event)
      player = ErosHelpers.require_player(event) or return
      return show_sealed(event, player) if Engine::SaintQuest.syn_gone?(player)

      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: "## 🖤 Syn's terms — #{player.display_name}")
        c.text_display(
          content: '_Syn catches your chin and turns you toward the parlour light. Her expression ' \
                   'softens as she reads your skin. "Beautiful," she murmurs. "The tower blesses you, ' \
                   'and you come to me asking for vandalism." Her needle taps the ledger. "Understand ' \
                   'me, pet: these curses are blessings — works of art. I loathe removing them, and I ' \
                   'only smother them under protest. But Lust Points talk. Pay me, and I will ruin the ' \
                   'artwork. Just do not mistake payment for approval."_'
        )
        c.text_display(
          content: "_**Remove** (#{Player::CURSE_REMOVE_COST} LP) pays Syn to destroy one for good. " \
                   "**Suppress** (#{Player::CURSE_SUPPRESS_COST} LP) pays her to smother one until your " \
                   "next defeat. **Unsuppress** (#{Player::CURSE_UNSUPPRESS_COST} LP) pays to wake " \
                   'a smothered blessing now. She accepts the Lust Points. She does not accept your taste._'
        )
        c.row do |row|
          row.button(label: '◀ Ledger', style: :primary, custom_id: "eros:curses:page:0:#{event.user.id}")
        end
      end
    end

    def show_sealed(event, player, notice = nil)
      names = (player.active_curses + player.suppressed_curses).map(&:name)
      list = names.empty? ? '_No blessings on you. The lock is still the lock._' : names.map { |name| "• **#{name}**" }.join("\n")
      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: "## 🖤 The Ledger Is Shut — #{player.display_name}")
        c.text_display(content: notice) if notice
        c.text_display(
          content: '_Berry has the book. Syn does not. Nothing on this page can be smothered, stripped, or paid back to sleep._'
        )
        c.text_display(content: list)
        c.row do |row|
          row.button(label: 'Talk to Berry', style: :secondary, custom_id: "eros:talk:berry:#{event.user.id}")
          row.button(label: 'Parlour', style: :secondary, custom_id: "eros:parlour:view:#{event.user.id}")
          row.button(label: 'Explore', style: :primary, custom_id: "eros:explore_path:#{event.user.id}")
        end
      end
    end

    def show_sleeping(event, player, suppressed)
      lines = suppressed.map { |curse| "• ~~#{curse.name}~~" }
      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: "## 🖤 Syn's Curse Ledger — #{player.display_name}")
        c.text_display(
          content: '_Syn regards the covered names with open distaste. "There they are, pet — beautiful ' \
                   'things, gagged under my ink because you paid me to smother them. I hate seeing blessings ' \
                   'muffled. They wake when you are defeated, at least. I look forward to that."_'
        )
        c.text_display(content: "**Smothered blessings:**\n#{lines.join("\n")}")
        c.row do |row|
          row.button(label: "Unsuppress (#{suppressed.size})", style: :primary,
                     custom_id: "eros:curses:wake:#{event.user.id}")
          row.button(label: 'Parlour', style: :secondary, custom_id: "eros:parlour:view:#{event.user.id}")
          row.button(label: 'Explore', style: :primary, custom_id: "eros:explore_path:#{event.user.id}")
        end
      end
    end

    # Same ledger as removal and suppression, but only smothered curses,
    # and the only action is to wake one for the suppression fee.
    def show_wake(event, page: 0, notice: nil)
      player = ErosHelpers.require_player(event) or return

      if Engine::SaintQuest.syn_gone?(player)
        return show_sealed(event, player, notice)
      end

      if Eros.encounter_for(player)
        ErosUI.reply_v2(event, ephemeral: true, with_actions: :combat) do |c|
          c.text_display(content: '_Syn\'s voice, flat: "Not mid-fight, pet."_')
        end
        return
      end

      suppressed = player.suppressed_curses.sort_by(&:name)
      if suppressed.empty?
        show(event, notice: notice || '_🖤 **Syn:** "Nothing is smothered, pet. Every blessing on you is already awake — for better or worse."_')
        return
      end

      pages = [(suppressed.size.to_f / PAGE_SIZE).ceil, 1].max
      page = page.to_i.clamp(0, pages - 1)
      slice = suppressed.slice(page * PAGE_SIZE, PAGE_SIZE) || []
      cost = Player::CURSE_UNSUPPRESS_COST

      ErosUI.reply_v2(event, colour: COLOUR) do |c|
        c.text_display(content: "## 🖤 Syn's Curse Ledger — #{player.display_name}")
        c.text_display(
          content: '_Syn looks at the covered names and her mouth tightens. "I hated smothering these. ' \
                   'Beautiful things, gagged under my ink because you paid me to." She taps the ledger. ' \
                   '"Pay me the same again and I will peel the ink back. Gladly. I still charge. Waking ' \
                   'a blessing is not a favour, pet. It is a purchase."_'
        )
        c.separator(divider: true, spacing: :small)
        summary = "**Smothered blessings:** #{suppressed.size} · **Your LP:** #{player.lp}\n" \
                  "_**Unsuppress** (#{cost} LP) pays Syn to wake one now. Only smothered blessings " \
                  'are on this page. The ones already awake stay on the ledger._'
        summary = "#{notice}\n\n#{summary}" if notice
        c.text_display(content: summary)

        slice.each do |curse|
          type_name = Engine::CurseCatalog.type_label(Engine::CurseCatalog.type_for(curse.name))
          c.text_display(
            content: "**#{curse.name}** · _#{type_name}_\n#{curse.description}"
          )
          c.row do |row|
            row.button(
              label: "Unsuppress · #{cost} LP",
              style: :primary,
              custom_id: "eros:curses:act:wake:#{curse.id}:#{page}:#{event.user.id}",
              disabled: player.lp < cost
            )
          end
        end

        Commands::Profile.attach_pager(c, 'eros:curses:wakepage', page, pages, event.user.id) if pages > 1

        c.row do |row|
          row.button(label: '◀ Ledger', style: :secondary, custom_id: "eros:curses:page:0:#{event.user.id}")
          row.button(label: 'Parlour', style: :secondary, custom_id: "eros:parlour:view:#{event.user.id}")
          row.button(label: 'Explore', style: :primary, custom_id: "eros:explore_path:#{event.user.id}")
        end

        c.separator(divider: false, spacing: :small)
        c.text_display(content: "-# Only smothered blessings · **Unsuppress** costs #{cost} LP")
      end
    end

    # Buttons carry the curse's catalogue id rather than a bare number,
    # so a stale panel can never quietly act on the wrong curse after
    # the numbering shifts.
    def apply(event, action, curse_id, page: 0)
      player = ErosHelpers.require_player(event) or return

      if Engine::SaintQuest.syn_gone?(player)
        return show_sealed(event, player)
      end

      if Eros.encounter_for(player)
        ErosUI.reply_v2(event, ephemeral: true, with_actions: :combat) do |c|
          c.text_display(content: '_Syn\'s voice, flat: "Not mid-fight, pet."_')
        end
        return
      end

      if action.to_s == 'wake'
        result = player.unsuppress_curse!(curse_id)
        notice = syn_wake_notice(result)
        if result[:ok] && player.suppressed_curses.empty?
          show(event, notice: notice)
        else
          show_wake(event, page: page, notice: notice)
        end
        return
      end

      action = action.to_s == 'suppress' ? :suppress : :remove
      index = player.active_curses_ordered.index { |curse| curse.id == curse_id.to_i }
      result =
        if index.nil?
          { ok: false, error: :stale, message: 'That curse is already gone from your skin.' }
        elsif action == :suppress
          player.suppress_curse_at!(index)
        else
          player.remove_curse_at!(index)
        end
      show(event, page: page, notice: syn_result_notice(result, action))
    end

    def apply_all(event, page: 0)
      player = ErosHelpers.require_player(event) or return

      if Engine::SaintQuest.syn_gone?(player)
        return show_sealed(event, player)
      end

      if Eros.encounter_for(player)
        ErosUI.reply_v2(event, ephemeral: true, with_actions: :combat) do |c|
          c.text_display(content: '_Syn\'s voice, flat: "Not mid-fight, pet."_')
        end
        return
      end

      result = player.remove_all_curses!
      show(event, page: page, notice: syn_bulk_notice(result))
    end

    def apply_suppress_all(event, page: 0)
      player = ErosHelpers.require_player(event) or return

      if Engine::SaintQuest.syn_gone?(player)
        return show_sealed(event, player)
      end

      if Eros.encounter_for(player)
        ErosUI.reply_v2(event, ephemeral: true, with_actions: :combat) do |c|
          c.text_display(content: '_Syn\'s voice, flat: "Not mid-fight, pet."_')
        end
        return
      end

      result = player.suppress_all_curses!
      show(event, page: page, notice: syn_suppress_all_notice(result))
    end

    def syn_result_notice(result, action)
      unless result[:ok]
        case result[:error]
        when :syn_gone
          return result[:message]
        when :insufficient_lp
          return "_🖤 **Syn:** \"No.\" She closes the ledger. \"Your Lust Points are the only reason " \
                 "I agree to this vandalism, pet. #{result[:message]}\"_"
        when :stale
          return '_🖤 **Syn:** "That blessing has already been taken from you, pet. Even I cannot ' \
                 'destroy the same work of art twice."_'
        else
          return "_🖤 **Syn:** \"Not so fast, pet.\" #{result[:message]}_"
        end
      end

      curse = result[:curse]
      lp_left = result[:message][/LP left: (\d+)/, 1]
      cost = action.to_sym == :suppress ? Player::CURSE_SUPPRESS_COST : Player::CURSE_REMOVE_COST
      line =
        if action.to_sym == :suppress
          "\"There,\" she says, like the word tastes bad. **#{curse.name}** is smothered under her " \
          'ink until your next defeat — still beautiful, still there, just silenced because your ' \
          'Lust Points asked louder than her principles.'
        else
          "\"Vandal.\" Syn watches **#{curse.name}** leave your skin. \"Gone. Permanently. Your " \
          'Lust Points bought the deed, pet. They did not buy my forgiveness."'
        end
      "_🖤 **Syn:** #{line} (#{cost} LP#{lp_left ? " · LP left: #{lp_left}" : ''})_"
    end

    def syn_wake_notice(result)
      unless result[:ok]
        case result[:error]
        when :syn_gone
          return result[:message]
        when :insufficient_lp
          return "_🖤 **Syn:** \"No.\" She keeps the ink where it is. \"Waking a blessing costs the same " \
                 "as smothering it, pet. #{result[:message]}\"_"
        when :stale
          return '_🖤 **Syn:** "That one is already awake, pet. I will not charge you to uncover a blessing ' \
                 'that is already shouting."_'
        else
          return "_🖤 **Syn:** \"Not so fast, pet.\" #{result[:message]}_"
        end
      end

      curse = result[:curse]
      lp_left = result[:message][/LP left: (\d+)/, 1]
      cost = Player::CURSE_UNSUPPRESS_COST
      "_🖤 **Syn:** She peels the ink back with something like relief. **#{curse.name}** stirs awake on " \
        "your skin. \"There. As it should be.\" She still holds out her hand. " \
        "**#{cost} LP#{lp_left ? " · LP left: #{lp_left}" : ''}**_"
    end

    def syn_bulk_notice(result)
      unless result[:ok]
        return result[:message] if result[:error] == :syn_gone
        if result[:error] == :insufficient_lp
          return "_🖤 **Syn:** \"No.\" She closes the ledger. \"Your Lust Points are the only reason " \
                 "I agree to this vandalism, pet. #{result[:message]}\"_"
        end

        return "_🖤 **Syn:** \"Not so fast, pet.\" #{result[:message]}_"
      end

      lp_left = result[:message][/LP left: (\d+)/, 1]
      "_🖤 **Syn:** \"Monster.\" She works over your skin until the whole gallery is stripped. \"I " \
        "did that for your Lust Points, pet. Do not expect me to call it anything but vandalism.\" " \
        "(**#{result[:count]} blessings** destroyed · #{result[:cost]} LP#{lp_left ? " · LP left: #{lp_left}" : ''})_"
    end

    def syn_suppress_all_notice(result)
      unless result[:ok]
        return result[:message] if result[:error] == :syn_gone
        return "_🖤 **Syn:** \"Not so fast, pet.\" #{result[:message]}_" if result[:error] == :ink_unbound
        if result[:error] == :insufficient_lp
          return "_🖤 **Syn:** \"No.\" She closes the ledger. \"Your Lust Points are the only reason " \
                 "I agree to this vandalism, pet. #{result[:message]}\"_"
        end

        return "_🖤 **Syn:** \"Not so fast, pet.\" #{result[:message]}_"
      end

      lp_left = result[:message][/LP left: (\d+)/, 1]
      "_🖤 **Syn:** \"Fine.\" She smothers the whole gallery under her ink, mouth tight. \"They wake " \
        "when you fall, pet. Do not thank me.\" " \
        "(**#{result[:count]} blessings** smothered · #{result[:cost]} LP#{lp_left ? " · LP left: #{lp_left}" : ''})_"
    end

    def run(event)
      show(event)
    end

    button(custom_id: /^eros:curses:terms:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Curses.show_terms(event)
    end

    button(custom_id: /^eros:curses:page:-?\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      page = event.custom_id[/\Aeros:curses:page:(-?\d+):\d+\z/, 1].to_i
      Commands::Curses.show(event, page: page)
    end

    button(custom_id: /^eros:curses:act:(remove|suppress|wake):\d+:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      match = event.custom_id.match(/\Aeros:curses:act:(remove|suppress|wake):(\d+):(\d+):(\d+)\z/)
      Commands::Curses.apply(event, match[1], match[2], page: match[3].to_i)
    end

    button(custom_id: /^eros:curses:wake:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      Commands::Curses.show_wake(event)
    end

    button(custom_id: /^eros:curses:wakepage:-?\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      page = event.custom_id[/\Aeros:curses:wakepage:(-?\d+):\d+\z/, 1].to_i
      Commands::Curses.show_wake(event, page: page)
    end

    button(custom_id: /^eros:curses:suppress_all:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      page = event.custom_id[/\Aeros:curses:suppress_all:(\d+):\d+\z/, 1].to_i
      Commands::Curses.apply_suppress_all(event, page: page)
    end

    button(custom_id: /^eros:curses:remove_all:\d+:\d+$/) do |event|
      next unless ErosHelpers.assert_button_owner!(event)

      page = event.custom_id[/\Aeros:curses:remove_all:(\d+):\d+\z/, 1].to_i
      Commands::Curses.apply_all(event, page: page)
    end

    application_command(:curses) { |event| Commands::Curses.run(event) }

    command(:curses, aliases: [:cur], description: "Syn's curse ledger: pay her to suppress, unsuppress, or remove blessings") do |event|
      Commands::Curses.run(event)
      nil
    end
  end
end
