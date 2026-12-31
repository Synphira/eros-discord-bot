# frozen_string_literal: true

require_relative 'transformation_system'
require_relative 'chastity_system'

module Engine
  # When a trap, event, or fight mentions the delver's body, name the
  # matching traits of the hybrid form they are wearing. Sex scenes that
  # never name those traits still get a short beat from the worn form.
  module HybridScenes
    REGIONS = {
      penis: /\b(cock|cocks|penis|shaft|knot|knotted)\b/i,
      vagina: /\b(pussy|cunt|clit|folds|vagina)\b/i,
      breasts: /\b(breast|breasts|nipple|nipples|chest|milk|lactat\w*)\b/i,
      anus: /\b(ass|anus|rim|hole)\b/i,
      body: /\b(body|skin|hips|thighs|tail|ears|horns|wings|fur|scales|belly|nose|paws?|claws?|fangs?|hair)\b/i
    }.freeze

    SEX = /\b(cock|pussy|cunt|clit|fuck|fucks|fucking|cum|cums|knot|ass|breasts?|nipples?|submit|ride|riding|mouth|milked|milking|thrust|thrusts)\b/i

    # Extra scene traits that belong to a form even when the look list
    # does not spell them out. Puppy knots only show if the delver has a cock.
    EXTRA = {
      'kitten' => { body: ['slit pupils', 'soft pawpads'] },
      'puppy' => { penis: ['knotted cock'], body: ['warm fur', 'eager pant'] },
      'hucow' => { breasts: ['heavier breasts', 'lactating'], body: ['wet cow nose'] },
      'harpy' => { body: ['downy chest feathers'] },
      'slimekin' => { body: ['cool gel skin'] },
      'succubus' => { body: ['spade-tipped tail'] },
      'incubus' => { body: ['spade-tipped tail'] },
      'imp' => { body: ['barbed tail'] },
      'dryad' => { body: ['sap-sweet scent'] },
      'alraune' => { body: ['nectar-damp petals'] },
      'living_doll' => { body: ['painted blush'] },
      'furniture' => { body: ['polished grain'] },
      'vampire' => { body: ['cool undead skin'] },
      'ghost' => { body: ['faint grave-chill'] },
      'latexdoll' => { body: ['painted latex shine'] },
      'rubberslime' => { body: ['tacky stretch'] },
      'angel' => { body: ['warm halo-light'] },
      'eldritch_bride' => { body: ['slick suckers'] },
      'weaver' => { body: ['silk-wet fingertips'] },
      'lamia' => { body: ['scaled hips', 'long serpent tail', 'forked tongue'] },
      'kitsune' => { body: ['foxfire at the tails'] },
      'hoard_dragon' => { body: ['warm scales'] },
      'gargoyle' => { body: ['cool stone hide'] },
      'mycelian' => { body: ['sweet spore haze'] },
      'centaur' => { body: ['sleek equine lower body', 'glossy tail'] },
      'siren' => { body: ['salt-wet scales'] },
      'minotaur' => { body: ['hot bovine breath'] },
      'clockwork_maid' => { body: ['warm brass joints'] },
      'porcelain_muse' => { body: ['cool glaze'] },
      'bone_marionette' => { body: ['clicking joints'] },
      'syn_fae' => { body: ['inked parlour skin'] },
      'pig' => { body: ['plush belly', 'wet snout'] },
      'bunny' => { body: ['powder-soft fur along the hips', 'cotton tail', 'twitching nose'] },
      'jellyfish' => { body: ['cool trailing fronds'] },
      'oni' => { body: ['hot crimson skin'] },
      'gorgon' => { body: ['hissing serpent hair'] }
    }.freeze

    SEX_BEATS = {
      'kitten' => [
        'Your cat ears flatten as the use goes on.',
        'Your cat tail lashes once against the floor.',
        'A rough purr catches in your throat.',
        'Your slit pupils blow wide.',
        'Soft pawpads flex and curl.'
      ],
      'puppy' => [
        'Your floppy ears bounce with every push.',
        'Your wagging tail thumps the stone, helpless and eager.',
        'Your keen nose fills with the smell of the body using you.',
        'Padded palms scrabble for purchase.',
        'Your knot throbs, shameless and full.'
      ],
      'hucow' => [
        'Your cow tail flicks while milk beads at your heavier breasts.',
        'Your small horns tip with every pull.',
        'Warm milk runs down the curve of your chest.',
        'Your wet cow nose flares at the heat.'
      ],
      'harpy' => [
        'Your feathered wings twitch and half-spread.',
        'Clawed feet scrape the floor for balance.',
        'Downy chest feathers lift with your breath.'
      ],
      'slimekin' => [
        'Your semi-translucent skin ripples around the touch.',
        'Amorphous limbs lose their shape and cling.',
        'Cool gel skin takes every mark and slowly forgets it.'
      ],
      'succubus' => [
        'Your small wings shiver.',
        'Your spade-tipped tail curls around the nearest limb.',
        'Supernatural beauty only makes the hunger look sweeter.'
      ],
      'incubus' => [
        'Your small wings flex.',
        'Your small horns catch the light while you take it.',
        'Supernatural charm makes the surrender look invited.'
      ],
      'imp' => [
        'Your wings flick.',
        'Your barbed tail lashes.',
        'Small stature writhes into the use.'
      ],
      'dryad' => [
        'Your bark skin warms.',
        'Leaves in your hair tremble.',
        'Root-like feet dig into the stone.',
        'A sap-sweet scent rises off you.'
      ],
      'alraune' => [
        'Your petal-like skin flushes.',
        'Vine hair reaches for more.',
        'Sweet scent thickens in the air.',
        'Nectar-damp petals cling to the touch.'
      ],
      'living_doll' => [
        'Your porcelain skin clicks at the joints.',
        'Glass eyes stay open.',
        'Painted blush never quite hides the heat.'
      ],
      'furniture' => [
        'Your wood-like skin takes the use the way a made thing takes weight.',
        'Your functional shape holds still and lets it happen.',
        'Polished grain warms under the hands on you.'
      ],
      'vampire' => [
        'Your fangs show.',
        'Red eyes stay locked while pale skin heats.',
        'Cool undead skin drinks the warmth of the body on you.'
      ],
      'ghost' => [
        'Your translucent body flickers.',
        'Cold touch still answers.',
        'You float a little higher, then sink back into the use.'
      ],
      'latexdoll' => [
        'Rubber skin shines.',
        'Your seamless body takes every mark.',
        'The featureless face still somehow looks wrecked.'
      ],
      'rubberslime' => [
        'Shiny translucent skin stretches.',
        'Your amorphous shape gives around the touch.',
        'Tacky stretch clings and then slowly lets go.'
      ],
      'angel' => [
        'Feathered wings flare.',
        'Your soft halo shakes.',
        'Radiant skin fails to keep you clean.'
      ],
      'eldritch_bride' => [
        'Tentacle hair reaches.',
        'Suckered fingertips clutch.',
        'Star-flecked eyes stay open while the second shadow watches.'
      ],
      'weaver' => [
        'Eight dark eyes stay open.',
        'Silk still clings to your fingertips.',
        'Chitin-kissed forearms flex and hold.'
      ],
      'lamia' => [
        'Your long serpent tail coils.',
        'Scaled hips roll into the use.',
        'A forked tongue tastes the air.',
        'Heat-sensing gaze tracks every movement.'
      ],
      'kitsune' => [
        'Fox ears pin back.',
        'Three flourishing tails wrap around the body being used.',
        'Quick golden eyes go soft and bright.'
      ],
      'hoard_dragon' => [
        'Curved horns tip.',
        'Scaled forearms clutch.',
        'Smoke leaves your breath.',
        'Gem-bright eyes stay greedy even like this.'
      ],
      'gargoyle' => [
        'Smooth stone skin takes the touch.',
        'Small folded wings twitch.',
        'Chiseled features hold, then crack into want.'
      ],
      'mycelian' => [
        'Mushroom-cap hair sheds a sweet haze.',
        'Spore-dusted skin glows.',
        'Glowing gill patterns pulse with your breath.'
      ],
      'centaur' => [
        'Your glossy tail lashes.',
        'Sleek equine lower body takes the use.',
        'Hooves ring once on the stone and then go still.'
      ],
      'siren' => [
        'Iridescent scale flecks flash.',
        'Hair that moves like water clings.',
        'The song in your throat breaks into a wet sound.'
      ],
      'minotaur' => [
        'Broad curved horns lower.',
        'The gold nose ring tugs.',
        'Corded muscle under soft hide shudders.'
      ],
      'clockwork_maid' => [
        'The brass key at your back keeps turning.',
        'Porcelain-smooth joints tick through the use.',
        'The frilled apron is the only modest thing left on you.'
      ],
      'porcelain_muse' => [
        'Glazed porcelain skin takes the touch.',
        'Painted lashes flutter.',
        'Fine cracks healed with gold catch the light.'
      ],
      'bone_marionette' => [
        'Strings at your joints jerk.',
        'Ball-jointed wrists go slack.',
        'The painted smile stays while the body is used.'
      ],
      'syn_fae' => [
        'Drooping smoked-glass black wings sag.',
        'Platinum hair falls into your face.',
        'Heavy-lidded violet eyes stay knowing.',
        'Inked and pierced skin takes every mark.'
      ],
      'pig' => [
        'Your curly tail wags.',
        'Soft floppy ears flop.',
        'The plush belly is used without mercy.',
        'Your wet snout huffs.'
      ],
      'bunny' => [
        'Long ears tremble.',
        'Your cotton tail pops.',
        'Digitigrade calves shake.',
        'Powder-soft fur along the hips is used.'
      ],
      'jellyfish' => [
        'Your soft bell-dome crown pulses.',
        'Trailing oral arms glow faintly against the touch.',
        'Translucent fringe-hair drifts.',
        'Faint bioluminescence brightens and then gutters.'
      ],
      'oni' => [
        'Short thick horns dip.',
        'Tusks show while crimson skin heats.',
        'Iron club calluses scrape the stone.'
      ],
      'gorgon' => [
        'Living serpent hair hisses.',
        'Slit-pupil eyes stay open.',
        'Scale-dusted cheekbones flush.',
        'The gaze that pins goes soft and hungry.'
      ]
    }.freeze

    module_function

    def annotate_log!(player, log)
      used = []
      entries = Array(log)
      sexual_log = entries.any? do |entry|
        text = entry.is_a?(Hash) ? (entry[:scene] || entry['scene']) : entry
        sex_scene?(text)
      end
      entries.map! do |entry|
        if entry.is_a?(Hash)
          key = entry.key?(:scene) ? :scene : (entry.key?('scene') ? 'scene' : nil)
          next entry unless key

          entry.merge(key => annotate(player, entry[key], sex: sexual_log, used: used))
        else
          annotate(player, entry, used: used)
        end
      end
    end

    def annotate(player, text, sex: false, used: nil)
      text = text.to_s
      return text if player.nil? || text.empty?
      return text if system_line?(text)

      form = TransformationSystem.active(player)
      return text unless form

      sexual = sex || sex_scene?(text)
      mentioned = mentioned_regions(text)
      mentioned << :body if sexual && !mentioned.include?(:body)
      return text if mentioned.empty?

      traits = traits_for(player, form, mentioned)
      rewritten = traits.empty? ? text : weave(text, traits)
      sexual ? dress_sex_scene(player, form, rewritten, force: true, used: used) : rewritten
    end

    def sex_scene?(text)
      line = text.to_s
      return false if system_line?(line)

      line.match?(SEX)
    end

    def system_line?(text)
      line = text.to_s
      line.match?(/\A\*\*Condition —/) ||
        line.match?(/fades as your body changes size/i) ||
        line.match?(/\A\*\*(New title unlocked|Achievement unlocked):/) ||
        line.match?(/\AYou unlocked \*\*\d+\*\* achievements/) ||
        line.match?(/LP on submit/i)
    end

    def dress_sex_scene(player, form, text, force: false, used: nil)
      return text unless force || sex_scene?(text)
      return text if form_visible?(text, form, player.active_transformation_key)

      beat = pick_beat(player, text, used)
      return text if beat.to_s.empty? || text.include?(beat)

      used << beat if used
      "#{text.rstrip} #{beat}"
    end

    def pick_beat(player, text, used)
      key = player.active_transformation_key.to_s
      pool = Array(SEX_BEATS[key])
      return nil if pool.empty?

      parts = ChastitySystem.scene_parts(player).map(&:to_s)
      pool = pool.reject { |beat| beat.match?(/cock|knot/i) } unless parts.include?('penis')
      pool = pool.reject { |beat| beat.match?(/breast|milk|lactat/i) } unless parts.include?('breasts')
      return nil if pool.empty?

      used = Array(used)
      regions = mentioned_regions(text)
      preferred = pool.select { |beat| beat_fits?(beat, regions) }
      preferred = pool if preferred.empty?
      unused = preferred.reject { |beat| used.include?(beat) || text.include?(beat) }
      unused = pool.reject { |beat| used.include?(beat) || text.include?(beat) } if unused.empty?
      return unused.first if unused.size == 1

      unused[text.hash.abs % unused.size] unless unused.empty?
    end

    def beat_fits?(beat, regions)
      down = beat.to_s.downcase
      regions.any? do |region|
        case region
        when :penis then down.match?(/cock|knot/)
        when :vagina then down.match?(/pussy|cunt|hips/)
        when :breasts then down.match?(/breast|milk|chest/)
        when :anus then down.match?(/tail|hips/)
        else down.match?(/tail|ears|wings|horns|skin|hair|fur|belly|eyes|nose/)
        end
      end
    end

    def form_visible?(text, form, key = nil)
      down = text.to_s.downcase
      extras = EXTRA.fetch(key.to_s, {})
      extras = Array(form[:combo]).each_with_object({}) do |form_key, memo|
        EXTRA.fetch(form_key.to_s, {}).each do |region, list|
          memo[region] = (Array(memo[region]) + list).uniq
        end
      end if form[:chimera]
      traits = Array(form[:appearance]) + extras.values.flatten
      traits.any? do |trait|
        phrase = trait.to_s.downcase.strip
        !phrase.empty? && down.include?(phrase)
      end
    end

    # Put the trait into the sentence itself. "your cock" becomes
    # "your knotted cock" instead of a separate traits line.
    def weave(text, traits)
      rewritten = text.dup
      traits.each do |trait|
        noun = trait_noun(trait)
        next unless noun

        pattern = /\byour #{Regexp.escape(noun)}\b/i
        next unless rewritten.match?(pattern)
        next if rewritten.downcase.include?(trait.downcase)

        rewritten = rewritten.sub(pattern, "your #{trait}")
      end

      if traits.include?('lactating') && rewritten.match?(/\bbreasts?\b/i) && !rewritten.match?(/lactat/i)
        rewritten = rewritten.sub(/\byour ((?:[\w-]+, )*[\w-]+ )?breasts\b/i) do
          phrase = Regexp.last_match(1).to_s.strip
          if phrase.empty?
            'your lactating breasts'
          elsif phrase.include?('lactating')
            "your #{phrase} breasts"
          else
            "your #{phrase.sub(/,\z/, '')}, lactating breasts"
          end
        end
      end

      rewritten
    end

    def trait_noun(trait)
      text = trait.to_s.downcase
      return 'cock' if text.include?('cock')
      return 'breasts' if text.include?('breast')
      return 'hips' if text.include?('hip')
      return 'thighs' if text.include?('thigh')
      return 'belly' if text.include?('belly')
      return 'tail' if text.include?('tail')
      return 'ears' if text.include?('ear')
      return 'horns' if text.include?('horn')
      return 'wings' if text.include?('wing')
      return 'skin' if text.include?('skin')
      return 'hair' if text.include?('hair')
      return 'nose' if text.include?('nose')
      return 'body' if text.include?('body')

      nil
    end

    def mentioned_regions(text)
      REGIONS.select { |_region, pattern| text.match?(pattern) }.keys
    end

    def traits_for(player, form, regions)
      parts = ChastitySystem.scene_parts(player).map(&:to_s)
      key = form[:chimera] ? nil : player.active_transformation_key.to_s
      extras = EXTRA.fetch(key, {}).dup
      if form[:chimera]
        Array(form[:combo]).each do |form_key|
          EXTRA.fetch(form_key.to_s, {}).each do |region, list|
            extras[region] = (Array(extras[region]) + list).uniq
          end
        end
      end

      wanted = []
      regions.each do |region|
        next if region == :penis && !parts.include?('penis')
        next if region == :vagina && !parts.include?('vagina')
        next if region == :breasts && !parts.include?('breasts')
        next if region == :anus && !parts.include?('anus')

        wanted.concat(Array(extras[region]))
        wanted.concat(appearance_for(form, region))
      end
      wanted.map(&:to_s).uniq
    end

    def appearance_for(form, region)
      Array(form[:appearance]).select { |trait| region_for(trait) == region }
    end

    def region_for(trait)
      text = trait.to_s.downcase
      return :penis if text.match?(/cock|knot/)
      return :breasts if text.match?(/breast|lactat|udder|milk/)
      return :vagina if text.match?(/pussy|cunt/)
      return :body
    end
  end
end
