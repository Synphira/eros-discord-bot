# frozen_string_literal: true

module Engine
  # Named equipment tiers. The database still stores the old 1–5 rank so
  # sorting stays stable. Display collapses that rank into four names.
  module ItemRarity
    # Add future legendaries here. The codex catalogue and the obtain
    # achievement both read this list, so a new name is tracked automatically.
    CATALOG = [
      {
        name: "Covar's Seam Ripper",
        hint: 'Buy it from Nerys after the dress is restored onto Covar.'
      },
      {
        name: 'The Returned Needle',
        hint: 'Buy it from Nerys after the hidden Saint story is finished.'
      },
      {
        name: 'Vow of the Second Wedding',
        hint: 'Buy it from Nerys after Syn\'s second wedding.'
      },
      {
        name: "Listener's Mantle",
        hint: 'Buy it from Nerys after Madame Vex keeps the Original.'
      },
      {
        name: 'Crown of the Seven Sins',
        hint: 'Buy it from Nerys after beating Lust at the end of the seven-sin climb.'
      },
      {
        name: "Throne's Mercy",
        hint: 'Eros gives this blade to the delver who protected her from Aurelle.'
      },
      {
        name: 'Angel Feather',
        hint: 'Buy it from Nerys after Aurelle is taken by Eros.'
      }
    ].freeze

    LEGENDARY_NAMES = CATALOG.map { |entry| entry[:name] }.freeze
    SEAM_RIPPER = "Covar's Seam Ripper"
    LISTENER_MANTLE = "Listener's Mantle"
    THRONE_MERCY = "Throne's Mercy"
    ANGEL_FEATHER = 'Angel Feather'

    module_function

    def legendary?(name)
      LEGENDARY_NAMES.include?(name.to_s)
    end

    # A story choice can close one legendary for good. Vex's dress ending
    # keeps either the Seam Ripper or Listener's Mantle closed. Aurelle's
    # throne choice keeps either Throne's Mercy or Angel Feather closed.
    # Before that choice, both still count.
    def locked_out?(player, name)
      case name.to_s
      when SEAM_RIPPER
        player.tracker_hash['vex_ending'].to_s == 'keep'
      when LISTENER_MANTLE
        player.tracker_hash['vex_ending'].to_s == 'mannequin'
      when THRONE_MERCY
        player.tracker_hash['aurelle_path'].to_s == 'angel'
      when ANGEL_FEATHER
        player.tracker_hash['aurelle_path'].to_s == 'eros'
      else
        false
      end
    end

    def shelf_names(player)
      obtained = obtained_names(player)
      LEGENDARY_NAMES.reject { |name| locked_out?(player, name) && !obtained.include?(name) }
    end

    # Remember every legendary the delver currently holds, including one
    # bought before this catalogue existed.
    def note_owned!(player)
      owned = player.equipment.map(&:name).select { |name| legendary?(name) }
      owned.each { |name| player.remember!('legendaries_obtained', name) }
      owned
    end

    def obtained_names(player)
      note_owned!(player)
      Array(player.tracker_hash['legendaries_obtained']).map(&:to_s) & LEGENDARY_NAMES
    end

    def catalog(player)
      obtained = obtained_names(player)
      names = shelf_names(player)
      CATALOG.filter_map do |entry|
        next unless names.include?(entry[:name])

        entry.merge(obtained: obtained.include?(entry[:name]))
      end
    end

    def rank(item)
      legendary?(item.name) ? 9 : item.rarity.to_i
    end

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
