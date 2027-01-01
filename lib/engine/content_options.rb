# frozen_string_literal: true

module Engine
  module ContentOptions
    module_function

    PREFERENCES = {
      'oral' => { label: 'Oral', group: :core, default: true, description: 'Mouths, tongues, and throats.' },
      'vaginal' => { label: 'Vaginal', group: :core, default: true, description: 'Pussy play and penetration.' },
      'anal' => { label: 'Anal', group: :core, default: true, description: 'Ass play and penetration.' },
      'breast_play' => { label: 'Breast Play', group: :core, default: true, description: 'Breasts and nipples.' },
      'knotting' => { label: 'Knotting', group: :core, default: true, description: 'Knotted beasts and demons.' },
      'tentacles' => { label: 'Tentacles', group: :core, default: true, description: 'Tentacles, vines, and appendages.' },
      'bondage' => { label: 'Bondage', group: :core, default: true, description: 'Binding, restraints, and being held.' },
      'choking' => { label: 'Breath Play', group: :core, default: true, description: 'Choking and tightening collars.' },
      'exhibitionism' => { label: 'Exhibitionism', group: :core, default: true, description: 'Being watched and put on display.' },
      'aphrodisiacs' => { label: 'Aphrodisiacs', group: :core, default: true, description: 'Mists, drugs, and heat.' },
      'possession' => { label: 'Possession', group: :core, default: true, description: 'Spirits controlling your body.' },
      'toys' => { label: 'Toys', group: :core, default: true, description: 'Dildos, vibrators, and devices.' },
      'cum_play' => { label: 'Cum Play', group: :core, default: true, description: 'Creampies, being filled, and cum dripping out.' },
      'lactation' => { label: 'Lactation & Milking', group: :body, default: false, description: 'Milking shrines, nectar, and leaking breasts.' },
      'growth' => { label: 'Part Growth', group: :body, default: false, description: 'Fountains that enlarge body parts (capped).' },
      'inflation' => { label: 'Inflation', group: :body, default: false, description: 'Being pumped full until your belly swells.' },
      'oviposition' => { label: 'Oviposition', group: :body, default: false, description: 'Creatures laying their eggs in your ass.' },
      'breeding' => { label: 'Breeding', group: :body, default: false, description: 'Impregnation and fertility magic.' },
      'bimbofication' => { label: 'Bimbofication', group: :body, default: false, description: 'Airheaded, curvier, giggly transformations.' },
      'futanari' => { label: 'Futanari', group: :body, default: false, description: 'Magic that grants an extra endowment.' },
      'gender_bending' => { label: 'Gender Bending', group: :body, default: false, description: 'Mirrors that swap your sex.' },
      'giant' => { label: 'Giant Growth', group: :body, default: false, description: 'Growing towering and huge.' },
      'shrinking' => { label: 'Shrinking', group: :body, default: false, description: 'Being made tiny and handled.' },
      'weight_gain' => { label: 'Weight Gain', group: :body, default: false, description: 'Feasts that leave you softer and heavier.' },
      'furry' => { label: 'Furry', group: :body, default: false, description: 'Growing fur, ears, and tails.' },
      'latex' => { label: 'Latex & Rubber', group: :body, default: false, description: 'Glossy rubber encasement.' },
      'living_clothing' => { label: 'Living Clothing', group: :body, default: false, description: 'Outfits that move — and bind to you.' },
      'monster_transformation' => { label: 'Monster Transformation', group: :body, default: false, description: 'Becoming part slime, demon, or plant for a while.' },
      'spanking' => { label: 'Spanking & Discipline', group: :kink, default: false, description: 'Paddles, punishments, and rules.' },
      'denial' => { label: 'Orgasm Denial', group: :kink, default: false, description: 'Edging and being kept on the brink.' },
      'chastity' => { label: 'Chastity', group: :kink, default: false, description: 'Locked-up devices and teasing.' },
      'feet' => { label: 'Feet', group: :kink, default: false, description: 'Foot worship and teasing.' },
      'petplay' => { label: 'Petplay', group: :kink, default: false, description: 'Collars, leashes, and being a good pet.' },
      'mind_control' => { label: 'Hypnosis', group: :kink, default: false, description: 'Hypnotic mists and suggestions.' },
      'mindbreak' => { label: 'Mindbreak', group: :kink, default: false, description: 'Whispers that melt your thoughts.' },
      'sensory_deprivation' => { label: 'Sensory Deprivation', group: :kink, default: false, description: 'Blindfolds, silence, and touch only.' },
      'objectification' => { label: 'Objectification', group: :kink, default: false, description: 'Being used as furniture or decor.' },
      'humiliation' => { label: 'Humiliation', group: :kink, default: false, description: 'Shameful displays and teasing crowds.' },
      'slavery' => { label: 'Slavery (fantasy)', group: :kink, default: false, description: 'Auctions and ownership roleplay.' },
      'voyeurism' => { label: 'Voyeurism', group: :kink, default: false, description: 'Watching others through the walls.' },
      'group_sex' => { label: 'Group Sex', group: :kink, default: false, description: 'Orgies and many partners at once.' },
      'bukkake' => { label: 'Bukkake', group: :kink, default: false, description: 'Many partners finishing on you.' },
      'facials' => { label: 'Facials', group: :kink, default: false, description: 'Finishing on your face.' },
      'pegging' => { label: 'Strap-ons', group: :kink, default: false, description: 'Strap-on play, giving or receiving.' },
      'watersports' => { label: 'Watersports', group: :kink, default: false, description: 'Golden showers (always opt-in).' },
      'overstimulation' => { label: 'Overstimulation', group: :fetish, default: false, description: 'Forced orgasms, one after another.' },
      'tickling' => { label: 'Tickling', group: :fetish, default: false, description: 'Feathers, giggles, and squirming.' },
      'sissification' => { label: 'Sissification', group: :fetish, default: false, description: 'Frills, lace, makeup, and curtsies.' },
      'corruption' => { label: 'Corruption', group: :fetish, default: false, description: 'Taint that builds each time you give in.' },
      'body_writing' => { label: 'Body Writing', group: :fetish, default: false, description: 'Filthy words and tally marks inked on you.' },
      'musk' => { label: 'Musk', group: :fetish, default: false, description: 'Heady scents that make you ache.' },
      'temperature' => { label: 'Temperature Play', group: :fetish, default: false, description: 'Ice cubes and warm wax.' },
      'size_difference' => { label: 'Size Difference', group: :fetish, default: false, description: 'Huge partners stretching you.' },
      'degradation' => { label: 'Degradation', group: :fetish, default: false, description: 'Name-calling instead of praise.' },
      'maid_service' => { label: 'Maid Service', group: :fetish, default: false, description: 'Uniforms and serving the house.' },
      'bunny_service' => { label: 'Bunny Service', group: :fetish, default: false,
                           description: 'Bunny outfits, club floors, and being put on display as the evening\'s entertainment.' },
      'pony_play' => { label: 'Pony Play', group: :fetish, default: false, description: 'Harnesses, bits, tails, and trotting.' },
      'gags_hoods' => { label: 'Gags & Hoods', group: :fetish, default: false, description: 'Ball gags, ring gags, and leather hoods.' },
      'gaping' => { label: 'Gaping & Fisting', group: :fetish, default: false, description: 'Fisting and being left stretched wide open.' },
      'clowns' => { label: 'Clowns', group: :fetish, default: false, description: 'Painted faces, balloons, pies, and carnival filth (opt-in).' },
      'halloween_scares' => { label: 'Halloween Scares', group: :fetish, default: false,
                              description: 'Jump-scare All Hallows rooms (opt-in; seasonal — only rolls Oct 30–Nov 5).' },
      'feast_excess' => { label: 'Feast Excess', group: :fetish, default: false,
                          description: 'Stuffing, seconds, and gravy-drunk rooms (opt-in; seasonal — only rolls Nov 23–30).' },
      'naughty_list' => { label: 'Naughty List', group: :fetish, default: false,
                          description: 'Coal-warm confessions and chimney traps (opt-in; seasonal — only rolls Dec 20–26).' },
      'resolutions' => { label: 'Broken Resolutions', group: :fetish, default: false,
                        description: 'Failed vows and champagne-drunk rooms (opt-in; seasonal — only rolls Dec 31–Jan 2).' },
      'heartbreak' => { label: 'Heartbreak', group: :fetish, default: false,
                        description: 'Broken-heart nooks and obsessive portraits (opt-in; seasonal — only rolls Feb 12–15).' },
      'parade_filth' => { label: 'Parade Filth', group: :fetish, default: false,
                          description: 'Float rides and unmasking chambers (opt-in; seasonal — only rolls Carnival / Fat Tuesday weekend).' },
      'spring_rut' => { label: 'Spring Rut', group: :fetish, default: false,
                        description: 'Fertile gardens and empty-tomb hunger (opt-in; seasonal — only rolls Good Friday–Easter Monday).' },
      'cruel_pranks' => { label: 'Cruel Pranks', group: :fetish, default: false,
                          description: 'Reverse rooms and Pip masterpieces (opt-in; seasonal — only rolls April 1).' },
      'maypole_bind' => { label: 'Maypole Binding', group: :fetish, default: false,
                          description: 'Ribbon bindings and Beltane bonfires (opt-in; seasonal — only rolls May 1–2).' },
      'fairy_rings' => { label: 'Fairy Rings', group: :fetish, default: false,
                         description: 'Ring bindings and shortest-night revels (opt-in; seasonal — only rolls June 20–22).' },
      'pride_excess' => { label: 'Parade Excess', group: :fetish, default: false,
                          description: 'Body paint and afterparty rooms (opt-in; seasonal — only rolls Jun 25–Jul 1).' }
    }.freeze

    CORE_KEYS = PREFERENCES.select { |_, v| v[:group] == :core }.keys.freeze
    BODY_KEYS = PREFERENCES.select { |_, v| v[:group] == :body }.keys.freeze
    KINK_KEYS = PREFERENCES.select { |_, v| v[:group] == :kink }.keys.freeze
    FETISH_KEYS = PREFERENCES.select { |_, v| v[:group] == :fetish }.keys.freeze
    EXTRA_KEYS = (BODY_KEYS + KINK_KEYS + FETISH_KEYS).freeze

    KEYWORDS = {
      'oral' => /\b(mouth|throat|suck\w*|lick\w*|tongue\w*|swallow\w*|blowjob|lips around)\b|\blaps? (at|up)\b|\blapp(ed|ing)\b/i,
      'vaginal' => /\b(pussy|cunt|vagina\w*|womb|clit\w*|folds)\b/i,
      'anal' => /\b(ass|asses|anus|anal|asshole|backdoor)\b/i,
      'breast_play' => /\b(breasts?|nipples?|tits|bust)\b/i,
      'knotting' => /\bknot\w*/i,
      'tentacles' => /\btentacle\w*/i,
      'bondage' => /\b(bind\w*|bound|restrain\w*|tied|shackle\w*|pinned|pins you)\b/i,
      'choking' => /\b(chok\w*|strangl\w*|air supply|cutting off your air|oxygen|around your (neck|throat)|squeez\w* your (neck|throat))\b/i,
      'exhibitionism' => /\b(public\w*|audience|onlookers|crowd|passersby|pass by|watching you|humiliat\w*)\b/i,
      'aphrodisiacs' => /\b(aphrodisiac\w*|drugg\w*)\b/i,
      'possession' => /\b(possess\w*|takes control|controls your)\b/i,
      'toys' => /\b(dildo\w*|vibrat\w*|toys?)\b/i,
      'cum_play' => /\b(creampie\w*|(cum|seed) (inside|into) (you|your)|fill\w* (you|your \w+)( up)? with ([a-z]+ )?(cum|seed)|(fill|pump)\w* you full|(cum|seed) (spill|drip|leak|flood|pour|run|ooz|trickl)\w*|(drenched|plastered|coated|covered|dripping) (in|with) (cum|seed))\b/i
    }.freeze

    NEUTRAL_SCENES = [
      'The moment blurs into a haze of heat and sensation.',
      'Warmth floods through you as the encounter plays out.',
      'You lose yourself for a while in pleasant, dizzy heat.',
      'Everything narrows to touch, breath, and a rising glow.'
    ].freeze

    BODY_SIZES = {
      'penis' => { label: 'Penis', requires: 'penis', options: %w[small average large], default: 'average' },
      'breasts' => { label: 'Breasts', requires: 'breasts', options: %w[flat a b c d e f], default: 'c',
                     option_labels: { 'flat' => 'Flat', 'a' => 'A cup', 'b' => 'B cup', 'c' => 'C cup',
                                      'd' => 'D cup', 'e' => 'E cup', 'f' => 'F cup' } },
      'butt' => { label: 'Butt', requires: nil, options: %w[small medium large huge], default: 'medium' }
    }.freeze

    # Saves made before the cup-size scale keep working.
    LEGACY_SIZE_MAP = {
      'breasts' => { 'small' => 'a', 'medium' => 'c', 'large' => 'e', 'huge' => 'f' }
    }.freeze

    def size_label(part, size)
      spec = BODY_SIZES[part.to_s] or return size.to_s

      (spec[:option_labels] || {}).fetch(size.to_s, size.to_s)
    end

    # Each holiday's opt-in theme. Untagged seasonal rooms still belong to it.
    SEASON_OPTIONS = {
      'halloween' => 'halloween_scares',
      'thanksgiving' => 'feast_excess',
      'christmas' => 'naughty_list',
      'new_year' => 'resolutions',
      'valentines' => 'heartbreak',
      'mardi_gras' => 'parade_filth',
      'easter' => 'spring_rut',
      'april_fools' => 'cruel_pranks',
      'may_day' => 'maypole_bind',
      'midsummer' => 'fairy_rings',
      'pride' => 'pride_excess'
    }.freeze

    def season_option(season)
      SEASON_OPTIONS[season.to_s]
    end

    def preference(key)
      PREFERENCES[key.to_s]
    end

    def resolve_key(input)
      norm = input.to_s.downcase.strip.gsub(/[\s-]+/, '_')
      return norm if PREFERENCES.key?(norm)

      PREFERENCES.find { |_, v| v[:label].downcase.gsub(/[^a-z]+/, '_').delete_suffix('_') == norm }&.first
    end

    def set!(player, key, value)
      saved = player.preferences.is_a?(Hash) ? player.preferences.dup : {}
      saved[key.to_s] = value ? true : false
      player.update(preferences: saved)
      Engine::Corruption.sync_option!(player) if key.to_s == 'corruption' && defined?(Engine::Corruption)
    end

    def preferences_for(player)
      saved = player.respond_to?(:preferences) && player.preferences.is_a?(Hash) ? player.preferences : {}
      PREFERENCES.to_h { |k, v| [k, saved.key?(k) ? saved[k] == true : v[:default]] }
    end

    def enabled?(player, key)
      return PREFERENCES.dig(key.to_s, :default) != false if player.nil?

      preferences_for(player).fetch(key.to_s, true)
    end

    def disabled_core(player)
      prefs = preferences_for(player)
      CORE_KEYS.reject { |k| prefs[k] }
    end

    def allowed_text?(player, text)
      disabled_core(player).none? { |k| KEYWORDS[k]&.match?(text.to_s) }
    end

    def pick(player, scenes, fallback: [])
      pool = Array(scenes).select { |s| allowed_text?(player, s) }
      pool = Array(fallback).select { |s| allowed_text?(player, s) } if pool.empty?
      pool.empty? ? NEUTRAL_SCENES.sample : pool.sample
    end

    def scrub!(player, log)
      return log if player.nil?

      Array(log).map! do |entry|
        scene = entry.is_a?(Hash) ? (entry[:scene] || entry['scene']) : nil
        next entry unless scene
        next entry if allowed_text?(player, scene)

        { scene: NEUTRAL_SCENES.sample }
      end
    end

    def applicable_sizes(player)
      parts = player.body_parts_list.map(&:to_s)
      BODY_SIZES.select { |_, v| v[:requires].nil? || parts.include?(v[:requires]) }
    end

    def size_of(player, part)
      spec = BODY_SIZES[part.to_s] or return nil
      saved = player.body_sizes.is_a?(Hash) ? player.body_sizes[part.to_s] : nil
      saved = LEGACY_SIZE_MAP.dig(part.to_s, saved) || saved
      spec[:options].include?(saved) ? saved : spec[:default]
    end

    def step_size(player, part, delta)
      spec = BODY_SIZES[part.to_s] or return [nil, nil]
      old = size_of(player, part)
      index = (spec[:options].index(old) + delta).clamp(0, spec[:options].size - 1)
      [old, spec[:options][index]]
    end

    def max_size?(player, part)
      spec = BODY_SIZES[part.to_s] or return true
      size_of(player, part) == spec[:options].last
    end
  end
end
