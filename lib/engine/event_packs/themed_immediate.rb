# frozen_string_literal: true

module Engine
  module EventPacks
    # One instant room per content toggle that did not already have one.
    THEMED_IMMEDIATE = {
      'oral_rush' => {
        name: 'Rush of Mouths', tag: 'oral', tracker: 'oral_events',
        blurb: 'the walls open their mouths.',
        description: 'Dozens of mouths surge from the walls at once. There is no negotiation. They kiss, suck, and swallow whatever you offer, then vanish as quickly as they came.',
        scenes: ['The mouths take you in a single hungry rush — lips on your throat, your chest, your thighs, sucking bruises of pleasure into your skin.'],
        parts: { 'penis' => 'A ring of lips swallows your cock and milks you dry in seconds.',
                 'vagina' => 'Tongues spear your pussy and lash your clit until you shake.',
                 'anus' => 'A tongue pushes into your ass and fucks you through the rush.' },
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'mouth_rushed', name: 'Mouth-Rushed', floors: 2, effects: { 'satisfy_bonus' => 0.06 } }
      },
      'vaginal_flash' => {
        name: 'Flash of Taking', tag: 'vaginal', tracker: 'vaginal_events', requires: 'vagina',
        blurb: 'something fills you before you can step back.',
        description: 'A slick shaft erupts from the floor and takes your pussy in one deep thrust, fucks you through a fast, brutal finish, and is gone.',
        scenes: ['It spears into your cunt, ruts you in a handful of wet strokes, and floods you before the shock has finished arriving.'],
        parts: { 'vagina' => 'Cum spills down your thighs as the shaft sinks away.' },
        lp: 4, lp_floor: true, lust: 16,
        condition: { key: 'flash_taken', name: 'Flash-Taken', floors: 2, effects: { 'lust_mult' => 1.1 } }
      },
      'anal_flash' => {
        name: 'Sudden Stretch', tag: 'anal', tracker: 'anal_events',
        blurb: 'oil, then a thick intrusion.',
        description: 'Oil splashes between your cheeks. A thick shaft follows immediately, fucks your ass through a short, deep finish, and withdraws.',
        scenes: ['The stretch is sudden and total. It pounds your ass, finishes deep, and leaves you open in the corridor.'],
        parts: { 'anus' => 'Cum leaks from your hole as you try to remember how to walk.',
                 'penis' => 'Your cock jerks and leaks untouched through the taking.',
                 'vagina' => 'Your pussy drips while your ass is used.' },
        lp: 4, lp_floor: true, lust: 15,
        condition: { key: 'sudden_stretch', name: 'Sudden Stretch', floors: 2, effects: { 'agility' => -1 } }
      },
      'breast_flash' => {
        name: 'Chest Rush', tag: 'breast_play', tracker: 'breast_play_events',
        blurb: 'hands close on your chest at once.',
        description: 'Invisible hands seize your chest, knead, pinch, and suck in a single overwhelming rush, then let go.',
        scenes: ['Your chest is used hard and fast — squeezed, bitten, worshipped — until your nipples throb.'],
        parts: { 'breasts' => 'Your breasts are left flushed and wet, nipples aching.' },
        lp: 3, lp_floor: true, lust: 13,
        condition: { key: 'chest_rushed', name: 'Chest-Rushed', floors: 2, effects: { 'lust_mult' => 1.08 } }
      },
      'knot_flash' => {
        name: 'Sudden Knot', tag: 'knotting', tracker: 'knotting_events',
        blurb: 'a beast hits you from behind.',
        description: 'A beast mounts you without preamble, knots you, finishes, and is gone down the corridor before you can name it.',
        scenes: ['The knot pops in. Heat floods you. The beast rips free and leaves you dripping.'],
        parts: { 'vagina' => 'Cum spills from your pussy around the memory of the knot.',
                 'anus' => 'Cum spills from your ass around the memory of the knot.' },
        lp: 5, lp_floor: true, lust: 16,
        condition: { key: 'flash_knotted', name: 'Flash-Knotted', floors: 2, effects: { 'beast_lust_mult' => 1.1 } }
      },
      'tentacle_flash' => {
        name: 'Sudden Coil', tag: 'tentacles', tracker: 'tentacle_events',
        blurb: 'the ceiling drops tentacles.',
        description: 'Tentacles drop, coil, fill, and finish in one wet rush, then slither back into the stone.',
        scenes: ['They pin you, fuck every hole they can find, and leave you glazed in slime.'],
        parts: { 'vagina' => 'A tentacle floods your pussy and pulls free.',
                 'penis' => 'A tentacle milks your cock dry.',
                 'anus' => 'A tentacle floods your ass and pulls free.' },
        lp: 4, lp_floor: true, lust: 16,
        condition: { key: 'coil_flashed', name: 'Coil-Flashed', floors: 2, effects: { 'lust_mult' => 1.1 } }
      },
      'bondage_flash' => {
        name: 'Sudden Bind', tag: 'bondage', tracker: 'bondage_events',
        blurb: 'the walls throw rope.',
        description: 'Ropes snap around your wrists and thighs, hold you open for a fast, thorough use, then drop you.',
        scenes: ['Bound, used, and released in the space of a few breaths. The rope burns fade slower than the shock.'],
        parts: { 'vagina' => 'Something fucks your pussy while the ropes hold you spread.',
                 'penis' => 'Something milks your cock while the ropes hold you helpless.' },
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'flash_bound', name: 'Flash-Bound', floors: 2, effects: { 'agility' => -1, 'flee_bonus' => -0.1 } }
      },
      'breath_flash' => {
        name: 'Stolen Breath', tag: 'choking', tracker: 'breath_play_events',
        blurb: 'a hand finds your throat.',
        description: 'A hand closes on your throat, holds your breath while something else uses you, then lets the air rush back.',
        scenes: ['The world narrows to pulse and pressure. When the hand opens, you gasp like you have been fucked by the air itself.'],
        parts: { 'vagina' => 'Fingers take your pussy while your breath is held.',
                 'penis' => 'A fist takes your cock while your breath is held.' },
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'breath_stolen', name: 'Breath-Stolen', floors: 2, effects: { 'resistance' => -1 } }
      },
      'aphro_flash' => {
        name: 'Sudden Heat', tag: 'aphrodisiacs', tracker: 'aphrodisiac_events',
        blurb: 'the air turns sweet and vicious.',
        description: 'A burst of aphrodisiac hits your lungs. Heat detonates between your legs. Then the air clears, and the ache stays.',
        scenes: ['You flush, drip, and throb through a chemical climax of wanting. Nothing touches you. You still feel used.'],
        parts: { 'vagina' => 'Your pussy gushes down your thighs with no one inside it.',
                 'penis' => 'Your cock jerks and leaks with no hand on it.' },
        lp: 3, lp_floor: true, lust: 18,
        condition: { key: 'heat_flashed', name: 'Heat-Flashed', floors: 2, effects: { 'lust_mult' => 1.15 } }
      },
      'possess_flash' => {
        name: 'Sudden Rider', tag: 'possession', tracker: 'possession_events',
        blurb: 'something steps into your skin.',
        description: 'A spirit takes your body for a handful of heartbeats, uses you with your own hands, and leaves.',
        scenes: ['Your fingers are not yours. They open you, stroke you, and finish you while you watch from behind your own eyes.'],
        parts: { 'vagina' => 'Your own hand fucks your pussy until you cum.',
                 'penis' => 'Your own hand milks your cock until you spill.' },
        lp: 4, lp_floor: true, lust: 15,
        condition: { key: 'flash_ridden', name: 'Flash-Ridden', floors: 2, effects: { 'submission' => 1 } }
      },
      'cum_flash' => {
        name: 'Sudden Glaze', tag: 'cum_play', tracker: 'cum_play_events',
        blurb: 'the ceiling finishes on you.',
        description: 'A rain of cum drops from the dark, fills what it can, paints the rest, and stops.',
        scenes: ['You are glazed in a heartbeat — face, chest, thighs — and left dripping in the corridor.'],
        parts: { 'vagina' => 'A pulse of seed floods your pussy as the rain hits.',
                 'breasts' => 'Cum paints your breasts and drips from your nipples.' },
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'flash_glazed', name: 'Flash-Glazed', floors: 2, effects: { 'submit_lp_bonus' => 2 } }
      },
      'breed_flash' => {
        name: 'Sudden Rut', tag: 'breeding', tracker: 'impregnation_events',
        blurb: 'something breeds you in passing.',
        description: 'A fertile thing catches you, ruts you full, and leaves you carrying the heat of it.',
        scenes: ['It mounts, thrusts, and finishes deep. The corridor smells of rut when it is gone.'],
        parts: { 'vagina' => 'Seed floods your pussy and leaks down your legs.',
                 'anus' => 'Seed floods your ass and leaks down your legs.' },
        lp: 5, lp_floor: true, lust: 16,
        condition: { key: 'flash_bred', name: 'Flash-Bred', floors: 2, effects: { 'healing_mult' => 1.1 } }
      },
      'bimbo_flash' => {
        name: 'Pink Flash', tag: 'bimbofication', tracker: 'bimbo_transformations',
        blurb: 'the light goes bubblegum.',
        description: 'A burst of pink magic hits. Thoughts fizz. Lips plump. For a moment you are exactly as empty and pretty as the tower likes.',
        scenes: ['You giggle at nothing. Your body feels made for show. The light fades; the gloss does not, not yet.'],
        lp: 4, lp_floor: true, lust: 12,
        condition: { key: 'pink_flash', name: 'Pink Flash', floors: 2, effects: { 'submission' => 1, 'resistance' => -1 } }
      },
      'futa_flash' => {
        name: 'Sudden Gift', tag: 'futanari', tracker: 'futanari_events',
        blurb: 'heat drops between your legs.',
        description: 'Magic grants or swells a cock in a single pulse, milks it once to prove the point, and leaves the gift in place.',
        scenes: ['The new weight throbs. You spill without meaning to. The corridor pretends not to notice.'],
        parts: { 'penis' => 'Your cock — new or newly heavy — jerks and paints the floor.' },
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'futa_blessing', name: 'Futa Blessing', floors: 4, effects: { 'strength' => 1 } }
      },
      'gender_flash' => {
        name: 'Sudden Other', tag: 'gender_bending', tracker: 'gender_bending_events',
        blurb: 'your body flips like a card.',
        description: 'A mirror-flash rewrites your sex, lets you feel the new shape for one shocked breath, and leaves the change on you.',
        scenes: ['Weight shifts. Emptiness and fullness trade places. You stand in the other body, dripping with the shock of it.'],
        lp: 4, lp_floor: true, lust: 12,
        condition: { key: 'mirror_changed', name: 'Mirror-Changed', floors: 4, effects: { 'agility' => 1 } }
      },
      'giant_flash' => {
        name: 'Sudden Height', tag: 'giant', tracker: 'body_growth_events',
        blurb: 'the ceiling drops away.',
        description: 'You surge upward in a rush of growth, fill the corridor, throb with giant arousal, and settle still towering.',
        scenes: ['Clothes strain. The floor feels farther. Your body is huge and helplessly turned on by it.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'towering', name: 'Towering', floors: 3, effects: { 'strength' => 2, 'agility' => -2 } }
      },
      'shrink_flash' => {
        name: 'Sudden Small', tag: 'shrinking', tracker: 'body_reduction_events',
        blurb: 'the corridor becomes a canyon.',
        description: 'You shrink in a blink. Dust motes become weather. Something vast notices you, touches you, and moves on.',
        scenes: ['A huge fingertip strokes the tiny length of you. Then the corridor is merely enormous, and so are you still small.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'pocket_sized', name: 'Pocket-Sized', floors: 3, effects: { 'agility' => 2, 'strength' => -2 } }
      },
      'weight_flash' => {
        name: 'Sudden Softness', tag: 'weight_gain', tracker: 'weight_gain_events',
        blurb: 'sweetness hits your blood.',
        description: 'A rush of feast-magic softens you at once — hips, belly, chest — and leaves you plush and flushed.',
        scenes: ['You thicken in a warm wave. Every step jiggles. The magic is pleased with the extra of you.'],
        lp: 3, lp_floor: true, lust: 11,
        condition: { key: 'flash_soft', name: 'Flash-Soft', floors: 2, effects: { 'agility' => -1, 'max_hp_bonus' => 6 } }
      },
      'furry_flash' => {
        name: 'Sudden Pelt', tag: 'furry', tracker: 'furry_events',
        blurb: 'fur races over your skin.',
        description: 'Beast-magic hits. Fur, ears, hunger. Something mounts or is mounted in a blur, and the pelt stays.',
        scenes: ['The rut is short and animal. When it ends you are furred, marked, and panting.'],
        lp: 4, lp_floor: true, lust: 15,
        condition: { key: 'flash_pelt', name: 'Flash-Pelt', floors: 3, effects: { 'agility' => 1, 'beast_lust_mult' => 1.1 } }
      },
      'latex_flash' => {
        name: 'Sudden Seal', tag: 'latex', tracker: 'latex_events',
        blurb: 'rubber slaps onto your skin.',
        description: 'Living latex seals you in a heartbeat, squeezes, shines, and peels away with a wet sound.',
        scenes: ['For a moment you are a glossy toy. Then the rubber is gone and your skin remembers the squeeze.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'flash_sealed', name: 'Flash-Sealed', floors: 2, effects: { 'agility' => -1 } }
      },
      'cloth_flash' => {
        name: 'Sudden Outfit', tag: 'living_clothing', tracker: 'living_clothing_events',
        blurb: 'clothes leap onto you.',
        description: 'A living outfit dresses you, teases you from the inside, and stays clinging.',
        scenes: ['Seams wander. Fabric mouths kiss. Then the clothes settle, smug, still touching you.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'flash_worn', name: 'Flash-Worn', floors: 2, effects: { 'satisfy_bonus' => 0.08 } }
      },
      'monster_flash' => {
        name: 'Sudden Other Skin', tag: 'monster_transformation', tracker: 'monster_form_events',
        blurb: 'your skin forgets it was human.',
        description: 'A pulse of monster-magic changes you — slime, demon, or bloom — and leaves the new hunger on you.',
        scenes: ['Your body answers like the creature you have become. Then the corridor is ordinary again, and you are not.'],
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'flash_formed', name: 'Flash-Formed', floors: 3, effects: { 'lust_mult' => 1.1 } }
      },
      'denial_flash' => {
        name: 'Sudden Brink', tag: 'denial', tracker: 'denial_events',
        blurb: 'pleasure spikes and stops.',
        description: 'Something takes you to the edge in seconds and rips the finish away. You are left shaking on the brink.',
        scenes: ['The almost-orgasm hurts sweetly. Nothing is allowed to finish.'],
        parts: { 'penis' => 'Your cock jerks at the edge and is abandoned.',
                 'vagina' => 'Your pussy clenches on the edge and is abandoned.' },
        lp: 3, lp_floor: true, lust: 16,
        condition: { key: 'flash_brink', name: 'Flash-Brink', floors: 2, effects: { 'deny_climax' => true } }
      },
      'chastity_flash' => {
        name: 'Sudden Lock', tag: 'chastity', tracker: 'chastity_events',
        blurb: 'metal kisses shut.',
        description: 'A lock snaps closed — or tightens, if you already wear one — and a tease runs over the steel before vanishing.',
        scenes: ['You throb behind the lock. The tease was the point. Release is not available.'],
        lp: 3, lp_floor: true, lust: 14,
        condition: { key: 'flash_locked', name: 'Flash-Locked', floors: 2, effects: { 'deny_climax' => true, 'submission' => 1 } }
      },
      'pet_flash' => {
        name: 'Sudden Collar', tag: 'petplay', tracker: 'petplay_events',
        blurb: 'a collar clicks shut.',
        description: 'A collar, a short walk, a use, and the collar gone. You were a pet for a handful of breaths.',
        scenes: ['You are walked, mounted or stroked, praised, and left kneeling in an empty corridor.'],
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'flash_pet', name: 'Flash-Pet', floors: 2, effects: { 'submission' => 1 } }
      },
      'hypno_flash' => {
        name: 'Sudden Drop', tag: 'mind_control', tracker: 'mind_control_events',
        blurb: 'a snap, and you are under.',
        description: 'A trigger hits. You drop, obey a filthy suggestion, and surface wet and confused.',
        scenes: ['You come back to yourself mid-moan, body already answering an order you do not remember hearing.'],
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'flash_dropped', name: 'Flash-Dropped', floors: 2, effects: { 'submission' => 2 } }
      },
      'mindbreak_flash' => {
        name: 'Sudden Soft', tag: 'mindbreak', tracker: 'mindbreak_events',
        blurb: 'your thoughts go sweet and thin.',
        description: 'A wave of bliss-magic melts the sharp edges of your mind. Pleasure floods in. Thinking can wait.',
        scenes: ['You smile at nothing. Your body cums or nearly cums on the wave. The corridor feels kind.'],
        lp: 4, lp_floor: true, lust: 16,
        condition: { key: 'flash_softmind', name: 'Flash-Softmind', floors: 2, effects: { 'resistance' => -1, 'satisfy_bonus' => 0.1 } }
      },
      'sense_flash' => {
        name: 'Sudden Dark', tag: 'sensory_deprivation', tracker: 'sensory_deprivation_events',
        blurb: 'sight and sound cut out.',
        description: 'The world goes dark and silent. Something uses you thoroughly. Then the corridor returns.',
        scenes: ['You never see what takes you. You feel all of it. When light returns you are dripping and alone.'],
        parts: { 'vagina' => 'Your pussy is fucked in the dark and left open.',
                 'penis' => 'Your cock is milked in the dark and left wet.',
                 'anus' => 'Your ass is fucked in the dark and left open.' },
        lp: 4, lp_floor: true, lust: 15,
        condition: { key: 'flash_dark', name: 'Flash-Dark', floors: 2, effects: { 'lust_mult' => 1.1 } }
      },
      'object_flash' => {
        name: 'Sudden Use', tag: 'objectification', tracker: 'objectification_events',
        blurb: 'you are treated like a fixture.',
        description: 'For a moment you are not a person. You are a hole, a handle, a toy. Then you are allowed to be a person again.',
        scenes: ['Something uses you without asking your name. It finishes. It leaves. You stand there, object-warm.'],
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'flash_used', name: 'Flash-Used', floors: 2, effects: { 'submit_lp_bonus' => 2 } }
      },
      'shame_flash' => {
        name: 'Sudden Audience', tag: 'humiliation', tracker: 'humiliation_events',
        blurb: 'the corridor fills with eyes.',
        description: 'A crowd appears, watches you come apart, laughs fondly, and is gone.',
        scenes: ['Your blush is the show. Your dripping is the encore. Then the corridor is empty and your face is still burning.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'flash_shame', name: 'Flash-Shame', floors: 2, effects: { 'appearance' => 2 } }
      },
      'slave_flash' => {
        name: 'Sudden Owner', tag: 'slavery', tracker: 'slavery_events',
        blurb: 'a tag is slapped on you.',
        description: 'Someone owns you for a minute. Orders, use, a pat, and the tag is taken back.',
        scenes: ['You kneel because the tag says so. You are used because the tag says so. Then you are unowned and shaking.'],
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'flash_owned', name: 'Flash-Owned', floors: 2, effects: { 'submission' => 1 } }
      },
      'voyeur_flash' => {
        name: 'Sudden Window', tag: 'voyeurism', tracker: 'voyeurism_events',
        blurb: 'a wall becomes glass.',
        description: 'You see a filthy scene in full. Your body answers. The glass goes dark.',
        scenes: ['The image burns in. You drip or leak watching it. Then there is only stone.'],
        lp: 3, lp_floor: true, lust: 13,
        condition: { key: 'flash_seen', name: 'Flash-Seen', floors: 2, effects: { 'lust_mult' => 1.08 } }
      },
      'group_flash' => {
        name: 'Sudden Crowd', tag: 'group_sex', tracker: 'group_sex_events',
        blurb: 'bodies close in at once.',
        description: 'A knot of partners takes you together, finishes together, and scatters.',
        scenes: ['Hands, mouths, cocks — all at once. You are shared in a rush and left glazed.'],
        lp: 5, lp_floor: true, lust: 17,
        condition: { key: 'flash_shared', name: 'Flash-Shared', floors: 2, effects: { 'submit_lp_bonus' => 2 } }
      },
      'bukkake_flash' => {
        name: 'Sudden Finish', tag: 'bukkake', tracker: 'bukkake_events',
        blurb: 'they finish on you all at once.',
        description: 'A ring of partners empties itself on your face and body in one shared climax, then is gone.',
        scenes: ['Cum hits in a warm volley. You blink through it. The corridor smells of sex.'],
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'flash_painted', name: 'Flash-Painted', floors: 2, effects: { 'submit_lp_bonus' => 2 } }
      },
      'facial_flash' => {
        name: 'Sudden Stripe', tag: 'facials', tracker: 'facial_events',
        blurb: 'someone finishes on your face.',
        description: 'A partner appears, finishes across your mouth and cheeks, and leaves you painted.',
        scenes: ['The stripe is hot and claiming. You lick what reaches your lips without deciding to.'],
        lp: 3, lp_floor: true, lust: 12,
        condition: { key: 'flash_faced', name: 'Flash-Faced', floors: 2, effects: { 'submit_lp_bonus' => 1 } }
      },
      'strap_flash' => {
        name: 'Sudden Strap', tag: 'pegging', tracker: 'strap_on_events',
        blurb: 'a harness appears behind you.',
        description: 'Someone straps on, oils you, fucks you through a fast finish, and unbuckles.',
        scenes: ['The strap takes you deep and quick. When it pulls out you are open and shaking.'],
        parts: { 'anus' => 'Your ass flutters around the sudden emptiness.' },
        lp: 4, lp_floor: true, lust: 15,
        condition: { key: 'flash_strapped', name: 'Flash-Strapped', floors: 2, effects: { 'submission' => 1 } }
      },
      'water_flash' => {
        name: 'Sudden Mark', tag: 'watersports', tracker: 'watersports_events',
        blurb: 'a warm stream marks you.',
        description: 'You are marked in a sudden, shameless stream, then left wet in the corridor.',
        scenes: ['Heat hits your skin. The claim is obvious. The marker is already gone.'],
        lp: 3, lp_floor: true, lust: 12,
        condition: { key: 'flash_marked', name: 'Flash-Marked', floors: 2, effects: { 'submit_lp_bonus' => 1 } }
      },
      'overstim_flash' => {
        name: 'Sudden Overload', tag: 'overstimulation', tracker: 'overstim_events',
        blurb: 'pleasure does not stop at one.',
        description: 'A machine-burst of pleasure forces you through a climax and keeps going, then cuts out.',
        scenes: ['You cum, then are dragged toward another before the first has finished. Then silence, and shaking.'],
        lp: 4, lp_floor: true, lust: 20,
        condition: { key: 'flash_overstim', name: 'Flash-Overstim', floors: 2, effects: { 'lust_mult' => 1.12 } }
      },
      'tickle_flash' => {
        name: 'Sudden Feathers', tag: 'tickling', tracker: 'tickling_events',
        blurb: 'feathers explode from the walls.',
        description: 'A burst of coordinated feathers tickles you helpless, then drops away.',
        scenes: ['You laugh, squirm, and drip. The feathers are gone. Your skin is still waiting for the next one.'],
        lp: 3, lp_floor: true, lust: 12,
        condition: { key: 'flash_tickled', name: 'Flash-Tickled', floors: 2, effects: { 'agility' => 1 } }
      },
      'sissy_flash' => {
        name: 'Sudden Lace', tag: 'sissification', tracker: 'sissy_events',
        blurb: 'frills hit you like weather.',
        description: 'Lace and gloss dress you in a blink, pose you, and leave the prettiness on.',
        scenes: ['You curtsy without meaning to. The corridor feels like a stage. The lace stays a while.'],
        lp: 4, lp_floor: true, lust: 12,
        condition: { key: 'sissified', name: 'Sissified', floors: 3, effects: { 'submission' => 1, 'agility' => 1 } }
      },
      'corrupt_flash' => {
        name: 'Sudden Taint', tag: 'corruption', tracker: 'corruption_events',
        blurb: 'sweet dark hits your blood.',
        description: 'A pulse of corruption makes giving in feel easy. Your body agrees before your mouth can argue.',
        scenes: ['The taint settles. You feel lewder, softer, more willing. The corridor has not changed. You have.'],
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'flash_tainted', name: 'Flash-Tainted', floors: 2, effects: { 'submission' => 1, 'submit_lp_bonus' => 2 } }
      },
      'ink_flash' => {
        name: 'Sudden Ink', tag: 'body_writing', tracker: 'body_writing_events',
        blurb: 'words write themselves on you.',
        description: 'Filthy words bloom across your skin in a rush of ink, then set.',
        scenes: ['Anyone looking at you can read what the tower thinks you are. The ink is warm. So are you.'],
        lp: 3, lp_floor: true, lust: 11,
        condition: { key: 'flash_inked', name: 'Flash-Inked', floors: 2, effects: { 'submit_lp_bonus' => 2 } }
      },
      'musk_flash' => {
        name: 'Sudden Musk', tag: 'musk', tracker: 'musk_events',
        blurb: 'the air goes thick.',
        description: 'A blast of musk drops you into ache. Bodies press in, use you, and leave the scent on your skin.',
        scenes: ['You breathe it, taste it, and drip for it. Then the corridor is only stone, and you still reek of the den.'],
        lp: 4, lp_floor: true, lust: 15,
        condition: { key: 'flash_musk', name: 'Flash-Musk', floors: 2, effects: { 'beast_lust_mult' => 1.1 } }
      },
      'temp_flash' => {
        name: 'Sudden Contrast', tag: 'temperature', tracker: 'temperature_events',
        blurb: 'ice, then wax.',
        description: 'Cold shocks you. Heat follows. Your nerves light up and stay lit.',
        scenes: ['You jerk from ice to melt in a single breath. Your skin hums afterward.'],
        lp: 3, lp_floor: true, lust: 13,
        condition: { key: 'flash_tempered', name: 'Flash-Tempered', floors: 2, effects: { 'lust_mult' => 1.08 } }
      },
      'size_flash' => {
        name: 'Sudden Scale', tag: 'size_difference', tracker: 'size_events',
        blurb: 'something huge — or many tiny — takes you.',
        description: 'Scale hits. You are stretched or swarmed, finished, and left feeling the difference.',
        scenes: ['The size of it is the whole event. Then ordinary proportions return, and your body does not believe them.'],
        lp: 4, lp_floor: true, lust: 15,
        condition: { key: 'flash_scaled', name: 'Flash-Scaled', floors: 2, effects: { 'lust_mult' => 1.1 } }
      },
      'degrade_flash' => {
        name: 'Sudden Names', tag: 'degradation', tracker: 'degradation_events',
        blurb: 'the walls call you filth.',
        description: 'A burst of degrading names, a fast use that makes them true, and silence.',
        scenes: ['The names stick. So does the heat. You walk on with the words still in your ears.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'flash_named', name: 'Flash-Named', floors: 2, effects: { 'submission' => 1 } }
      },
      'maid_flash' => {
        name: 'Sudden Service', tag: 'maid_service', tracker: 'maid_events',
        blurb: 'an apron ties itself on.',
        description: 'You are dressed, used as the help, thanked, and left with the apron half-off.',
        scenes: ['Service is brief and filthy. The house is satisfied. You are dripping under the uniform.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'flash_served', name: 'Flash-Served', floors: 2, effects: { 'submit_lp_bonus' => 2 } }
      },
      'bunny_flash' => {
        name: 'Sudden Bunny', tag: 'bunny_service', tracker: 'bunny_events',
        blurb: 'ears and a tail appear.',
        description: 'You are dressed as a bunny, groped by a passing floor, and left in the costume\'s afterglow.',
        scenes: ['Hands, tips, a quick use. Then the club is gone and you are still flushed like the entertainment.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'flash_bunny', name: 'Flash-Bunny', floors: 2, effects: { 'satisfy_bonus' => 0.08 } }
      },
      'pony_flash' => {
        name: 'Sudden Bit', tag: 'pony_play', tracker: 'pony_events',
        blurb: 'a bit seats itself.',
        description: 'Harness and bit appear, you are trotted and briefly ridden, then unharnessed.',
        scenes: ['The bit, the tail, the pace. Then the gear is gone and your jaw aches.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'flash_bitted', name: 'Flash-Bitted', floors: 2, effects: { 'submission' => 1 } }
      },
      'gag_flash' => {
        name: 'Sudden Gag', tag: 'gags_hoods', tracker: 'gag_events',
        blurb: 'leather fills your mouth.',
        description: 'A gag snaps in, you are used while silenced, and the gag is pulled free.',
        scenes: ['You drool around leather while something takes you. Then you can speak, and mostly moan.'],
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'flash_gagged', name: 'Flash-Gagged', floors: 2, effects: { 'no_flee' => true } }
      },
      'gape_flash' => {
        name: 'Sudden Open', tag: 'gaping', tracker: 'gaping_events',
        blurb: 'a hand opens you at once.',
        description: 'Oil, a fist, a held stretch, and emptiness. You are left gaping in the corridor.',
        scenes: ['The stretch is sudden and total. When the hand leaves, air finds you.'],
        parts: { 'anus' => 'Your ass gapes and flutters.',
                 'vagina' => 'Your pussy gapes and flutters.' },
        lp: 4, lp_floor: true, lust: 15,
        condition: { key: 'flash_gaped', name: 'Flash-Gaped', floors: 2, effects: { 'agility' => -1 } }
      },
      'clown_flash' => {
        name: 'Sudden Act', tag: 'clowns', tracker: 'clown_events',
        blurb: 'a horn honks behind you.',
        description: 'A clown appears, runs a filthy gag on your body, and vanishes in a puff of powder.',
        scenes: ['Paint, a laugh, a fast use. You are the punchline, dripping and ridiculous.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'flash_pranked', name: 'Flash-Pranked', floors: 2, effects: { 'appearance' => 1 } }
      },
      'halloween_flash' => {
        name: 'Sudden Haunt', tag: 'halloween_scares', tracker: 'halloween_scare_events', season: :halloween,
        blurb: 'something grabs you from the dark.',
        description: 'A haunt-scare that turns into a grab, a use, and a laugh. Then the corridor is empty.',
        scenes: ['Fear spikes. Hands follow. You are left shaking from both.'],
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'flash_haunted', name: 'Flash-Haunted', floors: 2, effects: { 'lust_mult' => 1.1 } }
      },
      'feast_flash' => {
        name: 'Sudden Stuffing', tag: 'feast_excess', tracker: 'feast_excess_events', season: :thanksgiving,
        blurb: 'a feast hits all at once.',
        description: 'Holiday excess in a rush — stuffed, glazed, and left full.',
        scenes: ['You take more than enough. The feast is gone. The fullness is not.'],
        lp: 3, lp_floor: true, lust: 12,
        condition: { key: 'flash_stuffed', name: 'Flash-Stuffed', floors: 2, effects: { 'agility' => -1 } }
      },
      'naughty_flash' => {
        name: 'Sudden Coal', tag: 'naughty_list', tracker: 'naughty_list_events', season: :christmas,
        blurb: 'your name is read aloud.',
        description: 'The list names you, corrects you in one filthy burst, and moves on.',
        scenes: ['Naughty, handled, and marked. The holiday does not do subtle.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'flash_listed', name: 'Flash-Listed', floors: 2, effects: { 'submission' => 1 } }
      },
      'resolution_flash' => {
        name: 'Sudden Break', tag: 'resolutions', tracker: 'resolution_events', season: :new_year,
        blurb: 'your vow snaps.',
        description: 'A vow fails in a single champagne-wet moment. You break it thoroughly.',
        scenes: ['The new year does not wait. You give in, dripping, and the vow is gone.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'flash_vow', name: 'Flash-Vow', floors: 2, effects: { 'lust_mult' => 1.08 } }
      },
      'heartbreak_flash' => {
        name: 'Sudden Ache', tag: 'heartbreak', tracker: 'heartbreak_events', season: :valentines,
        blurb: 'wanting hits like a wound.',
        description: 'A valentine ache spikes, your body answers, and the portraits blink.',
        scenes: ['You hurt and drip at once. Then the ache dulls, and does not leave.'],
        lp: 3, lp_floor: true, lust: 14,
        condition: { key: 'flash_ache', name: 'Flash-Ache', floors: 2, effects: { 'lust_mult' => 1.1 } }
      },
      'parade_flash' => {
        name: 'Sudden Beads', tag: 'parade_filth', tracker: 'parade_filth_events', season: :mardi_gras,
        blurb: 'beads hit your chest.',
        description: 'A carnival flash — beads, a flash of skin, a public finish — and the float is gone.',
        scenes: ['The krewe takes its toll in a cheer. You are beaded and flushed.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'flash_beads', name: 'Flash-Beads', floors: 2, effects: { 'appearance' => 2 } }
      },
      'spring_flash' => {
        name: 'Sudden Rut', tag: 'spring_rut', tracker: 'spring_rut_events', season: :easter,
        blurb: 'the garden takes you in passing.',
        description: 'Spring hunger hits. You are rutted full and left in the scent of pollen.',
        scenes: ['Seed, moss, a short brutal bloom. Then the garden is only a garden.'],
        lp: 4, lp_floor: true, lust: 15,
        condition: { key: 'flash_rut', name: 'Flash-Rut', floors: 2, effects: { 'plant_lust_mult' => 1.1 } }
      },
      'prank_flash' => {
        name: 'Sudden Punchline', tag: 'cruel_pranks', tracker: 'cruel_prank_events', season: :april_fools,
        blurb: 'the joke lands on you.',
        description: 'A cruel prank strips a little dignity and leaves you the punchline.',
        scenes: ['Laughter, a trap of a touch, and you standing there used and ridiculous.'],
        lp: 3, lp_floor: true, lust: 12,
        condition: { key: 'flash_joke', name: 'Flash-Joke', floors: 2, effects: { 'trap_avoid_bonus' => -0.05 } }
      },
      'maypole_flash' => {
        name: 'Sudden Ribbons', tag: 'maypole_bind', tracker: 'maypole_bind_events', season: :may_day,
        blurb: 'ribbons snap around you.',
        description: 'May ribbons bind, a body presses in, and the ribbons fall away.',
        scenes: ['Tied, touched, released. Petals stick to your sweat.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'flash_ribbons', name: 'Flash-Ribbons', floors: 2, effects: { 'agility' => -1 } }
      },
      'fairy_flash' => {
        name: 'Sudden Ring', tag: 'fairy_rings', tracker: 'fairy_ring_events', season: :midsummer,
        blurb: 'you step where the ring was.',
        description: 'A fairy ring flares, revels through you in a rush, and goes dark.',
        scenes: ['Petal-hands, a fae finish, and the shortest night packed into a breath.'],
        lp: 4, lp_floor: true, lust: 14,
        condition: { key: 'flash_ring', name: 'Flash-Ring', floors: 2, effects: { 'agility' => 1 } }
      },
      'pride_flash' => {
        name: 'Sudden Glitter', tag: 'pride_excess', tracker: 'pride_excess_events', season: :pride,
        blurb: 'glitter and hands hit at once.',
        description: 'An afterparty flash — paint, a kiss, a finish — and the music cuts.',
        scenes: ['You are celebrated with bodies. Then the corridor is quiet and sparkling.'],
        lp: 4, lp_floor: true, lust: 13,
        condition: { key: 'flash_glitter', name: 'Flash-Glitter', floors: 2, effects: { 'appearance' => 2 } }
      }
    }.freeze
  end
end
