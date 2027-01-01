# frozen_string_literal: true

module Engine
  # Permanent marks. A season badge is granted only when one of that season's
  # counters increases while the pack is active. Tower and story badges are
  # granted from progress already made. Nothing removes a season, tower, or
  # story key. Staff badges follow the role and are rewritten on view.
  #
  # Weight is rarity: a higher number is rarer. The profile shows the seven
  # rarest badges the delver holds. The Badges page lists the rest.
  module Badges
    STAFF = %w[developer debugger].freeze
    SHELF = 7
    PAGE_SIZE = 6

    CATEGORIES = {
      'season' => 'Seasonal',
      'tower' => 'Tower',
      'stories' => 'Stories',
      'staff' => 'Staff'
    }.freeze

    # Shown only when held. A locked row would spoil how it was earned.
    HIDDEN = %w[saint_returned wedding].freeze

    SEASONS = [
      { key: 'valentines', name: 'Heartstring', emoji: '<:Heartstring_Claim:1567996693255823511>',
        trackers: %w[valentines_submits valentines_hearts_eaten valentine_events heartbreak_events] },
      { key: 'mardi_gras', name: 'Carnival', emoji: '<:Carnival_of_Beads:1567996617951416451>',
        trackers: %w[mardi_gras_submits mardi_gras_cake_eaten carnival_events parade_filth_events] },
      { key: 'easter', name: "Hare's Hunt", emoji: '<:Hares_Hunt:1567996544207032530>',
        trackers: %w[easter_submits easter_eggs_eaten easter_hunt_events spring_rut_events] },
      { key: 'april_fools', name: "Fool's Trap", emoji: '<:Fools_Trap:1567996477505151137>',
        trackers: %w[april_fools_submits april_fools_sweets_eaten april_prank_events cruel_prank_events] },
      { key: 'may_day', name: 'Maypole', emoji: '<:Maypole_Raising:1567996410778099743>',
        trackers: %w[may_day_submits may_day_wine_eaten maypole_events maypole_bind_events] },
      { key: 'midsummer', name: 'Longest Day', emoji: '<:Longest_Day:1567996047312298095>',
        trackers: %w[midsummer_submits midsummer_honey_eaten midsummer_events fairy_ring_events] },
      { key: 'pride', name: 'Parade', emoji: '<:Pride_Parade:1567995360570245201>',
        trackers: %w[pride_submits pride_glitter_eaten pride_events pride_excess_events] },
      { key: 'labor_day', name: 'Field Test', emoji: '<:Pips_Slow_Spell:1567996288245440643>',
        trackers: %w[labor_day_submits] },
      { key: 'halloween', name: 'All Hallows', emoji: '<:All_Hallows_Heat:1567991700704460831>',
        trackers: %w[halloween_submits halloween_candy_eaten trick_or_treat_events halloween_scare_events] },
      { key: 'thanksgiving', name: 'The Feast', emoji: '<:Feast_of_the_Willing:1567992335109853407>',
        trackers: %w[thanksgiving_submits thanksgiving_leftovers_eaten feast_table_events feast_excess_events] },
      { key: 'christmas', name: 'Yule', emoji: '<:Yule_of_Surrender:1567996211737403423>',
        trackers: %w[christmas_submits christmas_candy_eaten mistletoe_events naughty_list_events] },
      { key: 'new_year', name: 'Midnight', emoji: '<:Midnight_Oath:1567996158444568726>',
        trackers: %w[new_year_submits new_year_bubbles_eaten midnight_events resolution_events] }
    ].freeze

    # Placeholder marks. Custom emoji can replace these later.
    TOWER = [
      { key: 'first_boss', name: 'First Boss', emoji: '⚔️', weight: 8, source: 'Defeat or satisfy a boss' },
      { key: 'level_ten', name: 'Level Ten', emoji: '⭐', weight: 12, source: 'Reach level 10' },
      { key: 'shifted', name: 'Shifted', emoji: '🦋', weight: 16, source: 'Unlock a hybrid form' },
      { key: 'wanted', name: 'Wanted', emoji: '💋', weight: 18, source: 'Win an admirer' },
      { key: 'tower_cleared', name: 'Tower Cleared', emoji: '🏛️', weight: 24, source: 'Clear the tower' },
      { key: 'relic_boss', name: 'Empty Throne', emoji: '🪦', weight: 30, source: 'Clear a relic boss' },
      { key: 'inked', name: 'Inked', emoji: '🖋️', weight: 34, source: 'Own five marks' },
      { key: 'legendary_held', name: 'Legendary', emoji: '💎', weight: 40, source: 'Hold a legendary' },
      { key: 'five_clears', name: 'Five Clears', emoji: '🔁', weight: 46, source: 'Clear the tower five times' },
      { key: 'level_twenty_five', name: 'Level Twenty-Five', emoji: '🌟', weight: 52, source: 'Reach level 25' },
      { key: 'seven_thrones', name: 'Seven Thrones', emoji: '👑', weight: 64, source: 'Clear all seven tower bosses' },
      { key: 'ten_clears', name: 'Ten Clears', emoji: '🔟', weight: 70, source: 'Clear the tower ten times' }
    ].freeze

    STORIES = [
      { key: 'vex_story', name: "Vex's Story", emoji: '🪡', weight: 56, source: "Finish Vex's story" },
      { key: 'pip_story', name: "Pip's Story", emoji: '🪤', weight: 56, source: "Finish Pip's story" },
      { key: 'nectar_story', name: "Nectar's Story", emoji: '🍯', weight: 56, source: "Finish Sister Nectar's story" },
      { key: 'cartographer_story', name: "Cartographer's Story", emoji: '🗺️', weight: 56, source: "Finish the Cartographer's story" },
      { key: 'alraune_story', name: "Alraune's Story", emoji: '🌿', weight: 56, source: "Finish the Alraune's story" },
      { key: 'covar_story', name: "Covar's Story", emoji: '🔔', weight: 58, source: "Finish Covar's story" },
      { key: 'seven_sins', name: 'Seven Sins', emoji: '😈', weight: 78, source: 'Finish the seven-sin climb' },
      { key: 'wedding', name: 'Second Wedding', emoji: '💍', weight: 84, source: 'Stand at the second wedding' },
      { key: 'saint_returned', name: 'The Pull', emoji: '<:Dark_Secrets:1567992033937854639>', weight: 96,
        source: 'The hidden Saint story' }
    ].freeze

    STAFF_MARKS = {
      'developer' => { name: 'Developer', emoji: '<:Developer:1567991747462697060>', weight: 120, source: 'Staff' },
      'debugger' => { name: 'Debugger', emoji: '<:Debugger:1567991787836936334>', weight: 110, source: 'Staff' }
    }.freeze

    SEASON_WEIGHT = 48

    SEASON_BY_TRACKER = SEASONS.each_with_object({}) do |row, map|
      row[:trackers].each { |tracker| map[tracker] = row[:key] }
    end.freeze

    module_function

    def held(player)
      Array(player.tracker_hash['badges']).map(&:to_s)
    end

    def holds?(player, key)
      held(player).include?(key.to_s)
    end

    # Called from Player#bump_tracker! after the counter increases.
    # Treats can still be eaten after a season ends, so the badge only
    # lands while that season is the one currently running.
    def note_tracker!(player, key)
      season = SEASON_BY_TRACKER[key.to_s]
      return unless season
      return unless player.tracker(key).positive?
      return unless season_running?(season)

      grant!(player, season)
    end

    def note_play!(player)
      return unless player

      pack = Engine::Seasons.active
      return unless pack.respond_to?(:key)

      grant!(player, pack.key.to_s)
    end

    # While a season is the one currently running, play already done this
    # window counts: souvenir counters, a shared-goal play mark, or a
    # holiday outfit bought while the pack is live.
    def grant_active!(player)
      return unless player

      pack = Engine::Seasons.active
      return unless pack.respond_to?(:key)

      row = SEASONS.find { |season| season[:key] == pack.key.to_s }
      return unless row
      return if holds?(player, row[:key])
      return unless played_active?(player, row, pack)

      grant!(player, row[:key])
    end

    # Tower and story badges can be earned from progress already on the save.
    # A season that is not running is not scanned here.
    def grant_earned!(player)
      return unless player

      (TOWER + STORIES).each do |row|
        grant!(player, row[:key]) if earned_now?(player, row[:key])
      end
    end

    def grant!(player, key)
      return if holds?(player, key)

      player.remember!('badges', key.to_s)
    end

    def season_running?(season)
      pack = Engine::Seasons.active
      pack.respond_to?(:key) && pack.key.to_s == season.to_s
    end

    def played_active?(player, row, pack)
      return true if row[:trackers].any? { |tracker| player.tracker(tracker).positive? }
      return true if defined?(Engine::SeasonGoal) && Engine::SeasonGoal.played?(player, pack)
      return true if player.tracker("season_played_#{pack.key}").positive?

      false
    end

    def earned_now?(player, key)
      case key.to_s
      when 'first_boss' then player.tracker('bosses_defeated') >= 1
      when 'level_ten' then player.highest_level_reached >= 10
      when 'shifted' then player.unlocked_transformations.any?
      when 'wanted' then defined?(Engine::Admirers) && Engine::Admirers.total(player).positive?
      when 'tower_cleared' then player.tracker('cycles_completed') >= 1
      when 'relic_boss' then player.tracker('relic_bosses_defeated') >= 1
      when 'inked' then defined?(Engine::Marks) && Engine::Marks.owned(player).size >= 5
      when 'legendary_held' then player.progress_value(:legendaries_obtained) >= 1
      when 'five_clears' then player.tracker('cycles_completed') >= 5
      when 'level_twenty_five' then player.highest_level_reached >= 25
      when 'seven_thrones' then player.progress_value(:unique_bosses_defeated) >= 7
      when 'ten_clears' then player.tracker('cycles_completed') >= 10
      when 'vex_story' then player.tracker('vex_story_done').positive?
      when 'pip_story' then player.tracker('pip_story_done').positive?
      when 'nectar_story' then player.tracker('nectar_story_done').positive?
      when 'cartographer_story' then player.tracker('cartographer_story_done').positive?
      when 'alraune_story' then player.tracker('alraune_story_done').positive?
      when 'covar_story' then player.tracker('covar_story_done').positive?
      when 'seven_sins' then player.tracker('sin_quest_done').positive?
      when 'wedding' then defined?(Engine::Quests) && Engine::Quests.story_done?(player)
      when 'saint_returned' then player.tracker('saint_quest_done').positive? || holds?(player, 'saint_returned')
      else false
      end
    end

    def sync_staff!(player)
      return unless player

      id = player.discord_id
      staff = []
      dev = Engine::Dev.owner?(id) || Engine::Dev.co_developer?(id)
      staff << 'developer' if dev
      staff << 'debugger' if dev || Engine::Dev.bug_tester?(id)
      kept = held(player) - STAFF
      updated = staff + kept
      return if updated == held(player)

      player.set_tracker!('badges', updated)
    end

    def catalog
      rows = []
      STAFF.each do |key|
        mark = STAFF_MARKS[key]
        rows << mark.merge(key: key, category: 'staff', hidden: true)
      end
      STORIES.each { |row| rows << row.merge(category: 'stories', hidden: HIDDEN.include?(row[:key])) }
      SEASONS.each do |row|
        rows << row.merge(category: 'season', weight: SEASON_WEIGHT, hidden: false, source: season_title(row[:key]))
      end
      TOWER.each { |row| rows << row.merge(category: 'tower', hidden: false) }
      rows.each_with_index.map { |row, index| row.merge(order: index) }
    end

    def entry(key)
      catalog.find { |row| row[:key] == key.to_s }
    end

    def weight_of(key)
      entry(key)&.dig(:weight).to_i
    end

    def rarity_name(weight)
      case weight.to_i
      when 0...20 then 'Common'
      when 20...45 then 'Uncommon'
      when 45...70 then 'Rare'
      else 'Legendary'
      end
    end

    def ordered(player)
      held_entries(player).map { |row| row[:key] }
    end

    def held_entries(player)
      keys = held(player)
      catalog.select { |row| keys.include?(row[:key]) }
             .sort_by { |row| [-row[:weight].to_i, row[:order]] }
    end

    # Staff marks lead the profile. Holding both hides Debugger on the card;
    # the Badges page still lists it. The remaining slots are the rarest
    # other badges, and the card still stops at seven.
    def shelf(player)
      rows = held_entries(player)
      if holds?(player, 'developer') && holds?(player, 'debugger')
        rows = rows.reject { |row| row[:key] == 'debugger' }
      end
      staff = STAFF.filter_map { |key| rows.find { |row| row[:key] == key } }
      rest = rows.reject { |row| STAFF.include?(row[:key]) }
      (staff + rest).first(SHELF)
    end

    def emoji_for(key)
      entry(key)&.dig(:emoji)
    end

    def profile_line(player)
      marks = shelf(player).filter_map { |row| row[:emoji] }
      return nil if marks.empty?

      line = "**Badges** #{marks.join(' ')}"
      extra = held_entries(player).size - marks.size
      return line unless extra.positive?

      "#{line}\n-# The 7 rarest. Open Badges for the rest."
    end

    def season_title(key)
      pack = Engine::Seasons.pack(key)
      pack.respond_to?(:name) ? pack.name : key
    end

    def visible_categories(player)
      CATEGORIES.select do |key, _label|
        key != 'staff' || STAFF.any? { |mark| holds?(player, mark) }
      end
    end

    def rows_in(player, category)
      catalog.select { |row| row[:category] == category.to_s }.reject do |row|
        row[:hidden] && !holds?(player, row[:key])
      end.sort_by { |row| [-row[:weight].to_i, row[:order]] }
    end

    def page_lines(player, category = 'season')
      rows_in(player, category).map do |row|
        if holds?(player, row[:key])
          "#{row[:emoji]} **#{row[:name]}** — _#{rarity_name(row[:weight])}_ · #{row[:source]}"
        else
          "_#{row[:name]}_ — not earned · #{row[:source]}"
        end
      end
    end
  end
end
