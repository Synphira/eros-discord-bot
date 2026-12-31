# frozen_string_literal: true

require_relative 'tower'
require_relative 'boss_fights'

module Engine
  # After three clears, beating Eros again lets her offer a climb against
  # the seven sins given form. The quest replaces that climb's floor bosses.
  # Winning Lust finishes it, opens a legendary at Berry's counter, and
  # leaves weaker roaming echoes of the sins near the floors they held.
  module SinQuest
    UNLOCK_CLEARS = 3
    QUEST_MULT = 1.25
    ROAM_MULT = 0.9
    ROAM_CHANCE = 0.06

    SINS = {
      5 => {
        key: 'pride', name: 'Pride', type: 'beast', type_name: 'Sin · Pride', color: 0xd4af37,
        description: 'A golden minotaur fills the threshold, hide bright as a throne from horn to hoof. Heavy chest, heavier hands, ' \
                     'and a cock already out as if the floor were his by right. Pride does not rush. He expects you to kneel first, ' \
                     'and he is already reaching to make that true.'
      },
      10 => {
        key: 'gluttony', name: 'Gluttony', type: 'eldritch', type_name: 'Sin · Gluttony', color: 0x6b2d5b,
        description: 'Gluttony is a mass of mouths and tentacles, every mouth wet and smiling, every tentacle tasting the air for the shape of you. ' \
                     'Tongues slide where a face should be. It does not hunt so much as open, and the chamber smells like a feast that means to eat the guest.'
      },
      15 => {
        key: 'sloth', name: 'Sloth', type: 'beast', type_name: 'Sin · Sloth', color: 0xc4a574,
        description: 'A satyr woman lounges across the threshold as if the fight were a bed she has not decided to leave. Soft belly, heavy breasts, ' \
                     'goat-legs kicked wide, smile lazy and wet. Her hands are not lazy. She wants you close, slow, and too spent to get back up.'
      },
      20 => {
        key: 'envy', name: 'Envy', type: 'demon', type_name: 'Sin · Envy', color: 0x4a1020,
        description: 'A fallen angel waits with black and red hair, wings that remember a brighter hall, and a body made to be looked at. ' \
                     'Envy looks at what you are and wants it ruined into something she can wear.'
      },
      25 => {
        key: 'greed', name: 'Greed', type: 'beast', type_name: 'Sin · Greed', color: 0xb8860b,
        description: 'The goblin king sits on a heap of stolen victories, gold rings in his ears, grin wide, cock out against the pile as if it belonged to the hoard. ' \
                     'Greed wants your breath, your purse, and the climb itself, and he means to keep all three.'
      },
      30 => {
        key: 'wrath', name: 'Wrath', type: 'beast', type_name: 'Sin · Wrath', color: 0x8b1a1a,
        description: 'A half-dragon man stands in the heat of his own temper, scales bright, wings half-spread, cock hard and patience already gone. ' \
                     'Wrath does not bargain. He hits, and he means to take you in the same motion.'
      },
      35 => {
        key: 'lust', name: 'Lust', type: 'eldritch', type_name: 'Sin · Lust', color: 0xff4fa3,
        description: 'Lust wears Eros\'s face and a pinker hunger. Pink-streaked hair, heart tattoos bright on her body, a more erotic pink cut of the goddess\'s own clothes, ' \
                     'horns and tentacles still hers. She smiles like the tower was only ever a bed. "Come here, pet. Let me show you the last sin properly."'
      }
    }.freeze

    module_function

    def active?(player)
      player.tracker('sin_quest_active').positive? && !done?(player)
    end

    def done?(player)
      player.tracker('sin_quest_done').positive?
    end

    def offer_due?(player)
      player.tracker('sin_offer_due').positive? && !active?(player) && !done?(player)
    end

    def note_clear!(player, log)
      return unless player.tracker('cycles_completed') >= UNLOCK_CLEARS
      return if done?(player) || active?(player)

      player.set_tracker!('sin_offer_due', 1)
      log << '_Eros does not send you down at once. "Three climbs, and you still come back to me," she says. ' \
             '"Conquer the tower again. This time the thrones will not hold my clergy. They will hold my sins, given form. ' \
             'Pride, Gluttony, Sloth, Envy, Greed, Wrath, and Lust. Accept, and the next climb is theirs."_'
    end

    def accept!(player)
      return 'There is no challenge waiting.' unless offer_due?(player)

      player.set_tracker!('sin_offer_due', 0)
      player.set_tracker!('sin_quest_active', 1)
      'Eros smiles like a door opening. "Good. Climb. My sins are already wearing the thrones."'
    end

    def decline!(player)
      return 'There is no challenge to refuse.' unless offer_due?(player)

      player.set_tracker!('sin_offer_due', 0)
      'Eros lets the offer cool. "Another time, then. The sins can wait. I am less patient than they are."'
    end

    def sin_for_floor(floor)
      SINS[floor.to_i]
    end

    def replaces_boss?(player, floor)
      active?(player) && SINS.key?(floor.to_i)
    end

    def boss_spec(player, floor)
      return nil unless replaces_boss?(player, floor)

      sin = SINS[floor.to_i]
      host = BossFights.boss_for_floor(floor)
      {
        name: sin[:name],
        title: sin[:name],
        type: sin[:type],
        type_name: sin[:type_name],
        description: sin[:description],
        color: sin[:color],
        strength: [(host[:strength] * QUEST_MULT).round, 1].max,
        agility: [(host[:agility] * QUEST_MULT).round, 1].max,
        lust_damage: [(host[:lust_damage] * QUEST_MULT).round, 1].max,
        hp: [(host[:hp] * QUEST_MULT).round, 20].max,
        max_hp: [(host[:hp] * QUEST_MULT).round, 20].max,
        special: host[:special],
        final: floor.to_i >= Tower::FINAL_BOSS_FLOOR,
        sin: true
      }
    end

    def finish_lust!(player, log)
      return unless active?(player)

      player.set_tracker!('sin_quest_active', 0)
      player.set_tracker!('sin_quest_done', 1)
      player.set_tracker!('sin_roaming', 1)
      log << '_Lust yields, and the pink leaves the throne. Eros is herself again, pleased and unhurried. ' \
             '"You beat what I made of myself," she says. "Pride, hunger, laziness, envy, greed, wrath, and the want underneath all of it. ' \
             'Good pet. Berry will sell you something worthy of that. And my sins will keep walking the floors that remember them."_'
      log << '_**Crown of the Seven Sins** is now for sale at Berry\'s gear counter. The seven sins can also appear as roaming bosses near the floors where you fought them._'
    end

    def roaming_sin(player)
      return nil unless player.tracker('sin_roaming').positive?
      return nil if Engine::Tower.boss_floor?(player.current_floor)

      floor = player.current_floor.to_i
      SINS.values.find do |sin|
        home = SINS.key(sin)
        (floor - home).abs <= 2
      end
    end

    def maybe_roam!(player)
      sin = roaming_sin(player)
      return nil unless sin && rand < ROAM_CHANCE

      start_roaming!(player, sin)
    end

    def start_roaming!(player, sin)
      home = SINS.key(sin)
      host = BossFights.boss_for_floor(home)
      threat = ThreatCalculator.monster_modifiers(player)
      cycle = player.cycle_multiplier
      level_hp = Tower.delver_hp_mult(player.level)
      # Weaker than the throne fight, still above a hallway mini-boss.
      strength = [(host[:strength] * ROAM_MULT * threat.stat_mult * cycle).round, 1].max
      agility = [(host[:agility] * ROAM_MULT * threat.stat_mult * cycle).round, 1].max
      hp = [(host[:hp] * ROAM_MULT * threat.stat_mult * cycle * level_hp).round, 16].max
      lust = [(host[:lust_damage] * ROAM_MULT * threat.lust_mult * cycle).round, 1].max

      encounter = CombatEngine::Encounter.new(
        name: sin[:name],
        type: sin[:type],
        type_name: "Roaming · #{sin[:name]}",
        color: sin[:color],
        strength: strength,
        agility: agility,
        lust_damage: lust,
        hp: hp,
        max_hp: hp,
        special: host[:special],
        is_boss: true
      )
      Engine::RoamingBosses.finish_start!(
        player, encounter,
        "**Floor #{player.current_floor}** — a sin that lost its throne is still walking.\n\n" \
        "You encounter **#{sin[:name]}** _(Roaming · Sin)_!\n_#{sin[:description]}_\n\n" \
        "This roaming sin is weaker than the throne fight and stronger than a hallway mini-boss. " \
        "Beat or satisfy it and the hall opens again — the floor does not.\n" \
        "HP #{hp}/#{hp} · STR #{strength} · AGI #{agility} · Lust hit #{lust}"
      )
    end
  end
end
