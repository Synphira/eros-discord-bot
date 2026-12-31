# frozen_string_literal: true

require_relative 'monster_types'
require_relative 'tower'

module Engine
  # Hidden hallway tally. Every ordinary defeat or satisfy counts. At 100,
  # the next hallway fight is a mini-boss: harder than a pest, weaker than
  # a floor boss or relic. Each one has an opening that is not announced
  # until it happens.
  module Minibosses
    THRESHOLD = 100
    COUNT_KEY = 'miniboss_progress'
    DUE_KEY = 'miniboss_due'
    OPENING_HITS = 3
    LP_BASE = 40

    BOSSES = {
      'fae' => {
        name: 'Titania & Oberon',
        intro: 'The court is already here. Titania is slight, bright, and almost impossible to please. ' \
               'Oberon is vast and patient, and he yields far sooner than his size suggests. ' \
               'You may fight either of them, or submit to either of them.'
      },
      'titania' => {
        name: 'Titania', type: 'fae',
        hp_mult: 1.25, lust_mult: 1.2, satisfy_mod: -0.4,
        intro: 'Titania does not raise her voice. She is smaller than the stories, and harder to finish, ' \
               'and her pleasure is a locked door.'
      },
      'oberon' => {
        name: 'Oberon', type: 'fae',
        hp_mult: 2.6, lust_mult: 1.25, satisfy_mod: 0.35,
        intro: 'Oberon fills the hall. There is a great deal of him to wear down, and he is already leaning toward you.'
      },
      'eldritch' => {
        name: 'Nyarlathotep', type: 'eldritch',
        hp_mult: 1.15, lust_mult: 1.75, satisfy_mod: 0.3, dodge: 0.45,
        intro: 'She is an eldritch horror wearing the shape of a sexy woman: too many angles under the skin, ' \
               'a mouth that smiles in the wrong place, and a body that still knows exactly how to be wanted. ' \
               'She is easy to please, hard to touch, and her lust lands hard.'
      },
      'beast' => {
        name: 'Fenrir', type: 'beast',
        hp_mult: 2.4, lust_mult: 1.8, satisfy_mod: 0.3,
        intro: 'Fenrir is the wolf the chains were made for. He has too much body and too much hunger, ' \
               'and he kneels more readily than he falls.'
      },
      'mimic' => {
        name: 'Broodswarm', type: 'mimic',
        hits: 10, satisfy_mod: -0.45,
        intro: 'Broodswarm is not one body. It is a knot of little mimics wearing a larger shape. ' \
               'Pleasing it is nearly hopeless. Breaking it takes ten solid hits.'
      },
      'clown' => {
        name: 'Loki', type: 'clown',
        hp: 1, satisfy_mod: 1.0, dodge: 0.8,
        intro: 'Loki bows, already laughing. One clean hit ends him, and one honest submission satisfies him. ' \
               'Landing either is the trick. He slips aside almost every time.'
      },
      'demon' => {
        name: 'Lilith', type: 'demon',
        hp_mult: 1.2, lust_mult: 1.9,
        intro: 'Lilith does not need a long fight. Her body is not the hard part. Her lust is.'
      },
      'undead' => {
        name: 'Charon', type: 'undead',
        hp_mult: 1.2, no_satisfy: true,
        intro: 'Charon waits with the patience of a fare already paid. He cannot be satisfied. ' \
               'He can be put down, and there is not much of him to put down.'
      },
      'plant' => {
        name: 'Gaia', type: 'plant',
        hp_mult: 2.5, lust_mult: 0.7, satisfy_mod: -0.25,
        intro: 'Gaia is the garden standing up. She is slow to bruise, gentle in her touch, and slow to be pleased.'
      },
      'slime' => {
        name: 'Slime King', type: 'slime',
        hp_mult: 1.8, lust_mult: 1.3, heal: 0.12,
        intro: 'The Slime King holds a crown that keeps sliding down his brow. Every turn, the body you broke ' \
               'pulls itself back together.'
      }
    }.freeze

    module_function

    def miniboss?(encounter)
      enc = encounter.is_a?(Hash) ? encounter : encounter.to_h
      enc[:miniboss] || enc['miniboss']
    end

    def due?(player)
      player.tracker(DUE_KEY).positive?
    end

    def note_clear!(player, encounter)
      return if miniboss?(encounter)

      count = player.tracker(COUNT_KEY) + 1
      player.set_tracker!(COUNT_KEY, count)
      player.set_tracker!(DUE_KEY, 1) if count >= THRESHOLD
    end

    def note_miniboss_clear!(player)
      player.set_tracker!(COUNT_KEY, 0)
      player.set_tracker!(DUE_KEY, 0)
      player.bump_tracker!('minibosses_cleared')
    end

    def reward_lp(player)
      (LP_BASE * player.lp_cycle_multiplier).round
    end

    def maybe_room(player, rolled)
      return nil unless due?(player)

      type = rolled[:type].to_s
      type = fallback_type(player) unless BOSSES.key?(type) && MonsterTypes.spawn_allows?(player, type.to_sym)
      return fae_choice(player, rolled) if type == 'fae'

      monster = build(player, type, rolled)
      { monster: monster, message: intro_message(player, monster) }
    end

    def fae_choice(player, rolled)
      player.store_event!(
        type: 'fae_court', mode: 'choice', name: 'Titania & Oberon',
        level: player.current_floor, monster: rolled
      )
      {
        event: true,
        colour: MonsterTypes::TYPES[:fae][:color],
        log: [
          "**Floor #{player.current_floor}** — the court has come downstairs.",
          { scene: BOSSES['fae'][:intro] }
        ],
        choices: choices
      }
    end

    def choices
      [
        { key: 'fight_titania', label: 'Fight Titania', text: 'She is slighter, and harder to finish' },
        { key: 'fight_oberon', label: 'Fight Oberon', text: 'He is vast, and slower to fall' },
        { key: 'submit_titania', label: 'Submit to Titania', text: 'Offer yourself to the queen' },
        { key: 'submit_oberon', label: 'Submit to Oberon', text: 'Offer yourself to the king' }
      ]
    end

    def choose!(player, data, choice)
      rolled = (data[:monster] || {}).transform_keys(&:to_sym)
      key = choice.to_s
      partner = key.end_with?('titania') ? 'titania' : key.end_with?('oberon') ? 'oberon' : nil
      unless partner && (key.start_with?('fight_') || key.start_with?('submit_'))
        return { ok: true, mode: :choice, name: 'Titania & Oberon', colour: MonsterTypes::TYPES[:fae][:color],
                 log: ['They are both still waiting. Choose one.'], choices: choices }
      end

      monster = build(player, partner, rolled)
      player.clear_event!
      {
        ok: true, mode: :combat, name: monster[:name], colour: monster[:color],
        log: [intro_message(player, monster)], monster: monster, choices: [],
        opening_action: key.start_with?('submit_') ? :submit : nil
      }
    end

    def build(player, key, rolled)
      spec = BOSSES.fetch(key.to_s)
      type = spec[:type]
      info = MonsterTypes::TYPES.fetch(type.to_sym)
      base = rolled if rolled[:type].to_s == type
      base ||= MonsterTypes.generate_monster(player.current_floor, player: player, type: type.to_sym, elite: false)

      hp = if spec[:hp]
             spec[:hp]
           elsif spec[:hits]
             spec[:hits]
           else
             [(base[:hp].to_i * spec[:hp_mult].to_f).round, 12].max
           end
      lust = [(base[:lust_damage].to_i * (spec[:lust_mult] || 1.35)).round, 1].max
      strength = [(base[:strength].to_i * 1.35).round, 1].max
      agility = [(base[:agility].to_i * 1.2).round, 1].max

      {
        name: spec[:name],
        base_name: spec[:name],
        type: type,
        type_name: "Mini-boss · #{info[:name]}",
        type_description: spec[:intro],
        color: info[:color],
        strength: strength,
        agility: agility,
        lust_damage: lust,
        hp: hp,
        max_hp: hp,
        miniboss: true,
        miniboss_key: key.to_s,
        satisfy_mod: spec[:satisfy_mod].to_f,
        no_satisfy: spec[:no_satisfy] ? true : false,
        dodge: spec[:dodge].to_f,
        heal: spec[:heal].to_f,
        hits_needed: spec[:hits].to_i,
        opening: false,
        hits_landed: 0,
        submits: 0
      }
    end

    def intro_message(player, monster)
      hp_label = monster[:hits_needed].to_i.positive? ? "Hits #{monster[:hp]}/#{monster[:max_hp]}" : "HP #{monster[:hp]}/#{monster[:max_hp]}"
      <<~MSG.strip
        **Floor #{player.current_floor}** — the hall goes quiet.
        You encounter **#{monster[:name]}** _(#{monster[:type_name]})_!
        _#{monster[:type_description]}_
        #{hp_label} · STR #{monster[:strength]} · AGI #{monster[:agility]} · Lust hit #{monster[:lust_damage]}
      MSG
    end

    def fallback_type(player)
      pool = MonsterTypes::TYPES.keys.select { |type| BOSSES.key?(type.to_s) && MonsterTypes.spawn_allows?(player, type) }
      (pool.sample || :beast).to_s
    end

    def note_hit!(enc, log)
      return unless miniboss?(enc)

      enc[:hits_landed] = enc[:hits_landed].to_i + 1
      open_if_ready!(enc, log)
    end

    def note_submit!(enc, log)
      return unless miniboss?(enc)

      enc[:submits] = enc[:submits].to_i + 1
      open_if_ready!(enc, log)
    end

    def open_if_ready!(enc, log)
      return if enc[:opening]
      return unless enc[:hits_landed].to_i >= OPENING_HITS || enc[:submits].to_i >= 1

      enc[:opening] = true
      log << '_Something in the fight gives. The next blows land harder, and they are easier to please._'
    end

    def fight_damage(enc, damage)
      return damage unless miniboss?(enc)

      damage *= 2 if enc[:opening]
      if enc[:hits_needed].to_i.positive?
        damage = enc[:opening] ? 2 : 1
      end
      damage
    end

    def dodge_chance(enc)
      return 0.0 unless miniboss?(enc)

      chance = enc[:dodge].to_f
      chance *= 0.35 if enc[:opening]
      chance
    end

    def satisfy_chance(enc, chance)
      return chance unless miniboss?(enc)
      return 0.0 if enc[:no_satisfy]
      return 1.0 if enc[:miniboss_key].to_s == 'clown'

      chance += enc[:satisfy_mod].to_f
      chance += 0.35 if enc[:opening]
      chance.clamp(0.02, 0.95)
    end

    def heal!(enc, log)
      return unless miniboss?(enc) && enc[:heal].to_f.positive? && !enc[:opening]
      return if enc[:hp].to_i <= 0

      healed = [(enc[:max_hp].to_i * enc[:heal].to_f).round, 1].max
      before = enc[:hp].to_i
      enc[:hp] = [before + healed, enc[:max_hp].to_i].min
      gained = enc[:hp].to_i - before
      log << "_#{enc[:name]} pulls itself back together. **+#{gained} HP** (#{enc[:hp]}/#{enc[:max_hp]})._" if gained.positive?
    end
  end
end
