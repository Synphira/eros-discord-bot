# frozen_string_literal: true

module Engine
  # Optional climb rules. Unlocked on floor 1 after a cycle has been beaten.
  # Double LP is the bait. Caps, fights, traps, and Submit are the price.
  module HardMode
    PREF_KEY = 'hard_mode'
    LP_MULT = 2.0
    STR_CAP = 36
    AGI_CAP = 24
    RES_CAP = 32
    DEFIANCE_CAP = 130
    HALL_HITS = 12
    BOSS_HITS = 18
    HALL_LUST_HIT = 28
    BOSS_LUST_HIT = 36
    HALL_FLEE_CAP = 35
    BOSS_FLEE_CAP = 18
    TRAP_AVOID_CAP = 0.30
    SUBMIT_SATISFY_MULT = 0.45
    CURSE_BONUS = 0.15

    module_function

    def active?(player)
      return false unless player
      return false unless beaten_cycle?(player)

      prefs = player.respond_to?(:preferences) && player.preferences.is_a?(Hash) ? player.preferences : {}
      prefs[PREF_KEY] == true || prefs[PREF_KEY].to_s == 'true'
    end

    def unlocked?(player)
      player.current_floor.to_i == 1 && beaten_cycle?(player)
    end

    def beaten_cycle?(player)
      player.tracker('cycles_completed').to_i >= 1 || player.current_cycle.to_i > 1
    end

    def can_toggle?(player)
      player.current_floor.to_i == 1 && beaten_cycle?(player) &&
        !player.in_combat && !player.active_event? && player.encounter_data.nil?
    end

    def set!(player, enabled)
      return { ok: false, message: toggle_block_reason(player) } unless can_toggle?(player)

      saved = player.preferences.is_a?(Hash) ? player.preferences.dup : {}
      saved[PREF_KEY] = enabled ? true : false
      player.update(preferences: saved)
      player.clamp_defiance! if enabled
      {
        ok: true,
        enabled: enabled,
        message: enabled ? on_notice : off_notice
      }
    end

    def toggle_block_reason(player)
      unless beaten_cycle?(player)
        return 'Hard Mode opens after you have beaten at least one cycle.'
      end
      unless player.current_floor.to_i == 1
        return 'Hard Mode can only be switched on floor 1.'
      end
      if player.in_combat || player.active_event? || player.encounter_data
        return 'Finish the current fight or room before changing Hard Mode.'
      end

      'Hard Mode cannot be changed right now.'
    end

    def on_notice
      '_Hard Mode is on. LP gains are doubled. STR, AGI, RES, and max Defiance are capped. ' \
        'Every fight is tuned to those caps. Traps and Submit are worse. Gear, conditions, and curses matter._'
    end

    def off_notice
      '_Hard Mode is off. The tower returns to its usual numbers._'
    end

    def status_line(player)
      return nil unless active?(player)

      "**Hard Mode** — LP ×#{LP_MULT.to_i} · STR cap #{STR_CAP} · AGI cap #{AGI_CAP} · " \
        "RES cap #{RES_CAP} · Defiance cap #{DEFIANCE_CAP}"
    end

    def cap_stat(player, stat, value)
      return value unless active?(player)

      cap = { strength: STR_CAP, agility: AGI_CAP, resistance: RES_CAP }[stat.to_sym]
      cap ? [value.to_i, cap].min : value
    end

    def cap_defiance(player, value)
      return value unless active?(player)

      [value.to_i, DEFIANCE_CAP].min
    end

    def lp_gain(player, amount)
      return amount unless active?(player) && amount.to_i.positive?

      (amount.to_f * LP_MULT).round
    end

    def trap_avoid(player, chance)
      return chance unless active?(player)

      [(chance.to_f * 0.5), TRAP_AVOID_CAP].min
    end

    def event_escape(player, chance)
      return chance unless active?(player)

      (chance.to_f * 0.5).clamp(0.03, 0.20)
    end

    def trap_lust(player, amount)
      return amount unless active?(player)

      [(amount.to_f * 1.5).round, amount.to_i + 1].max
    end

    def submit_lust(player, amount)
      return amount unless active?(player)

      [(amount.to_f * 2.0).round, 1].max
    end

    def satisfy_chance(player, chance)
      return chance unless active?(player)

      (chance.to_f * SUBMIT_SATISFY_MULT).clamp(0.02, 0.35)
    end

    def boss_satisfy_needed(player, needed)
      active?(player) ? needed.to_i + 2 : needed.to_i
    end

    def curse_chance(player, chance)
      return chance unless active?(player)

      [chance.to_f + CURSE_BONUS, 0.95].min
    end

    def flee_cap(player, encounter)
      return nil unless active?(player)

      boss = encounter[:is_boss] || encounter['is_boss']
      boss ? BOSS_FLEE_CAP : HALL_FLEE_CAP
    end

    def scale_encounter!(player, encounter)
      return encounter unless active?(player)
      return encounter if wrath_locked?(player, encounter)

      boss = encounter[:is_boss] || encounter['is_boss']
      hits = boss ? BOSS_HITS : HALL_HITS
      lust_target = boss ? BOSS_LUST_HIT : HALL_LUST_HIT
      agility = encounter[:agility] || encounter['agility']
      scaled_agi = [agility.to_i, (player.effective_agility * (boss ? 2.2 : 2.0)).round].max
      hit = estimated_hit(player, scaled_agi)
      # Retune to the capped sheet. Keeping leftover cycle HP or lust would
      # turn deep climbs into unwinnable attrition once damage is capped.
      hp = [hit * hits, 8].max.to_i
      lust = threatening_lust(player, lust_target).to_i

      write_stat(encounter, :agility, scaled_agi)
      write_stat(encounter, :hp, hp)
      write_stat(encounter, :max_hp, hp)
      write_stat(encounter, :lust_damage, lust)
      encounter
    end

    def wrath_locked?(player, encounter)
      return false unless defined?(Engine::SaintQuest) && Engine::SaintQuest.eros_wrath?(player)

      name = encounter[:name] || encounter['name']
      defined?(Engine::BossFights) && Engine::BossFights.canonical_name(name) == 'Eros'
    end

    def estimated_hit(player, monster_agi)
      strike = CombatEngine.strike_power(player.effective_strength)
      cut = [monster_agi.to_f / 2.0, strike * CombatEngine::AGI_CUT_CAP].min
      base = [(strike - cut).round, 1].max
      base + player.equipment_effect_sum('damage').round
    end

    def threatening_lust(player, target_hit)
      res = player.effective_resistance.to_i
      factor = 100.0 / (100 + (res * 3.5))
      floor_raw = (target_hit / CombatEngine::LUST_HIT_FLOOR).ceil
      soft_raw = (target_hit / [factor, 0.01].max).ceil
      [floor_raw, soft_raw].min
    end

    def write_stat(encounter, key, value)
      if encounter.is_a?(Hash)
        encounter[key] = value
        encounter[key.to_s] = value if encounter.key?(key.to_s)
      elsif encounter.respond_to?("#{key}=")
        encounter.public_send("#{key}=", value)
      end
    end
  end
end
