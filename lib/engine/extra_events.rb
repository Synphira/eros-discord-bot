# frozen_string_literal: true

module Engine
  module ExtraEvents
    KEYS = %w[milking_shrine swelling_fountain bloating_slime egg_chamber paddle_golem foot_idol].freeze

    TRACKERS = {
      'milking_shrine' => %w[being_milked_events lactation_events],
      'swelling_fountain' => %w[body_growth_events],
      'bloating_slime' => %w[inflation_events],
      'egg_chamber' => %w[oviposition_events],
      'paddle_golem' => %w[discipline_events],
      'foot_idol' => %w[foot_fetish_events],
      'edging_altar' => %w[chastity_events]
    }.freeze

    META = {
      'milking_shrine' => {
        name: 'Milking Shrine',
        blurb: 'brass pumps hiss rhythmically.',
        description: 'A padded stall full of brass pumps and suction cups designed to draw every drop of liquid from your body.'
      },
      'swelling_fountain' => {
        name: 'Swelling Fountain',
        blurb: 'water fizzes invitingly.',
        description: 'A fountain bubbling with potent transformation magic that makes your body parts swell dramatically.'
      },
      'bloating_slime' => {
        name: 'Bloating Slime',
        blurb: 'the floor softens and pulses beneath you.',
        description: 'A gelatinous slime that forces its way into every entrance it can find and swells inside you, stretching you fuller and fuller.'
      },
      'egg_chamber' => {
        name: 'Egg Chamber',
        blurb: 'a pulsating ovipositor awaits.',
        description: 'A strange creature with a thick, ribbed ovipositor that desperately needs to implant its eggs in a warm body.'
      },
      'paddle_golem' => {
        name: 'Paddle Golem',
        blurb: 'a wooden golem holds a paddle.',
        description: 'A rough-hewn golem that wants to bend you over its knee and spank you until you are squirming, soaked, and begging it to keep count.'
      },
      'edging_altar' => {
        name: 'Edging Altar',
        blurb: 'an altar glows with patient light.',
        description: 'Glowing runes coil around your wrists as you touch the altar. A voice purrs that you may feel everything — except release...'
      },
      'foot_idol' => {
        name: 'Foot Idol',
        blurb: 'a stone foot glows with power.',
        description: 'A giant stone foot that radiates magical energy, demanding worship through intense foot-focused pleasure.'
      }
    }.freeze

    SIZE_WORDS = {
      'penis' => { 'small' => 'petite', 'average' => 'eager', 'large' => 'heavy, thick' },
      'breasts' => { 'flat' => 'flat', 'a' => 'small, perky', 'b' => 'perky', 'c' => 'firm', 'd' => 'heavy',
                     'e' => 'huge', 'f' => 'enormous', 'small' => 'perky', 'medium' => 'firm', 'large' => 'heavy',
                     'huge' => 'enormous' },
      'butt' => { 'small' => 'tight', 'medium' => 'round', 'large' => 'plump', 'huge' => 'enormous' }
    }.freeze

    DENIAL_CAP = Player::CLIMAX_THRESHOLD - 5

    module_function

    def meta(type)
      META[type.to_s]
    end

    def size_word(player, part)
      SIZE_WORDS.dig(part, Engine::ContentOptions.size_of(player, part)) || ''
    end

    def reward!(player, lp, lust, log)
      player.gain_lp!(lp) if lp.positive?
      player.gain_lust!(lust)
      bits = []
      bits << "**+#{lp} LP**" if lp.positive?
      bits << "lust **+#{lust}** (now #{player.lust})"
      log << bits.join(' · ')
    end

    def milkable?(player)
      parts = player.body_parts_list.map(&:to_s)
      (parts & %w[breasts penis]).any?
    end

    def apply!(player, type, level, log)
      parts = Engine::ChastitySystem.scene_parts(player)
      if type.to_s == 'milking_shrine' && !milkable?(player)
        log << { scene: 'The cups drift over you, searching for breasts or a cock to latch onto, then retreat with a disappointed hiss. ' \
                        'The shrine powers down, leaving you untouched.' }
        return
      end

      bump_trackers!(player, type)
      if type.to_s == 'milking_shrine' && player.tracker('nectar_met').positive?
        player.bump_tracker!('nectar_milkings')
        log << { scene: 'Sister Nectar herself adjusts the cups before they seal — the keeper of this ' \
                        'shrine, somehow already here. "Arrive tense," she murmurs, "leave drained."' }
      end
      case type
      when 'milking_shrine' then milking!(player, parts, level, log)
      when 'swelling_fountain' then swelling!(player, level, log)
      when 'bloating_slime' then bloating!(player, level, log)
      when 'egg_chamber' then eggs!(player, parts, level, log)
      when 'paddle_golem' then paddle!(player, level, log)
      when 'foot_idol' then feet!(player, level, log)
      end
    end

    def bump_trackers!(player, type)
      Array(TRACKERS[type.to_s]).each { |t| player.bump_tracker!(t) }
    end

    def milking!(player, parts, level, log)
      breasts = parts.include?('breasts')
      bonus = 0
      if breasts
        size = Engine::ContentOptions.size_of(player, 'breasts')
        log << { scene: "The brass cups settle over your #{size_word(player, 'breasts')} breasts and seal snugly. A slow, rhythmic " \
                        'suction coaxes milk from your nipples in thick, steady streams, filling the collection tubes with creamy white fluid.' }
        bonus += { 'flat' => 0, 'a' => 0, 'b' => 1, 'c' => 2, 'd' => 3, 'e' => 4, 'f' => 5 }.fetch(size, 0)
      end
      if parts.include?('penis')
        log << { scene: 'A soft sleeve descends and seals around your cock, pulsing in time with the pumps. It milks you with shameless ' \
                        'patience, drawing thick ropes from your tip again and again into the waiting tubes.' }
        bonus += 2
      elsif (caged = Engine::ChastitySystem.line(player, :milking))
        log << { scene: caged }
        bonus += 2
      end
      if breasts && parts.include?('penis')
        log << { scene: 'At last the rhythm eases. The cups pop free of your breasts and the sleeve slides off your cock ' \
                        'together, leaving both heavy, flushed and thoroughly drained as the shrine hums its approval.' }
      elsif breasts
        log << { scene: 'At last the rhythm eases. The cups release with a soft pop, leaving your breasts heavy, flushed and slick ' \
                        'with milk as the shrine hums its approval.' }
      elsif parts.include?('penis')
        log << { scene: 'At last the rhythm eases. The sleeve loosens and withdraws, leaving your cock twitching and thoroughly ' \
                        'drained as the shrine hums its approval.' }
      else
        log << { scene: 'At last the rhythm eases and the pumps fall silent, leaving your cock throbbing, untouched, behind ' \
                        'its cage — milked dry without ever being freed, as the shrine hums its approval.' }
      end
      lp = Engine::TransformationSystem.tagged_event_lp(player, 'lactation', 3 + (level / 3) + (bonus / 2))
      reward!(player, lp, 10 + (level / 2) + bonus, log)
    end

    def swelling!(player, level, log)
      growable = Engine::ContentOptions.applicable_sizes(player).keys.reject { |p| Engine::ContentOptions.max_size?(player, p) }
      if growable.empty?
        log << { scene: 'The water fizzes against your skin, but you are already as generously shaped as the tower allows. It settles for ' \
                        'making you tingle all over, your already massive assets bouncing with every step.' }
        reward!(player, 2, 6 + (level / 2), log)
        return
      end

      part = growable.sample
      old, new = Engine::ContentOptions.step_size(player, part, 1)
      sizes = player.body_sizes.is_a?(Hash) ? player.body_sizes.dup : {}
      player.update(body_sizes: sizes.merge(part => new))
      label = Engine::ContentOptions::BODY_SIZES[part][:label].downcase
      scene =
        case part
        when 'breasts'
          'Warmth pools in your chest as your breasts begin to swell dramatically. You watch in fascination as they expand through ' \
            'cup sizes, the skin stretching tight, your nipples darkening and turning rock hard as the growth continues until they ' \
            "settle at their new #{new} size."
        when 'butt'
          'Intense heat spreads through your ass and hips as your cheeks swell outward. You can feel them growing heavier and wider, ' \
            'the skin stretching, until your underwear rides deep into the crack of your expanded ass as your new curves settle.'
        when 'penis'
          'Your cock begins to lengthen and thicken dramatically. You watch as it grows, veins becoming more pronounced, the head ' \
            'swelling and flushing dark. Your balls swell too, hanging heavier between your legs.'
        else
          "Your #{label} begins to swell with alarming speed, the skin stretching tight as the magic works its changes. The sensation " \
            'is overwhelming as the growth continues.'
        end
      log << { scene: scene }
      log << "_Your #{label} grew: **#{old} → #{new}** (tonics in the shop's Potions aisle can change it further)._"

      reward!(player, 3, 8 + (level / 2), log)
    end

    def bloating!(player, level, log)
      log << { scene: 'The slime suddenly surges into your mouth, forcing its way down your throat in thick, pulsing gulps. You can feel ' \
                      'it expanding inside your stomach, filling you completely. Your belly begins to swell outward, stretching ' \
                      'obscenely taut as the creature pumps more and more of itself into you.' }
      log << { scene: 'Another tendril of slime forces its way between your cheeks and deep into your ass, the cool gelatinous mass ' \
                      'filling you from the other side. Stuffed from both ends, you can barely breathe, your distended belly round ' \
                      'and heavy as it rocks you with every obscene slosh inside you.' }
      log << { scene: 'Content at last, the slime begins to slowly withdraw, the sensation of its departure as intense as its entry. As it ' \
                      'leaves your ass with a wet sucking sound, your body collapses inward, leaving you trembling, dripping and empty.' }
      reward!(player, 4 + (level / 3), 12 + (level / 2), log)
    end

    def eggs!(player, _parts, level, log)
      log << { scene: 'The creature guides you onto all fours, and its thick, ribbed ovipositor presses against your ' \
                      'asshole. It eases in slow and slick, the ridges stroking you open as it sinks deep into your ass. ' \
                      'One by one, warm, fist-sized eggs travel down the tube, each one stretching you deliciously wide ' \
                      'as it slips inside.' }
      log << { scene: 'The eggs settle deep in your ass, each one making your belly swell a little more. You can feel ' \
                      'them shifting inside you, their smooth shells pressing snugly against each other. The creature ' \
                      'chirps happily, its ovipositor still buried in you as it deposits the last egg, then slides free ' \
                      'and leaves you full, flushed and gaping.' }
      log << { scene: 'A short while later the eggs begin to dissolve, their shells melting away into a warm, tingling sensation inside ' \
                      'you. The energy spreads through your body, leaving you feeling both full and empty at the same time.' }
      reward!(player, 5 + (level / 3), 14 + (level / 2), log)
    end

    def paddle!(player, level, log)
      size = Engine::ContentOptions.size_of(player, 'butt')
      log << { scene: "The golem bends you over its knee and bares your #{size_word(player, 'butt')} ass to the room. The wooden paddle " \
                      'lands with a crack that echoes off the stone, and your hips buck at every swat, heat blooming hotter across ' \
                      'your cheeks. By the tenth you are grinding against its hard wooden thigh, gasping and shamelessly wet.' }
      extra = { 'small' => 0, 'medium' => 1, 'large' => 2, 'huge' => 3 }.fetch(size, 0)
      log << { scene: 'After twenty counted swats the golem sets the paddle aside and rubs slow, heavy circles over your heated, ' \
                      'tingling cheeks, its rough wooden fingers dipping teasingly between them to find how soaked the spanking ' \
                      'left you. It nods, satisfied, and lets you up on trembling legs.' }
      player.adjust_defiance!(-3)
      log << "The relentless spanking costs you **3** defiance. (now #{player.defiance}/#{player.max_defiance})"
      reward!(player, 3 + (level / 3) + extra, 8 + (level / 2) + (extra * 2), log)
    end

    def feet!(player, level, log)
      log << { scene: 'The stone foot comes to life, its toes separating and wrapping around your ankles. It lifts your feet to a mouth ' \
                      'of living stone, where a rough tongue begins to lick your soles with relentless intensity, probing every ' \
                      'sensitive spot between your toes.' }
      log << { scene: 'Stone lips close around each of your toes in turn, sucking with firm pressure while the tongue explores your ' \
                      'arches in impossibly wet strokes. The pleasure builds to an unbearable intensity as it focuses on your most ' \
                      'sensitive spots.' }
      log << { scene: 'When your boots slide back on, your feet are still tingling and sensitive. Every step sends residual pleasure ' \
                      'through your body, making it hard to walk straight as you remember the stone tongue that worshipped you so ' \
                      'thoroughly.' }
      reward!(player, 3 + (level / 3), 8 + (level / 2), log)
    end

    def edging_turn!(player, parts, turn, log)
      penis = parts.include?('penis')
      vagina = parts.include?('vagina')
      scene =
        case turn
        when 1
          touch =
            if penis && vagina then 'They wrap around your cock and slip over your clit at once, stroking both in a steady rhythm'
            elsif penis then 'They wrap around the head of your cock and stroke in a steady rhythm'
            elsif vagina then 'They find your clit and circle it in a steady rhythm'
            else 'They find every sensitive spot you have left and work it in a steady rhythm'
            end
          'Ghostly hands force your legs apart, invisible fingers tracing circles over your most sensitive places, building heat ' \
            "with maddening patience. #{touch}, bringing you right to the edge of orgasm but never letting you fall."
        when 2
          state =
            if penis && vagina then 'your cock throbbing and your cunt dripping'
            elsif penis then 'your cock throbbing'
            elsif vagina then 'your cunt dripping'
            else 'your whole body aching'
            end
          'The runes pulse brightly, forcing you right to the brink with overwhelming pleasure. They hold you there, trembling, ' \
            "#{state} as they deny you release."
        else
          'The voice laughs softly as it pulls you back from the edge one final time, then releases the runes. Your body collapses, ' \
            'unsatisfied and desperate for more.'
        end
      log << { scene: scene }
      if turn == 2
        caged = Engine::ChastitySystem.line(player, :edging)
        if caged
          log << { scene: caged }
        elsif penis
          log << { scene: 'Your cock flushes dark and strains, leaking and desperate for a release that will not come.' }
        end
      end
      gained = [10 + (turn * 5), DENIAL_CAP - player.lust].min
      player.gain_lust!(gained) if gained.positive?
      lp = 2 + turn
      player.gain_lp!(lp)
      log << "Denied, you earn **+#{lp} LP**. Lust held at `#{player.lust}` — just short of release."
    end
  end
end
