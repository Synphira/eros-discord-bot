# frozen_string_literal: true

require_relative 'transformation_system'
require_relative 'chastity_system'

module Engine
  # When a trap, event, or fight mentions the delver's body, name the
  # matching traits of the hybrid form they are wearing.
  module HybridScenes
    REGIONS = {
      penis: /\b(cock|cocks|penis|shaft|knot|knotted)\b/i,
      vagina: /\b(pussy|cunt|clit|folds|vagina)\b/i,
      breasts: /\b(breast|breasts|nipple|nipples|chest|milk|lactat\w*)\b/i,
      anus: /\b(ass|anus|rim|hole)\b/i,
      body: /\b(body|skin|hips|thighs|tail|ears|horns|wings|fur|scales)\b/i
    }.freeze

    # Extra scene traits that belong to a form even when the look list
    # does not spell them out. Puppy knots only show if the delver has a cock.
    EXTRA = {
      'puppy' => { penis: ['knotted cock'] },
      'hucow' => { breasts: ['heavier breasts', 'lactating'] }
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

    def annotate(player, text)
      text = text.to_s
      return text if player.nil? || text.empty?

      form = TransformationSystem.active(player)
      return text unless form

      mentioned = mentioned_regions(text)
      return text if mentioned.empty?

      traits = traits_for(player, form, mentioned)
      return text if traits.empty?

      weave(text, traits)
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
      return 'tail' if text.include?('tail')
      return 'ears' if text.include?('ear')
      return 'horns' if text.include?('horn')
      return 'wings' if text.include?('wing')
      return 'skin' if text.include?('skin')
      return 'hair' if text.include?('hair')

      nil
    end

    def mentioned_regions(text)
      REGIONS.select { |_region, pattern| text.match?(pattern) }.keys
    end

    def traits_for(player, form, regions)
      parts = ChastitySystem.scene_parts(player).map(&:to_s)
      key = form[:chimera] ? nil : player.active_transformation_key.to_s
      extras = EXTRA.fetch(key, {})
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
