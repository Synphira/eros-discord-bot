# frozen_string_literal: true

module Engine
  # Aurelle, Angel of Purity. She kept the vow of the ruined altar after
  # Syn carried that stone upstairs. She is not clergy. A clean delver
  # can take her blessing. A fully corrupted delver can refuse her fight.
  # Protecting Eros puts her back in the halls as a roaming boss.
  # Protecting the angel ends with Eros swallowing her, and she does not return.
  module Aurelle
    NAME = 'Aurelle'
    QUEST_BOSSES = [
      'Mimic Broodmother', 'Succubus Queen', 'Incubus King',
      'Verdant Dryad', 'Lich Lord', 'Alpha Beast'
    ].freeze
    WEAPON = "Throne's Mercy"
    FEATHER = 'Angel Feather'
    HOSTILE_FLEE_CAP = 6

    module_function

    def corruption(player)
      return 0 unless defined?(Engine::Corruption)

      Engine::Corruption.level(player)
    end

    def hostile?(player)
      player.tracker('aurelle_hostile').positive?
    end

    def quest_step(player)
      player.tracker('aurelle_quest_step')
    end

    def path(player)
      player.tracker_hash['aurelle_path'].to_s
    end

    def blocks_relics?(player)
      quest_step(player) == 2
    end

    def talk_ready?(player)
      quest_step(player) == 1
    end

    def eros_hardened?(player)
      path(player) == 'angel'
    end

    def feather_unlocked?(player)
      path(player) == 'angel'
    end

    def spawn_chance(player)
      appearance = Engine::ThreatCalculator.appearance_component(player) / Engine::ThreatCalculator::APPEARANCE_MAX
      taint = corruption(player) / 100.0
      base = hostile?(player) ? 0.06 : 0.015
      [base + (appearance * 0.08) + (taint * 0.10), 0.28].min
    end

    def maybe_meet!(player)
      return nil unless player
      # Eros swallowed her. The angel ending is not a roam.
      return nil if path(player) == 'angel'
      return start_hostile!(player) if hostile?(player) && rand < spawn_chance(player)
      return nil if hostile?(player)

      clean = corruption(player) <= 0
      full = corruption(player) >= Engine::Corruption::MAX
      return nil unless clean || full
      return nil unless rand < spawn_chance(player)

      if clean
        offer_clean!(player)
      else
        offer_challenge!(player)
      end
    end

    def offer_clean!(player)
      player.set_tracker!('aurelle_met', 1)
      player.store_event!(type: 'aurelle_clean', mode: 'choice', name: NAME, level: player.current_floor)
      {
        roaming: false,
        mode: :choice,
        name: NAME,
        colour: 0xf4e7c5,
        log: clean_log(player),
        choices: choices(player, 'aurelle_clean')
      }
    end

    def offer_challenge!(player)
      player.set_tracker!('aurelle_met', 1)
      player.store_event!(type: 'aurelle_challenge', mode: 'choice', name: NAME, level: player.current_floor)
      {
        roaming: false,
        mode: :choice,
        name: NAME,
        colour: 0xf4e7c5,
        log: [
          "**Floor #{player.current_floor}** — white wings close the hall.",
          { scene: 'Aurelle stands in the candle smoke as if the tower itself has offended her. Gold hair, bare feet, a blade held low. "You are full of this place," she says. "I came to pull delvers out of it. Fight me, or run. I will not bless what you have become."' }
        ],
        choices: choices(player, 'aurelle_challenge')
      }
    end

    def clean_log(player)
      blessed = player.tracker('aurelle_blessed').positive?
      [
        "**Floor #{player.current_floor}** — the hall goes quiet, and clean.",
        { scene: blessed ?
          'Aurelle is waiting where the candles burn lowest. "You are still untouched," she says. "The vow is still open. Purify the tower, if you will hear it."' :
          'An angel stands in the hall with her wings folded tight, as if the stone might stain them. "I kept the old altar\'s vow after they carried the stone upstairs," she says. "You have not given this tower your sin. Let me bless you, and then hear what I came to ask."' }
      ]
    end

    def choices(player, type)
      case type.to_s
      when 'aurelle_clean'
        list = []
        unless player.tracker('aurelle_blessed').positive?
          list << { key: 'aurelle_bless', label: 'Accept her blessing', text: 'She offers a Purity Token' }
        end
        if quest_step(player).zero?
          list << { key: 'aurelle_accept', label: 'Accept the quest', text: 'Purify the tower' }
          list << { key: 'aurelle_leave', label: 'Leave her', text: 'The vow can wait' }
        else
          list << { key: 'aurelle_leave', label: 'Leave her', text: 'You already carry the vow' }
        end
        list
      when 'aurelle_challenge'
        [
          { key: 'aurelle_fight', label: 'Fight Aurelle', text: 'She will not step aside' },
          { key: 'aurelle_flee', label: 'Flee', text: 'Leave the hall while she lets you' }
        ]
      when 'aurelle_throne'
        [
          { key: 'aurelle_protect_eros', label: 'Protect Eros', text: 'Stand with the goddess' },
          { key: 'aurelle_protect_angel', label: 'Protect the Angel', text: 'Stand with Aurelle' }
        ]
      else
        []
      end
    end

    def choose!(player, data, key)
      case data[:type].to_s
      when 'aurelle_clean' then choose_clean!(player, key)
      when 'aurelle_challenge' then choose_challenge!(player, key)
      when 'aurelle_throne' then choose_throne!(player, key)
      else
        { ok: false, log: ['Aurelle is not waiting on that.'] }
      end
    end

    def continue_throne!(player)
      data = player.event_data
      return nil unless data && data[:type].to_s == 'aurelle_throne'

      player.store_event!(type: 'aurelle_throne', mode: 'choice', name: NAME, level: player.current_floor)
      {
        ok: true,
        mode: :choice,
        name: NAME,
        colour: 0xf4e7c5,
        log: [
          'Aurelle steps into the throne room. The goddess is spent, and the angel does not bow.',
          { scene: '"This ends," Aurelle says. Her blade is already bright. Eros laughs, breathless, tentacles loose on the stone. "Choose, pet. Me, or the clean little vow."' }
        ],
        choices: choices(player, 'aurelle_throne')
      }
    end

    def choose_clean!(player, key)
      case key.to_s
      when 'aurelle_bless'
        return done('She has already blessed you.') if player.tracker('aurelle_blessed').positive?

        player.set_tracker!('aurelle_blessed', 1)
        count = player.grant_purity_tokens!(1)
        line = "Aurelle touches your brow. A **Purity Token** settles against your heart. You hold **#{count}**."
        return done(line) unless quest_step(player).zero?

        player.store_event!(type: 'aurelle_clean', mode: 'choice', name: NAME, level: player.current_floor)
        {
          ok: true,
          mode: :choice,
          name: NAME,
          colour: 0xf4e7c5,
          log: [line, 'The vow is still open. She waits to hear whether you will take it.'],
          choices: choices(player, 'aurelle_clean')
        }
      when 'aurelle_accept'
        player.clear_event!
        player.set_tracker!('aurelle_quest_step', 1)
        done('Aurelle nods once. "Speak to Syn first. The builder should hear the vow before the priests fall."')
      else
        player.clear_event!
        done('Aurelle lets you pass. The hall remembers the white of her wings.')
      end
    end

    def choose_challenge!(player, key)
      if key.to_s == 'aurelle_flee'
        player.clear_event!
        return done('You leave. Aurelle does not chase a delver who will not stand.')
      end
      return choose_challenge!(player, 'wait') unless key.to_s == 'aurelle_fight'

      player.clear_event!
      {
        ok: true,
        mode: :combat,
        name: NAME,
        colour: 0xf4e7c5,
        log: ['Aurelle lifts the blade. "Then be judged."'],
        monster: encounter_hash(player, roaming: true),
        choices: []
      }
    end

    def choose_throne!(player, key)
      player.clear_event!
      if key.to_s == 'aurelle_protect_angel'
        player.set_tracker!('aurelle_path', 'angel')
        player.set_tracker!('aurelle_quest_step', 4)
        return done('You step in front of Aurelle. Eros does not argue. Her tentacles take the angel whole, white feathers vanishing into the goddess. When Eros looks at you again, she is more goddess than lover, and she is not finished.')
      end

      player.set_tracker!('aurelle_path', 'eros')
      player.set_tracker!('aurelle_quest_step', 4)
      player.set_tracker!('aurelle_hostile', 1)
      grant = grant_weapon!(player)
      done("You stand with Eros. Aurelle leaves the throne room bleeding, and she will hunt you for it. #{grant}")
    end

    def note_syn!(player)
      return unless talk_ready?(player)

      player.set_tracker!('aurelle_quest_step', 2)
      player.set_tracker!('aurelle_bosses', [])
    end

    def note_boss!(player, encounter, log)
      return unless quest_step(player) == 2
      return if encounter[:relic] || encounter['relic']

      name = Engine::BossFights.canonical_name((encounter[:name] || encounter['name']).to_s)
      return unless QUEST_BOSSES.include?(name)

      beaten = Array(player.tracker_hash['aurelle_bosses']).map(&:to_s)
      return if beaten.include?(name)

      beaten << name
      player.set_tracker!('aurelle_bosses', beaten)
      log << "_Aurelle's vow: **#{beaten.size}/#{QUEST_BOSSES.size}** domain lords cleared._"
    end

    def note_eros!(player, log)
      return false unless quest_step(player) == 2
      beaten = Array(player.tracker_hash['aurelle_bosses']).map(&:to_s)
      return false unless (QUEST_BOSSES - beaten).empty?

      player.set_tracker!('aurelle_quest_step', 3)
      log << '_The throne room is not empty. Something white is waiting past the clear. Press **Continue**._'
      true
    end

    def store_throne!(player)
      return unless quest_step(player) == 3

      player.store_event!(type: 'aurelle_throne', mode: 'continue', name: NAME, level: 1)
    end

    def note_defeat!(player, encounter)
      name = (encounter[:name] || encounter['name']).to_s
      return unless name == NAME

      player.set_tracker!('aurelle_hostile', 1)
    end

    def start_hostile!(player)
      encounter = encounter_object(player)
      Engine::RoamingBosses.finish_start!(player, encounter, hostile_intro(player, encounter))
    end

    def encounter_hash(player, roaming:)
      enc = encounter_object(player)
      snap = CombatEngine.encounter_snapshot(enc)
      snap[:roaming] = true if roaming
      snap[:is_boss] = true
      snap
    end

    def encounter_object(player)
      threat = ThreatCalculator.monster_modifiers(player)
      cycle = player.cycle_multiplier
      level_hp = Tower.delver_hp_mult(player.level)
      hp = [(210 * threat.stat_mult * cycle * level_hp).round, 30].max
      CombatEngine::Encounter.new(
        name: NAME,
        type: 'fae',
        type_name: hostile?(player) ? 'Roaming · Angel' : 'Angel of Purity',
        color: 0xf4e7c5,
        strength: [(24 * threat.stat_mult * cycle).round, 1].max,
        agility: [(22 * threat.stat_mult * cycle).round, 1].max,
        lust_damage: [(16 * threat.lust_mult * cycle).round, 1].max,
        hp: hp,
        max_hp: hp,
        special: 'purity_brand',
        is_boss: true
      )
    end

    def hostile_intro(player, encounter)
      <<~MSG.strip
        **Floor #{player.current_floor}** — white feathers on the stone.

        You encounter **Aurelle** _(Roaming · Angel)_!
        _She came to purify the tower. Now she has come for you. Fleeing her is almost impossible._

        This foe is a roaming boss. Beat or satisfy her and the hall opens again — the floor does not.
        HP #{encounter.hp}/#{encounter.max_hp} · STR #{encounter.strength} · AGI #{encounter.agility} · Lust hit #{encounter.lust_damage}
      MSG
    end

    def scale_eros!(encounter)
      encounter.strength = [(encounter.strength * 1.25).round, 1].max
      encounter.agility = [(encounter.agility * 1.2).round, 1].max
      encounter.hp = [(encounter.hp * 1.3).round, 20].max
      encounter.max_hp = encounter.hp
      encounter.lust_damage = [(encounter.lust_damage * 1.25).round, 1].max
      encounter
    end

    def eros_look
      'Eros no longer sits the throne like a lover waiting to be climbed to. The horns are a crown. The tentacles are a mantle. What Aurelle left in her has made the goddess look like the thing the temple was built to worship.'
    end

    def feather_effects(player)
      clean = 1.0 - (corruption(player) / 100.0)
      {
        'strength' => (1 + (5 * clean)).round,
        'agility' => (1 + (5 * clean)).round,
        'resistance' => (1 + (5 * clean)).round,
        'max_hp' => (6 + (24 * clean)).round,
        'lust_mult' => (0.95 - (0.20 * clean)).round(2)
      }
    end

    def grant_weapon!(player)
      Engine::Legendaries.sync_to_db!
      item = ::Equipment.first(name: WEAPON)
      return 'Eros meant to put a blade in your hand, but the throne room had none ready.' unless item
      return "You already carry **#{WEAPON}**." if player.owns_equipment?(item.id)

      grant = player.grant_equipment!(item)
      grant[:ok] ? "Eros sets **#{WEAPON}** in your hand. \"Keep it, pet. She will be back.\"" : grant[:message]
    end

    def topics
      [
        {
          key: 'aurelle_vow', label: 'Aurelle', question: 'An angel asked me to purify the tower.',
          category: 'general', unlock: :aurelle_vow,
          syn: '"Aurelle." Syn\'s smirk goes thin. "She kept the old altar\'s vow after I carried the stone upstairs. She wants the priests down and Eros quiet. Do it, if you like. I built this place. I will still be here when her wings are gone."'
        }
      ]
    end

    def done(text)
      { ok: true, mode: :done, name: NAME, colour: 0xf4e7c5, log: [text], choices: [] }
    end
  end
end
