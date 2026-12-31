# frozen_string_literal: true

require_relative 'threat_calculator'
require_relative 'tower'
require_relative 'seasons'

module Engine
  module MonsterTypes
    TYPES = {
      beast: {
        name: 'Beast',
        description: 'Animalistic creatures driven by instinct',
        common_monsters: ['Wolf', 'Bear', 'Minotaur', 'Gargoyle', 'Silkweaver', 'Giant Spider',
                          'Giant Moth', 'Giant Bee', 'Broodmother', 'Lamia', 'Naga', 'Centaur',
                          'Harpy', 'Satyr', 'Ogre', 'Troll', 'Goblin', 'Orc', 'Kitsune', 'Dragon',
                          'HuCow', 'Wildcat', 'Wild Dog', 'Basilisk', 'Gorgon Matron',
                          'Griffin', 'Manticore', 'Unicorn', 'Sphinx', 'Fenrir'],
        color: 0x8b4513
      },
      demon: {
        name: 'Demon',
        description: 'Otherworldly beings of dark energy',
        common_monsters: ['Imp', 'Succubus', 'Incubus', 'Hellhound', 'Demoness', 'Oni', 'Siren',
                          'Fae Trickster', 'Cambion', 'Rakshasa', 'Ifrit', 'Djinn', 'Night Hag',
                          'Pit Fiend', 'Chain Devil', 'Velvet Devil', 'Sin Eater', 'Dream Eater',
                          'Carnal Fiend', 'Ember Fiend', 'Marionette Mistress',
                          'Balor', 'Lilin', 'Alp', 'Gremlin', 'Aeshma'],
        color: 0xff0000
      },
      slime: {
        name: 'Slime',
        description: 'Amorphous creatures that can change shape',
        common_monsters: ['Green Slime', 'Purple Slime', 'Jelly Cube', 'Gelatinous Mass',
                          'Amber Slime', 'Cream Slime', 'Crystal Slime', 'Rubber Slime', 'Jellyfish',
                          'Rose Slime', 'Honey Slime', 'Milk Slime', 'Oil Slime', 'Bubble Slime',
                          'Syrup Slime', 'Pudding Slime', 'Mercury Slime', 'Glow Slime', 'Tar Slime',
                          'Foam Slime', 'Champagne Slime', 'Wine Slime', 'Ink Slime', 'Pearl Slime',
                          'Magma Slime', 'Soap Slime'],
        color: 0x00ff00
      },
      undead: {
        name: 'Undead',
        description: 'Reanimated corpses and spirits',
        common_monsters: ['Zombie', 'Skeleton', 'Ghost', 'Wraith', 'Vampire', 'Lich', 'Banshee',
                          'Ghoul', 'Mummy', 'Revenant', 'Specter', 'Wight', 'Poltergeist', 'Dullahan',
                          'Jiangshi', 'Headless Knight', 'Tomb Widow', 'Pale Bride', 'Crypt Keeper',
                          'Bone Dancer', 'Draugr', 'Penanggalan', 'Nachzehrer', 'Grave Hag', 'Shade'],
        color: 0x9370db
      },
      plant: {
        name: 'Plant',
        description: 'Carnivorous flora and nature spirits',
        common_monsters: ['Tentacle Vine', 'Alraune', 'Man-Eating Flower', 'Living Ivy', 'Dryad',
                          'Mycelian', 'Black Orchid', 'Treant', 'Mandrake', 'Corpse Flower',
                          'Blood Rose', 'Venus Mantrap', 'Pitcher Plant', 'Sundew', 'Moonflower',
                          'Strangler Fig', 'Thorn Vine', 'Pollen Sprite', 'Sap Dryad', 'Nightshade',
                          'Rafflesia', 'Willow Vine', 'Lotus Dryad', 'Bramble Queen', 'Honeyblossom'],
        color: 0x228b22
      },
      mimic: {
        name: 'Mimic',
        description: 'Shape-shifting creatures that disguise themselves as objects',
        common_monsters: ['Chest Mimic', 'Door Mimic', 'Statue Mimic', 'Item Pile Mimic', 'Chair Mimic',
                          'Wardrobe Mimic', 'Couch Mimic', 'Clothing Mimic', 'Stone Golem', 'Bed Mimic',
                          'Book Mimic', 'Mirror Mimic', 'Bath Mimic', 'Throne Mimic', 'Curtain Mimic',
                          'Rug Mimic', 'Chandelier Mimic', 'Clock Mimic', 'Piano Mimic', 'Loom Mimic',
                          'Armor Mimic', 'Fountain Mimic', 'Coffin Mimic', 'Lantern Mimic', 'Carriage Mimic'],
        color: 0x696969
      },
      # Only rolled when ContentOptions "clowns" is on — carnival filth for
      # the opt-in crowd (and one very spoiled Alpha Beast).
      clown: {
        name: 'Clown',
        description: 'Painted carnival pests — balloons, pies, honks, and sticky applause',
        common_monsters: ['Carnival Clown', 'Balloon Mistress', 'Pie Clown', 'Honker',
                          'Ringmaster', 'Jester', 'Cotton-Candy Imp', 'Big-Shoe Brute',
                          'Balloon Dog', 'Cream-Pie Nun', 'Calliope', 'Tightrope Tease', 'Confetti Brute'],
        color: 0xff69b4,
        requires_option: 'clowns'
      },
      # True Fae (not the demon-typed tricksters) only wander from cycle 5.
      fae: {
        name: 'Fae',
        description: 'Glamoured court pests — bargains, wings, and too-clever hands',
        common_monsters: ['Pixie', 'Sidhe Knight', 'Redcap', 'Selkie', 'Puck',
                          'Gancanagh', 'Leanan Sidhe', 'Will-o-Wisp'],
        color: 0x7cfc00,
        requires_cycle: 5
      },
      # Hallway eldritch are lesser wrong-angled pests. Eros and the
      # Drowned Saint stay relics/bosses and are never rolled here.
      # The pool opens at cycle 5, same as Fae.
      eldritch: {
        name: 'Eldritch',
        description: 'Lesser things from outside the temple\'s categories — wrong angles, too many mouths',
        common_monsters: ['Star Spawn', 'Void Polyp', 'Many-Angled One', 'Dreaming Maw',
                          'Ink Tendril', 'Hollow Choir', 'Unnamed Depth', 'Prism Leech'],
        color: 0x5c0a2e,
        requires_cycle: 5
      },
      # Other people in the halls. They leave no curse, pay better, and
      # take LP with them if they put you down.
      human: {
        name: 'Human',
        description: 'Another person in the halls, armed, hungry, and not here to share the climb',
        common_monsters: ['Delver', 'Rogue', 'Bandit', 'Cutpurse', 'Sellsword', 'Hedge Witch',
                          'Fallen Knight', 'Camp Thief', 'Toll Taker', 'Deserter',
                          'Bounty Hunter', 'Shrine Robber'],
        color: 0xc4a574
      }
    }.freeze

    ENCOUNTER_KEYS = {
      beast: %w[beast_encounter_rate],
      undead: %w[undead_tracking undead_encounter_rate],
      plant: %w[plant_encounter_rate],
      fae: %w[fae_encounter_rate],
      eldritch: %w[eldritch_encounter_rate]
    }.freeze

    # Small combat differences by kind. Applied when the monster is rolled,
    # and read again in the fight for dodge, flee, satisfy, and curses.
    TRAITS = {
      'beast' => { name: 'Hungry', line: 'Beasts hit with hungrier lust.', lust_mult: 1.15 },
      'demon' => { name: 'Branding', line: 'Demons brand you more readily.', curse_bonus: 0.08 },
      'slime' => { name: 'Yielding', line: 'Slimes are softer, and their touch runs hotter.', hp_mult: 0.9, lust_mult: 1.2 },
      'undead' => { name: 'Enduring', line: 'The dead take more killing, and are harder to satisfy.', hp_mult: 1.15, satisfy_penalty: 0.05 },
      'plant' => { name: 'Rooted', line: 'Plants hold the floor. Fleeing them is harder.', flee_penalty: 10 },
      'mimic' => { name: 'Tougher', line: 'Mimics are tougher than they look.', hp_mult: 1.3, strength_mult: 1.15 },
      'clown' => { name: 'Slippery', line: 'Clowns slip aside, and their mess runs hot.', lust_mult: 1.1, dodge: 0.12 },
      'fae' => { name: 'Glamour', line: 'Fae have a natural chance to slip your blows.', dodge: 0.2 },
      'eldritch' => { name: 'Wrong', line: 'Eldritch things hit harder, and their lust lands worse.', strength_mult: 1.1, lust_mult: 1.25 },
      'human' => { name: 'Mortal', line: 'They leave no curse. Beat one and the purse is richer. Lose, and they take a cut on the way out.' }
    }.freeze

    HUMAN_LOOKS = {
      'Delver' => 'A fellow delver, kit scuffed, eyes already measuring your purse and your body.',
      'Rogue' => 'A rogue in close leather, smile easy, hands never far from a blade or a belt.',
      'Bandit' => 'A bandit blocks the hall, weapon loose, looking at you like loot that might also kneel.',
      'Cutpurse' => 'A cutpurse slips out of the dark, fingers quick, gaze already on your hips and your coin.',
      'Sellsword' => 'A sellsword waits with a hired blade and a hired hunger, paid to stop whoever climbs.',
      'Hedge Witch' => 'A hedge witch watches from the edge of the hall, charms clicking, mouth already deciding what you are worth.',
      'Fallen Knight' => 'A fallen knight still wears the armour, and none of the vows. The visor is up. The want is not.',
      'Camp Thief' => 'A camp thief grins like your bedroll is already theirs, and so is the rest of you.',
      'Toll Taker' => 'A toll taker holds the passage and names a price that is never only coin.',
      'Deserter' => 'A deserter has nowhere left to run. They look at you like the last warm thing in the tower.',
      'Bounty Hunter' => 'A bounty hunter has your measure on a scrap of paper, and a second hunger that is not on the contract.',
      'Shrine Robber' => 'A shrine robber still smells of stolen offerings, and looks ready to take a living one.'
    }.freeze

    def trait(type)
      TRAITS[type.to_s]
    end
    module_function :trait

    # Texture families: what a monster's body is actually like, so scene
    # text can match the creature in front of you instead of assuming
    # every beast is furry and every demon has the same tail. Names not
    # listed (bosses, pinned event monsters) fall back by monster type.
    TEXTURES = {
      # Beast
      'Wolf' => :furred, 'Bear' => :furred, 'Minotaur' => :furred, 'Gargoyle' => :stone,
      'Silkweaver' => :chitin, 'Giant Spider' => :chitin, 'Giant Moth' => :chitin,
      'Giant Bee' => :chitin, 'Broodmother' => :chitin, 'Lamia' => :scaled, 'Naga' => :scaled,
      'Basilisk' => :scaled, 'Gorgon Matron' => :scaled,
      'Centaur' => :equine, 'Harpy' => :feathered, 'Satyr' => :equine, 'Ogre' => :brute,
      'Troll' => :brute, 'Goblin' => :brute, 'Orc' => :brute, 'Kitsune' => :furred,
      'Dragon' => :scaled, 'HuCow' => :furred, 'Wildcat' => :furred, 'Wild Dog' => :furred,
      'Griffin' => :feathered, 'Manticore' => :furred, 'Unicorn' => :equine, 'Sphinx' => :furred,
      'Fenrir' => :furred,
      # Demon
      'Imp' => :hellish, 'Succubus' => :hellish, 'Incubus' => :hellish, 'Hellhound' => :hellish,
      'Marionette Mistress' => :hellish,
      'Demoness' => :hellish, 'Oni' => :hellish, 'Siren' => :aquatic, 'Fae Trickster' => :fae,
      'Cambion' => :hellish, 'Rakshasa' => :hellish, 'Ifrit' => :hellish, 'Djinn' => :fae,
      'Night Hag' => :hellish, 'Pit Fiend' => :hellish, 'Chain Devil' => :hellish,
      'Velvet Devil' => :hellish, 'Sin Eater' => :hellish, 'Dream Eater' => :hellish,
      'Carnal Fiend' => :hellish, 'Ember Fiend' => :hellish,
      'Balor' => :hellish, 'Lilin' => :hellish, 'Alp' => :hellish, 'Gremlin' => :hellish,
      'Aeshma' => :hellish,
      # Slime
      'Green Slime' => :gelatinous, 'Purple Slime' => :gelatinous, 'Jelly Cube' => :gelatinous,
      'Gelatinous Mass' => :gelatinous, 'Amber Slime' => :gelatinous, 'Cream Slime' => :gelatinous,
      'Crystal Slime' => :gelatinous, 'Rubber Slime' => :gelatinous, 'Jellyfish' => :gelatinous,
      'Rose Slime' => :gelatinous, 'Honey Slime' => :gelatinous, 'Milk Slime' => :gelatinous,
      'Oil Slime' => :gelatinous, 'Bubble Slime' => :gelatinous, 'Syrup Slime' => :gelatinous,
      'Pudding Slime' => :gelatinous, 'Mercury Slime' => :gelatinous, 'Glow Slime' => :gelatinous,
      'Tar Slime' => :gelatinous, 'Foam Slime' => :gelatinous, 'Champagne Slime' => :gelatinous,
      'Wine Slime' => :gelatinous, 'Ink Slime' => :gelatinous, 'Pearl Slime' => :gelatinous,
      'Magma Slime' => :gelatinous, 'Soap Slime' => :gelatinous,
      # Undead
      'Zombie' => :corporeal, 'Skeleton' => :corporeal, 'Ghost' => :spectral, 'Wraith' => :spectral,
      'Vampire' => :corporeal, 'Lich' => :corporeal, 'Banshee' => :spectral, 'Ghoul' => :corporeal,
      'Mummy' => :corporeal, 'Revenant' => :corporeal, 'Specter' => :spectral, 'Wight' => :corporeal,
      'Poltergeist' => :spectral, 'Dullahan' => :corporeal, 'Jiangshi' => :corporeal,
      'Headless Knight' => :corporeal, 'Tomb Widow' => :corporeal, 'Pale Bride' => :corporeal,
      'Crypt Keeper' => :corporeal, 'Bone Dancer' => :corporeal,
      'Draugr' => :corporeal, 'Penanggalan' => :corporeal, 'Nachzehrer' => :corporeal,
      'Grave Hag' => :corporeal, 'Shade' => :spectral,
      # Plant
      'Tentacle Vine' => :floral, 'Alraune' => :floral, 'Man-Eating Flower' => :floral,
      'Living Ivy' => :floral, 'Dryad' => :floral, 'Mycelian' => :floral, 'Black Orchid' => :floral,
      'Treant' => :floral, 'Mandrake' => :floral, 'Corpse Flower' => :floral, 'Blood Rose' => :floral,
      'Venus Mantrap' => :floral, 'Pitcher Plant' => :floral, 'Sundew' => :floral,
      'Moonflower' => :floral, 'Strangler Fig' => :floral, 'Thorn Vine' => :floral,
      'Pollen Sprite' => :floral, 'Sap Dryad' => :floral, 'Nightshade' => :floral,
      'Rafflesia' => :floral, 'Willow Vine' => :floral, 'Lotus Dryad' => :floral,
      'Bramble Queen' => :floral, 'Honeyblossom' => :floral,
      # Mimic
      'Chest Mimic' => :object, 'Door Mimic' => :object, 'Statue Mimic' => :object,
      'Item Pile Mimic' => :object, 'Chair Mimic' => :object, 'Wardrobe Mimic' => :object,
      'Couch Mimic' => :object, 'Clothing Mimic' => :object, 'Stone Golem' => :object,
      'Bed Mimic' => :object, 'Book Mimic' => :object, 'Mirror Mimic' => :object,
      'Bath Mimic' => :object, 'Throne Mimic' => :object, 'Curtain Mimic' => :object,
      'Rug Mimic' => :object, 'Chandelier Mimic' => :object, 'Clock Mimic' => :object,
      'Piano Mimic' => :object, 'Loom Mimic' => :object,
      'Armor Mimic' => :object, 'Fountain Mimic' => :object, 'Coffin Mimic' => :object,
      'Lantern Mimic' => :object, 'Carriage Mimic' => :object,
      # Clown
      'Carnival Clown' => :painted, 'Balloon Mistress' => :painted, 'Pie Clown' => :painted,
      'Honker' => :painted, 'Ringmaster' => :painted, 'Jester' => :painted,
      'Cotton-Candy Imp' => :painted, 'Big-Shoe Brute' => :painted,
      'Balloon Dog' => :painted, 'Cream-Pie Nun' => :painted, 'Calliope' => :painted,
      'Tightrope Tease' => :painted, 'Confetti Brute' => :painted,
      # Fae
      'Pixie' => :fae, 'Sidhe Knight' => :fae, 'Redcap' => :fae, 'Selkie' => :fae,
      'Puck' => :fae, 'Gancanagh' => :fae, 'Leanan Sidhe' => :fae, 'Will-o-Wisp' => :fae,
      # Eldritch
      'Star Spawn' => :smooth, 'Void Polyp' => :smooth, 'Many-Angled One' => :smooth,
      'Dreaming Maw' => :smooth, 'Ink Tendril' => :smooth, 'Hollow Choir' => :smooth,
      'Unnamed Depth' => :smooth, 'Prism Leech' => :smooth,
      # Human
      'Delver' => :human, 'Rogue' => :human, 'Bandit' => :human, 'Cutpurse' => :human,
      'Sellsword' => :human, 'Hedge Witch' => :human, 'Fallen Knight' => :human,
      'Camp Thief' => :human, 'Toll Taker' => :human, 'Deserter' => :human,
      'Bounty Hunter' => :human, 'Shrine Robber' => :human
    }.freeze

    DEFAULT_FAMILIES = {
      'beast' => :furred, 'demon' => :hellish, 'slime' => :gelatinous,
      'undead' => :corporeal, 'plant' => :floral, 'mimic' => :object,
      'clown' => :painted, 'fae' => :fae, 'eldritch' => :smooth, 'human' => :human
    }.freeze

    module_function

    def fetch(type)
      TYPES[type.to_sym]
    end

    def keys
      TYPES.keys
    end

    def family_for(name, type = nil, base_name: nil)
      candidates = [base_name, name].compact.map(&:to_s).uniq
      candidates.each do |n|
        return TEXTURES[n] if TEXTURES[n]
      end
      # Elite affix ("Ravenous Wolf") or seasonal alias that keeps the base as a suffix.
      candidates.each do |n|
        hit = TEXTURES.keys.select { |base| n == base || n.end_with?(" #{base}") }.max_by(&:length)
        return TEXTURES[hit] if hit
      end
      DEFAULT_FAMILIES[type.to_s] || :smooth
    end

    def all_names
      TYPES.values.flat_map { |t| t[:common_monsters] }
    end

    def generate_monster(floor, player: nil, type: nil, elite: true)
      f = [floor.to_i, 1].max
      requested = type && TYPES.key?(type.to_sym) ? type.to_sym : nil
      # Option-gated kinds (clowns) and cycle-gated kinds (fae, eldritch)
      # never spawn unless the delver qualifies — even if a caller
      # hard-codes the type.
      type =
        if requested && spawn_allows?(player, requested)
          requested
        else
          weighted_type(player)
        end
      info = TYPES.fetch(type)

      strength = 2 + (f / 2)
      agility = 1 + (f / 3)
      lust_damage = 7 + f
      hp = 20 + (f * 5)

      if player
        threat = ThreatCalculator.monster_modifiers(player)
        cycle = player.cycle_multiplier
        level_hp = Tower.delver_hp_mult(player.level)
        strength = [(strength * threat.stat_mult * cycle).round, 1].max
        agility = [(agility * threat.stat_mult * cycle).round, 1].max
        hp = [(hp * threat.stat_mult * cycle * level_hp).round, 8].max
        lust_damage = [(lust_damage * threat.lust_mult * cycle).round, 1].max
      end

      if (kind = trait(type))
        strength = [(strength * kind[:strength_mult]).round, 1].max if kind[:strength_mult]
        hp = [(hp * kind[:hp_mult]).round, 8].max if kind[:hp_mult]
        lust_damage = [(lust_damage * kind[:lust_mult]).round, 1].max if kind[:lust_mult]
      end

      base_name = info[:common_monsters].sample || 'Nameless Eldritch'
      display = Engine::Seasons.monster_alias(base_name) || base_name
      gender = type == :human ? %w[male female].sample : nil
      type_name = info[:name]
      type_name = "#{info[:name]} · #{gender == 'female' ? 'Woman' : 'Man'}" if gender
      monster = {
        name: display,
        base_name: base_name,
        type: type.to_s,
        type_name: type_name,
        gender: gender,
        type_description: HUMAN_LOOKS[base_name] || info[:description],
        color: info[:color],
        strength: strength,
        agility: agility,
        lust_damage: lust_damage,
        hp: hp,
        max_hp: hp,
        trait: trait(type)&.fetch(:name),
        trait_line: trait(type)&.fetch(:line)
      }
      # The Marionette Mistress opens every fight with her strings down.
      monster[:tangled] = true if base_name == 'Marionette Mistress'
      player && elite ? Engine::Elites.roll!(monster, f) : monster
    end

    def option_allows?(player, type)
      req = TYPES.dig(type.to_sym, :requires_option)
      return true if req.nil?
      return false unless player

      Engine::ContentOptions.enabled?(player, req)
    end

    def cycle_allows?(player, type)
      need = TYPES.dig(type.to_sym, :requires_cycle).to_i
      return true if need <= 1
      return false unless player

      player.current_cycle.to_i >= need
    end

    def spawn_allows?(player, type)
      info = TYPES[type.to_sym]
      return false unless info
      return false if Array(info[:common_monsters]).empty?

      option_allows?(player, type) && cycle_allows?(player, type)
    end

    def encounterable_types(player)
      keys.select { |t| spawn_allows?(player, t) }
    end

    def weighted_type(player)
      # Empty pools never roll. Option-gated types (clown) stay out unless
      # the delver opted in. Cycle-gated types (fae, eldritch) stay out
      # until cycle 5.
      pool = encounterable_types(player)
      weights = pool.map do |type|
        weight = 1.0
        if player
          Array(ENCOUNTER_KEYS[type]).each do |key|
            weight *= player.curse_effect_product(key, default: 1.0)
          end
          weight *= Engine::TransformationSystem.monster_weight(player, type)
          weight *= Engine::Biomes.monster_weight(player, type)
        end
        weight *= Engine::Weekly.monster_weight(type)
        weight *= Engine::TowerLife.monster_weight(player, type) if player && defined?(Engine::TowerLife)
        # Appearance: the lustier kinds find a provocative — or
        # depraved — looking delver more often. Being seen is a lure.
        weight *= ThreatCalculator.encounter_weight(player, type) if player
        # Desire Magnet: the tower approves of honesty. A delver's
        # chosen kind simply turns up more often.
        weight *= 1.5 if player && player.tracker_hash['desire_magnet'].to_s == type.to_s
        [type, [weight, 0.01].max]
      end
      total = weights.sum { |(_, w)| w }
      roll = rand * total
      weights.each do |type, weight|
        roll -= weight
        return type if roll <= 0
      end
      pool.sample || :beast
    end
  end
end
