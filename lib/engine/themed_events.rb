# frozen_string_literal: true

require_relative 'event_packs/themed_timed'
require_relative 'event_packs/themed_immediate'
require_relative 'event_packs/themed_traps'

module Engine
  # Data-driven timed, immediate, and trap rooms that fill the gaps
  # left by the older catalog: every content toggle gets one of each
  # play style, unless that style already exists for the toggle.
  module ThemedEvents
    TIMED = EventPacks::THEMED_TIMED
    IMMEDIATE = EventPacks::THEMED_IMMEDIATE
    TRAPS = EventPacks::THEMED_TRAPS

    TIMED_KEYS = TIMED.keys.freeze
    IMMEDIATE_KEYS = IMMEDIATE.keys.freeze
    KEYS = (TIMED_KEYS + IMMEDIATE_KEYS).freeze
    TAGS = TIMED.merge(IMMEDIATE).transform_values { |spec| spec[:tag] }.freeze

    SEASON_FOR_TAG = {
      'halloween_scares' => :halloween,
      'feast_excess' => :thanksgiving,
      'naughty_list' => :christmas,
      'resolutions' => :new_year,
      'heartbreak' => :valentines,
      'parade_filth' => :mardi_gras,
      'spring_rut' => :easter,
      'cruel_pranks' => :april_fools,
      'maypole_bind' => :may_day,
      'fairy_rings' => :midsummer,
      'pride_excess' => :pride
    }.freeze

    module_function

    def event?(key)
      KEYS.include?(key.to_s)
    end

    def timed?(key)
      TIMED.key?(key.to_s)
    end

    def immediate?(key)
      IMMEDIATE.key?(key.to_s)
    end

    def spec(key)
      TIMED[key.to_s] || IMMEDIATE[key.to_s]
    end

    def trap_for(name)
      TRAPS.find { |trap| trap[:name].to_s == name.to_s }
    end

    def season_for(spec)
      spec[:season] || SEASON_FOR_TAG[spec[:tag].to_s]
    end

    def season_open?(spec)
      season = season_for(spec)
      season.nil? || Engine::Seasons.active?(season)
    end

    def available?(player, key)
      data = spec(key) or return false
      return false unless season_open?(data)

      parts = player.body_parts_list.map(&:to_s)
      if data[:requires_any]
        return false if (Array(data[:requires_any]).map(&:to_s) & parts).empty?
      end
      return false if data[:requires] && !parts.include?(data[:requires].to_s)

      true
    end

    def trap_available?(player, trap)
      return false unless season_open?(trap)
      return false if trap[:tag] && player && !Engine::ContentOptions.enabled?(player, trap[:tag])

      parts = player ? player.body_parts_list.map(&:to_s) : []
      if trap[:requires_any] && player
        return false if (Array(trap[:requires_any]).map(&:to_s) & parts).empty?
      end
      return false if trap[:requires] && player && !parts.include?(trap[:requires].to_s)

      true
    end

    def duration(key)
      (TIMED.dig(key.to_s, :duration) || 3).to_i
    end

    def meta(key)
      data = spec(key) or return nil

      { name: data[:name], blurb: data[:blurb], description: data[:description] }
    end

    def turn!(player, key, turn, log)
      data = TIMED[key.to_s] or return
      step = Array(data[:turns])[turn.to_i - 1] || Array(data[:turns]).last
      return unless step

      log << { scene: step[:scene] }
      parts = Engine::ChastitySystem.scene_parts(player)
      Hash(step[:parts]).each do |part, line|
        log << { scene: line } if parts.include?(part.to_s)
      end
      player.gain_lust!(step[:lust].to_i)
      log << "Lust now `#{player.lust}`."
    end

    def complete!(player, key, level, log)
      data = TIMED[key.to_s] or return
      finish = data[:complete] || {}
      Array(data[:tracker]).each { |tracker| player.bump_tracker!(tracker) }
      gain = finish[:lp].to_i
      gain += level.to_i / 3 if finish[:lp_floor]
      gain = Engine::TransformationSystem.tagged_event_lp(player, data[:tag], gain)
      if gain.positive?
        player.gain_lp!(gain)
        log << "You endured it to the end. **+#{gain} LP**."
      end
      apply_theme_specials!(player, data, log)
      apply_condition!(player, finish[:condition], log) unless special_condition?(data)
      log << finish[:log] if finish[:log]
    end

    def immediate!(player, key, level, log)
      data = IMMEDIATE[key.to_s] or return
      Array(data[:scenes]).each { |scene| log << { scene: scene } }
      parts = Engine::ChastitySystem.scene_parts(player)
      Hash(data[:parts]).each do |part, line|
        log << { scene: line } if parts.include?(part.to_s)
      end
      Array(data[:tracker]).each { |tracker| player.bump_tracker!(tracker) }
      lp = data[:lp].to_i
      lp += level.to_i / 3 if data[:lp_floor]
      lp = Engine::TransformationSystem.tagged_event_lp(player, data[:tag], lp)
      player.gain_lp!(lp) if lp.positive?
      lust = data[:lust].to_i
      player.gain_lust!(lust) if lust.positive?
      bits = []
      bits << "**+#{lp} LP**" if lp.positive?
      bits << "lust **+#{lust}** (now #{player.lust})" if lust.positive?
      log << bits.join(' · ') unless bits.empty?
      apply_theme_specials!(player, data, log)
      apply_condition!(player, data[:condition], log) unless special_condition?(data)
    end

    def apply_trap!(player, trap)
      data = trap_for(trap[:name]) || trap
      lines = Array(data[:scenes]).dup
      parts = Engine::ChastitySystem.scene_parts(player)
      Hash(data[:parts]).each do |part, line|
        lines << line if parts.include?(part.to_s)
      end
      Array(data[:tracker]).each { |tracker| player.bump_tracker!(tracker) }
      lust = (data[:lust] || trap[:value]).to_i
      lust = Engine::Exploration.trap_lust_amount(player, lust) if lust.positive?
      player.gain_lust!(lust) if lust.positive?
      apply_theme_specials!(player, data, lines)
      apply_condition!(player, data[:condition], lines) unless special_condition?(data)
      lines << "Lust **+#{lust}** (now #{player.lust})." if lust.positive?
      Engine::Exploration.trap_finish_lust!(player, lines)
    end

    def special_condition?(data)
      %w[futanari gender_bending].include?(data[:tag].to_s)
    end

    def apply_theme_specials!(player, data, log)
      case data[:tag].to_s
      when 'futanari' then Engine::FetishEvents.futa!(player, log)
      when 'gender_bending' then Engine::FetishEvents.gender_swap!(player, log)
      when 'corruption' then Engine::Corruption.add!(player, 10, log)
      when 'monster_transformation' then Engine::FetishEvents.monster_form!(player, log)
      end
    end

    def apply_condition!(player, cond, log)
      return unless cond

      summary = Engine::FetishEvents.describe_effects(cond[:effects])
      player.add_condition!(cond[:key], name: cond[:name], floors: cond[:floors],
                                       effects: cond[:effects], summary: summary)
      log << "**Condition — #{cond[:name]}** _(#{cond[:floors]} floors)_: #{summary}"
    end
  end
end
