# frozen_string_literal: true

require_relative 'threat_calculator'
require_relative 'tower'
require_relative 'boss_fights'

module Engine
  # Rare hallway bosses. They do not hold a gate and do not open stairs.
  # Lingering Sin is an echo of the fused relic, after that story is done.
  # Syn comes herself from cycle 5, once she is actually in the tower.
  module RoamingBosses
    LINGERING_CHANCE = 0.05
    SYN_CHANCE = 0.04
    SYN_CYCLE = 5
    SYN_SATISFY_EXTRA = 2
    SYN_FLEE_CAP = 8
    LINGERING_FLEE_CAP = 25

    module_function

    def maybe_start!(player)
      return nil unless player
      return start_syn!(player) if syn_eligible?(player) && rand < SYN_CHANCE
      return start_lingering!(player) if lingering_eligible?(player) && rand < LINGERING_CHANCE
      if defined?(Engine::SinQuest) && (sin = Engine::SinQuest.maybe_roam!(player))
        return sin
      end

      nil
    end

    def lingering_eligible?(player)
      defined?(Engine::SaintQuest) && player.tracker('saint_quest_done').positive?
    end

    def syn_eligible?(player)
      return false if player.current_cycle.to_i < SYN_CYCLE
      return false if defined?(Engine::SaintQuest) && Engine::SaintQuest.syn_gone?(player)

      true
    end

    def roaming?(encounter)
      enc = encounter.is_a?(Hash) ? encounter : encounter.to_h
      enc[:roaming] || enc['roaming']
    end

    def note_clear!(player, encounter, satisfied: false)
      player.bump_tracker!('roaming_bosses_cleared')
      player.bump_tracker!('roaming_bosses_satisfied') if satisfied
      name = (encounter[:name] || encounter['name']).to_s
      player.bump_tracker!('lingering_sin_clears') if name == 'Lingering Sin'
      player.bump_tracker!('syn_roaming_clears') if name == 'Syn'
    end

    def flee_cap(encounter)
      name = (encounter[:name] || encounter['name']).to_s
      return SYN_FLEE_CAP if name == 'Syn'
      return LINGERING_FLEE_CAP if name == 'Lingering Sin'

      nil
    end

    def satisfy_needed(player, encounter)
      needed = CombatEngine.boss_satisfy_needed(player)
      needed += SYN_SATISFY_EXTRA if (encounter[:name] || encounter['name']).to_s == 'Syn'
      needed
    end

    def reward_lp(player, encounter)
      name = (encounter[:name] || encounter['name']).to_s
      base = name == 'Syn' ? 180 : 90
      (base * player.lp_cycle_multiplier * [player.current_floor.to_i, 1].max / 10.0).round
    end

    def start_lingering!(player)
      relic = BossFights::RELICS['drowned_sin']
      host = host_for(player)
      threat = ThreatCalculator.monster_modifiers(player)
      cycle = player.cycle_multiplier
      level_hp = Tower.delver_hp_mult(player.level)
      strength = [((host[:strength] * relic[:strength_mult]) * threat.stat_mult * cycle).round, 1].max
      agility = [((host[:agility] * relic[:agility_mult]) * threat.stat_mult * cycle).round, 1].max
      hp = [((host[:hp] * relic[:hp_mult]) * threat.stat_mult * cycle * level_hp).round, 20].max
      lust_damage = [((host[:lust_damage] * relic[:lust_mult]) * threat.lust_mult * cycle).round, 1].max

      encounter = CombatEngine::Encounter.new(
        name: 'Lingering Sin',
        type: relic[:type],
        type_name: 'Roaming · Eldritch',
        color: relic[:color],
        strength: strength,
        agility: agility,
        lust_damage: lust_damage,
        hp: hp,
        max_hp: hp,
        special: relic[:special],
        is_boss: true
      )
      finish_start!(player, encounter, lingering_intro(player, encounter, threat, cycle))
    end

    def start_syn!(player)
      threat = ThreatCalculator.monster_modifiers(player)
      cycle = player.cycle_multiplier
      level_hp = Tower.delver_hp_mult(player.level)

      # Super-Eros baseline, then raised to the delver who has not struggled.
      strength = [(52 * threat.stat_mult * cycle).round, 1].max
      agility = [(40 * threat.stat_mult * cycle).round, 1].max
      hp = [(380 * threat.stat_mult * cycle * level_hp).round, 40].max
      lust_damage = [(32 * threat.lust_mult * cycle).round, 1].max

      hit = estimated_player_hit(player, agility)
      hp = [hp, (hit * 16)].max
      # High enough that a stacked delver's dodge sits near the floor.
      agility = [agility, (player.effective_agility * 2.05).round].max
      aimed = threatening_lust(player)
      lust_damage = [[lust_damage, aimed].max, (aimed * 1.15).round].min
      strength = [strength, (player.effective_strength * 0.55).round].max

      encounter = CombatEngine::Encounter.new(
        name: 'Syn',
        type: 'fae',
        type_name: 'Roaming · Syn',
        color: 0x6b3fa0,
        strength: strength,
        agility: agility,
        lust_damage: lust_damage,
        hp: hp,
        max_hp: hp,
        special: 'parlour_ruin',
        is_boss: true
      )
      finish_start!(player, encounter, syn_intro(player, encounter, threat, cycle))
    end

    def host_for(player)
      floor = player.current_floor.to_i
      section_end = ((floor - 1) / 5 + 1) * 5
      BossFights::BOSSES[section_end] || BossFights::BOSSES[Tower::FINAL_BOSS_FLOOR]
    end

    def estimated_player_hit(player, monster_agi)
      strike = CombatEngine.strike_power(player.effective_strength)
      cut = [monster_agi.to_f / 2.0, strike * CombatEngine::AGI_CUT_CAP].min
      [(strike - cut).round, 1].max
    end

    # High RES still eats the lust floor. Aim for a hit that climaxes a
    # fresh bar in about three turns, so a stacked delver still feels her.
    def threatening_lust(player)
      res = player.effective_resistance.to_i
      sub = player.submission.to_i
      sub_mult = if sub.negative?
                   1.0 + (sub * (0.15 / 3.0))
                 elsif sub.positive?
                   1.0 + (sub * (0.25 / 3.0))
                 else
                   1.0
                 end
      sub_mult = sub_mult.clamp(0.75, 1.45)
      target_hit = 32
      floor_raw = (target_hit / (CombatEngine::LUST_HIT_FLOOR * sub_mult)).ceil
      factor = 100.0 / (100 + (res * 3.5))
      soft_raw = (target_hit / [factor * sub_mult, 0.01].max).ceil
      [floor_raw, soft_raw].min
    end

    def finish_start!(player, encounter, message)
      Engine::HardMode.scale_encounter!(player, encounter) if defined?(Engine::HardMode)
      snapshot = CombatEngine.encounter_snapshot(encounter)
      snapshot[:roaming] = true
      snapshot[:is_boss] = true
      player.store_encounter!(snapshot)
      start_lines = player.apply_combat_start_effects!(encounter.type)
      if (stance = CombatEngine.stance_start_line(player))
        start_lines << stance
      end
      message = "#{message}\n#{start_lines.join("\n")}" if start_lines.any?
      { ok: true, encounter: snapshot, message: message, is_boss: true, roaming: true }
    end

    def lingering_intro(player, encounter, threat, cycle)
      cycle_note = player.current_cycle.to_i > 1 ? " · Cycle #{player.current_cycle} ×#{cycle.round(2)}" : ''
      <<~MSG.strip
        **Floor #{player.current_floor}** — the water remembers a shape.

        You encounter **Lingering Sin** _(Roaming · Eldritch)_!
        _What the tank could not keep still walks the hall: platinum hair ruined into ash-grey bangs, horns through a smudged tiara, violet eyes burning red, white tentacles and an inked needle arriving together. She is not the relic in the glass. She is what the glass left behind._

        This foe is a roaming boss. Beat or satisfy her and the hall opens again — the floor does not.
        _(Threat #{threat.category.to_s.upcase} — ×#{threat.stat_mult} power · ×#{threat.lust_mult} lust#{cycle_note})_
        HP #{encounter.hp}/#{encounter.max_hp} · STR #{encounter.strength} · AGI #{encounter.agility} · Lust hit #{encounter.lust_damage}
      MSG
    end

    def syn_intro(player, encounter, threat, cycle)
      cycle_note = player.current_cycle.to_i > 1 ? " · Cycle #{player.current_cycle} ×#{cycle.round(2)}" : ''
      <<~MSG.strip
        **Floor #{player.current_floor}** — the parlour has come downstairs.

        You encounter **Syn** _(Roaming · Syn)_!
        _She looks at you the way she looks at a curse that has gotten comfortable. Waist-length platinum hair, violet eyes, smoked-glass wings, needle already in her fingers. "You've gone long enough without falling," she says. "I came to ruin you myself."_

        This fight is not a courtesy. Fleeing her is a rumour. Beat or satisfy her and the hall opens again — the floor does not.
        _(Threat #{threat.category.to_s.upcase} — ×#{threat.stat_mult} power · ×#{threat.lust_mult} lust#{cycle_note})_
        HP #{encounter.hp}/#{encounter.max_hp} · STR #{encounter.strength} · AGI #{encounter.agility} · Lust hit #{encounter.lust_damage}
      MSG
    end
  end
end
