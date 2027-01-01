# frozen_string_literal: true

require_relative 'threat_calculator'
require_relative 'monster_types'
require_relative 'monster_scenes'
require_relative 'curse_catalog'
require_relative 'boss_fights'
require_relative 'exploration'
require_relative 'roaming_bosses'
require_relative 'minibosses'

module Engine
  class CombatEngine
    VICTORY_LP = 15
    HUMAN_LP_MULT = 1.5
    HUMAN_LP_LOSS = 0.2
    BOSS_SATISFY_NEEDED = 3
    BOSS_SATISFY_LP_MULT = 1.75

    # Bosses demand one extra successful submit every two cycles.
    def self.boss_satisfy_needed(player)
      needed = BOSS_SATISFY_NEEDED + ((player.current_cycle.to_i - 1) / 2)
      defined?(Engine::HardMode) ? Engine::HardMode.boss_satisfy_needed(player, needed) : needed
    end
    PHASE_ACTIONS = %i[resist give_in].freeze
    PHASE_RESIST_COST = 0.1
    PHASE_RESIST_DAMAGE = 0.15
    PHASE_RAGE_MULT = 1.2
    PHASE_GIVE_LUST = 20
    PHASE_GIVE_LP = 10
    PHASE_GIVE_HEAL = 0.1

    # Curses no longer wait for a defeat. The tower brands you for cumming
    # in combat, for satisfying a monster, and sometimes just for winning.
    # Each extra cycle adds +5% to every roll (see curse_chance).
    CURSE_CHANCE_ORGASM = 0.35
    CURSE_CHANCE_SATISFIED = 0.30
    CURSE_CHANCE_VICTORY = 0.10
    CURSE_CHANCE_ELITE_VICTORY = 0.25
    CURSE_CHANCE_BOSS = 0.40
    CURSE_CHANCE_PER_CYCLE = 0.05
    CURSE_CHANCE_CAP = 0.85

    # Fight damage: diminishing softcap plus a linear floor so deep-cycle
    # AGI (which also scales with cycle) cannot erase high STR entirely.
    # strike = softcap(STR) + LINEAR_STR_SHARE * STR; AGI cuts at most 45%.
    STR_SOFT = 90.0
    LINEAR_STR_SHARE = 0.5
    AGI_CUT_CAP = 0.45
    # Resistance never blunts a lust hit below this fraction of raw lust_damage.
    LUST_HIT_FLOOR = 0.22

    Encounter = Struct.new(
      :name, :type, :type_name, :color, :strength, :agility, :lust_damage, :hp, :max_hp,
      :special, :enraged, :is_boss, :elite, :relic, :roaming, :gender,
      :phase, :satisfaction, :negation_used, :pliant, :tangled, :gaze_averted, :base_name,
      :miniboss, :miniboss_key, :satisfy_mod, :no_satisfy, :dodge, :heal,
      :hits_needed, :opening, :hits_landed, :submits, :court, :partners,
      :practice,
      keyword_init: true
    )

    def self.encounter_value(enc, key)
      return nil if enc.nil?
      return enc[key] || enc[key.to_s] if enc.is_a?(Hash)
      return enc[key] if enc.respond_to?(:members) && enc.members.include?(key.to_sym)
      return enc[key] if enc.respond_to?(:[]) && !enc.is_a?(Struct)

      nil
    rescue NameError
      nil
    end

    def self.start_encounter(player, monster: nil, intro_stats: false)
      new(player).start_encounter(monster: monster, intro_stats: intro_stats)
    end

    def self.monster_status_line(encounter)
      snap = encounter.is_a?(Hash) ? encounter : (encounter.respond_to?(:to_h) ? encounter.to_h : {})
      name = encounter_value(snap, :name) || 'Foe'
      type_name = encounter_value(snap, :type_name) || 'Monster'
      if Engine::Minibosses.court?(snap)
        "**#{name}** _(#{type_name})_ — #{Engine::Minibosses.court_status_line(snap)}"
      else
        hp = encounter_value(snap, :hp)
        max_hp = encounter_value(snap, :max_hp)
        strength = encounter_value(snap, :strength)
        agility = encounter_value(snap, :agility)
        lust = encounter_value(snap, :lust_damage)
        "**#{name}** _(#{type_name})_ — HP `#{hp}/#{max_hp}` · STR `#{strength}` · AGI `#{agility}` · Lust hit `#{lust}`"
      end
    end

    def self.act!(player, action, encounter)
      new(player).act!(action, encounter)
    end

    # Public helpers for boss intros and the balance:combat rake.
    def self.stance_start_line(player)
      new(player).send(:submission_stance_line)
    end

    def self.softcap_strength(str)
      str = str.to_f
      return 0.0 if str <= 0

      STR_SOFT * (1.0 - (1.0 / (1.0 + (str / STR_SOFT))))
    end

    def self.strike_power(str)
      str = str.to_f
      return 0.0 if str <= 0

      softcap_strength(str) + (LINEAR_STR_SHARE * str)
    end

    def self.submission_lust_mult(player)
      new(player).send(:submission_lust_mult)
    end

    def self.encounter_snapshot(encounter)
      h = encounter.is_a?(Hash) ? encounter : encounter.to_h
      {
        name: h[:name] || h['name'],
        type: h[:type] || h['type'],
        type_name: h[:type_name] || h['type_name'],
        color: h[:color] || h['color'],
        strength: (h[:strength] || h['strength']).to_i,
        agility: (h[:agility] || h['agility']).to_i,
        lust_damage: (h[:lust_damage] || h['lust_damage']).to_i,
        hp: (h[:hp] || h['hp']).to_i,
        max_hp: (h[:max_hp] || h['max_hp'] || h[:hp] || h['hp']).to_i,
        special: h[:special] || h['special'],
        enraged: h[:enraged] || h['enraged'],
        is_boss: h[:is_boss] || h['is_boss'],
        elite: h[:elite] || h['elite'],
        relic: h[:relic] || h['relic'],
        roaming: h[:roaming] || h['roaming'],
        gender: h[:gender] || h['gender'],
        phase: h[:phase] || h['phase'],
        satisfaction: (encounter_value(encounter, :satisfaction) || h[:satisfaction] || h['satisfaction']).to_i,
        negation_used: encounter_value(encounter, :negation_used) || h[:negation_used] || h['negation_used'],
        pliant: (encounter_value(encounter, :pliant) || h[:pliant] || h['pliant']).to_f,
        tangled: h[:tangled] || h['tangled'],
        gaze_averted: h[:gaze_averted] || h['gaze_averted'],
        base_name: h[:base_name] || h['base_name'],
        miniboss: h[:miniboss] || h['miniboss'],
        miniboss_key: h[:miniboss_key] || h['miniboss_key'],
        satisfy_mod: (h[:satisfy_mod] || h['satisfy_mod']).to_f,
        no_satisfy: h[:no_satisfy] || h['no_satisfy'],
        dodge: (h[:dodge] || h['dodge']).to_f,
        heal: (h[:heal] || h['heal']).to_f,
        hits_needed: (h[:hits_needed] || h['hits_needed']).to_i,
        opening: h[:opening] || h['opening'],
        hits_landed: (h[:hits_landed] || h['hits_landed']).to_i,
        submits: (h[:submits] || h['submits']).to_i,
        court: h[:court] || h['court'],
        partners: h[:partners] || h['partners'],
        practice: h[:practice] || h['practice']
      }
    end

    def initialize(player)
      @player = player
    end

    def start_encounter(monster: nil, intro_stats: false)
      template = monster || Exploration.generate_monster(@player.current_floor, player: @player)
      type = (template[:type] || 'beast').to_s
      info = MonsterTypes.fetch(type) || MonsterTypes.fetch(:beast)
      hp = (template[:hp] || template[:max_hp] || (20 + @player.current_floor * 5)).to_i
      max_hp = (template[:max_hp] || hp).to_i
      encounter = Encounter.new(
        name: template[:name],
        type: type,
        type_name: template[:type_name] || info[:name],
        color: template[:color] || info[:color],
        strength: template[:strength].to_i,
        agility: template[:agility].to_i,
        lust_damage: template[:lust_damage].to_i,
        hp: hp,
        max_hp: max_hp,
        elite: template[:elite],
        is_boss: template[:is_boss] || template['is_boss'],
        relic: template[:relic] || template['relic'],
        roaming: template[:roaming] || template['roaming'],
        practice: template[:practice] || template['practice'],
        gender: template[:gender] || template['gender'],
        miniboss: template[:miniboss] || template['miniboss'],
        miniboss_key: template[:miniboss_key] || template['miniboss_key'],
        satisfy_mod: template[:satisfy_mod] || template['satisfy_mod'],
        no_satisfy: template[:no_satisfy] || template['no_satisfy'],
        dodge: template[:dodge] || template['dodge'],
        heal: template[:heal] || template['heal'],
        hits_needed: template[:hits_needed] || template['hits_needed'],
        opening: template[:opening] || template['opening'],
        hits_landed: template[:hits_landed] || template['hits_landed'],
        submits: template[:submits] || template['submits'],
        court: template[:court] || template['court'],
        partners: template[:partners] || template['partners']
      )
      Engine::HardMode.scale_encounter!(@player, encounter) if defined?(Engine::HardMode)
      if template[:miniboss] || template['miniboss']
        encounter.hp = template[:hp].to_i
        encounter.max_hp = template[:max_hp].to_i
        encounter.partners = template[:partners] || template['partners'] if template[:court] || template['court']
      end

      snapshot = self.class.encounter_snapshot(encounter)
      snapshot[:base_name] = template[:base_name] || template['base_name']
      snapshot[:tangled] = true if template[:tangled] || template['tangled']
      snapshot[:gaze_averted] = true if template[:gaze_averted] || template['gaze_averted']
      if template[:miniboss] || template['miniboss']
        snapshot.merge!(self.class.encounter_snapshot(template).slice(
          :miniboss, :miniboss_key, :satisfy_mod, :no_satisfy, :dodge, :heal,
          :hits_needed, :opening, :hits_landed, :submits, :court, :partners, :gender
        ))
        Engine::Minibosses.sync_court!(snapshot) if snapshot[:court]
      end
      start_lines = @player.apply_combat_start_effects!(type)
      if (stance = submission_stance_line)
        start_lines << stance
      end
      Engine::TransformationSystem.combat_start!(@player, snapshot, start_lines)
      Engine::Admirers.intervene_start!(@player, snapshot, start_lines)
      if @player.tracker('bottled_ceremony').positive?
        @player.bump_tracker!('bottled_ceremony', -1)
        snapshot[:pliant] = snapshot[:pliant].to_f + 0.25
        start_lines << '🍵 _You unstopper the **Bottled Ceremony** and offer the tea first, like a good ' \
                       'guest. The foe drinks — and the heat that was meant for you spreads through ' \
                       'them instead, leaving them pliant and far easier to satisfy._'
      end
      encounter.agility = snapshot[:agility]
      encounter.strength = snapshot[:strength]
      encounter.lust_damage = snapshot[:lust_damage]
      encounter.pliant = snapshot[:pliant]
      @player.store_encounter!(snapshot)
      message = build_start_message(encounter, monster_stats: !intro_stats)
      if snapshot[:tangled]
        message += "\n\n_Strings rain down from the dark above her and settle around your wrists and " \
                   'ankles — the Marionette Mistress\'s opening courtesy. Your first move will be spent ' \
                   'sawing yourself free._'
      end
      message += "\n\n#{start_lines.join("\n")}" if start_lines.any?
      {
        ok: true,
        encounter: encounter,
        message: message
      }
    end

    def act!(action, encounter)
      enc = normalize(encounter)
      unless @player.in_combat || @player.encounter_data
        return { ok: false, error: :not_in_combat, log: ['You are not in combat.'] }
      end
      @player.update(in_combat: true) unless @player.in_combat
      log = []
      @climaxed_this_turn = false
      @phylactery_held = false
      @purity_held = false

      if action.to_sym == :flee
        @player.bump_tracker!('flee_attempts')
        @player.bump_tracker!('run_flee_attempts')
      end

      if Engine::Minibosses.court?(enc)
        return act_court!(action, enc, log)
      end

      is_boss = enc[:is_boss]

      phase_choice = PHASE_ACTIONS.include?(action.to_sym)
      if enc[:phase] == 'pending' && !phase_choice
        return { ok: false, error: :phase, phase: phase_labels(enc), encounter: enc,
                 log: ["#{foe_name(enc, 'The')} is waiting for your answer. Choose one of the two options."] }
      end
      if phase_choice && enc[:phase] != 'pending'
        return { ok: false, error: :no_phase, log: ['There is nothing to answer right now.'] }
      end

      if is_boss && !phase_choice
        special_result = Engine::BossFights.apply_boss_special(@player, enc, action, log)
        if special_result == :blocked
          action = :blocked
        end
      end

      if enc[:tangled] && %i[fight submit].include?(action.to_sym)
        # The Marionette Mistress's strings eat your first real move:
        # you spend it sawing free while she takes her turn.
        enc[:tangled] = false
        log << { scene: 'The strings sing tight and puppet your limbs into a little bow you did not ' \
                        'agree to. You spend your move sawing at silk-strong cords with everything you ' \
                        'have, and come free snapping and furious — while she arranges the stage.' }
      else
      case action.to_sym
      when :fight
        broken = apply_fight!(enc, log)
        return finish_broken!(enc, log) if broken == true
        return start_phase!(enc, log) if phase_ready?(enc)
      when :resist, :give_in
        outcome = apply_phase!(enc, log, action.to_sym)
        return finish_broken!(enc, log) if outcome == :broken
        return finish_victory!(enc, log, satisfied: true) if outcome == :satisfied
      when :flee
        flee_result = apply_flee!(enc, log)
        return finish_flee!(enc, log) if flee_result == :fled
      when :submit
        outcome = apply_submit!(enc, log)
        return finish_broken!(enc, log) if outcome == :broken
        if outcome == :satisfied
          return finish_victory!(enc, log, satisfied: true) if is_boss

          return finish_satisfied!(enc, log)
        end
      when :blocked
      else
        return { ok: false, error: :unknown_action, log: ['Unknown action.'] }
      end
      end

      return finish_victory!(enc, log) if enc[:hp] <= 0

      broken = apply_monster_turn!(enc, log, action.to_sym)
      return finish_broken!(enc, log) if broken
      return finish_victory!(enc, log) if enc[:hp] <= 0

      @player.check_mimic_violations!(log)
      broken = climax_from_mimics?(enc, log)
      return finish_broken!(enc, log) if broken
    
      if @player.defiance <= 0
        if immortal_vs?(enc[:type])
          @player.update(defiance: 1)
          log << 'A curse keeps you conscious — you cannot be finished by this foe (defiance holds at **1**).'
        elsif !spared_by_phylactery?(log)
          return finish_defeat!(enc, log)
        end
      end
    
      @player.store_encounter!(enc)
      { ok: true, ongoing: true, encounter: enc, log: log }
    end

    def act_court!(action, enc, log)
      Engine::Minibosses.sync_court!(enc)
      who, verb = Engine::Minibosses.court_action(action)
      verb = action.to_sym if who.nil?

      if verb == :flee
        flee_result = apply_flee!(enc, log)
        return finish_flee!(enc, log) if flee_result == :fled
      elsif %i[fight submit].include?(verb)
        unless who
          return { ok: false, error: :court_target, encounter: enc,
                   log: ['Both of them are in this fight. Choose Titania or Oberon.'] }
        end
        unless Engine::Minibosses.overlay_partner!(enc, who)
          Engine::Minibosses.sync_court!(enc)
          return { ok: false, error: :court_target, encounter: enc,
                   log: ["#{who.capitalize} is already out of this fight. Choose the one still standing."] }
        end

        if verb == :fight
          broken = apply_fight!(enc, log)
          Engine::Minibosses.writeback_partner!(enc)
          return finish_broken!(enc, log) if broken == true
        else
          outcome = apply_submit!(enc, log)
          if outcome == :satisfied
            Engine::Minibosses.mark_satisfied!(enc, who)
            log << "_#{who.capitalize} is spent. The other one is still in the fight._" unless Engine::Minibosses.court_cleared?(enc)
          else
            Engine::Minibosses.writeback_partner!(enc)
          end
          return finish_broken!(enc, log) if outcome == :broken
        end
      else
        return { ok: false, error: :unknown_action, log: ['Unknown action.'] }
      end

      if Engine::Minibosses.court_cleared?(enc)
        if Engine::Minibosses.court_all_satisfied?(enc)
          return finish_satisfied!(enc, log)
        end

        return finish_victory!(enc, log)
      end

      broken = apply_court_turns!(enc, log, verb)
      return finish_broken!(enc, log) if broken

      @player.check_mimic_violations!(log)
      broken = climax_from_mimics?(enc, log)
      return finish_broken!(enc, log) if broken

      if @player.defiance <= 0
        if immortal_vs?(enc[:type])
          @player.update(defiance: 1)
          log << 'A curse keeps you conscious — you cannot be finished by this foe (defiance holds at **1**).'
        elsif !spared_by_phylactery?(log)
          return finish_defeat!(enc, log)
        end
      end

      Engine::Minibosses.sync_court!(enc)
      @player.store_encounter!(enc)
      { ok: true, ongoing: true, encounter: enc, log: log }
    end

    def apply_court_turns!(enc, log, action)
      first = true
      Engine::Minibosses.active_partners(enc).each_key do |key|
        Engine::Minibosses.overlay_partner!(enc, key)
        broken = apply_monster_turn!(enc, log, action, skip_prep: !first)
        Engine::Minibosses.writeback_partner!(enc)
        return true if broken

        first = false
      end
      false
    end

    private

    # "The Drowned Sin" already carries its article. Other foes do not.
    def foe_name(enc, article = 'the')
      name = enc[:name].to_s
      return name.sub(/\Athe\b/i, article) if name.match?(/\Athe\b/i)
      return name if Engine::BossFights::PROPER_NAMES.include?(name)
      return name if Engine::Minibosses::BOSSES.values.any? { |spec| spec[:name] == name }

      "#{article} #{name}"
    end

    def normalize(encounter)
      type = (encounter[:type] || encounter['type'] || 'beast').to_s
      info = MonsterTypes.fetch(type)
      strength = (encounter[:strength] || encounter['strength']).to_i
      raw_hp = encounter[:hp] || encounter['hp']
      hp = raw_hp.nil? ? [strength * 5, 18].max : raw_hp.to_i
      max_hp = (encounter[:max_hp] || encounter['max_hp'] || hp).to_i
      {
        name: encounter[:name] || encounter['name'] || 'Unknown Horror',
        type: type,
        type_name: encounter[:type_name] || encounter['type_name'] || info&.dig(:name) || type.capitalize,
        color: encounter[:color] || encounter['color'] || info&.dig(:color) || 0x8b1a1a,
        strength: strength,
        agility: (encounter[:agility] || encounter['agility']).to_i,
        lust_damage: (encounter[:lust_damage] || encounter['lust_damage']).to_i,
        hp: hp,
        max_hp: max_hp,
        special: encounter[:special] || encounter['special'],
        enraged: encounter[:enraged] || encounter['enraged'],
        is_boss: encounter[:is_boss] || encounter['is_boss'],
        elite: encounter[:elite] || encounter['elite'],
        relic: encounter[:relic] || encounter['relic'],
        roaming: encounter[:roaming] || encounter['roaming'],
        gender: encounter[:gender] || encounter['gender'],
        phase: encounter[:phase] || encounter['phase'],
        negation_used: encounter[:negation_used] || encounter['negation_used'],
        satisfaction: (encounter[:satisfaction] || encounter['satisfaction']).to_i,
        pliant: (encounter[:pliant] || encounter['pliant']).to_f,
        tangled: encounter[:tangled] || encounter['tangled'],
        gaze_averted: encounter[:gaze_averted] || encounter['gaze_averted'],
        miniboss: encounter[:miniboss] || encounter['miniboss'],
        miniboss_key: encounter[:miniboss_key] || encounter['miniboss_key'],
        satisfy_mod: (encounter[:satisfy_mod] || encounter['satisfy_mod']).to_f,
        no_satisfy: encounter[:no_satisfy] || encounter['no_satisfy'],
        dodge: (encounter[:dodge] || encounter['dodge']).to_f,
        heal: (encounter[:heal] || encounter['heal']).to_f,
        hits_needed: (encounter[:hits_needed] || encounter['hits_needed']).to_i,
        opening: encounter[:opening] || encounter['opening'],
        hits_landed: (encounter[:hits_landed] || encounter['hits_landed']).to_i,
        submits: (encounter[:submits] || encounter['submits']).to_i,
        court: encounter[:court] || encounter['court'],
        partners: encounter[:partners] || encounter['partners'],
        practice: encounter[:practice] || encounter['practice'],
        potion_used: encounter[:potion_used] || encounter['potion_used']
      }.tap { |enc| Engine::Minibosses.sync_court!(enc) if enc[:court] }
    end

    def eros_wrath_fight?(enc)
      return false unless defined?(Engine::SaintQuest) && Engine::SaintQuest.eros_wrath?(@player)

      name = enc.is_a?(Hash) ? (enc[:name] || enc['name']) : enc&.name
      Engine::BossFights.canonical_name(name) == 'Eros'
    end

    def fight_strength(enc = nil)
      return Engine::SaintQuest.wrath_strength if eros_wrath_fight?(enc || current_encounter)

      @player.effective_strength
    end

    def fight_agility(enc = nil)
      return Engine::SaintQuest.wrath_agility if eros_wrath_fight?(enc || current_encounter)

      @player.effective_agility
    end

    def fight_resistance(enc = nil)
      return Engine::SaintQuest.wrath_resistance if eros_wrath_fight?(enc || current_encounter)

      @player.effective_resistance
    end

    def current_encounter
      data = @player.encounter_data
      data.is_a?(Hash) ? data : nil
    end

    def player_hit_damage(enc)
      strike = self.class.strike_power(fight_strength(enc))
      agi_cut = enc[:agility].to_f / 2.0
      agi_cut = [agi_cut, strike * AGI_CUT_CAP].min
      base = (strike - agi_cut).round
      # Fighting a Basilisk with your eyes averted: you land less.
      base = [(base * 0.75).round, 1].max if enc[:gaze_averted]
      base = 1 if base < 1
      return base if eros_wrath_fight?(enc)

      base + @player.equipment_effect_sum('damage').round +
        @player.curse_effect_sum('damage').round +
        @player.curse_effect_sum("#{enc[:type]}_thorns").round
    end

    def resistance_factor(enc = nil)
      100.0 / (100 + (fight_resistance(enc) * 3.5))
    end

    # Signed submission (stance + gear + curses). Unlike effective_submission,
    # this may be negative — Resistant stays Resistant for lust tradeoffs.
    def combat_submission
      @player.submission.to_i +
        @player.equipment_effect_sum('submission').round +
        @player.curse_effect_sum('submission').round
    end

    # Resistant takes less lust; Eager takes more. Clamped for gear stacks.
    def submission_lust_mult
      sub = combat_submission
      mult = if sub.negative?
               1.0 + (sub * (0.15 / 3.0))
             elsif sub.positive?
               1.0 + (sub * (0.25 / 3.0))
             else
               1.0
             end
      mult.clamp(0.75, 1.45)
    end

    # Eager and stacked Submission pay extra LP on Submit actions.
    def submission_submit_lp_bonus
      sub = combat_submission
      return 0 if sub <= 0

      [(sub * 2) / 3, 0].max.floor
    end

    def submission_stance_line
      sub = combat_submission
      return nil if sub.zero?

      mult = submission_lust_mult
      pct = ((mult - 1.0) * 100).round
      if sub.negative?
        "_Resistant: lust taken ×#{format('%.2f', mult)} (#{pct}%)._"
      else
        bonus = submission_submit_lp_bonus
        extra = bonus.positive? ? " · Submit +#{bonus} LP" : ''
        "_Eager lean: lust taken ×#{format('%.2f', mult)} (+#{pct}%)#{extra}._"
      end
    end

    def monster_lust_hit(enc)
      lust_resist = eros_wrath_fight?(enc) ? 0 : @player.effective_lust_resist
      base = (enc[:lust_damage] * resistance_factor(enc)) - lust_resist
      weak = Engine::TransformationSystem.weakness_lust_mult(@player, enc[:type])
      base *= 0.9 if weak <= 1.0 && Engine::TransformationSystem.resonance?(@player, enc[:type])
      base = (base * @player.curse_effect_product("#{enc[:type]}_damage_mult", default: 1.0)).to_f
      base *= @player.lust_damage_multiplier(monster_type: enc[:type])
      base *= weak
      base *= Engine::Residents.grove_plant_mult(@player, enc[:type]) if defined?(Engine::Residents)
      base = base.round
      # Resistance can blunt a lust hit, but never below this fraction of
      # raw strength — deep-cycle delvers still feel the tower's touch.
      floor_hit = [(enc[:lust_damage].to_i * LUST_HIT_FLOOR).ceil, 1].max
      hit = [base, floor_hit].max
      hit = [(hit * submission_lust_mult).round, 1].max
      hit
    end

    def curse_chance(base, enc)
      chance = base.to_f
      chance += CURSE_CHANCE_PER_CYCLE * (@player.current_cycle.to_i - 1)
      chance += 0.10 if Engine::Elites.elite?(enc)
      chance += Engine::MonsterTypes.trait(enc[:type])&.fetch(:curse_bonus, 0).to_f
      chance = [chance, CURSE_CHANCE_CAP].min
      defined?(Engine::HardMode) ? Engine::HardMode.curse_chance(@player, chance) : chance
    end

    def roll_curse!(enc, log, base_chance, flavour)
      return if enc[:type].to_s == 'human'

      result = @player.apply_curse!(monster_type: enc[:type], chance: curse_chance(base_chance, enc))
      return unless result && result[:curse]

      log << "#{flavour} — the tower brands you with **#{result[:curse].name}**: #{result[:entry][:description]} " \
             '_(curses feed your Threat — see `/curses`)_'
    end

    def apply_fight!(enc, log)
      spell = defined?(Engine::Alraune) ? Engine::Alraune.spellbook_for(@player) : nil
      return apply_spell!(enc, log, spell) if spell

      slip = Engine::Minibosses.dodge_chance(enc)
      slip = Engine::MonsterTypes.trait(enc[:type])&.fetch(:dodge, 0).to_f unless slip.positive?
      if !Engine::Dev.debug?(@player) && slip.positive? && rand < slip
        log << "#{foe_name(enc, 'The')} slips the blow. _(#{(slip * 100).round}% chance)_"
        return false
      end

      damage = Engine::Dev.debug?(@player) ? enc[:hp] : player_hit_damage(enc)
      damage = Engine::Minibosses.fight_damage(enc, damage) unless Engine::Dev.debug?(@player)
      surprise = !Engine::Dev.debug?(@player) && !eros_wrath_fight?(enc) &&
                 rand < @player.curse_effect_sum('crit_chance')
      damage *= 2 if surprise
      enc[:hp] = [enc[:hp] - damage, 0].max
      log << "**Surprise attack!** You catch #{foe_name(enc, 'the')} off guard." if surprise
      log << { scene: MonsterScenes.combat_line(@player, :fight, enc[:name], enc[:type]) }
      Engine::Minibosses.note_hit!(enc, log)
      hit_label = enc[:hits_needed].to_i.positive? ? 'Hits' : 'HP'
      log << "You deal **#{damage}** damage to #{foe_name(enc, 'the')}! " \
             "(#{hit_label} `#{enc[:hp]}/#{enc[:max_hp]}`)"

      lifesteal = @player.curse_effect_sum('lifesteal')
      if lifesteal.positive?
        drunk = @player.heal_defiance!([(damage * lifesteal).round, 1].max)
        log << "_You drink in **#{drunk}** defiance from the blow._" if drunk.positive?
      end
      Engine::Treasure.weapon_proc!(@player, enc, log)

      climax = climax!(enc)
      if climax
        log.concat(climax[:lines])
        if climax[:broken]
          if immortal_vs?(enc[:type])
            @player.update(defiance: 1)
            log << 'A curse keeps you conscious — you cannot be finished by this foe (defiance holds at **1**).'
          elsif !spared_by_phylactery?(log)
            log << "You've been completely broken! Game over."
            return true
          end
        end
      end

      return false unless enc[:type] == 'undead' && @player.curse_effect_flag?('undead_drain')

      drain = @player.heal_defiance!([damage / 2, 1].max)
      log << "Life Drain: you siphon **#{drain}** defiance! (now #{@player.defiance}/#{@player.max_defiance})"
      false
    end

    # Spell books spend the Fight action on a stacking willingness, not a wound.
    def apply_spell!(enc, log, spell)
      before = enc[:pliant].to_f
      cap = spell['spell_cap'].to_f
      cap = 0.30 if cap <= 0
      enc[:pliant] = [before + spell['spell_stack'].to_f, cap].min
      gained = ((enc[:pliant] - before) * 100).round
      now = (enc[:pliant] * 100).round
      if gained.positive?
        log << "You open the book and cast. #{foe_name(enc, 'The foe')} grows more willing to be satisfied " \
               "_(satisfy +#{gained}% this fight, now +#{now}%)_. The spell leaves no wound."
      else
        log << "You open the book and cast. #{foe_name(enc, 'The foe')} is already as willing as this rite can make them " \
               "_(satisfy +#{now}% this fight)_. The spell leaves no wound."
      end

      climax = climax!(enc)
      if climax
        log.concat(climax[:lines])
        if climax[:broken]
          if immortal_vs?(enc[:type])
            @player.update(defiance: 1)
            log << 'A curse keeps you conscious — you cannot be finished by this foe (defiance holds at **1**).'
          elsif !spared_by_phylactery?(log)
            log << "You've been completely broken! Game over."
            return true
          end
        end
      end
      false
    end

    def dodge_chance(enc)
      base = 0.1 + (0.02 * (fight_agility(enc) - (enc[:agility].to_i / 2.0)))
      unless eros_wrath_fight?(enc)
        base += @player.curse_effect_sum('dodge_bonus') + @player.curse_effect_sum("#{enc[:type]}_dodge_bonus")
      end
      base.clamp(0.05, 0.5)
    end

    def apply_flee!(enc, log)
      if Engine::Burdens.active?(@player, 'slow_feet')
        log << 'Your burdened feet won\'t carry you — **Slow Feet** roots you in place!'
        return :blocked
      end
      if @player.curse_effect_flag?("#{enc[:type]}_no_flee")
        log << "You can't escape from this monster!"
        return :blocked
      end
      if @player.curse_effect_flag?('no_flee') && !Engine::Dev.debug?(@player)
        log << "Something holds you in place — a condition you're under won't let you run!"
        return :blocked
      end

      flee_chance = fight_agility(enc) * 10.0
      flee_chance *= 1.0 + @player.flee_bonus
      flee_chance *= @player.curse_effect_product("#{enc[:type]}_escape_bonus", default: 1.0)
      flee_chance *= @player.curse_effect_product("#{enc[:type]}_escape_penalty", default: 1.0)
      bind = @player.curse_effect_product("#{enc[:type]}_bind_bonus", default: 1.0)
      flee_chance /= bind if bind.positive?
      flee_chance -= Engine::MonsterTypes.trait(enc[:type])&.fetch(:flee_penalty, 0).to_i
      flee_chance = [[flee_chance.round, 1].max, 100].min
      if (cap = Engine::RoamingBosses.flee_cap(enc))
        flee_chance = [flee_chance, cap].min
      end
      if defined?(Engine::Aurelle) && Engine::Aurelle.hostile?(@player) && (enc[:name] || enc['name']).to_s == Engine::Aurelle::NAME
        flee_chance = [flee_chance, Engine::Aurelle::HOSTILE_FLEE_CAP].min
      end
      flee_chance = [flee_chance, Engine::SaintQuest::WRATH_FLEE_CAP].min if eros_wrath_fight?(enc)
      if defined?(Engine::HardMode) && (hard_cap = Engine::HardMode.flee_cap(@player, enc))
        flee_chance = [flee_chance, hard_cap].min
      end
      flee_chance = 100 if Engine::Dev.debug?(@player)

      if rand(100) < flee_chance
        log << { scene: MonsterScenes.combat_line(@player, :flee, enc[:name], enc[:type]) }
        log << 'You successfully flee from combat!'
        :fled
      else
        log << { scene: MonsterScenes.combat_line(@player, :flee_fail, enc[:name], enc[:type]) }
        log << 'You failed to escape!'
        :failed
      end
    end

    def finish_flee!(enc, log)
      if defined?(Engine::TowerLife) && Engine::TowerLife.practice?(enc)
        @player.clear_encounter!
        log << '_Practice ends. Nothing was earned, and nothing was lost._'
        return { ok: true, fled: true, encounter: enc, log: log }
      end
      @player.clear_encounter!
      { ok: true, fled: true, encounter: enc, log: log }
    end

    def apply_submit!(enc, log)
      lp_reward = 1 + (enc[:strength].to_i / 2)
      lp_reward += (@player.curse_effect_sum('submit_lp_bonus') +
                    @player.curse_effect_sum("#{enc[:type]}_submit_lp")).round
      lp_reward += submission_submit_lp_bonus
      lp_reward = (lp_reward * @player.curse_effect_product('submit_lp_mult', default: 1.0) *
                   Engine::Elites.submit_lp_mult(enc)).round
      lp_reward = (lp_reward * @player.lp_cycle_multiplier).round
      lp_reward = [lp_reward, 1].max
      lp_reward = (lp_reward * HUMAN_LP_MULT).round if enc[:type].to_s == 'human'
      practice = defined?(Engine::TowerLife) && Engine::TowerLife.practice?(enc)
      unless practice
        @player.gain_lp!(lp_reward)
        @player.bump_tracker!('submissions')
        Engine::TowerLife.note_week!(@player, 'submits') if defined?(Engine::TowerLife)
        Engine::WeeklyGoal.note!(:submit, log, type: enc[:type]) if defined?(Engine::WeeklyGoal)
        if defined?(Engine::SeasonGoal)
          Engine::SeasonGoal.note_play!(@player)
          Engine::SeasonGoal.note!(:submit, log)
        end
        @player.bump_tracker!('run_submissions')
        @player.bump_tracker!("#{enc[:type]}_submissions")
        Engine::Seasons.note_submit!(@player)
        demon_kind = demon_kind(enc)
        @player.bump_tracker!("#{demon_kind}_submissions") if demon_kind
        log << "You submit to #{foe_name(enc, 'the')}, gaining **#{lp_reward}** Lust Points for your willingness."
      else
        log << "You submit to #{foe_name(enc, 'the')}. Practice pays nothing."
      end
      log << "_Satisfy chance this turn: **#{(monster_satisfy_chance(enc) * 100).round}%**._"
      if defined?(Engine::TowerLife)
        Engine::TowerLife.note_monster!(@player, enc[:name], enc[:type], :met)
      end

      boss_scene = enc[:is_boss] && Engine::BossFights.scene(@player, enc[:name], :willing)
      if boss_scene
        log << { scene: boss_scene }
      else
        log << { scene: MonsterScenes.generate_willing_scene(@player, enc[:name], monster_type: enc[:type], gender: enc[:gender]) }
        log << { scene: MonsterScenes.generate_praise(@player, enc[:name], enc[:type]) }
      end

      lust_increase = (monster_lust_hit(enc) * 0.5).round
      lust_increase = Engine::HardMode.submit_lust(@player, lust_increase) if defined?(Engine::HardMode)
      @player.gain_lust!(lust_increase)
      log << "Your lust increases by **#{lust_increase}** from the passionate encounter! (now #{@player.lust})"
      Engine::Corruption.add!(@player, 5, log)

      climax = climax!(enc)
      if climax
        log.concat(climax[:lines])
        if climax[:broken]
          if immortal_vs?(enc[:type])
            @player.update(defiance: 1)
            log << 'A curse keeps you conscious — you cannot be finished by this foe (defiance holds at **1**).'
          elsif !spared_by_phylactery?(log)
            log << "You've been completely consumed by pleasure! Game over."
            return :broken
          end
        end
      end

      Engine::Minibosses.note_submit!(enc, log)
      chance = monster_satisfy_chance(enc)
      if enc[:no_satisfy]
        log << "#{foe_name(enc, 'The')} cannot be satisfied. The fight goes on."
        return nil
      end
      return boss_submit_roll!(enc, log, chance) if enc[:is_boss]

      if rand < chance
        log << { scene: MonsterScenes.combat_line(@player, :satisfied, enc[:name], enc[:type]) }
        log << "#{foe_name(enc, 'The')} shudders with pleasure, completely satisfied by your submission!"
        log << 'The monster, now spent, lets you slip away without further incident.'
        return :satisfied
      end

      log << "#{foe_name(enc, 'The')} isn't satisfied yet _(#{(chance * 100).round}% chance)_…"
      nil
    end

    def boss_submit_roll!(enc, log, chance)
      if eros_wrath_fight?(enc)
        boss_line!(enc, :unimpressed, log)
        log << Engine::SaintQuest.eros_wrath_unsatisfied
        return nil
      end

      needed = if defined?(Engine::RoamingBosses) && Engine::RoamingBosses.roaming?(enc)
                 Engine::RoamingBosses.satisfy_needed(@player, enc)
               else
                 self.class.boss_satisfy_needed(@player)
               end
      if defined?(Engine::Aurelle) && Engine::Aurelle.eros_hardened?(@player) &&
         Engine::BossFights.canonical_name((enc[:name] || enc['name']).to_s) == 'Eros'
        needed += 2
      end
      if rand < chance
        enc[:satisfaction] = enc[:satisfaction].to_i + 1
        if enc[:satisfaction] >= needed
          boss_line!(enc, :sated, log)
          log << "#{foe_name(enc, 'The')} arches and cries out, **completely satisfied**!"
          log << 'Spent and sated, it lets you pass deeper into the tower.'
          return :satisfied
        end
        boss_line!(enc, :wanting, log)
        log << "#{foe_name(enc, 'The')} moans, clearly enjoying you — **satisfaction #{enc[:satisfaction]}/#{needed}** " \
               "_(#{(chance * 100).round}% per submit)_. It wants more…"
      else
        boss_line!(enc, :unimpressed, log)
        log << "#{foe_name(enc, 'The')} is unimpressed — satisfaction stays at **#{enc[:satisfaction]}/#{needed}** " \
               "_(#{(chance * 100).round}% per submit)_."
      end
      nil
    end

    def phase_ready?(enc)
      enc[:is_boss] && enc[:phase].nil? && enc[:hp].positive? && enc[:hp] <= enc[:max_hp] / 2 &&
        Engine::BossFights.phase(enc[:name])
    end

    def phase_labels(enc)
      spec = Engine::BossFights.phase(enc[:name]) or return nil
      { resist: spec[:resist_label], give_in: spec[:give_label] }
    end

    def start_phase!(enc, log)
      enc[:phase] = 'pending'
      spec = Engine::BossFights.phase(enc[:name])
      log << { scene: Engine::BossFights.phase_line(@player, enc[:name], :intro) }
      cost = [(@player.max_defiance * PHASE_RESIST_COST).round, 1].max
      lp = (PHASE_GIVE_LP * @player.lp_cycle_multiplier).round
      give_hint = "(+#{PHASE_GIVE_LUST} lust, +#{lp} LP, +1 satisfaction, it recovers a little)"
      foe = enc[:name].to_s.delete_prefix('The ')
      label = Engine::BossFights::PROPER_NAMES.include?(enc[:name].to_s) ? foe : "The #{foe}"
      log << "**#{label} changes tactics!** " \
             "**#{spec[:resist_label]}** _(−#{cost} defiance, a heavy blow, but it fights harder after)_ or " \
             "**#{spec[:give_label]}** _#{give_hint}_?"
      @player.store_encounter!(enc)
      { ok: true, ongoing: true, phase: phase_labels(enc), encounter: enc, log: log }
    end

    def apply_phase!(enc, log, choice)
      enc[:phase] = 'done'
      if choice == :resist
        cost = [(@player.max_defiance * PHASE_RESIST_COST).round, 1].max
        damage = [(enc[:max_hp] * PHASE_RESIST_DAMAGE).round, 1].max
        @player.adjust_defiance!(-cost)
        enc[:hp] = [enc[:hp] - damage, 0].max
        enc[:lust_damage] = (enc[:lust_damage] * PHASE_RAGE_MULT).round
        log << { scene: Engine::BossFights.phase_line(@player, enc[:name], :resist) }
        log << "You resist! **−#{cost}** defiance (now #{@player.defiance}/#{@player.max_defiance}) · " \
               "**#{damage}** damage (HP `#{enc[:hp]}/#{enc[:max_hp]}`). It fights back harder: lust hits ×#{PHASE_RAGE_MULT}."
        return nil
      end

      lp = (PHASE_GIVE_LP * @player.lp_cycle_multiplier).round
      heal = [(enc[:max_hp] * PHASE_GIVE_HEAL).round, 1].max
      @player.gain_lust!(PHASE_GIVE_LUST)
      @player.gain_lp!(lp)
      enc[:hp] = [enc[:hp] + heal, enc[:max_hp]].min
      wrath = eros_wrath_fight?(enc)
      enc[:satisfaction] = enc[:satisfaction].to_i + 1 unless wrath
      log << { scene: Engine::BossFights.phase_line(@player, enc[:name], :give) }
      if wrath
        needed = self.class.boss_satisfy_needed(@player)
        log << "You give in. Lust **+#{PHASE_GIVE_LUST}** (now #{@player.lust}) · **+#{lp} LP** · " \
               "satisfaction **#{enc[:satisfaction].to_i}/#{needed}** · it recovers **#{heal}** HP."
      else
        log << "You give in. Lust **+#{PHASE_GIVE_LUST}** (now #{@player.lust}) · **+#{lp} LP** · " \
               "satisfaction **#{enc[:satisfaction]}/#{(defined?(Engine::RoamingBosses) && Engine::RoamingBosses.roaming?(enc) ? Engine::RoamingBosses.satisfy_needed(@player, enc) : self.class.boss_satisfy_needed(@player))}** · it recovers **#{heal}** HP."
      end
      climax = climax!(enc)
      if climax
        log.concat(climax[:lines])
        if climax[:broken]
          if immortal_vs?(enc[:type])
            @player.update(defiance: 1)
            log << 'A curse keeps you conscious — you cannot be finished by this foe (defiance holds at **1**).'
          elsif !spared_by_phylactery?(log)
            return :broken
          end
        end
      end
      return nil if eros_wrath_fight?(enc)
      needed = if defined?(Engine::RoamingBosses) && Engine::RoamingBosses.roaming?(enc)
                 Engine::RoamingBosses.satisfy_needed(@player, enc)
               else
                 self.class.boss_satisfy_needed(@player)
               end
      return nil if enc[:satisfaction] < needed

      boss_line!(enc, :sated, log)
      log << "#{foe_name(enc, 'The')} arches and cries out, **completely satisfied**!"
      :satisfied
    end

    def boss_line!(enc, key, log)
      text = Engine::BossFights.line(@player, enc[:name], key)
      log << { scene: text } if text
      season_kind = %i[sated wanting].include?(key.to_sym) ? :praise : :victory
      if (season = Engine::Seasons.clergy_line(enc[:name], season_kind))
        log << { scene: season }
      end
    end

    def monster_satisfy_chance(enc = {})
      # Submission still helps, but with diminishing returns, and each new
      # cycle makes the tower's creatures harder to please.
      type = self.class.encounter_value(enc, :type)
      chance = 0.15 + (@player.effective_submission * 0.055) + @player.curse_effect_sum('satisfy_bonus') +
               self.class.encounter_value(enc, :pliant).to_f + Engine::Elites.satisfy_bonus(enc) +
               Engine::ThreatCalculator.satisfy_bonus(@player)
      chance += 0.08 if Engine::TransformationSystem.resonance?(@player, type)
      chance -= 0.05 * (@player.current_cycle.to_i - 1)
      chance -= 0.05 if self.class.encounter_value(enc, :is_boss)
      chance -= Engine::MonsterTypes.trait(type)&.fetch(:satisfy_penalty, 0).to_f
      cap = (0.70 - (0.02 * (@player.current_cycle.to_i - 1))).clamp(0.40, 0.70)
      chance = chance.clamp(0.05, cap)
      chance = Engine::Minibosses.satisfy_chance(enc, chance)
      chance = 1.0 if Engine::Dev.debug?(@player)
      chance = 0.0 if eros_wrath_fight?(enc)
      chance = 0.0 if self.class.encounter_value(enc, :no_satisfy)
      chance = Engine::HardMode.satisfy_chance(@player, chance) if defined?(Engine::HardMode) && !Engine::Dev.debug?(@player)
      chance
    end

    def demon_kind(enc)
      name = enc[:name].to_s.downcase
      return 'succubus' if name.include?('succubus')
      return 'incubus' if name.include?('incubus')

      nil
    end

    def award_combat_end_bonus!(log)
      bonus = @player.curse_effect_sum('victory_lp_bonus').round
      return unless bonus.positive?

      @player.gain_lp!(bonus)
      log << "_Your conditions reward the encounter's end: **+#{bonus} LP**._"
    end

    def finish_satisfied!(enc, log)
      if defined?(Engine::TowerLife) && Engine::TowerLife.practice?(enc)
        @player.clear_encounter!
        @player.bump_tracker!('practice_bouts')
        log << '_Practice ends. Nothing was earned, and nothing was lost._'
        return { ok: true, satisfied: true, encounter: enc, log: log }
      end
      if defined?(Engine::TowerLife)
        Engine::TowerLife.note_monster!(@player, enc[:name], enc[:type], :satisfied)
        Engine::TowerLife.note_weakness!(@player, enc[:type], satisfied: true)
        Engine::TowerLife.note_contract!(@player, :satisfy_demon, log) if enc[:type].to_s == 'demon'
      end
      Engine::TransformationSystem.record_deepen!(@player, log)
      if defined?(Engine::WeeklyGoal)
        Engine::WeeklyGoal.note!(:satisfy, log, type: enc[:type], elite: Engine::Elites.elite?(enc))
      end
      Engine::Altars.gain_attention!(@player, enc[:is_boss] ? 12 : 3, log)
      Engine::Admirers.record_satisfaction!(@player, enc, log)
      award_combat_end_bonus!(log)
      roll_curse!(enc, log, CURSE_CHANCE_SATISFIED,
                  "Satisfied, #{foe_name(enc, 'the')} leaves its mark on you")
      if Engine::Elites.elite?(enc)
        @player.gain_lp!(Engine::Elites::SATISFY_LP_BONUS)
        @player.bump_tracker!('elites_satisfied')
        log << "_Satisfying an elite earns you **+#{Engine::Elites::SATISFY_LP_BONUS} LP**._"
      end
      if Engine::Minibosses.miniboss?(enc)
        lp = Engine::Minibosses.reward_lp(@player)
        @player.gain_lp!(lp)
        Engine::Minibosses.note_miniboss_clear!(@player)
        Engine::TowerLife.note_week!(@player, 'bosses') if defined?(Engine::TowerLife)
        log << "_The mini-boss yields. **+#{lp} LP**._"
      else
        Engine::Minibosses.note_clear!(@player, enc)
      end
      @player.clear_encounter!
      { ok: true, satisfied: true, encounter: enc, log: log }
    end

    def climax!(enc)
      climax = @player.try_climax!(monster_type: enc[:type], brief: @climaxed_this_turn)
      @climaxed_this_turn = true if climax
      if climax && !climax[:broken] && !@player.climax_denied?
        roll_curse!(enc, climax[:lines], CURSE_CHANCE_ORGASM,
                    "Cumming for #{foe_name(enc, 'the')} marks you as the tower's own")
      end
      climax
    end

    def climax_from_mimics?(enc, log)
      climax = climax!(enc)
      return false unless climax

      log.concat(climax[:lines])
      return false unless climax[:broken]

      if immortal_vs?(enc[:type])
        @player.update(defiance: 1)
        log << 'A curse keeps you conscious — you cannot be finished by this foe (defiance holds at **1**).'
        return false
      end
      return false if spared_by_phylactery?(log)

      log << "You've been broken by your own living gear! Game over."
      true
    end

    def apply_monster_turn!(enc, log, action = nil, skip_prep: false)
      return false if enc[:hp] <= 0
      return false if Engine::Dev.debug?(@player)

      unless skip_prep
        Engine::Minibosses.heal!(enc, log)

        regen = (@player.equipment_effect_sum('defiance_regen') +
                 Engine::Wardrobe.effect_sum(@player, 'defiance_regen')).round
        if regen.positive?
          gained = @player.heal_defiance!(regen)
          log << "Your gear restores **#{gained}** defiance. (now #{@player.defiance}/#{@player.max_defiance})" if gained.positive?
        end
      end

      return false if Engine::TransformationSystem.combat_special!(@player, enc, log) == :skip

      if rand < @player.curse_effect_sum('intimidate_chance')
        log << "#{foe_name(enc, 'The')} falters before your radiance and backs away without touching you!"
        return false
      end

      negation = @player.curse_effect_sum('negation_chance')
      if !enc[:negation_used] && negation.positive? && rand < negation
        enc[:negation_used] = true
        log << "Your flesh briefly merges with a nearby object — #{foe_name(enc, 'the')}'s attack is **absorbed**! " \
               '_(Phantom Latch, once per combat)_'
        return false
      end

      if enc[:type] != 'undead' && rand >= @player.curse_effect_product('accuracy', default: 1.0)
        log << "#{foe_name(enc, 'The')} flinches from your necrotic aura and **misses** you!"
        return false
      end

      if action != :submit && rand < dodge_chance(enc)
        log << { scene: MonsterScenes.combat_line(@player, :dodge, enc[:name], enc[:type]) }
        log << "You dodge #{foe_name(enc, 'the')}! _(#{(dodge_chance(enc) * 100).round}% dodge chance)_"
        return false
      end

      lust_hit = monster_lust_hit(enc)
      @player.gain_lust!(lust_hit)

      log << if enc[:name] == 'Mirror Queen'
               'You close in on yourself, wearing your own body, your own hands already reaching!'
             else
               "#{foe_name(enc, 'The')} closes in and gets its hands on you!"
             end
      assault_scene = (enc[:is_boss] && Engine::BossFights.scene(@player, enc[:name], :assault)) ||
                      MonsterScenes.generate_assault(@player, enc[:name], monster_type: enc[:type], gender: enc[:gender])
      log << { scene: assault_scene }
      weak = Engine::TransformationSystem.weakness_lust_mult(@player, enc[:type])
      if weak > 1.0
        log << "Your form's weakness answers — lust damage ×#{weak}."
      end
      log << "Lust hit **#{lust_hit}** after resistance, stance, and form weakness. (now #{@player.lust})"
      hit_lp = @player.curse_effect_sum('hit_lp').round
      if hit_lp.positive?
        @player.gain_lp!(hit_lp)
        log << "_Being handled like this earns you **+#{hit_lp} LP**._"
      end

      climax = climax!(enc)
      return false unless climax

      log.concat(climax[:lines])
      if climax[:broken]
        if immortal_vs?(enc[:type])
          @player.update(defiance: 1)
          log << 'A curse keeps you conscious — you cannot be finished by this foe (defiance holds at **1**).'
        elsif !spared_by_phylactery?(log)
          log << "The relentless pleasure overwhelms you completely! Game over."
          return true
        end
      end

      false
    end

    def finish_victory!(enc, log, satisfied: false)
      if defined?(Engine::TowerLife) && Engine::TowerLife.practice?(enc)
        @player.clear_encounter!
        @player.bump_tracker!('practice_bouts')
        log << '_Practice ends. Nothing was earned, and nothing was lost._'
        return { ok: true, victory: true, satisfied: satisfied, encounter: enc, log: log }
      end
      if defined?(Engine::TowerLife)
        Engine::TowerLife.note_monster!(@player, enc[:name], enc[:type], satisfied ? :satisfied : :killed)
        Engine::TowerLife.note_weakness!(@player, enc[:type], satisfied: satisfied)
        Engine::TowerLife.note_contract!(@player, :kills, log) unless satisfied
        Engine::TowerLife.note_contract!(@player, :satisfy_demon, log) if satisfied && enc[:type].to_s == 'demon'
      end
      Engine::Admirers.record_satisfaction!(@player, enc, log) if satisfied
      Engine::TransformationSystem.record_deepen!(@player, log)
      @player.bump_tracker!('run_kills') unless satisfied
      award_combat_end_bonus!(log)
      if defined?(Engine::WeeklyGoal)
        action = satisfied ? :satisfy : :victory
        Engine::WeeklyGoal.note!(action, log, type: enc[:type], elite: Engine::Elites.elite?(enc))
      end
      @player.clear_encounter!

      is_boss = enc[:is_boss]
      unless satisfied
        @player.bump_tracker!("#{enc[:type]}_defeats") if enc[:type]
        kind = demon_kind(enc)
        @player.bump_tracker!("#{kind}_defeats") if kind
      end

      if is_boss && (enc[:roaming] || enc['roaming'])
        Engine::RoamingBosses.note_clear!(@player, enc, satisfied: satisfied)
        Engine::TowerLife.note_week!(@player, 'bosses') if defined?(Engine::TowerLife)
        lp = Engine::RoamingBosses.reward_lp(@player, enc)
        lp = (lp * BOSS_SATISFY_LP_MULT).round if satisfied
        @player.gain_lp!(lp)
        if satisfied
          log << "You satisfied #{foe_name(enc, 'the')}! You gain **#{lp}** Lust Points " \
                 "_(×#{BOSS_SATISFY_LP_MULT} for winning through submission)_!"
        else
          log << "You defeated #{foe_name(enc, 'the')}! You gain **#{lp}** Lust Points!"
        end
        log << '_The hall is only a hall again. The floor does not open._'
        roll_curse!(enc, log, CURSE_CHANCE_BOSS,
                    "Even spent, #{foe_name(enc, 'the')} leaves a mark on you")
        return { ok: true, victory: true, satisfied: satisfied, encounter: enc, log: log }
      end

      if is_boss
        @player.bump_tracker!('bosses_defeated')
        Engine::TowerLife.note_week!(@player, 'bosses') if defined?(Engine::TowerLife)
        @player.bump_tracker!('bosses_satisfied') if satisfied
        first_meeting_key = enc[:relic] ? 'relic_bosses_seen' : 'bosses_seen'
        first_meeting = !Array(@player.tracker_hash[first_meeting_key]).map(&:to_s)
                                       .include?(Engine::BossFights.canonical_name(enc[:name].to_s))
        if enc[:relic]
          # Relic bosses are tracked apart from the clergy: they must
          # never inflate the "all 7 tower bosses" count.
          @player.bump_tracker!('relic_bosses_defeated')
          @player.remember!('relic_bosses_seen', Engine::BossFights.canonical_name(enc[:name].to_s))
          @player.remember!('relic_bosses_satisfied', Engine::BossFights.canonical_name(enc[:name].to_s)) if satisfied
        else
          @player.remember!('bosses_seen', Engine::BossFights.canonical_name(enc[:name].to_s))
          @player.remember!('bosses_satisfied_names', Engine::BossFights.canonical_name(enc[:name].to_s)) if satisfied
        end
        boss_line!(enc, :beaten, log) unless satisfied
        note_broodmother_feat!(enc, log, satisfied: satisfied)
        Engine::SaintQuest.note_fight!(@player, enc, log, satisfied: satisfied) if defined?(Engine::SaintQuest)
        Engine::Aurelle.note_boss!(@player, enc, log) if defined?(Engine::Aurelle)
        if first_meeting && (memento = Engine::BossFights.memento_for(enc[:name]))
          @player.add_keepsake!(memento)
          log << "_Kept, for the shelf: #{memento}._"
        end
        reward = Engine::BossFights.boss_defeat_reward(@player, enc)
        return finish_tower_clear!(enc, log, satisfied: satisfied) if reward[:tower_clear]

        lp = reward[:lp].to_i
        lp = (lp * BOSS_SATISFY_LP_MULT).round if satisfied
        @player.gain_lp!(lp)
        if satisfied
          log << "You satisfied #{foe_name(enc, 'the')}! You gain **#{lp}** Lust Points " \
                 "_(×#{BOSS_SATISFY_LP_MULT} for winning through submission)_!"
          if (closing = Engine::BossFights.satisfy_closing(enc[:name]))
            log << { scene: closing }
          end
          roll_curse!(enc, log, CURSE_CHANCE_BOSS,
                      "Even satisfied, #{foe_name(enc, 'the')} does not let you leave unmarked")
        else
          log << "You defeated #{foe_name(enc, 'the')}! You gain **#{lp}** Lust Points!"
          roll_curse!(enc, log, CURSE_CHANCE_BOSS,
                      "Victory tastes sweet — and #{foe_name(enc, 'the')} makes sure you pay for it")
        end

        if reward[:special_item]
          Engine::BossFights.sync_trophies!
          item = ::Equipment.first(name: reward[:special_item])
          slot_free = @player.equipment_for_slot(Player::TROPHY_SLOT).nil?
          grant = @player.grant_equipment!(item, auto_equip: slot_free)
          if grant[:ok]
            log << "You also received **#{reward[:special_item]}** as a trophy! _(#{item.description})_"
            log << "_Only one trophy can be worn at a time — swap with `/equip #{item.name}`._" unless slot_free
          elsif grant[:error] == :duplicate
            log << "You already carry **#{reward[:special_item]}** — no duplicate trophy."
          else
            log << grant[:message]
          end
        end

        cleared = @player.current_floor
        @player.update(
          highest_boss_defeated: [cleared, @player.highest_boss_defeated.to_i].max
        )
        expired = @player.advance_floor!
        log << "The path beyond opens — you advance to **Floor #{@player.current_floor}**."
        worn = Player.worn_off_line(expired)
        log << worn if worn
      else
        lp_gain = VICTORY_LP
        lp_gain = (lp_gain * @player.curse_effect_product("#{enc[:type]}_lp_mult", default: 1.0)).to_i
        lp_gain += @player.curse_effect_sum("#{enc[:type]}_lp_bonus").round

        @player.bump_tracker!('monsters_killed')
        Engine::TowerLife.note_week!(@player, 'kills') if defined?(Engine::TowerLife)
        if Engine::Minibosses.miniboss?(enc)
          Engine::Minibosses.note_miniboss_clear!(@player)
          Engine::TowerLife.note_week!(@player, 'bosses') if defined?(Engine::TowerLife)
        else
          Engine::Minibosses.note_clear!(@player, enc)
        end
        Engine::Admirers.gift!(@player, log)
        if enc[:name].to_s.include?('Champagne Slime')
          bonus = 10 + @player.current_floor.to_i
          @player.gain_lp!(bonus)
          log << "🍾 _The Champagne Slime goes out like a cork — a fountain of golden fizz that rains " \
                 "pure celebration over you. **+#{bonus} LP**._"
        end
        log << { scene: MonsterScenes.combat_line(@player, :victory, enc[:name], enc[:type]) }
        if @player.curse_effect_flag?("#{enc[:type]}_no_lp")
          log << "You defeated #{foe_name(enc, 'the')}! You gain no Lust Points due to your curse."
          roll_curse!(enc, log,
                      Engine::Elites.elite?(enc) ? CURSE_CHANCE_ELITE_VICTORY : CURSE_CHANCE_VICTORY,
                      "As #{foe_name(enc, 'the')} yields, the tower slips its brand into you")
          return { ok: true, victory: true, satisfied: satisfied, encounter: enc, log: log, lp_gained: 0 }
        end

        lp_gain = (lp_gain * @player.lp_cycle_multiplier).round
        lp_gain = Engine::Minibosses.reward_lp(@player) if Engine::Minibosses.miniboss?(enc)
        lp_gain *= Engine::Elites::VICTORY_LP_MULT if Engine::Elites.elite?(enc)
        lp_gain = (lp_gain * HUMAN_LP_MULT).round if enc[:type].to_s == 'human'
        lp_gain = 1 if lp_gain < 1
        @player.gain_lp!(lp_gain)
        @player.bump_tracker!('elites_defeated') if Engine::Elites.elite?(enc)
        elite_note = Engine::Elites.elite?(enc) ? " _(×#{Engine::Elites::VICTORY_LP_MULT} for an elite)_" : ''
        human_note = enc[:type].to_s == 'human' ? " _(×#{HUMAN_LP_MULT} for a human)_" : ''
        log << "You defeated #{foe_name(enc, 'the')}! You gain **#{lp_gain}** Lust Points!#{elite_note}#{human_note}"
        roll_curse!(enc, log,
                    Engine::Elites.elite?(enc) ? CURSE_CHANCE_ELITE_VICTORY : CURSE_CHANCE_VICTORY,
                    "As #{foe_name(enc, 'the')} yields, the tower slips its brand into you")
      end
      
      { ok: true, victory: true, satisfied: satisfied, encounter: enc, log: log }
    end

    BROODMOTHER_CURSED_ITEMS = 5

    def note_broodmother_feat!(enc, log, satisfied: false)
      return unless enc[:name] == Engine::BossFights::BOSSES[5][:name]
      return if @player.tracker('mimic_broodmother_cursed').positive?
      return if @player.equipped_mimics.size < BROODMOTHER_CURSED_ITEMS

      @player.set_tracker!('mimic_broodmother_cursed', 1)
      log << if satisfied
               'Draped in living gear, you gave the Mimic Broodmother everything she craved!'
             else
               'Despite being draped in living gear, you have defeated the Mimic Broodmother!'
             end
      log << 'The remaining mimics bow to you, recognizing you as one of their own.'
    end

    def finish_tower_clear!(enc, log, satisfied: false)
      if @player.tracker('depraved_armed').positive?
        @player.bump_tracker!('depraved_tower_clears')
        log << '_Every desire laid bare before her — this clear counts toward **Depraved One**._'
      end
      @player.set_tracker!('depraved_armed', 0)
      granted_warmth = defined?(Engine::SaintQuest) && Engine::SaintQuest.note_eros!(@player, log, satisfied: satisfied)
      Engine::Aurelle.note_eros!(@player, log) if defined?(Engine::Aurelle)
      if satisfied && (closing = Engine::BossFights.satisfy_closing(enc[:name]))
        log << { scene: closing }
      end
      sin_clear = defined?(Engine::SinQuest) && Engine::SinQuest.active?(@player) && enc[:name].to_s == 'Lust'
      clear = @player.complete_cycle!(deepen: !granted_warmth)
      Engine::SinQuest.finish_lust!(@player, log) if sin_clear
      Engine::SinQuest.note_clear!(@player, log) if defined?(Engine::SinQuest) && !sin_clear
      Engine::TowerLife.open_camp!(@player) if defined?(Engine::TowerLife)
      log << "**#{enc[:name]} yields!** The Endless Ruins shudder — you have conquered the goddess's tower!"
      log << "Tower clear reward: **+#{clear[:lp]} LP**."
      log << "The ruins twist and reset around you. You awaken on **Floor 1** of **Cycle #{clear[:new_cycle]}** — " \
             'your level, stats, LP, and every piece of gear come with you.'
      log << "_Monsters now have ×#{@player.cycle_multiplier.round(2)} base stats, and LP rewards grow faster, " \
             "at ×#{@player.lp_cycle_multiplier.round(2)}. Fall, and you return to Cycle 1._"
      worn = Player.worn_off_line(clear[:conditions_expired])
      log << worn if worn
      log.concat(Engine::TowerLife.ledger_lines(@player, 'Clear')) if defined?(Engine::TowerLife)
      log << '_Camp is open on floor 1. Talk, spend, then begin the next climb._' if defined?(Engine::TowerLife)
      Engine::Aurelle.store_throne!(@player) if defined?(Engine::Aurelle)
      if (carried = Engine::Corruption.camp_line(@player))
        log << carried
      end
      { ok: true, victory: true, satisfied: satisfied, tower_cleared: true, encounter: enc, log: log }
    end

    def finish_defeat!(enc, log)
      if defined?(Engine::TowerLife) && Engine::TowerLife.practice?(enc)
        @player.clear_encounter!
        @player.update(defiance: [@player.defiance, 1].max)
        log << '_Practice ends. The fall does not count._'
        return { ok: true, defeated: true, encounter: enc, log: log }
      end
      if spared_by_phylactery?(log)
        @player.store_encounter!(enc)
        return { ok: true, ongoing: true, encounter: enc, log: log }
      end

      if enc[:name].to_s.include?('Champagne Slime')
        log << { scene: 'She does not finish you so much as toast you — raised, golden, and entirely ' \
                        'the centrepiece, while the tower applauds in fizz. You are, regrettably, delicious.' }
        Engine::Altars.gain_attention!(@player, 3, log)
      end
      log << { scene: MonsterScenes.combat_line(@player, :defeated, enc[:name], enc[:type]) }
      @player.set_tracker!('depraved_armed', 0)
      Engine::SaintQuest.note_death!(@player, enc) if defined?(Engine::SaintQuest)
      result = human_foe?(enc) ? { curse: nil, entry: nil, newly_afflicted: false } : @player.apply_defeat_curse!(monster_type: enc[:type])
      loss = @player.reset_run!
      @player.clear_encounter!

      log << curse_affliction_line(result[:curse], result[:entry], result[:newly_afflicted]) unless human_foe?(enc)
      log << human_lp_loss_line!(enc) if human_foe?(enc)

      if loss[:level_lost] > 0 || loss[:str_lost] > 0
        log << "The dungeon's power strips your growth: back to **Level 1** " \
               "(−#{loss[:level_lost]} Lv · −#{loss[:str_lost]} STR · " \
               "−#{loss[:agi_lost]} AGI · −#{loss[:res_lost]} RES)."
      end

      if loss[:gear_lost]&.any?
        log << "Your non-cursed gear and trophies are lost: #{loss[:gear_lost].map { |n| "**#{n}**" }.join(', ')}."
      end
      if loss[:curses_reactivated]&.any?
        log << "Your suppressed curses **reawaken**: #{loss[:curses_reactivated].map { |n| "**#{n}**" }.join(', ')}."
      end
      log << "You are cast out of **Cycle #{loss[:cycle_lost]}** — the tower begins again from **Cycle 1**." if loss[:cycle_lost]
      log << human_reset_line(enc)
      if (kept = Engine::Corruption.defeat_line(loss[:corruption_kept]))
        log << kept
      end
      if defined?(Engine::TowerLife)
        log.concat(Engine::TowerLife.ledger_lines(@player, 'Defeat', gear_lost: loss[:gear_lost], curse: result[:curse]&.name))
      end
      { ok: true, defeated: true, encounter: enc, log: log, curse: result[:curse] }
    end

    def finish_broken!(enc, log)
      if defined?(Engine::TowerLife) && Engine::TowerLife.practice?(enc)
        @player.clear_encounter!
        @player.update(defiance: [@player.defiance, 1].max)
        log << '_Practice ends. The fall does not count._'
        return { ok: true, defeated: true, encounter: enc, log: log }
      end
      if spared_by_phylactery?(log)
        @player.store_encounter!(enc)
        return { ok: true, ongoing: true, encounter: enc, log: log }
      end

      log << { scene: MonsterScenes.combat_line(@player, :broken, enc[:name], enc[:type]) }
      result = human_foe?(enc) ? { curse: nil, entry: nil, newly_afflicted: false } : @player.apply_defeat_curse!(monster_type: enc[:type])
      loss = @player.reset_run!
      @player.clear_encounter!
      log << curse_affliction_line(result[:curse], result[:entry], result[:newly_afflicted]) unless human_foe?(enc)
      log << human_lp_loss_line!(enc) if human_foe?(enc)
      if loss[:level_lost] > 0 || loss[:str_lost] > 0
        log << "The dungeon's power strips your growth: back to **Level 1** " \
               "(−#{loss[:level_lost]} Lv · −#{loss[:str_lost]} STR · " \
               "−#{loss[:agi_lost]} AGI · −#{loss[:res_lost]} RES)."
      end
      if loss[:gear_lost]&.any?
        log << "Your non-cursed gear and trophies are lost: #{loss[:gear_lost].map { |n| "**#{n}**" }.join(', ')}."
      end
      if loss[:curses_reactivated]&.any?
        log << "Your suppressed curses **reawaken**: #{loss[:curses_reactivated].map { |n| "**#{n}**" }.join(', ')}."
      end
      log << "You are cast out of **Cycle #{loss[:cycle_lost]}** — the tower begins again from **Cycle 1**." if loss[:cycle_lost]
      log << human_reset_line(enc)
      if (kept = Engine::Corruption.defeat_line(loss[:corruption_kept]))
        log << kept
      end
      if defined?(Engine::TowerLife)
        log.concat(Engine::TowerLife.ledger_lines(@player, 'Defeat', gear_lost: loss[:gear_lost], curse: result[:curse]&.name))
      end
      { ok: true, broken: true, encounter: enc, log: log, curse: result[:curse] }
    end

    # One charge covers the whole action. The first break spends it. Anything
    # else in that same click that would finish the run is held back.
    def spared_by_phylactery?(log)
      if @phylactery_held
        if @player.defiance <= 0
          restored = [(@player.max_defiance / 2.0).round, 1].max
          @player.update(defiance: restored)
          log << "_The phylactery is still open. It holds you at **#{restored}** defiance._"
        end
        return true
      end
      if @purity_held
        if @player.defiance <= 0 || @player.lust.positive?
          @player.update(defiance: @player.max_defiance, lust: 0)
          log << '_The purity token is still spent. It holds you at full defiance and no lust._'
        end
        return true
      end

      saved = @player.try_cheat_death!(log)
      return false unless saved

      @phylactery_held = true if saved == :phylactery
      @purity_held = true if saved == :purity
      true
    end

    def immortal_vs?(type)
      @player.curse_effect_flag?("#{type}_no_death")
    end

    def human_foe?(enc)
      enc[:type].to_s == 'human'
    end

    def human_lp_loss_line!(enc)
      have = @player.lp.to_i
      lost = [(have * HUMAN_LP_LOSS).round, have].min
      @player.update(lp: have - lost) if lost.positive?
      who = foe_name(enc, 'the')
      return "#{who.capitalize} searches you and finds no LP worth taking." if lost <= 0

      "#{who.capitalize} takes **#{lost} LP** off you before leaving you on the floor. You still have **#{@player.lp}**."
    end

    def human_reset_line(enc)
      if human_foe?(enc)
        'Floor, defiance, and lust reset. Curses and living gear stay. The LP they took does not come back with the run.'
      else
        'Floor, defiance, and lust reset — LP, curses, and living (cursed) gear persist.'
      end
    end

    def curse_affliction_line(curse, entry, newly)
      return 'The tower reaches for a fresh curse to brand you with — and finds you already bear every one of them.' unless curse

      if newly
        "You've been cursed with **#{curse.name}**: #{entry[:description]}"
      else
        "The brand of **#{curse.name}** burns again — you already bear this curse."
      end
    end

    public

    def player_status_block(encounter = nil)
      "**Your Defiance** `#{@player.defiance}/#{@player.max_defiance}`\n" \
        "Lust `#{@player.lust}` · STR #{fight_strength(encounter)} · AGI #{fight_agility(encounter)} · RES #{fight_resistance(encounter)}"
    end

    def self.player_status_block(player, encounter = nil)
      new(player).player_status_block(encounter)
    end

    def combat_readout(encounter)
      if Engine::Minibosses.court?(encounter)
        bits = Engine::Minibosses.active_partners(encounter).map do |key, partner|
          overlay = encounter.merge(partner.merge(miniboss: true, miniboss_key: key, type: encounter[:type] || encounter['type']))
          "#{partner[:name]} satisfy **#{(monster_satisfy_chance(overlay) * 100).round}%**"
        end
        weak = Engine::TransformationSystem.weakness_lust_mult(@player, encounter[:type] || encounter['type'])
        bits << "Weakness **×#{weak}** lust" if weak > 1.0
        return bits.join(' · ')
      end

      weak = Engine::TransformationSystem.weakness_lust_mult(@player, encounter[:type])
      bits = [
        "Dodge **#{(dodge_chance(encounter) * 100).round}%**",
        "Satisfy **#{(monster_satisfy_chance(encounter) * 100).round}%**"
      ]
      bits << "Weakness **×#{weak}** lust" if weak > 1.0
      bits.join(' · ')
    end

    def build_start_message(encounter, monster_stats: true)
      elite = Engine::Elites.intro(encounter)
      snap = encounter.respond_to?(:to_h) ? encounter.to_h : encounter
      monster_line = monster_stats ? "\n\n#{self.class.monster_status_line(snap)}" : ''
      if Engine::Minibosses.court?(snap)
        return <<~MSG.strip
          **Combat!** What do you want to do?#{elite ? "\n\n#{elite}" : ''}#{monster_line}

          Both of them are in this fight. Choose **Fight Titania**, **Fight Oberon**, **Submit to Titania**, or **Submit to Oberon**. Flee if you can.
          #{combat_readout(snap)}
        MSG
      end

      foe = encounter.type.to_s == 'human' ? 'This person wants you whatever you choose.' : 'This monster wants you whatever you choose.'
      <<~MSG.strip
        **Combat!** What do you want to do?#{elite ? "\n\n#{elite}" : ''}#{monster_line}

        #{foe} Choose **Fight**, **Flee**, or **Submit** — or type `e,fight` / `e,flee` / `e,submit`.
        #{combat_readout(encounter)}
      MSG
    end
  end
end
