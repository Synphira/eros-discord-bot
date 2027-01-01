# frozen_string_literal: true

module Engine
  module ProfileSystem
    STATS = {
      'cycles' => {
        label: 'Cycles Completed',
        value: ->(p) { Engine::ProfileSystem.board_gain(p, 'cycles', p.tracker('cycles_completed')) },
        format: ->(v) { "#{v} cycle#{'s' unless v == 1}" }
      },
      'depth' => {
        label: 'Deepest Reached',
        value: ->(p) { Engine::ProfileSystem.board_best(p, 'depth', p.deepest_depth) },
        format: ->(v) { v.to_i <= 0 ? 'No climb yet' : Player.depth_label(v) }
      },
      'level' => {
        label: 'Highest Level',
        value: ->(p) { Engine::ProfileSystem.board_best(p, 'level', p.progress_value(:highest_level)) },
        format: ->(v) { v.to_i <= 0 ? 'No level yet' : "Lv #{v}" }
      },
      'kills' => {
        label: 'Monsters Defeated',
        value: ->(p) { Engine::ProfileSystem.board_gain(p, 'kills', p.tracker('monsters_killed')) },
        format: ->(v) { "#{v} kills" }
      },
      'lp' => {
        label: 'LP Earned',
        value: ->(p) { Engine::ProfileSystem.board_gain(p, 'lp', p.tracker('lp_earned')) },
        format: ->(v) { "#{v} LP" }
      },
      'admirers' => {
        label: 'Admirers Won',
        value: ->(p) { Engine::ProfileSystem.board_gain(p, 'admirers', Engine::Admirers.total(p)) },
        format: ->(v) { "#{v} admirer#{'s' unless v == 1}" }
      }
    }.freeze

    WEEKLY_STATS = {
      'depth' => {
        label: 'Deepest This Week',
        value: ->(p) { Engine::TowerLife.weekly_value(p, 'depth') },
        format: ->(v) { "Floor #{v}" }
      },
      'cycles' => {
        label: 'Cycles This Week',
        value: ->(p) { Engine::TowerLife.weekly_value(p, 'cycles') },
        format: ->(v) { "#{v} cycle#{'s' unless v == 1}" }
      },
      'kills' => {
        label: 'Kills This Week',
        value: ->(p) { Engine::TowerLife.weekly_value(p, 'kills') },
        format: ->(v) { "#{v} kills" }
      },
      'bosses' => {
        label: 'Bosses This Week',
        value: ->(p) { Engine::TowerLife.weekly_value(p, 'bosses') },
        format: ->(v) { "#{v} boss#{'es' unless v == 1}" }
      },
      'submits' => {
        label: 'Submits This Week',
        value: ->(p) { Engine::TowerLife.weekly_value(p, 'submits') },
        format: ->(v) { "#{v} submit#{'s' unless v == 1}" }
      },
      'lp' => {
        label: 'LP Earned This Week',
        value: ->(p) { Engine::TowerLife.weekly_value(p, 'lp') },
        format: ->(v) { "#{v} LP" }
      },
      'admirers' => {
        label: 'Admirers This Week',
        value: ->(p) { Engine::TowerLife.weekly_value(p, 'admirers') },
        format: ->(v) { "#{v} admirer#{'s' unless v == 1}" }
      }
    }.freeze

    DEFAULT_STAT = 'cycles'
    DEFAULT_WEEKLY_STAT = 'depth'
    DEFAULT_PERIOD = 'all'
    # Developer test account. Dev commands inflate these numbers, so the
    # delver stays off every ranking. The save itself is left alone.
    HIDDEN_DISCORD_IDS = [701_432_383_160_975_380].freeze
    # All-time boards also hide the owner. The weekly board shows the owner.
    # The test account above stays hidden on both.

    module_function

    def normalize_period(period)
      raw = period.to_s.downcase
      return 'week' if %w[week weekly].include?(raw)
      return 'all' if %w[all alltime all-time lifetime].include?(raw)

      DEFAULT_PERIOD
    end

    def stats_for(period)
      normalize_period(period) == 'week' ? WEEKLY_STATS : STATS
    end

    def normalize_stat(stat, period = DEFAULT_PERIOD)
      board = stats_for(period)
      return stat.to_s if board.key?(stat.to_s)

      normalize_period(period) == 'week' ? DEFAULT_WEEKLY_STAT : DEFAULT_STAT
    end

    # The developer test account stays off every board. All-time boards
    # also hide the owner. The weekly board shows the owner.
    def hidden_from_leaderboard?(player, period: DEFAULT_PERIOD)
      return false unless player

      id = player.respond_to?(:discord_id) ? player.discord_id : player
      id = id.to_i
      return true if HIDDEN_DISCORD_IDS.include?(id)
      return false if normalize_period(period) == 'week'

      defined?(Engine::Dev) && Engine::Dev.owner?(id)
    end

    def ranked(stat, period: DEFAULT_PERIOD)
      period = normalize_period(period)
      spec = stats_for(period).fetch(normalize_stat(stat, period))
      Player.exclude(character_name: nil).all
            .reject { |p| hidden_from_leaderboard?(p, period: period) }
            .map { |p| { player: p, value: spec[:value].call(p).to_i } }
            .reject { |row| period == 'week' && row[:value] <= 0 }
            .sort_by { |row| [-row[:value], row[:player].character_name.downcase] }
    end

    def leaderboard(stat, limit: 10, period: DEFAULT_PERIOD)
      ranked(stat, period: period).first(limit)
    end

    def rank_of(player, stat, period: DEFAULT_PERIOD)
      index = ranked(stat, period: period).index { |row| row[:player].discord_id == player.discord_id }
      index && index + 1
    end

    def format_value(stat, value, period: DEFAULT_PERIOD)
      stats_for(period).fetch(normalize_stat(stat, period))[:format].call(value)
    end

    # Tower-wide sums for staff. Defeats, LP spent, and conditions applied
    # start counting when those trackers were added; older play is not rebuilt.
    COMMUNITY_TOTALS = [
      ['floors_cleared', 'Floors cleared'],
      ['cycles_completed', 'Cycles completed'],
      ['defeats', 'Defeats'],
      ['submissions', 'Submits'],
      ['bosses', 'Bosses beaten'],
      ['monsters_killed', 'Monsters beaten'],
      ['traps_triggered', 'Traps triggered'],
      ['curses_gained', 'Curses inflicted'],
      ['conditions_applied', 'Conditions applied'],
      ['lp_earned', 'LP earned'],
      ['lp_spent', 'LP spent']
    ].freeze

    def community_totals
      totals = COMMUNITY_TOTALS.to_h { |key, _label| [key, 0] }
      Player.each do |player|
        totals['floors_cleared'] += player.tracker('floors_cleared')
        totals['cycles_completed'] += player.tracker('cycles_completed')
        totals['defeats'] += player.tracker('defeats')
        totals['submissions'] += player.tracker('submissions')
        totals['bosses'] += player.tracker('bosses_defeated') +
                            player.tracker('roaming_bosses_cleared') +
                            player.tracker('minibosses_cleared')
        totals['monsters_killed'] += player.tracker('monsters_killed')
        totals['traps_triggered'] += player.tracker('traps_triggered')
        curses = player.tracker_hash.key?('curses_gained') ? player.tracker('curses_gained') : player.progress_value(:curses_acquired)
        totals['curses_gained'] += curses.to_i
        totals['conditions_applied'] += player.tracker('conditions_applied')
        totals['lp_earned'] += player.tracker('lp_earned')
        totals['lp_spent'] += player.tracker('lp_spent')
      end
      totals
    end

    WEEK_TRACKER = /\Aweek_(?:floor|cycles|kills|bosses|submits|lp|admirers)_\d+\z/

    # Career totals stay on the save. After a reset, boards rank only
    # progress earned since that reset.
    def boards_reset?(player)
      player.tracker('lb_reset').positive?
    end

    def board_gain(player, stat, lifetime)
      lifetime = lifetime.to_i
      return lifetime unless boards_reset?(player)

      [lifetime - player.tracker("lb_base_#{stat}"), 0].max
    end

    def board_best(player, stat, lifetime)
      return lifetime.to_i unless boards_reset?(player)

      player.tracker("lb_#{stat}")
    end

    def note_board_depth!(player, depth)
      return unless player && boards_reset?(player)

      depth = depth.to_i
      player.set_tracker!('lb_depth', depth) if depth > player.tracker('lb_depth')
    end

    def note_board_level!(player, level)
      return unless player && boards_reset?(player)

      level = level.to_i
      player.set_tracker!('lb_level', level) if level > player.tracker('lb_level')
    end

    # Clears every all-time and weekly ranking. Profiles, titles,
    # achievements, and community totals keep the career numbers.
    def reset_leaderboards!
      count = 0
      Player.each do |player|
        data = player.tracker_hash.dup
        data.keys.grep(WEEK_TRACKER).each { |key| data.delete(key) }
        data['lb_reset'] = 1
        data['lb_base_cycles'] = player.tracker('cycles_completed')
        data['lb_base_kills'] = player.tracker('monsters_killed')
        data['lb_base_lp'] = player.tracker('lp_earned')
        data['lb_base_admirers'] = Engine::Admirers.total(player)
        data['lb_depth'] = 0
        data['lb_level'] = 0
        player.update(trackers: data)
        count += 1
      end
      count
    end

    def community_totals_text
      totals = community_totals
      lines = ['**Community totals**']
      COMMUNITY_TOTALS.each do |key, label|
        lines << "#{label}: **#{totals[key]}**"
      end
      lines << '_Bosses beaten includes tower bosses, roaming bosses, and mini-bosses._'
      lines << '_Defeats, LP spent, and conditions applied count from the update that started those tallies._'
      lines.join("\n")
    end
  end
end
