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
        name: "Nerys's Open Book",
        hint: 'Finish The Grove Counter and clear the tower without defeating a monster.'
      },
      {
        name: "Pip's Framed Hinge",
        hint: 'Finish Pip\'s Frame and be caught by 100 traps.'
      },
      {
        name: "Fang's Carried Page",
        hint: 'Finish The Blank Wing and buy 15 of Fang\'s sketches.'
      },
      {
        name: "The Queen's Unanswered Petal",
        hint: 'Deliver the Queen\'s signed note, satisfy the Succubus Queen, and submit 40 times.'
      },
      {
        name: "Nectar's Kept Pour",
        hint: 'Finish Lacta\'s Frame and be milked 25 times.'
      },
      {
        name: "The Dryad's Season Fruit",
        hint: 'Choose the grove ending and face the Verdant Dryad.'
      },
      {
        name: "The Lich's Corrected Page",
        hint: 'Satisfy the Lich Lord and acquire 15 different curses.'
      },
      {
        name: "Alpha's Borrowed Scent",
        hint: 'Satisfy the Alpha Beast and flee 25 fights.'
      },
      {
        name: "The First Altar's Warm Chip",
        hint: 'Hear who made the First Altar, draw Eros\'s attention, and face the First Altar Stone.'
      },
      {
        name: "Eros's Returned Thread",
        hint: 'Face Eros and finish 3 cycles.'
      }
    ].freeze

    LEGENDARY_NAMES = CATALOG.map { |entry| entry[:name] }.freeze
    SEAM_RIPPER = "Covar's Seam Ripper"
    LISTENER_MANTLE = "Listener's Mantle"

    module_function

    def legendary?(name)
      LEGENDARY_NAMES.include?(name.to_s)
    end

    # Vex's dress choice closes one legendary for good. Keep the Original
    # and the Seam Ripper never opens. Send it to the mannequin and the
    # Listener's Mantle never opens. Before that choice, both still count.
    def locked_out?(player, name)
      ending = player.tracker_hash['vex_ending'].to_s
      return false if ending.empty?

      case name.to_s
      when SEAM_RIPPER then ending == 'keep'
      when LISTENER_MANTLE then ending == 'mannequin'
      else false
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
