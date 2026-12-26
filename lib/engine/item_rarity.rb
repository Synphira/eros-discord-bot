# frozen_string_literal: true

module Engine
  # Named equipment tiers. The database still stores the old 1–5 rank so
  # sorting stays stable. Display collapses that rank into four names.
  # Covar's Seam Ripper is the only Legendary piece for now.
  module ItemRarity
    LEGENDARY_NAMES = ["Covar's Seam Ripper"].freeze

    module_function

    def label(item_or_name, rarity = nil)
      name, rank =
        if item_or_name.respond_to?(:name)
          [item_or_name.name.to_s, item_or_name.rarity.to_i]
        else
          [item_or_name.to_s, rarity.to_i]
        end

      return 'Legendary' if LEGENDARY_NAMES.include?(name)

      case rank
      when 1 then 'Common'
      when 2 then 'Uncommon'
      else 'Rare'
      end
    end
  end
end
