# frozen_string_literal: true

module Engine
  module ProfileSystem
    STATS = {
      'cycles' => {
        label: 'Cycles Completed',
        value: ->(p) { p.tracker('cycles_completed') },
        format: ->(v) { "#{v} cycle#{'s' unless v == 1}" }
      },
      'depth' => {
        label: 'Deepest Reached',
        value: ->(p) { p.deepest_depth },
        format: ->(v) { Player.depth_label(v) }
      },
      'level' => {
        label: 'Highest Level',
        value: ->(p) { p.progress_value(:highest_level) },
        format: ->(v) { "Lv #{v}" }
      },
      'kills' => {
        label: 'Monsters Defeated',
        value: ->(p) { p.tracker('monsters_killed') },
        format: ->(v) { "#{v} kills" }
      },
      'lp' => {
        label: 'LP Earned',
        value: ->(p) { p.tracker('lp_earned') },
        format: ->(v) { "#{v} LP" }
      },
      'admirers' => {
        label: 'Admirers Won',
        value: ->(p) { Engine::Admirers.total(p) },
        format: ->(v) { "#{v} admirer#{'s' unless v == 1}" }
      }
    }.freeze

    DEFAULT_STAT = 'cycles'
    # Developer test account. Dev commands inflate these numbers, so the
    # delver stays off every ranking. The save itself is left alone.
    HIDDEN_DISCORD_IDS = [701_432_383_160_975_380].freeze

    module_function

    def normalize_stat(stat)
      STATS.key?(stat.to_s) ? stat.to_s : DEFAULT_STAT
    end

    def hidden_from_leaderboard?(player)
      return false unless player

      id = player.respond_to?(:discord_id) ? player.discord_id : player
      HIDDEN_DISCORD_IDS.include?(id.to_i) ||
        (defined?(Engine::Dev) && Engine::Dev.owner?(id))
    end

    def ranked(stat)
      spec = STATS.fetch(normalize_stat(stat))
      Player.exclude(character_name: nil).all
            .reject { |p| hidden_from_leaderboard?(p) }
            .map { |p| { player: p, value: spec[:value].call(p) } }
            .sort_by { |row| [-row[:value], row[:player].character_name.downcase] }
    end

    def leaderboard(stat, limit: 10)
      ranked(stat).first(limit)
    end

    def rank_of(player, stat)
      index = ranked(stat).index { |row| row[:player].discord_id == player.discord_id }
      index && index + 1
    end

    def format_value(stat, value)
      STATS.fetch(normalize_stat(stat))[:format].call(value)
    end
  end
end
