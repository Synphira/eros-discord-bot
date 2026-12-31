# frozen_string_literal: true

module Engine
  # Permanent tattoos and piercings from Syn's parlour bench. Stored in the
  # player's trackers, so they survive defeats, restarts of a run, and cycles.
  module Marks
    TRACKER = 'marks_owned'
    MAX_MARKS = 5
    MASTERWORK_MAX_MARKS = 6

    MARKS = {
      'womb_sigil' => {
        kind: :tattoo, name: 'Womb Sigil', place: 'low on the belly', cost: 60, part: 'vagina',
        perk: '+3 LP whenever you submit, +4% chance to satisfy monsters',
        effects: { 'submit_lp_bonus' => 3, 'satisfy_bonus' => 0.04 },
        scene: "Syn kneels between your thighs and traces a heart-shaped sigil just above your crotch with one glowing " \
               "fingernail. The ink sinks in like warm honey, and the moment it settles it pulses, a slow throb that " \
               "goes straight between your legs. \"There,\" she purrs. \"Now everything down there knows who it's for.\""
      },
      'serpent_coil' => {
        kind: :tattoo, name: 'Serpent Coil', place: 'around one thigh', cost: 50,
        perk: '+2 agility, +4% dodge chance', effects: { 'agility' => 2, 'dodge_bonus' => 0.04 },
        scene: "A serpent of black ink winds up your inner thigh under Syn's fingertip, its head resting a teasing inch " \
               "from your crotch. It shifts when you walk, sliding against your skin like a lover's hand."
      },
      'lower_back_vines' => {
        kind: :tattoo, name: 'Lower-back Vines', place: 'across the small of the back', cost: 40,
        perk: '+8% flee chance, +5% trap avoidance',
        effects: { 'flee_bonus' => 0.08, 'trap_avoid_bonus' => 0.05 },
        scene: "Syn bends you over her velvet bench and paints curling vines across the small of your back, finishing " \
               "with an arrow pointing straight down at your ass. She gives it a slap for luck. \"So they know where to aim.\""
      },
      'watching_eyes' => {
        kind: :tattoo, name: 'Watching Eyes', place: 'over the shoulders', cost: 50, requires: 'exhibitionism',
        perk: '+2 LP every room you explore, +1 LP whenever you submit',
        effects: { 'explore_lp' => 2, 'submit_lp_bonus' => 1 },
        scene: "A ring of half-lidded eyes opens across your shoulders, inked in shimmering violet. They blink at anyone " \
               "who looks at you, and you can feel every glance they catch like fingertips on bare skin."
      },
      'tally_marks' => {
        kind: :tattoo, name: 'Tally Marks', place: 'on the hip', cost: 50, requires: 'body_writing',
        perk: '+2 LP on every victory, +3% surprise-hit chance',
        effects: { 'victory_lp_bonus' => 2, 'crit_chance' => 0.03 },
        scene: "Syn inks a neat row of tally marks on your hip, then leaves room for plenty more. \"One for every monster " \
               "that's had you,\" she says, \"or that you've had. The tower will keep count for you.\""
      },
      'property_mark' => {
        kind: :tattoo, name: 'Property of the Tower', place: 'across the ass', cost: 60, requires: 'degradation',
        perk: '+5% chance to satisfy monsters, +2 LP whenever you submit',
        effects: { 'satisfy_bonus' => 0.05, 'submit_lp_bonus' => 2 },
        scene: "*PROPERTY OF THE TOWER* curls across your ass in elegant script while Syn hums to herself. \"Every slut " \
               "who walks these halls should be labelled,\" she says, and gives the fresh ink a proprietary squeeze."
      },
      'nipple_rings' => {
        kind: :piercing, name: 'Nipple Rings', place: 'through both nipples', cost: 50, requires: 'breast_play',
        perk: '+2 LP whenever a monster gets its hands on you, +3% chance to satisfy monsters',
        effects: { 'hit_lp' => 2, 'satisfy_bonus' => 0.03 },
        scene: "Syn rolls each nipple between her fingers until they're stiff and aching, then presses a little gold ring " \
               "to each. The metal melts through with a hot, sweet tingle and closes itself. Every breath now tugs them " \
               "against your top, and every tug sends a spark straight down your spine."
      },
      'clit_hood' => {
        kind: :piercing, name: 'Clit Jewel', place: 'through the clit hood', cost: 60, requires: 'vaginal', part: 'vagina',
        perk: '+5% chance to satisfy monsters, +2 LP whenever you submit',
        effects: { 'satisfy_bonus' => 0.05, 'submit_lp_bonus' => 2 },
        scene: "Syn spreads you open with two fingers and sets a tiny pink jewel against your clit. It slips into place " \
               "with a warm, fizzing rush, and from then on every step rubs it right where you're most sensitive. You're " \
               "wet before you're off her bench."
      },
      'crown_ring' => {
        kind: :piercing, name: 'Crown Ring', place: 'through the head of the cock', cost: 60, part: 'penis',
        perk: '+5% surprise-hit chance, +1 damage', effects: { 'crit_chance' => 0.05, 'damage' => 1 },
        scene: "Syn strokes you hard first, slowly and thoroughly, then threads a silver ring through the head of your " \
               "cock with a warm, fizzing tingle. She flicks it once and you nearly come on the spot. \"Sensitive,\" she " \
               "says, delighted."
      },
      'tongue_stud' => {
        kind: :piercing, name: 'Tongue Stud', place: 'through the tongue', cost: 50, requires: 'oral',
        perk: '+3 LP whenever you submit, +4% chance to satisfy monsters',
        effects: { 'submit_lp_bonus' => 3, 'satisfy_bonus' => 0.04 },
        scene: "Syn tips your chin up, has you stick your tongue out, and sets a little silver stud in the middle. It " \
               "settles with a cool tingle. \"Monsters will feel the difference,\" she promises, \"and so will you.\""
      },
      'navel_charm' => {
        kind: :piercing, name: 'Navel Charm', place: 'through the navel', cost: 40,
        perk: '+2 resistance, −1 lust per hit', effects: { 'resistance' => 2, 'lust_resist' => 1 },
        scene: "A tiny dangling charm shaped like a key settles into your navel with a warm tingle. It sways when you " \
               "move and chimes softly whenever you're aroused, which, in this tower, is always."
      },
      'rose_thorns' => {
        kind: :tattoo, name: 'Rose & Thorns', place: 'winding down one arm', cost: 45,
        perk: '+2 strength, +1 damage', effects: { 'strength' => 2, 'damage' => 1 },
        scene: "A deep-red rose blooms over your shoulder under Syn's fingertip, thorned vines curling all the way " \
               "down to your wrist. The petals flush darker whenever your blood is up. \"Beautiful and armed,\" " \
               "Syn murmurs. \"My favourite kind of customer.\""
      },
      'moon_moth' => {
        kind: :tattoo, name: 'Moon Moth', place: 'on the sternum', cost: 50,
        perk: '+4 LP from treasure, +1 LP every room you explore',
        effects: { 'treasure_lp' => 4, 'explore_lp' => 1 },
        scene: "Syn inks a pale moth between your breasts — or flat across your chest — its wings spread around a " \
               "crescent moon. It flutters faintly toward anything valuable, tugging your skin like a compass " \
               "with appetites. \"It likes gold,\" Syn says. \"It has that in common with Berry.\""
      },
      'inked_collar' => {
        kind: :tattoo, name: 'Inked Collar', place: 'around the throat', cost: 50, requires: 'petplay',
        perk: '+2 submission, +4% chance to satisfy monsters',
        effects: { 'submission' => 2, 'satisfy_bonus' => 0.04 },
        scene: "A black lace collar blooms around your throat under Syn's fingertip, complete with a tiny inked " \
               "heart where a tag would hang. It warms whenever someone gives you an order. \"There,\" Syn " \
               "purrs, thumb stroking the line. \"Now everyone knows you're the well-trained kind.\""
      },
      'padlocked_heart' => {
        kind: :tattoo, name: 'Padlocked Heart', place: 'over the heart', cost: 55, requires: 'chastity',
        perk: '+5% dodge chance, −1 lust per hit',
        effects: { 'dodge_bonus' => 0.05, 'lust_resist' => 1 },
        scene: "Syn inks a glossy heart over yours and snaps a little padlock through it, the keyhole shaped like " \
               "a teasing wink. It clicks whenever something reaches for you, and somehow you're always half a " \
               "step sideways when it matters. \"Locked up and hard to catch,\" she says. \"Berry approves.\""
      },
      'gate_sigil' => {
        kind: :tattoo, name: 'Gate Sigil', place: 'ringed around your hole', cost: 65, requires: 'gaping',
        perk: '+6% chance to satisfy monsters, +1 LP whenever a monster gets its hands on you',
        effects: { 'satisfy_bonus' => 0.06, 'hit_lp' => 1 },
        scene: "Syn spreads your cheeks and inks a ring of curling, welcoming script around your hole, every letter " \
               "angled like an open door. It tingles invitingly whenever something big gets close. \"A door that " \
               "pretty,\" Syn says, giving your ass an admiring squeeze, \"is just begging to be opened.\""
      },
      'ear_chain' => {
        kind: :piercing, name: 'Ear Cuff Chain', place: 'along one ear', cost: 40,
        perk: '+8% trap avoidance, +4% flee chance',
        effects: { 'trap_avoid_bonus' => 0.08, 'flee_bonus' => 0.04 },
        scene: "A fine silver chain threads itself along the curve of your ear with a cool, fizzing tingle, ending " \
               "in a tiny bell. It rings — softly, impossibly — a heartbeat before hidden things shift in the " \
               "dark. \"My early-warning system,\" Syn says. \"Try not to die; returns are a nightmare.\""
      },
      'lip_ring' => {
        kind: :piercing, name: 'Lip Ring', place: 'through the lower lip', cost: 45, requires: 'oral',
        perk: '+4% chance to satisfy monsters, +1 LP whenever you submit',
        effects: { 'satisfy_bonus' => 0.04, 'submit_lp_bonus' => 1 },
        scene: "Syn holds your chin, runs her thumb over your lower lip until it parts for her, and a little silver " \
               "ring melts through with a warm tingle. She tugs it once, gently, watching your eyes. \"Monsters " \
               "will follow this like a handle,\" she promises."
      },
      'brow_bar' => {
        kind: :piercing, name: 'Brow Bar', place: 'through one eyebrow', cost: 50,
        perk: '+6% chance monsters back off, +1 resistance',
        effects: { 'intimidate_chance' => 0.06, 'resistance' => 1 },
        scene: "A sleek black bar settles through your eyebrow with a cool fizz, and your reflection immediately " \
               "looks like trouble. Even the tower's hungrier residents hesitate when you raise it. \"Careful " \
               "with that look, darling,\" Syn says. \"It works on me, too.\""
      },
      'labia_rings' => {
        kind: :piercing, name: 'Labia Rings', place: 'through both outer labia', cost: 65, requires: 'vaginal', part: 'vagina',
        perk: '+3 LP whenever a monster gets its hands on you, +4% chance to satisfy monsters',
        effects: { 'hit_lp' => 3, 'satisfy_bonus' => 0.04 },
        scene: "Syn spreads you wide and sets a row of tiny gold rings down each side of your pussy, each melting " \
               "through with a hot, sweet tingle. They chime against each other when you walk and sing when " \
               "something spreads you wider. \"Music,\" Syn says happily, \"everywhere you go.\""
      },
      'frenum_ladder' => {
        kind: :piercing, name: 'Frenum Ladder', place: 'runged under the cock', cost: 65, part: 'penis',
        perk: '+2 damage, +3% surprise-hit chance', effects: { 'damage' => 2, 'crit_chance' => 0.03 },
        scene: "Syn strokes you hard and keeps you there with a practised hand while a ladder of little silver rungs " \
               "settles under your cock, each with a warm, fizzing rush. Every thrust will drag them deliciously " \
               "against tight heat. \"Now you'll hit harder,\" she says, flicking a rung, \"in every sense.\""
      },
      'wedding_mark' => {
        kind: :tattoo, name: 'The Wedding Mark', place: 'a tribal collar band around the neck', cost: 150, story: true,
        perk: '+8% chance to satisfy monsters, +4 LP whenever you submit, +1 submission',
        effects: { 'satisfy_bonus' => 0.08, 'submit_lp_bonus' => 4, 'submission' => 1 },
        scene: "Both fairies work on this one. Syn tips your chin up and inks a bold tribal band around your " \
               "neck, its sweeping black points circling your throat like a collar and meeting at the front in " \
               "a heart — with a ripe red strawberry at its centre, Berry's colours worn right where everyone " \
               "can see them. Berry holds your hand the whole time and cries, unrepentant. \"It's a collar " \
               "and a wedding band,\" she sobs happily. \"So nobody gets confused.\" \"There,\" Syn adds, almost " \
               "gentle, thumb brushing the fresh ink at your throat. \"Now you're family. It shows.\" The mark " \
               "warms whenever either fairy is near — and glows faintly when Eros is watching, which is always."
      }
    }.freeze

    module_function

    def max_marks(player)
      Engine::Quests.story_done?(player) ? MASTERWORK_MAX_MARKS : MAX_MARKS
    end

    def owned(player)
      Array(player.tracker_hash[TRACKER]).select { |key| MARKS.key?(key) }
    end

    def owns?(player, key)
      owned(player).include?(key.to_s)
    end

    def available(player)
      parts = player.body_parts_list.map(&:to_s)
      MARKS.reject do |key, mark|
        owns?(player, key) ||
          (mark[:requires] && !Engine::ContentOptions.enabled?(player, mark[:requires])) ||
          (mark[:story] && !Engine::Quests.story_done?(player)) ||
          (mark[:part] && !parts.include?(mark[:part]))
      end
    end

    def effects(player)
      totals = Hash.new(0)
      owned(player).each { |key| MARKS[key][:effects].each { |stat, v| totals[stat] += v } }
      totals
    end

    def buy!(player, key)
      if defined?(Engine::SaintQuest) && Engine::SaintQuest.syn_gone?(player)
        return { ok: false, error: :syn_gone, message: Engine::SaintQuest.marks_closed_line }
      end

      mark = MARKS[key.to_s]
      return { ok: false, message: 'Syn has never heard of that design.' } unless mark
      return { ok: false, message: "You already wear the **#{mark[:name]}**." } if owns?(player, key)
      return { ok: false, message: 'That design is not on offer for you.' } unless available(player).key?(key.to_s)
      if owned(player).size >= max_marks(player)
        return { ok: false, message: "You have no room left for more marks (#{max_marks(player)} max). Remove one first." }
      end
      price = player.lp_price(Engine::Tower.price(mark[:cost]))
      discount = defined?(Engine::LoreLife) ? Engine::LoreLife.mark_discount(player) : 0
      price = [price - discount, 1].max if discount.positive? && price.positive?
      unless player.spend_lp!(price, already_priced: true)
        return { ok: false, message: "The **#{mark[:name]}** costs **#{price} LP** — you have #{player.lp}." }
      end
      Engine::LoreLife.consume_mark_discount!(player) if discount.positive?

      player.update(trackers: player.tracker_hash.merge(TRACKER => owned(player) + [key.to_s]))
      visit_lines = []
      Engine::Altars.gain_attention!(player, 4, visit_lines)
      { ok: true, mark: mark,
        message: "_#{mark[:scene]}_\n**#{mark[:name]}** added (−#{price} LP). #{mark[:perk].sub(/\A[a-z]/, &:upcase)}.\n" \
                 "_Syn taps the matching **#{mark[:name]}** displayed on her own inked, pierced skin and winks. \"Twins now, darling.\"" \
                 "#{visit_lines.empty? ? '' : "\n#{visit_lines.join("\n")}"}" }
    end

    def remove!(player, key)
      if defined?(Engine::SaintQuest) && Engine::SaintQuest.syn_gone?(player)
        return { ok: false, error: :syn_gone, message: Engine::SaintQuest.marks_closed_line }
      end

      mark = MARKS[key.to_s]
      return { ok: false, message: "You don't wear that mark." } unless mark && owns?(player, key)

      player.update(trackers: player.tracker_hash.merge(TRACKER => owned(player) - [key.to_s]))
      { ok: true, message: "Syn fades the **#{mark[:name]}** away with a slow kiss. The skin underneath is smooth again." }
    end

    def label(key)
      mark = MARKS[key]
      "#{mark[:kind] == :tattoo ? 'Tattoo' : 'Piercing'}: **#{mark[:name]}** (#{mark[:place]})"
    end

    def profile_line(player)
      list = owned(player)
      return nil if list.empty?

      "**Marks:** #{list.map { |k| MARKS[k][:name] }.join(', ')}"
    end
  end
end

