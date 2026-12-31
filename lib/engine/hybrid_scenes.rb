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
      body: /\b(body|skin|hips|thighs|tail|ears|horns|wings|fur|scales|belly)\b/i
    }.freeze

    SEX = /\b(cock|pussy|cunt|clit|fuck|fucks|fucking|cum|cums|knot|ass|breasts?|nipples?|submit|ride|riding|mouth|milked|milking)\b/i

    # Extra scene traits that belong to a form even when the look list
    # does not spell them out. Puppy knots only show if the delver has a cock.
    EXTRA = {
      'puppy' => { penis: ['knotted cock'] },
      'hucow' => { breasts: ['heavier breasts', 'lactating'] },
      'lamia' => { body: ['scaled hips', 'long serpent tail'] },
      'bunny' => { body: ['powder-soft fur along the hips', 'cotton tail'] },
      'centaur' => { body: ['sleek equine lower body'] },
      'pig' => { body: ['plush belly'] }
    }.freeze

    SEX_BEATS = {
      'kitten' => 'Your cat ears flatten and your cat tail lashes while this body is used.',
      'puppy' => 'Your floppy ears bounce and your wagging tail will not stay still.',
      'hucow' => 'Your cow tail flicks and your small horns tip with every pull.',
      'harpy' => 'Your feathered wings twitch and your clawed feet scrape the floor.',
      'slimekin' => 'Your semi-translucent skin ripples and your amorphous limbs lose their shape around the touch.',
      'succubus' => 'Your small wings shiver and your tail curls while the hunger answers.',
      'incubus' => 'Your small wings flex and your small horns catch the light while you take it.',
      'imp' => 'Your wings flick and your tail lashes, small stature writhing into the use.',
      'dryad' => 'Your bark skin warms and the leaves in hair tremble.',
      'alraune' => 'Your petal-like skin flushes and your vine hair reaches for more.',
      'living_doll' => 'Your porcelain skin clicks at the joints and your glass eyes stay open.',
      'furniture' => 'Your wood-like skin takes the use the way a made thing takes weight.',
      'vampire' => 'Your fangs show and your red eyes stay locked while your pale skin heats.',
      'ghost' => 'Your translucent body flickers and your cold touch still answers.',
      'latexdoll' => 'Your rubber skin shines and your seamless body takes every mark.',
      'rubberslime' => 'Your shiny translucent skin stretches and your amorphous shape gives around the touch.',
      'angel' => 'Your feathered wings flare and your soft halo shakes while the light fails to keep you clean.',
      'eldritch_bride' => 'Your tentacle hair reaches and your suckered fingertips clutch while the second shadow watches.',
      'weaver' => 'Your eight dark eyes stay open and silk still clings to your fingertips.',
      'lamia' => 'Your long serpent tail coils and your scaled hips roll into the use.',
      'kitsune' => 'Your fox ears pin back and your three flourishing tails wrap around the body being used.',
      'hoard_dragon' => 'Your curved horns tip and your scaled forearms clutch while smoke leaves your breath.',
      'gargoyle' => 'Your smooth stone skin takes the touch and your small folded wings twitch.',
      'mycelian' => 'Your mushroom-cap hair sheds a sweet haze and your spore-dusted skin glows.',
      'centaur' => 'Your glossy tail lashes while your sleek equine lower body takes the use.',
      'siren' => 'Your iridescent scale flecks flash and your hair that moves like water clings while the song breaks.',
      'minotaur' => 'Your broad curved horns lower and the gold nose ring tugs while the heavy body is used.',
      'clockwork_maid' => 'The brass key at your back keeps turning and your porcelain-smooth joints tick through the use.',
      'porcelain_muse' => 'Your glazed porcelain skin takes the touch and the gold-healed cracks catch the light.',
      'bone_marionette' => 'The strings at your joints jerk and your painted smile stays while the body is used.',
      'syn_fae' => 'Your drooping smoked-glass black wings sag and your platinum hair falls into your face.',
      'pig' => 'Your curly tail wags and your soft floppy ears flop while the plush belly is used.',
      'bunny' => 'Your long ears tremble and your cotton tail pops while powder-soft fur along the hips is used.',
      'jellyfish' => 'Your soft bell-dome crown pulses and your trailing oral arms glow faintly against the touch.',
      'oni' => 'Your short thick horns dip and your tusks show while the crimson skin heats.',
      'gorgon' => 'Your living serpent hair hisses and your slit-pupil eyes stay open.'
    }.freeze

    module_function

    def annotate_log!(player, log)
      Array(log).map! do |entry|
        if entry.is_a?(Hash)
          key = entry.key?(:scene) ? :scene : (entry.key?('scene') ? 'scene' : nil)
          next entry unless key

          entry.merge(key => annotate(player, entry[key]))
        else
          annotate(player, entry)
        end
      end
    end

    def annotate(player, text, sex: false)
      text = text.to_s
      return text if player.nil? || text.empty?

      form = TransformationSystem.active(player)
      return text unless form

      sexual = sex || sex_scene?(text)
      mentioned = mentioned_regions(text)
      mentioned << :body if sexual && !mentioned.include?(:body)
      return text if mentioned.empty?

      traits = traits_for(player, form, mentioned)
      rewritten = traits.empty? ? text : weave(text, traits)
      sexual ? dress_sex_scene(player, form, rewritten, force: true) : rewritten
    end

    def sex_scene?(text)
      text.to_s.match?(SEX)
    end

    def dress_sex_scene(player, form, text, force: false)
      return text unless force || sex_scene?(text)
      key = player.active_transformation_key.to_s
      beat = SEX_BEATS[key]
      return text if beat.to_s.empty? || text.include?(beat)
      return text if form_visible?(text, form)

      "#{text.rstrip} #{beat}"
    end

    def form_visible?(text, form)
      down = text.to_s.downcase
      Array(form[:appearance]).any? do |trait|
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
