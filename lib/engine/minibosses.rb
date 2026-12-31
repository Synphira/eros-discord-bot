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
    COURT_KEYS = %w[titania oberon].freeze
    PARTNER_FIELDS = %i[
      name hp max_hp strength agility lust_damage satisfy_mod opening
      hits_landed submits dodge gender down satisfied
    ].freeze

    BOSSES = {
      'fae' => {
        name: 'Titania & Oberon',
        intro: 'The court has come downstairs together. Titania stands in front, slight and bright, ' \
               'gold caught in her hair and a mouth that looks made to be kissed and never quite given. ' \
               'Oberon waits at her shoulder, vast through the chest and heavy in the hands, a crown sitting ' \
               'as if it grew there. Both of them are looking at you. Both of them mean to have you.'
      },
      'titania' => {
        name: 'Titania', type: 'fae', gender: 'female',
        hp_mult: 1.25, lust_mult: 1.2, satisfy_mod: -0.4,
        intro: 'Titania is smaller than the stories, and lovelier for it. Silk clings to a narrow waist, ' \
               'wings catch the hall-light, and her eyes stay cool while the rest of her looks offered. ' \
               'She does not raise her voice. She does not need to.'
      },
      'oberon' => {
        name: 'Oberon', type: 'fae', gender: 'male',
        hp_mult: 2.6, lust_mult: 1.25, satisfy_mod: 0.35,
        intro: 'Oberon fills the hall the way a bed fills a room. Broad chest, heavy thighs, hands that ' \
               'could close around your waist and still have room. He watches you with a patient hunger, ' \
               'already leaning as if the fight is only the courtesy before he takes you.'
      },
      'eldritch' => {
        name: 'Nyarlathotep', type: 'eldritch', gender: 'female',
        hp_mult: 1.15, lust_mult: 1.75, satisfy_mod: 0.3, dodge: 0.45,
        intro: 'She wears a woman the way a mask wears a face. The breasts are right, the hips are right, ' \
               'and then the angles under the skin go wrong. Her mouth smiles a little too wide. Something ' \
               'with too many joints is looking out through a body that still knows exactly how to be wanted.'
      },
      'beast' => {
        name: 'Fenrir', type: 'beast', gender: 'male',
        hp_mult: 2.4, lust_mult: 1.8, satisfy_mod: 0.3,
        intro: 'Fenrir is the wolf the chains were made for. Dark fur, a heavy knot of muscle, and a hunger ' \
               'that sits in the hips as much as the jaws. Broken links still hang from his throat. He looks ' \
               'at you like meat that might also be a mate.'
      },
      'mimic' => {
        name: 'Broodswarm', type: 'mimic',
        hits: 10, satisfy_mod: -0.45,
        intro: 'Broodswarm is not one body. Little mimics cling and crawl over a larger stolen shape, mouths ' \
               'opening where furniture should be, tongues tasting the air for you. The knot shifts when you ' \
               'look at it, already trying on the idea of wearing you.'
      },
      'clown' => {
        name: 'Loki', type: 'clown',
        hp: 1, satisfy_mod: 1.0, dodge: 0.8,
        intro: 'Loki bows in paint and bells, hips cocked, smile too wide and far too pleased with itself. ' \
               'The costume is cut to show more than it hides. He looks easy to catch until he moves, and ' \
               'then the hall is only laughter and a body that will not stay where you put your hands.'
      },
      'demon' => {
        name: 'Lilith', type: 'demon', gender: 'female',
        hp_mult: 1.2, lust_mult: 1.9,
        intro: 'Lilith does not bother with armour. Dark hair, a mouth stained like wine, breasts bare above ' \
               'a belt of old gold. Heat comes off her in a slow wave. She looks at you as if the fight is ' \
               'already over and the only question is how thoroughly she ruins you.'
      },
      'undead' => {
        name: 'Charon', type: 'undead', gender: 'male',
        hp_mult: 1.2, no_satisfy: true,
        intro: 'Charon waits with a ferryman\'s patience. Pale skin drawn tight over a long body, a coin-dark ' \
               'gaze, hands that have already counted you. There is no warmth in him to wake. He looks like ' \
               'a fare already paid, and he has come to collect.'
      },
      'plant' => {
        name: 'Gaia', type: 'plant', gender: 'female',
        hp_mult: 2.5, lust_mult: 0.7, satisfy_mod: -0.25,
        intro: 'Gaia is the garden standing up. Bark and petal share her skin, vines curl at her wrists, and ' \
               'her breasts are heavy with sap-sweet weight. She smells like crushed flowers and wet earth. ' \
               'She is slow, and she is in no hurry to let you leave her shade.'
      },
      'slime' => {
        name: 'Slime King', type: 'slime', gender: 'male',
        hp_mult: 1.8, lust_mult: 1.3, heal: 0.12,
        intro: 'The Slime King holds a crown that keeps sliding down a brow that will not stay solid. His body ' \
               'is a thick, glossy weight, royal only because the others puddle at his feet. When you break ' \
               'him, the shine pulls itself closed again, warm and clingy and sure of its throne.'
      }
    }.freeze

    module_function

    def miniboss?(encounter)
      enc = encounter_hash(encounter)
      enc[:miniboss] || enc['miniboss']
    end

    def court?(encounter)
      enc = encounter_hash(encounter)
      enc[:court] || enc['court']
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
      monster = type == 'fae' ? build_court(player, rolled) : build(player, type, rolled)
      { monster: monster, message: intro_message(player, monster) }
    end

    def choices
      [{ key: 'face', label: 'Face the court', text: 'Titania and Oberon are both waiting' }]
    end

    # Old saves may still be sitting on the pre-fight choice. Any click
    # opens the real court fight, with both of them present.
    def choose!(player, data, _choice = nil)
      rolled = (data[:monster] || {}).transform_keys(&:to_sym)
      monster = build_court(player, rolled)
      player.clear_event!
      {
        ok: true, mode: :combat, name: monster[:name], colour: monster[:color],
        log: [intro_message(player, monster)], monster: monster, choices: []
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
        gender: spec[:gender],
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

    def build_court(player, rolled)
      titania = build(player, 'titania', rolled)
      oberon = build(player, 'oberon', rolled)
      info = MonsterTypes::TYPES.fetch(:fae)
      {
        name: BOSSES['fae'][:name],
        base_name: BOSSES['fae'][:name],
        type: 'fae',
        type_name: "Mini-boss · #{info[:name]}",
        type_description: BOSSES['fae'][:intro],
        color: info[:color],
        strength: [titania[:strength], oberon[:strength]].max,
        agility: [titania[:agility], oberon[:agility]].max,
        lust_damage: titania[:lust_damage] + oberon[:lust_damage],
        hp: titania[:hp] + oberon[:hp],
        max_hp: titania[:max_hp] + oberon[:max_hp],
        miniboss: true,
        miniboss_key: 'fae',
        court: true,
        partners: {
          'titania' => partner_from(titania),
          'oberon' => partner_from(oberon)
        },
        opening: false,
        hits_landed: 0,
        submits: 0
      }
    end

    def partner_from(monster)
      {
        name: monster[:name],
        hp: monster[:hp],
        max_hp: monster[:max_hp],
        strength: monster[:strength],
        agility: monster[:agility],
        lust_damage: monster[:lust_damage],
        satisfy_mod: monster[:satisfy_mod],
        dodge: monster[:dodge],
        gender: monster[:gender],
        opening: false,
        hits_landed: 0,
        submits: 0,
        down: false,
        satisfied: false
      }
    end

    def partners(encounter)
      raw = encounter_hash(encounter)[:partners] || encounter_hash(encounter)['partners'] || {}
      raw.each_with_object({}) do |(key, value), out|
        next unless value.is_a?(Hash)

        out[key.to_s] = value.transform_keys(&:to_sym)
      end
    end

    def partner_active?(partner)
      partner && !partner[:down] && !partner[:satisfied] && partner[:hp].to_i.positive?
    end

    def active_partners(encounter)
      partners(encounter).select { |_key, partner| partner_active?(partner) }
    end

    def court_cleared?(encounter)
      court?(encounter) && active_partners(encounter).empty?
    end

    def court_all_satisfied?(encounter)
      list = partners(encounter)
      COURT_KEYS.all? { |key| list.dig(key, :satisfied) }
    end

    def court_action(action)
      key = action.to_s
      return [nil, action.to_sym] unless key.include?('_')

      verb, who = key.split('_', 2)
      return [nil, action.to_sym] unless COURT_KEYS.include?(who) && %w[fight submit].include?(verb)

      [who, verb.to_sym]
    end

    def overlay_partner!(enc, key)
      partner = partners(enc)[key.to_s]
      return nil unless partner_active?(partner)

      enc[:court_target] = key.to_s
      PARTNER_FIELDS.each { |field| enc[field] = partner[field] if partner.key?(field) }
      enc[:miniboss_key] = key.to_s
      enc[:no_satisfy] = false
      partner
    end

    def writeback_partner!(enc)
      return enc unless court?(enc)

      key = enc[:court_target].to_s
      list = partners(enc)
      partner = list[key]
      return sync_court!(enc) unless partner

      PARTNER_FIELDS.each { |field| partner[field] = enc[field] if enc.key?(field) }
      partner[:down] = true if partner[:hp].to_i <= 0
      list[key] = partner
      enc[:partners] = list
      enc[:court_target] = nil
      sync_court!(enc)
    end

    def mark_satisfied!(enc, key)
      list = partners(enc)
      partner = list[key.to_s]
      return enc unless partner

      partner[:satisfied] = true
      partner[:hp] = 0
      list[key.to_s] = partner
      enc[:partners] = list
      sync_court!(enc)
    end

    def sync_court!(enc)
      return enc unless court?(enc)

      list = partners(enc)
      living = list.values.select { |partner| partner_active?(partner) }
      enc[:partners] = list
      enc[:name] = BOSSES['fae'][:name]
      enc[:miniboss_key] = 'fae'
      enc[:hp] = living.sum { |partner| partner[:hp].to_i }
      enc[:max_hp] = list.values.sum { |partner| partner[:max_hp].to_i }
      if living.size == 1
        only = living.first
        enc[:strength] = only[:strength]
        enc[:agility] = only[:agility]
        enc[:lust_damage] = only[:lust_damage]
      elsif living.size > 1
        enc[:strength] = living.map { |partner| partner[:strength].to_i }.max
        enc[:agility] = living.map { |partner| partner[:agility].to_i }.max
        enc[:lust_damage] = living.sum { |partner| partner[:lust_damage].to_i }
      end
      enc
    end

    def court_status_line(encounter)
      partners(encounter).map do |key, partner|
        name = partner[:name] || key.capitalize
        if partner[:satisfied]
          "#{name} spent"
        elsif partner[:down] || partner[:hp].to_i <= 0
          "#{name} down"
        else
          "#{name} HP `#{partner[:hp]}/#{partner[:max_hp]}`"
        end
      end.join(' · ')
    end

    def intro_message(player, monster)
      if monster[:court]
        return <<~MSG.strip
          **Floor #{player.current_floor}** — the hall goes quiet.
          You encounter **#{monster[:name]}** _(#{monster[:type_name]})_!
          _#{monster[:type_description]}_
          #{court_status_line(monster)}
        MSG
      end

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
      who = enc[:name].to_s
      log << "_Something in #{who} gives. The next blows land harder, and they are easier to please._"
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

    def encounter_hash(encounter)
      return encounter if encounter.is_a?(Hash)
      return encounter.to_h if encounter.respond_to?(:to_h)

      {}
    end
  end
end
