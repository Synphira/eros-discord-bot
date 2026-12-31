# frozen_string_literal: true

module Engine
  module EventPacks
    # One timed ordeal per content toggle that did not already have one.
    # Continue advances the turn; each Continue can slip free on AGI.
    THEMED_TIMED = {
      'oral_font' => {
        name: 'Font of Mouths', tag: 'oral', tracker: 'oral_events', duration: 3,
        blurb: 'the basin is full of tongues.',
        description: 'A stone font brims with warm water — and with mouths. Soft lips rise from the surface, kissing the air, waiting for anything that leans close enough to worship.',
        turns: [
          { scene: 'The first mouths find your fingers, then your wrists, sucking and licking as if tasting a sacrament. The water climbs your arms in warm, eager kisses.', lust: 7,
            parts: { 'penis' => 'A pair of lips seals around the head of your cock and suckles, patient and wet.',
                     'vagina' => 'A tongue slips between your thighs and laps at your slit, slow and thorough.' } },
          { scene: 'More mouths join. They kiss your throat, your chest, the insides of your thighs, never hurrying, never quite letting you choose where they go next.', lust: 10,
            parts: { 'breasts' => 'Lips close on your nipples and suck, tongues flicking until they ache.',
                     'anus' => 'A tongue parts your cheeks and rims you in slow, shameless circles.' } },
          { scene: 'The font drinks you in. Mouths work you together until your knees shake, then recede into the water with a last, satisfied kiss.', lust: 12,
            parts: { 'penis' => 'They milk your cock in overlapping sucks until you spill into the basin.',
                     'vagina' => 'Tongues fuck your pussy and worry your clit until you cum against the stone rim.' } }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The font stills. Your mouth tastes of someone else\'s worship.',
                    condition: { key: 'font_kissed', name: 'Font-Kissed', floors: 2,
                                 effects: { 'satisfy_bonus' => 0.08, 'submit_lp_bonus' => 1 } } }
      },
      'vaginal_well' => {
        name: 'Well of Taking', tag: 'vaginal', tracker: 'vaginal_events', duration: 3, requires: 'vagina',
        blurb: 'the well wants to be filled.',
        description: 'A narrow well opens in the floor, its rim slick and warm. Something thick and living stirs in the dark below, rising toward you with a slow, hungry pulse.',
        turns: [
          { scene: 'The well\'s rim spreads your thighs. A thick shaft rises from the water and rubs your slit until you are slick enough to take it.', lust: 8,
            parts: { 'vagina' => 'It pushes into your pussy inch by inch, stretching you around its girth.' } },
          { scene: 'The well fucks you in deep, rolling thrusts. Water slaps the stone. You cannot close your legs; the rim holds them open.', lust: 11,
            parts: { 'vagina' => 'Every thrust grinds your clit against the warm rim while the shaft fills you.' } },
          { scene: 'The well finishes with a shudder. Heat floods you, then the shaft sinks away and leaves you dripping on the stone.', lust: 13,
            parts: { 'vagina' => 'Cum spills out of your pussy and down your thighs as the well goes quiet.' } }
        ],
        complete: { lp: 5, lp_floor: true, log: 'You crawl back from the rim, used and glowing.',
                    condition: { key: 'well_taken', name: 'Well-Taken', floors: 2,
                                 effects: { 'lust_mult' => 1.1, 'submit_lp_bonus' => 2 } } }
      },
      'anal_press' => {
        name: 'The Slow Press', tag: 'anal', tracker: 'anal_events', duration: 3,
        blurb: 'a padded bench waits, already oiled.',
        description: 'A low bench, straps at the hips, and a polished stone phallus on a patient arm. The arm is already moving, small testing thrusts in the air, as if measuring you.',
        turns: [
          { scene: 'The bench tips you forward. Oil drips between your cheeks, and the stone head kisses your hole, circling until the muscle softens.', lust: 7,
            parts: { 'anus' => 'It pushes in slowly, stretching your ass around the thick stone head.' } },
          { scene: 'The press finds a rhythm. Deep, unhurried thrusts rock the bench. There is nowhere to go but onto it.', lust: 10,
            parts: { 'anus' => 'The stone fucks your ass in long strokes, grinding deeper each time.',
                     'penis' => 'Your cock swings untouched beneath you, leaking with every thrust.',
                     'vagina' => 'Your pussy drips onto the bench, clenching around nothing.' } },
          { scene: 'The press bottoms out and holds, pulsing, then withdraws in one long slide that leaves you open and shaking.', lust: 12,
            parts: { 'anus' => 'Your hole flutters around the emptiness, slick with oil and thoroughly used.' } }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The bench releases you. Walking takes a moment.',
                    condition: { key: 'well_pressed', name: 'Well-Pressed', floors: 2,
                                 effects: { 'agility' => -1, 'submit_lp_bonus' => 2 } } }
      },
      'breast_mill' => {
        name: 'The Breast Mill', tag: 'breast_play', tracker: 'breast_play_events', duration: 3,
        blurb: 'soft rollers turn in a warm alcove.',
        description: 'Padded rollers, warm oil, and a pair of waiting cups. The mill is built for chests. It does not ask whether you meant to stop.',
        turns: [
          { scene: 'The cups close over your chest and the rollers begin, oiling and kneading in slow circles that make your breath catch.', lust: 7,
            parts: { 'breasts' => 'Your breasts are lifted, squeezed, and rolled until the nipples stand stiff.' } },
          { scene: 'The mill speeds up. Pinching, tugging, sucking cups — every pass finds a new way to make your chest ache.', lust: 10,
            parts: { 'breasts' => 'Your nipples are tugged and flicked until pleasure sparks straight down between your legs.' } },
          { scene: 'The mill finishes with a long, shuddering squeeze, then opens. Your chest throbs in time with your pulse.', lust: 12,
            parts: { 'breasts' => 'Your breasts feel heavy and used, nipples wet and oversensitive.' } }
        ],
        complete: { lp: 4, lp_floor: true, log: 'The rollers stop. You are still flushed to the collarbone.',
                    condition: { key: 'mill_tender', name: 'Mill-Tender', floors: 2,
                                 effects: { 'lust_mult' => 1.08, 'satisfy_bonus' => 0.05 } } }
      },
      'knot_den' => {
        name: 'Knotting Pit', tag: 'knotting', tracker: 'knotting_events', duration: 3,
        blurb: 'the pit smells of musk and fur.',
        description: 'A shallow pit lined with hides. Something canine paces the rim, already swollen at the base, watching you with a patient, breeding stare.',
        turns: [
          { scene: 'It drops into the pit behind you and mounts, cock sliding between your thighs, the knot fat and hot against you.', lust: 8,
            parts: { 'vagina' => 'The head pushes into your pussy and the beast starts to rut.',
                     'anus' => 'The head pushes into your ass and the beast starts to rut.',
                     'penis' => 'Your own cock is trapped against the hides, leaking as you are mounted.' } },
          { scene: 'The thrusts turn short and hard. The knot kisses you on every stroke, threatening to lock, never quite yet.', lust: 11,
            parts: { 'vagina' => 'Your pussy stretches around the swelling knot with every push.',
                     'anus' => 'Your ass stretches around the swelling knot with every push.' } },
          { scene: 'The knot pops in and holds. Heat floods you as the beast grinds through its finish, then finally slips free.', lust: 14,
            parts: { 'vagina' => 'Cum spills from your pussy as the knot tugs loose.',
                     'anus' => 'Cum spills from your ass as the knot tugs loose.' } }
        ],
        complete: { lp: 6, lp_floor: true, log: 'The pit lets you climb out, marked and unsteady.',
                    condition: { key: 'knot_sore', name: 'Knot-Sore', floors: 3,
                                 effects: { 'agility' => -1, 'beast_lust_mult' => 1.1 } } }
      },
      'breath_choir' => {
        name: 'Choir of Hands', tag: 'choking', tracker: 'breath_play_events', duration: 3,
        blurb: 'hands rise from the dark like a hymn.',
        description: 'The corridor narrows. Hands — warm, many, unhurried — settle on your shoulders, your waist, and then your throat, as if the dark itself wanted to hold your breath.',
        turns: [
          { scene: 'Fingers close lightly around your throat. Not crushing. Measuring. Your pulse jumps against their palms.', lust: 7 },
          { scene: 'The grip tightens in time with a second pair of hands between your legs. Breath becomes a privilege they ration.', lust: 11,
            parts: { 'vagina' => 'Fingers slide into your pussy while the hands at your throat keep you dizzy and open.',
                     'penis' => 'A fist strokes your cock while the hands at your throat keep you dizzy and hard.' } },
          { scene: 'They hold you at the edge of air, then release all at once. The rush back into your lungs feels like a climax of its own.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The hands fade. Your throat remembers them.',
                    condition: { key: 'breath_held', name: 'Breath-Held', floors: 2,
                                 effects: { 'resistance' => -1, 'satisfy_bonus' => 0.1 } } }
      },
      'show_stage' => {
        name: 'The Open Stage', tag: 'exhibitionism', tracker: 'exhibitionism_events', duration: 3,
        blurb: 'footlights bloom on an empty stage.',
        description: 'A little stage, curtains already drawn, seats filling with shadows that have eyes. The light finds you whether you step forward or not.',
        turns: [
          { scene: 'The light pins you. Clothes are tugged aside by unseen stagehands. The audience leans in, murmuring.', lust: 7,
            parts: { 'breasts' => 'Your breasts are bared to the seats, nipples tightening under the stare.',
                     'penis' => 'Your cock is lifted into the light, already half-hard from being seen.',
                     'vagina' => 'Your thighs are parted for the front row, your pussy on display.' } },
          { scene: 'Hands from the wings touch you for the crowd. Every gasp earns a sound from the seats.', lust: 10,
            parts: { 'vagina' => 'Fingers spread your folds so the audience can watch you drip.',
                     'penis' => 'A hand strokes you slowly so the audience can watch you leak.' } },
          { scene: 'The finale is you, shaking, finished or nearly, while the shadows applaud with wet, delighted hands.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The curtain falls. You can still feel the seats watching.',
                    condition: { key: 'stage_flushed', name: 'Stage-Flushed', floors: 2,
                                 effects: { 'appearance' => 2, 'submit_lp_bonus' => 2 } } }
      },
      'toy_mill' => {
        name: 'The Toy Mill', tag: 'toys', tracker: 'toy_events', duration: 3,
        blurb: 'the mill is already humming.',
        description: 'A rack of toys on patient arms. The mill picks one, oils it, and works you through three long turns before it is satisfied.',
        turns: [
          { scene: 'The first toy kisses you, then pushes in or seals on, buzzing awake.', lust: 8,
            parts: { 'vagina' => 'A toy fills your pussy and starts to thrust.',
                     'penis' => 'A sleeve seals around your cock and starts to milk.',
                     'anus' => 'A toy fills your ass and starts to thrust.' } },
          { scene: 'The mill changes toys without asking. The new one is thicker, or faster, or both.', lust: 11 },
          { scene: 'The last toy finishes its work and withdraws, leaving you buzzing and open.', lust: 13 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The mill powers down. You do not.',
                    condition: { key: 'mill_toyed', name: 'Mill-Toyed', floors: 2,
                                 effects: { 'lust_mult' => 1.1, 'submit_lp_bonus' => 1 } } }
      },
      'claim_rite' => {
        name: 'Rite of Claiming', tag: 'cum_play', tracker: 'cum_play_events', duration: 3,
        blurb: 'statues drip, and the floor is already wet.',
        description: 'A ring of stone lovers, each frozen mid-finish. Their cocks weep steadily onto the floor. The rite is simple: stand in the circle and be marked.',
        turns: [
          { scene: 'The first statue pulses. Warm cum stripes your chest and belly, thick and claiming.', lust: 7,
            parts: { 'breasts' => 'It paints your breasts, dripping from your nipples.' } },
          { scene: 'More statues join. You are stroked, filled, and glazed until the stone ring smells of sex.', lust: 11,
            parts: { 'vagina' => 'A stone cock pushes into your pussy and pumps you full.',
                     'penis' => 'Your cock is milked onto the floor while another statue finishes on your stomach.',
                     'anus' => 'A second shaft fills your ass and leaves it leaking.' } },
          { scene: 'The circle finishes together. Cum runs down your thighs. The statues go still, satisfied with their work.', lust: 13 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'You leave the ring glazed and dripping.',
                    condition: { key: 'rite_marked', name: 'Rite-Marked', floors: 2,
                                 effects: { 'submit_lp_bonus' => 2, 'lust_mult' => 1.08 } } }
      },
      'milk_font' => {
        name: 'Overflow Font', tag: 'lactation', tracker: 'lactation_events', duration: 3,
        requires_any: %w[breasts penis],
        blurb: 'the font is already running.',
        description: 'A shallow font fitted with warm cups and a patient sleeve. It starts the moment you lean over the rim, as if it had been waiting for a body to empty.',
        turns: [
          { scene: 'The cups and sleeve seal. Suction begins, slow and rhythmic, drawing from you in steady pulls.', lust: 7,
            parts: { 'breasts' => 'Milk beads, then streams, from your nipples into the waiting tubes.',
                     'penis' => 'The sleeve milks your cock in long, coaxing pulses.' } },
          { scene: 'The font drinks deeper. Every pull tugs a moan out of you. Stopping is not one of the options.', lust: 10,
            parts: { 'breasts' => 'Your breasts ache and leak faster, nipples swollen in the cups.',
                     'penis' => 'Your cock throbs in the sleeve, spilling again before it can soften.' } },
          { scene: 'The font eases off only when you are shaking and empty. The cups pop free with a wet kiss.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'You leave the font lighter, flushed, and dripping.',
                    condition: { key: 'font_drained', name: 'Font-Drained', floors: 2,
                                 effects: { 'resistance' => -1, 'submit_lp_bonus' => 2 } } }
      },
      'growth_rite' => {
        name: 'Rite of Swelling', tag: 'growth', tracker: 'part_growth_events', duration: 3,
        blurb: 'the altar hums under your hands.',
        description: 'A low altar carved with swollen fruit and fuller bodies. Heat gathers wherever you are already sensitive, promising more of you than you walked in with.',
        turns: [
          { scene: 'Warmth sinks into your skin. Sensitive places plump and tingle, heavier with every breath.', lust: 7,
            parts: { 'breasts' => 'Your breasts swell against your clothes, nipples tight.',
                     'penis' => 'Your cock thickens and lifts, heavier than it was a moment ago.' } },
          { scene: 'The rite builds. Growth comes in waves — stretch, heat, a helpless little sound from your throat.', lust: 10 },
          { scene: 'The altar finishes with a pulse that leaves you fuller, flushed, and aching to be touched.', lust: 12 }
        ],
        complete: { lp: 4, lp_floor: true, log: 'The hum fades. Your body feels newly generous.',
                    condition: { key: 'rite_swollen', name: 'Rite-Swollen', floors: 3,
                                 effects: { 'appearance' => 2, 'lust_mult' => 1.08 } } }
      },
      'inflate_bellows' => {
        name: 'The Bellows Room', tag: 'inflation', tracker: 'inflation_events', duration: 3,
        blurb: 'a bellows sighs, already warm.',
        description: 'A hose, a bellows, and a padded rail. The room fills people. It is very good at its work, and it has noticed you.',
        turns: [
          { scene: 'The hose finds a way in and the bellows sigh. Warmth floods you, a first swell that makes your belly tighten.', lust: 8,
            parts: { 'anus' => 'The hose seats itself in your ass and begins to pump.' } },
          { scene: 'Pulse after pulse. You grow rounder, heavier, sloshing when you shift. The rail holds you through it.', lust: 11 },
          { scene: 'The bellows finish with a last deep pump, hold you full, then ease the hose free. You feel every inch of the emptiness.', lust: 13 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'You leave the rail stretched and unsteady.',
                    condition: { key: 'bellows_full', name: 'Bellows-Full', floors: 2,
                                 effects: { 'agility' => -2, 'max_hp_bonus' => 8 } } }
      },
      'egg_rite' => {
        name: 'Clutch Rite', tag: 'oviposition', tracker: 'oviposition_events', duration: 3,
        blurb: 'eggs tick softly in a warm nest.',
        description: 'A nest of silk and heat. An ovipositor uncurls from the dark, already wet, already sure of where it means to leave its clutch.',
        turns: [
          { scene: 'The ovipositor noses between your cheeks and pushes in, thick and ridged, seating itself deep.', lust: 8,
            parts: { 'anus' => 'Your ass stretches around it as it settles, pulsing.' } },
          { scene: 'The first eggs come in slow, heavy pulses. You feel each one settle inside you.', lust: 11,
            parts: { 'anus' => 'Your belly tightens around the clutch as more eggs are laid.' } },
          { scene: 'The ovipositor withdraws with a wet slide, leaving you plugged and full of its clutch.', lust: 13 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The nest goes quiet. You are carrying what it gave you.',
                    condition: { key: 'clutch_laden', name: 'Clutch-Laden', floors: 3,
                                 effects: { 'agility' => -1, 'submit_lp_bonus' => 2 } } }
      },
      'breed_altar' => {
        name: 'Altar of the Rut', tag: 'breeding', tracker: 'impregnation_events', duration: 3,
        blurb: 'the altar is warm as a body.',
        description: 'Fertility runes glow under a padded altar. Something large waits behind it, already hard, already sure you came here to be filled.',
        turns: [
          { scene: 'You are bent over the altar. A thick cock rubs through your folds or between your cheeks, painting you with precum.', lust: 8,
            parts: { 'vagina' => 'It pushes into your pussy and starts to rut.',
                     'anus' => 'It pushes into your ass and starts to rut.' } },
          { scene: 'The rut is deep and claiming. The runes flare every time it bottoms out.', lust: 11 },
          { scene: 'It finishes with a growl, pumping you full, holding you on the altar until the last pulse.', lust: 14,
            parts: { 'vagina' => 'Seed floods your pussy and leaks around the shaft.',
                     'anus' => 'Seed floods your ass and leaks down your thighs.' } }
        ],
        complete: { lp: 6, lp_floor: true, log: 'The altar cools. You are still dripping with the rite.',
                    condition: { key: 'rut_bred', name: 'Rut-Bred', floors: 3,
                                 effects: { 'healing_mult' => 1.15, 'submit_lp_bonus' => 2 } } }
      },
      'bimbo_parlor' => {
        name: 'The Pink Parlor', tag: 'bimbofication', tracker: 'bimbo_transformations', duration: 3,
        blurb: 'everything in here is glossy and giggly.',
        description: 'Pink light, soft music, and a chair that reclines on its own. The parlor does not argue. It sweetens.',
        turns: [
          { scene: 'The chair takes you. Warm gloss paints your lips. Thoughts go fizzy and pleased.', lust: 7 },
          { scene: 'Hands and brushes work you over — shine, bounce, a giggle you did not plan. Your body feels made to be shown.', lust: 10,
            parts: { 'breasts' => 'Your breasts feel heavier, perkier, eager for attention.',
                     'penis' => 'Your cock stays pretty and eager, twitching at every giggle.' } },
          { scene: 'The parlor finishes with a kiss of pink light. You leave shinier, emptier-headed, and smiling.', lust: 11 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The music fades. You still want to twirl.',
                    condition: { key: 'parlor_gloss', name: 'Parlor Gloss', floors: 3,
                                 effects: { 'submission' => 1, 'resistance' => -1, 'satisfy_bonus' => 0.08 } } }
      },
      'futa_font' => {
        name: 'Font of the Extra Gift', tag: 'futanari', tracker: 'futanari_events', duration: 3,
        blurb: 'the font offers more than one blessing.',
        description: 'A pale font whose water smells of musk and flowers. The blessing is anatomical, and the font is patient about delivering it.',
        turns: [
          { scene: 'The water climbs your thighs. Heat gathers between your legs, a new weight promising itself.', lust: 7,
            parts: { 'penis' => 'Your cock throbs and swells, answering the font.',
                     'vagina' => 'Your pussy aches as the blessing takes root above it.' } },
          { scene: 'The gift arrives in a rush of heat. You are stroked by the water itself, learning the new shape.', lust: 11,
            parts: { 'penis' => 'A cock stands proud from you, hard and leaking into the font.' } },
          { scene: 'The font milks the blessing once, just to prove it works, then lets you go dripping.', lust: 13 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The water stills. The gift remains.',
                    condition: { key: 'futa_blessing', name: 'Futa Blessing', floors: 4,
                                 effects: { 'strength' => 1 } } }
      },
      'gender_pool' => {
        name: 'Pool of the Other Self', tag: 'gender_bending', tracker: 'gender_bending_events', duration: 3,
        blurb: 'your reflection is already undressing.',
        description: 'A still pool. The body in the water is yours, rearranged. It smiles and holds out a hand, inviting you to try the other shape on.',
        turns: [
          { scene: 'You touch the water and your reflection\'s hands become yours. Skin shifts. Familiar places rewrite themselves.', lust: 7 },
          { scene: 'The change runs through you in a hot wave. New weight, new emptiness, new sensitivity — all of it yours for now.', lust: 10 },
          { scene: 'The pool finishes the rewrite and lets you stand, gasping, in a body that answers differently.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'Your reflection blows you a kiss and is gone.',
                    condition: { key: 'mirror_changed', name: 'Mirror-Changed', floors: 4,
                                 effects: { 'agility' => 1 } } }
      },
      'giant_hall' => {
        name: 'Hall of the Tall', tag: 'giant', tracker: 'body_growth_events', duration: 3,
        blurb: 'the ceiling is much too far away.',
        description: 'A hall built for giants. The air thickens around you, and the floor seems to drop as your body starts to take up more of the room.',
        turns: [
          { scene: 'Heat floods your limbs. You grow in a dizzy rush, clothes straining, the hall shrinking around you.', lust: 7 },
          { scene: 'Every step booms. Your body is huge, heavy, and helplessly aroused by its own scale.', lust: 10,
            parts: { 'penis' => 'Your cock hangs massive and hard, brushing your thigh.',
                     'breasts' => 'Your breasts are enormous, swaying with every giant breath.' } },
          { scene: 'The hall holds you at full height for one long, throbbing moment, then lets the magic settle.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'You fill the doorway on the way out.',
                    condition: { key: 'towering', name: 'Towering', floors: 3,
                                 effects: { 'strength' => 2, 'agility' => -2, 'satisfy_bonus' => 0.05 } } }
      },
      'shrink_nook' => {
        name: 'Nook of Small Things', tag: 'shrinking', tracker: 'body_reduction_events', duration: 3,
        blurb: 'the furniture is suddenly architecture.',
        description: 'A cozy nook whose cushions are the size of beds. The air tastes of sugar and smallness. The nook prefers its guests portable.',
        turns: [
          { scene: 'The world swells. You shrink in a rush of vertigo, clothes becoming landscape.', lust: 7 },
          { scene: 'Huge fingers — or vines, or a curious tongue — explore the tiny shape of you. Every touch is enormous.', lust: 10,
            parts: { 'vagina' => 'Something vast strokes your tiny pussy until you shake.',
                     'penis' => 'Something vast rolls your tiny cock between careful pads.' } },
          { scene: 'The nook finishes playing and leaves you small, flushed, and very aware of how large everything else is.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'You toddle out of the nook, still pocket-sized.',
                    condition: { key: 'pocket_sized', name: 'Pocket-Sized', floors: 3,
                                 effects: { 'agility' => 2, 'strength' => -2, 'dodge_bonus' => 0.1 } } }
      },
      'feast_table' => {
        name: 'The Endless Course', tag: 'weight_gain', tracker: 'weight_gain_events', duration: 3,
        blurb: 'the table keeps serving.',
        description: 'A feast that does not end when you are full. Sweet, heavy dishes arrive on their own, and the chairs are built to hold more of you than you arrived with.',
        turns: [
          { scene: 'The first course is rich and warm. It settles in your belly and hips almost at once.', lust: 6 },
          { scene: 'More plates. You soften as you eat, thighs thickening, belly rounding, pleasure humming under the fullness.', lust: 9,
            parts: { 'breasts' => 'Your breasts grow heavier with every sweet bite.' } },
          { scene: 'The last course leaves you stuffed, plush, and flushed, too content to pretend you did not enjoy it.', lust: 11 }
        ],
        complete: { lp: 4, lp_floor: true, log: 'The table clears itself. You leave softer than you came.',
                    condition: { key: 'feast_soft', name: 'Feast-Soft', floors: 3,
                                 effects: { 'max_hp_bonus' => 8, 'agility' => -1 } } }
      },
      'fur_moon' => {
        name: 'Moon of Fur', tag: 'furry', tracker: 'furry_events', duration: 3,
        blurb: 'moonlight falls like a pelt.',
        description: 'A shaft of false moonlight. Fur prickles under your skin. Something in the dark howls, pleased, as the change takes you.',
        turns: [
          { scene: 'Fur races down your arms. Your ears twitch. The moonlight makes every new hair sensitive.', lust: 7 },
          { scene: 'The change deepens. You are mounted, or you mount, in a tangle of fur and heat.', lust: 11,
            parts: { 'vagina' => 'A beast cock fills your pussy while fur brushes your thighs.',
                     'penis' => 'Your cock ruts into willing heat, knotless and desperate.',
                     'anus' => 'You are taken from behind, fur to fur.' } },
          { scene: 'The moon finishes its work. You shake through the last of it, half-beast and fully used.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The moonlight thins. The fur does not, not yet.',
                    condition: { key: 'moon_pelt', name: 'Moon Pelt', floors: 4,
                                 effects: { 'strength' => 1, 'flee_bonus' => 0.1, 'beast_lust_mult' => 1.1 } } }
      },
      'latex_vat' => {
        name: 'The Gloss Vat', tag: 'latex', tracker: 'latex_events', duration: 3,
        blurb: 'rubber shines in a warm tank.',
        description: 'A vat of living latex. It climbs a body the way water climbs a wick — except it squeezes, shines, and does not intend to let go quickly.',
        turns: [
          { scene: 'Latex sheets up your legs, sealing, shining, turning your skin into a second, tighter skin.', lust: 7 },
          { scene: 'It closes over your chest and groin. Every breath is a squeeze. Every squeeze is a caress.', lust: 10,
            parts: { 'breasts' => 'The rubber cups your breasts and pinches the nipples through the shine.',
                     'penis' => 'A glossy sheath seals around your cock and strokes as it sets.',
                     'vagina' => 'A ridge of latex settles against your pussy and rubs as you squirm.' } },
          { scene: 'The vat finishes the seal, admires you, then peels away in a long, sucking strip that leaves you gasping.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'You step out shining and rubber-slick.',
                    condition: { key: 'vat_gloss', name: 'Vat-Gloss', floors: 2,
                                 effects: { 'agility' => -1, 'satisfy_bonus' => 0.08 } } }
      },
      'living_suit' => {
        name: 'The Fitting That Walks', tag: 'living_clothing', tracker: 'living_clothing_events', duration: 3,
        blurb: 'a suit steps off its hanger.',
        description: 'Clothes with opinions. They dress you, undress you, and dress you again, learning your body by wearing it.',
        turns: [
          { scene: 'Sleeves slide up your arms. The cloth tightens, warming, becoming a second skin with wandering seams.', lust: 7 },
          { scene: 'The outfit teases from the inside — pinching, stroking, holding you posed for its own pleasure.', lust: 10,
            parts: { 'breasts' => 'Fabric mouths close on your nipples and suck through the weave.',
                     'penis' => 'A pouch forms around your cock and milks it lazily.',
                     'vagina' => 'A seam settles between your folds and rubs your clit.' } },
          { scene: 'The suit finishes by wearing you hard, then loosening, smug, still clinging in all the interesting places.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The clothes settle. They are not done with you, only paused.',
                    condition: { key: 'worn_by_the_room', name: 'Worn by the Room', floors: 3,
                                 effects: { 'satisfy_bonus' => 0.1, 'submit_lp_bonus' => 2, 'agility' => -1 } } }
      },
      'monster_pool' => {
        name: 'Pool of Other Skins', tag: 'monster_transformation', tracker: 'monster_form_events', duration: 3,
        blurb: 'the pool reflects a different creature.',
        description: 'Dark water that shows you as slime, demon, or bloom. The pool does not only show. It lends.',
        turns: [
          { scene: 'You step in and the water climbs. Your skin changes under your hands — slick, horned, or petaled.', lust: 7 },
          { scene: 'The new body wants. You are touched in the ways that shape prefers, and you answer like the creature you are becoming.', lust: 11 },
          { scene: 'The pool finishes the loan. You rise changed, dripping, and hungry in a new way.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The water forgets you. Your skin does not.',
                    condition: { key: 'pool_lent', name: 'Pool-Lent', floors: 3,
                                 effects: { 'lust_mult' => 1.1, 'submit_lp_bonus' => 2 } } }
      },
      'spank_rail' => {
        name: 'The Counting Rail', tag: 'spanking', tracker: 'discipline_events', duration: 3,
        blurb: 'a rail, a paddle, and a number waiting.',
        description: 'You are bent over a padded rail. A paddle lifts. Someone, or something, intends to count, and to make sure you feel every number.',
        turns: [
          { scene: 'The first blows land warm and sharp. Your ass heats. The count begins.', lust: 7 },
          { scene: 'The pace builds. Between blows, a hand rubs the heat in — or lower, if you are already wet.', lust: 10,
            parts: { 'vagina' => 'Fingers slide into your pussy between spankings, rewarding every cry.',
                     'penis' => 'A hand strokes your cock between spankings, keeping you hard for the count.' } },
          { scene: 'The last number lands. The paddle rests on your burning skin, then lifts away.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The count is finished. Sitting will be a negotiation.',
                    condition: { key: 'counted', name: 'Counted', floors: 2,
                                 effects: { 'submission' => 1, 'satisfy_bonus' => 0.08 } } }
      },
      'chastity_watch' => {
        name: 'The Long Watch', tag: 'chastity', tracker: 'chastity_events', duration: 3,
        blurb: 'a key hangs just out of reach.',
        description: 'A locked frame, a ticking clock, and a key on a ribbon. You are teased for the length of the watch. Release is not on the schedule.',
        turns: [
          { scene: 'Hands and toys work you toward the edge. The clock ticks. Nothing is allowed to finish.', lust: 8,
            parts: { 'penis' => 'Your cock is stroked to the brink and abandoned.',
                     'vagina' => 'Your clit is circled to the brink and abandoned.' } },
          { scene: 'The watch continues. Every time you get close, the touch gentles into cruelty.', lust: 10 },
          { scene: 'The clock chimes. You are left aching, locked in need, the key still swinging.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The watch ends. The ache does not.',
                    condition: { key: 'watched_edge', name: 'Watched Edge', floors: 2,
                                 effects: { 'deny_climax' => true, 'submission' => 1 } } }
      },
      'foot_procession' => {
        name: 'Procession of Soles', tag: 'feet', tracker: 'foot_fetish_events', duration: 3,
        blurb: 'bare feet pass at mouth height.',
        description: 'A low gallery. Worshippers\' feet — and stranger feet — pause above you, waiting to be kissed, licked, and adored.',
        turns: [
          { scene: 'The first sole presses to your lips. You kiss, then lick, as the procession expects.', lust: 7 },
          { scene: 'More feet. Toes in your mouth, arches on your tongue, the taste of the tower on every one.', lust: 10,
            parts: { 'penis' => 'A sole grinds your cock while you worship another.',
                     'vagina' => 'Toes tease your pussy while you kiss a waiting arch.' } },
          { scene: 'The procession ends with a last sole on your tongue and a blessing that feels like being stepped on kindly.', lust: 11 }
        ],
        complete: { lp: 4, lp_floor: true, log: 'The gallery empties. Your mouth still tastes of worship.',
                    condition: { key: 'sole_blessed', name: 'Sole-Blessed', floors: 2,
                                 effects: { 'submission' => 1, 'submit_lp_bonus' => 1 } } }
      },
      'pet_yard' => {
        name: 'The Yard', tag: 'petplay', tracker: 'petplay_events', duration: 3,
        blurb: 'a collar hangs from a hook.',
        description: 'A yard with a hook, a bowl, and a handler who does not use your name. Pets are walked, posed, and rewarded.',
        turns: [
          { scene: 'The collar clicks shut. You are walked on all fours, praised when you keep pace.', lust: 7 },
          { scene: 'Training continues — sit, present, take a treat from fingers that then wander.', lust: 10,
            parts: { 'vagina' => 'The handler fingers your pussy as a reward for staying.',
                     'penis' => 'The handler strokes your cock as a reward for staying.' } },
          { scene: 'The yard finishes with a thorough petting that leaves you panting and eager for the next command.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The collar comes off. You almost miss it.',
                    condition: { key: 'yard_trained', name: 'Yard-Trained', floors: 3,
                                 effects: { 'beast_lust_mult' => 0.9, 'submission' => 1 } } }
      },
      'hypno_lamp' => {
        name: 'The Slow Lamp', tag: 'mind_control', tracker: 'mind_control_events', duration: 3,
        blurb: 'a lamp swings, and the room agrees.',
        description: 'A hanging lamp, a soft voice, and a suggestion that arrives already believed. Your body listens even when you mean not to.',
        turns: [
          { scene: 'The lamp swings. The voice counts down. Your thoughts go warm and obedient.', lust: 7 },
          { scene: 'Suggestions become touches. You open, kneel, or present because the voice said the world works that way.', lust: 10,
            parts: { 'vagina' => 'You spread for the voice, pussy dripping on command.',
                     'penis' => 'You stroke yourself for the voice, cock leaking on command.' } },
          { scene: 'The lamp stops. The suggestions linger, sweet and heavy, as you come back to yourself.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The voice wishes you a pleasant descent.',
                    condition: { key: 'lamp_soft', name: 'Lamp-Soft', floors: 2,
                                 effects: { 'submission' => 2, 'resistance' => -1 } } }
      },
      'mindbreak_well' => {
        name: 'Well of Soft Thoughts', tag: 'mindbreak', tracker: 'mindbreak_events', duration: 3,
        blurb: 'the well whispers in your own voice.',
        description: 'A well that speaks kindly and ruins concentration. Pleasure is the argument. By the end, arguing feels unnecessary.',
        turns: [
          { scene: 'The whisper starts. Every filthy promise lands like a kiss behind your eyes.', lust: 8 },
          { scene: 'Pleasure follows the whisper. Thinking gets harder. Wanting gets easier.', lust: 11,
            parts: { 'vagina' => 'Your pussy clenches on nothing while the well tells you to give in.',
                     'penis' => 'Your cock throbs while the well tells you to give in.' } },
          { scene: 'The well finishes by leaving you smiling, empty, and grateful for the quiet.', lust: 13 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The whisper fades. Some of it stays.',
                    condition: { key: 'well_soft', name: 'Well-Soft', floors: 3,
                                 effects: { 'submission' => 2, 'resistance' => -1, 'satisfy_bonus' => 0.1 } } }
      },
      'sense_hood' => {
        name: 'The Quiet Hood', tag: 'sensory_deprivation', tracker: 'sensory_deprivation_events', duration: 3,
        blurb: 'the hood is already warm.',
        description: 'Darkness, silence, and touch. The hood takes sight and sound. What remains is whatever the room decides to do with your skin.',
        turns: [
          { scene: 'The hood drops. The world becomes breath and the first unexpected touch.', lust: 7 },
          { scene: 'Touches arrive without warning — lips, fingers, something thicker. You cannot brace. You can only feel.', lust: 11,
            parts: { 'vagina' => 'Something slides into your pussy in the dark and fucks you slowly.',
                     'penis' => 'A mouth finds your cock in the dark and sucks.',
                     'anus' => 'Something slick pushes into your ass while you cannot see it coming.' } },
          { scene: 'The hood lifts. Light feels loud. Your body is still answering touches that have stopped.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'You blink the room back into place.',
                    condition: { key: 'hood_hush', name: 'Hood-Hush', floors: 2,
                                 effects: { 'dodge_bonus' => -0.05, 'lust_mult' => 1.1 } } }
      },
      'object_shelf' => {
        name: 'The Display Shelf', tag: 'objectification', tracker: 'objectification_events', duration: 3,
        blurb: 'a plaque waits with your measurements.',
        description: 'A shelf, a pose, and visitors. You are arranged, labeled, and used like a favorite piece. Furniture does not get to decline the next hand.',
        turns: [
          { scene: 'You are posed. Hands adjust you. A plaque is hung. You are on display.', lust: 7 },
          { scene: 'Visitors try the merchandise. Mouths, cocks, fingers — whatever the shelf is for today.', lust: 11,
            parts: { 'vagina' => 'Someone uses your pussy like a fixture and leaves you dripping on the shelf.',
                     'penis' => 'Someone uses your cock like a handle and leaves you leaking.',
                     'anus' => 'Someone uses your ass and sets you back in place.' } },
          { scene: 'Closing time. You are wiped down, praised as a good object, and allowed to step down.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The plaque comes down. You still feel displayed.',
                    condition: { key: 'shelf_kept', name: 'Shelf-Kept', floors: 2,
                                 effects: { 'submission' => 1, 'submit_lp_bonus' => 2 } } }
      },
      'shame_square' => {
        name: 'The Little Square', tag: 'humiliation', tracker: 'humiliation_events', duration: 3,
        blurb: 'a crowd has already gathered.',
        description: 'A square, a crowd, and a list of your most embarrassing reactions. They intend to collect all of them.',
        turns: [
          { scene: 'The crowd names what they see. Your blush is catalogued. Your body is commented on.', lust: 7 },
          { scene: 'They make you perform the reactions they asked for — dripping, begging, showing.', lust: 10,
            parts: { 'penis' => 'They laugh fondly at how hard you are in public.',
                     'vagina' => 'They point out how wet you are and make you show them.' } },
          { scene: 'The square finishes with applause for your shame. You are allowed to leave, still burning.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The crowd disperses. The heat in your face does not.',
                    condition: { key: 'square_shame', name: 'Square-Shame', floors: 2,
                                 effects: { 'appearance' => 2, 'submit_lp_bonus' => 2 } } }
      },
      'slave_shift' => {
        name: 'The Owned Shift', tag: 'slavery', tracker: 'slavery_events', duration: 3,
        blurb: 'a collar tag waits with a blank for a name.',
        description: 'A short shift of ownership. You are tagged, ordered, and used. The shift ends. The feeling of being kept does not, not immediately.',
        turns: [
          { scene: 'The tag is written. Orders begin — kneel, present, serve.', lust: 7 },
          { scene: 'Service becomes use. You are fucked, ridden, or filled because the tag says you may be.', lust: 11,
            parts: { 'vagina' => 'Your owner uses your pussy and thanks the tag, not you.',
                     'penis' => 'Your owner uses your cock and thanks the tag, not you.',
                     'anus' => 'Your owner uses your ass and sets you back to waiting.' } },
          { scene: 'The shift ends. The tag is collected. You are told you did well.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The collar comes off. Your knees remember the shift.',
                    condition: { key: 'shift_owned', name: 'Shift-Owned', floors: 3,
                                 effects: { 'submission' => 1, 'submit_lp_bonus' => 2 } } }
      },
      'watch_gallery' => {
        name: 'The Long Gallery', tag: 'voyeurism', tracker: 'voyeurism_events', duration: 3,
        blurb: 'the walls are mostly windows.',
        description: 'A gallery of occupied rooms. You are meant to watch. Watching, here, is never only watching — your body keeps score.',
        turns: [
          { scene: 'The first window shows a slow, shameless coupling. You cannot look away.', lust: 7 },
          { scene: 'More windows. The scenes grow filthier. Your hand, or the gallery\'s, finds you while you watch.', lust: 10,
            parts: { 'vagina' => 'You drip down your thighs as the gallery fucks on without you.',
                     'penis' => 'You leak against your clothes as the gallery fucks on without you.' } },
          { scene: 'The last window goes dark. You are left aching, having finished nothing and seen everything.', lust: 12 }
        ],
        complete: { lp: 4, lp_floor: true, log: 'The gallery empties. The images stay.',
                    condition: { key: 'gallery_eyed', name: 'Gallery-Eyed', floors: 2,
                                 effects: { 'lust_mult' => 1.1, 'satisfy_bonus' => 0.05 } } }
      },
      'group_pit' => {
        name: 'The Shared Pit', tag: 'group_sex', tracker: 'group_sex_events', duration: 3,
        blurb: 'too many hands, and all of them eager.',
        description: 'A warm pit of bodies. You are passed, filled, and shared. Nobody waits their turn for long.',
        turns: [
          { scene: 'Hands pull you in. Mouths and cocks find you at once.', lust: 8,
            parts: { 'vagina' => 'A cock pushes into your pussy while another fills your mouth.',
                     'penis' => 'A mouth takes your cock while someone grinds back onto you.',
                     'anus' => 'A cock pushes into your ass while the pit closes around you.' } },
          { scene: 'The pit uses you in shifts. Every hole, every hand, every finish.', lust: 12 },
          { scene: 'They finish on and in you, then ease you to the rim, dripping and marked.', lust: 14 }
        ],
        complete: { lp: 6, lp_floor: true, log: 'You climb out of the pit thoroughly shared.',
                    condition: { key: 'pit_shared', name: 'Pit-Shared', floors: 2,
                                 effects: { 'submit_lp_bonus' => 3, 'lust_mult' => 1.08 } } }
      },
      'bukkake_ring' => {
        name: 'The Finish Ring', tag: 'bukkake', tracker: 'bukkake_events', duration: 3,
        blurb: 'the ring is already crowded.',
        description: 'A ring of cocks and waiting faces. The point is the finish — many of them, all over you.',
        turns: [
          { scene: 'The first loads stripe your chest and face. The ring cheers.', lust: 7 },
          { scene: 'More finish. You are glazed, marked, and kept in the center.', lust: 11,
            parts: { 'breasts' => 'Cum paints your breasts and drips from your nipples.' } },
          { scene: 'The ring empties itself on you in a last shared finish, then lets you stand, dripping.', lust: 13 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'You leave the ring painted.',
                    condition: { key: 'ring_glazed', name: 'Ring-Glazed', floors: 2,
                                 effects: { 'submit_lp_bonus' => 2, 'appearance' => 1 } } }
      },
      'facial_line' => {
        name: 'The Finishing Line', tag: 'facials', tracker: 'facial_events', duration: 3,
        blurb: 'they are already close.',
        description: 'A line of partners, each one waiting to finish on your face. Kneeling is the expected posture.',
        turns: [
          { scene: 'The first cock finishes across your lips and cheeks.', lust: 7 },
          { scene: 'The line continues. Your face is painted, your tongue offered, your eyes blinking through it.', lust: 10 },
          { scene: 'The last partner finishes, thumbs a streak across your mouth, and steps away.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The line is done. You are not.',
                    condition: { key: 'line_painted', name: 'Line-Painted', floors: 2,
                                 effects: { 'submit_lp_bonus' => 2, 'satisfy_bonus' => 0.05 } } }
      },
      'strap_bench' => {
        name: 'The Strap Bench', tag: 'pegging', tracker: 'strap_on_events', duration: 3,
        blurb: 'a harness hangs beside the bench.',
        description: 'A bench, oil, and a strap. Someone intends to wear it. Someone intends to receive it. The bench does not much care which of you is which, only that it happens.',
        turns: [
          { scene: 'The strap is buckled. Oil. The head kisses your hole, or you guide it into theirs.', lust: 8,
            parts: { 'anus' => 'The strap pushes into your ass and starts to thrust.' } },
          { scene: 'The bench rocks. Deep, steady strokes. Hands on hips. Nowhere to be but here.', lust: 11,
            parts: { 'anus' => 'The strap fucks your ass in long, claiming strokes.',
                     'penis' => 'Your cock swings and leaks with every thrust.',
                     'vagina' => 'Your pussy drips while the strap works your ass.' } },
          { scene: 'The strap finishes its work and withdraws. The bench is wet. So are you.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The harness is hung back up, still warm.',
                    condition: { key: 'bench_strapped', name: 'Bench-Strapped', floors: 2,
                                 effects: { 'submission' => 1, 'submit_lp_bonus' => 2 } } }
      },
      'water_rite' => {
        name: 'The Marking Stream', tag: 'watersports', tracker: 'watersports_events', duration: 3,
        blurb: 'the drain is already running.',
        description: 'A tiled rite. Bodies mark bodies. Warm, shameless, and thorough. The drain is there for a reason.',
        turns: [
          { scene: 'The first stream marks your skin, hot and claiming.', lust: 7 },
          { scene: 'More of the rite. You are marked, and invited to mark in turn.', lust: 10 },
          { scene: 'The rite ends at the drain. You are wet, flushed, and unmistakably claimed.', lust: 12 }
        ],
        complete: { lp: 4, lp_floor: true, log: 'The tiles shine. So do you.',
                    condition: { key: 'stream_marked', name: 'Stream-Marked', floors: 2,
                                 effects: { 'submit_lp_bonus' => 2, 'lust_mult' => 1.05 } } }
      },
      'sissy_walk' => {
        name: 'The Pretty Walk', tag: 'sissification', tracker: 'sissy_events', duration: 3,
        blurb: 'heels click in an empty hall.',
        description: 'Lace, heels, and a hall meant for practice. You are dressed, posed, and walked until the walk looks like it belongs to you.',
        turns: [
          { scene: 'Lace is eased onto you. Heels. A mirror. The first steps are a lesson.', lust: 7,
            parts: { 'penis' => 'Panties cup you, the lace a constant tease as you walk.' } },
          { scene: 'The walk continues. Curtsy. Present. Every stumble is corrected with a touch that lingers.', lust: 10 },
          { scene: 'The hall applauds in silence. You finish the walk flushed, pretty, and wet.', lust: 11 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The heels come off. The posture stays a while.',
                    condition: { key: 'sissified', name: 'Sissified', floors: 3,
                                 effects: { 'submission' => 1, 'agility' => 1, 'strength' => -1 } } }
      },
      'corrupt_font' => {
        name: 'Font of the Soft Fall', tag: 'corruption', tracker: 'corruption_events', duration: 3,
        blurb: 'the water is darker than it should be.',
        description: 'A font of sweet taint. Each sip, each splash, makes giving in feel like the sensible choice.',
        turns: [
          { scene: 'The water touches you and warmth sinks in — not just lust. Permission.', lust: 8 },
          { scene: 'The taint spreads. Resistance feels fussy. The font offers more.', lust: 11 },
          { scene: 'You leave the font marked inside, smiling at thoughts you would have refused upstairs.', lust: 13 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The water stills. The taint does not.',
                    condition: { key: 'soft_fall', name: 'Soft Fall', floors: 3,
                                 effects: { 'submission' => 1, 'submit_lp_bonus' => 2, 'resistance' => -1 } } }
      },
      'ink_rite' => {
        name: 'The Writing Rite', tag: 'body_writing', tracker: 'body_writing_events', duration: 3,
        blurb: 'brushes lift on their own.',
        description: 'Living brushes. They write on skin the way other rooms write on paper — slowly, filthily, and where clothes will not hide it for long.',
        turns: [
          { scene: 'The first words bloom across your belly and thighs.', lust: 7 },
          { scene: 'More writing. The brushes linger, tracing letters until the ink feels like touch.', lust: 10,
            parts: { 'breasts' => 'A filthy word is inked across your breasts.',
                     'penis' => 'A tally is inked down the underside of your cock.' } },
          { scene: 'The rite finishes with a last signature where anyone looking down will see it.', lust: 11 }
        ],
        complete: { lp: 4, lp_floor: true, log: 'The brushes sleep. The ink does not.',
                    condition: { key: 'rite_inked', name: 'Rite-Inked', floors: 3,
                                 effects: { 'submit_lp_bonus' => 2, 'hit_lp' => 1 } } }
      },
      'musk_den' => {
        name: 'The Close Den', tag: 'musk', tracker: 'musk_events', duration: 3,
        blurb: 'the air is thick enough to taste.',
        description: 'A den of bodies and heat. The smell arrives first. Then the bodies. Then the ache.',
        turns: [
          { scene: 'Musk fills your lungs. Your mouth waters. Your thighs loosen.', lust: 7 },
          { scene: 'You are pressed into fur and skin. The scent is on your tongue, your face, between your legs.', lust: 11,
            parts: { 'vagina' => 'You are rutted in the musk, pussy taking a thick cock.',
                     'penis' => 'You rut in the musk, cock buried in willing heat.' } },
          { scene: 'The den finishes and leaves you reeking of it, dizzy and used.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The air outside tastes thin. You still smell like the den.',
                    condition: { key: 'den_drunk', name: 'Den-Drunk', floors: 3,
                                 effects: { 'beast_lust_mult' => 1.15, 'submit_lp_bonus' => 2 } } }
      },
      'temp_rite' => {
        name: 'Rite of Heat and Cold', tag: 'temperature', tracker: 'temperature_events', duration: 3,
        blurb: 'ice on one side, wax on the other.',
        description: 'A rite of contrast. Cold that shocks, heat that melts, and a body kept between them until every nerve is loud.',
        turns: [
          { scene: 'Ice traces your nipples and inner thighs. You jerk. Heat follows, melting the shock into ache.', lust: 7 },
          { scene: 'Wax drips. Ice returns. Your skin cannot decide what it wants, only that it wants.', lust: 10,
            parts: { 'penis' => 'Ice, then warmth, closes around your cock.',
                     'vagina' => 'Ice, then warmth, circles your clit.' } },
          { scene: 'The rite ends on warmth. You are flushed, marked, and humming.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The last wax cools on your skin.',
                    condition: { key: 'rite_tempered', name: 'Rite-Tempered', floors: 2,
                                 effects: { 'lust_mult' => 1.1, 'satisfy_bonus' => 0.05 } } }
      },
      'size_rite' => {
        name: 'Rite of Scale', tag: 'size_difference', tracker: 'size_events', duration: 3,
        blurb: 'the shadow over you is a person.',
        description: 'Someone much larger. Or many someones much smaller. Scale is the point. So is being handled by it.',
        turns: [
          { scene: 'Huge hands — or a swarm of tiny ones — arrange you. The difference in size is the first touch.', lust: 8 },
          { scene: 'You are taken at that scale: stretched around something vast, or used by many small mouths.', lust: 12,
            parts: { 'vagina' => 'Your pussy stretches around a cock far too big, or is worshipped by many small tongues.',
                     'penis' => 'Your cock is swallowed by a huge mouth, or milked by many small hands.',
                     'anus' => 'Your ass is stretched at a scale that makes you shake.' } },
          { scene: 'The rite ends. You feel the size difference in every step.', lust: 13 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'Scale returns to ordinary. Your body disagrees.',
                    condition: { key: 'scale_shaken', name: 'Scale-Shaken', floors: 2,
                                 effects: { 'agility' => -1, 'lust_mult' => 1.1 } } }
      },
      'degrade_choir' => {
        name: 'Choir of Names', tag: 'degradation', tracker: 'degradation_events', duration: 3,
        blurb: 'they already know what to call you.',
        description: 'A choir that does not praise. Every name they give you is filthier than the last, and your body answers as if the names were hands.',
        turns: [
          { scene: 'The first names land. Slut. Toy. Something worse. Heat follows the words.', lust: 7 },
          { scene: 'The choir keeps naming you while hands make the names true.', lust: 10,
            parts: { 'vagina' => 'They call you a hole while they use your pussy.',
                     'penis' => 'They call you a toy while they use your cock.' } },
          { scene: 'The last name is the filthiest. They make you repeat it.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The choir goes quiet. The names stay.',
                    condition: { key: 'named_low', name: 'Named Low', floors: 2,
                                 effects: { 'submission' => 1, 'submit_lp_bonus' => 2 } } }
      },
      'maid_shift' => {
        name: 'The Long Service', tag: 'maid_service', tracker: 'maid_events', duration: 3,
        blurb: 'an apron is already tied.',
        description: 'A shift of service. Dusting becomes kneeling. Kneeling becomes being used. The house is very clear about the order of chores.',
        turns: [
          { scene: 'You are dressed and set to work. The uniform is short on purpose.', lust: 6 },
          { scene: 'The master of the room interrupts the chores for other service.', lust: 10,
            parts: { 'vagina' => 'You are bent over the table and used, apron still on.',
                     'penis' => 'You are stroked and ridden, apron still on.',
                     'anus' => 'You are taken over the sideboard, apron still on.' } },
          { scene: 'Service ends. You are thanked like furniture that performed well.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The apron comes off. The house remembers you.',
                    condition: { key: 'shift_served', name: 'Shift-Served', floors: 2,
                                 effects: { 'submit_lp_bonus' => 2, 'treasure_lp' => 1 } } }
      },
      'bunny_floor' => {
        name: 'The Floor Show', tag: 'bunny_service', tracker: 'bunny_events', duration: 3,
        blurb: 'ears, cuffs, and a crowded floor.',
        description: 'A club floor. You are dressed as the evening\'s bunny and put to work — serving, posing, and being the entertainment.',
        turns: [
          { scene: 'Ears, cuffs, tail. The floor notices you immediately.', lust: 7 },
          { scene: 'Service becomes handsy. Guests take what the bunny is for.', lust: 11,
            parts: { 'vagina' => 'A guest uses your pussy against the bar while you keep smiling.',
                     'penis' => 'A guest strokes your cock through the costume while you keep smiling.' } },
          { scene: 'Last call. You are tipped in touches and sent off the floor dripping.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The ears come off. The floor still whistles.',
                    condition: { key: 'floor_bunny', name: 'Floor Bunny', floors: 2,
                                 effects: { 'satisfy_bonus' => 0.1, 'appearance' => 2 } } }
      },
      'pony_ring' => {
        name: 'The Training Ring', tag: 'pony_play', tracker: 'pony_events', duration: 3,
        blurb: 'a bit hangs from a post.',
        description: 'Harness, bit, tail. The ring is for trotting, presenting, and being ridden. Ponies do not set the pace.',
        turns: [
          { scene: 'The bit goes in. The harness cinches. You are walked around the ring.', lust: 7 },
          { scene: 'Training becomes riding. The tail plug, the reins, the pace they choose.', lust: 11,
            parts: { 'anus' => 'The tail plug seats in your ass as you trot.',
                     'vagina' => 'A rider uses your pussy between laps.',
                     'penis' => 'Your cock is harnessed and teased between laps.' } },
          { scene: 'Cool-down. You are brushed, praised, and unharnessed.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The bit comes out. Your jaw remembers it.',
                    condition: { key: 'ring_broken', name: 'Ring-Broken', floors: 3,
                                 effects: { 'flee_bonus' => 0.1, 'submission' => 1 } } }
      },
      'gag_rite' => {
        name: 'Rite of Silence', tag: 'gags_hoods', tracker: 'gag_events', duration: 3,
        blurb: 'leather waits on a hook.',
        description: 'A gag, a hood, and a rite that does not need your words. Sounds are allowed. Speech is not.',
        turns: [
          { scene: 'The gag seats. The world narrows to breath and leather.', lust: 7 },
          { scene: 'You are used while silenced. Every moan stays behind the gag.', lust: 11,
            parts: { 'vagina' => 'Your pussy is fucked while you drool around the gag.',
                     'penis' => 'Your cock is milked while you drool around the gag.',
                     'anus' => 'Your ass is fucked while you drool around the gag.' } },
          { scene: 'The gag comes out. Your jaw aches. Your voice returns slowly.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The leather is hung back up, wet.',
                    condition: { key: 'rite_gagged', name: 'Rite-Gagged', floors: 2,
                                 effects: { 'no_flee' => true, 'submission' => 1 } } }
      },
      'gape_rite' => {
        name: 'Rite of Opening', tag: 'gaping', tracker: 'gaping_events', duration: 3,
        blurb: 'oil, patience, and a very open hand.',
        description: 'A rite of stretching. Fingers become a hand. The hand stays until you are open, then leaves you that way long enough to feel it.',
        turns: [
          { scene: 'Oil. Fingers. A slow stretch that makes your breath catch.', lust: 8,
            parts: { 'anus' => 'Two fingers become three in your ass.',
                     'vagina' => 'Two fingers become three in your pussy.' } },
          { scene: 'The hand follows. You are opened, held, and gently fucked by the stretch itself.', lust: 12 },
          { scene: 'The hand withdraws. You gape, flutter, and feel the air.', lust: 13 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The rite ends. Closing takes a while.',
                    condition: { key: 'rite_opened', name: 'Rite-Opened', floors: 2,
                                 effects: { 'agility' => -1, 'lust_mult' => 1.1 } } }
      },
      'clown_tent' => {
        name: 'The Long Act', tag: 'clowns', tracker: 'clown_events', duration: 3,
        blurb: 'calliope music, and a tent flap.',
        description: 'A carnival tent. Painted faces, balloons, and an act that gets filthier with every minute you stay under the canvas.',
        turns: [
          { scene: 'The clown bows. A balloon animal becomes a restraint. The act begins.', lust: 7 },
          { scene: 'Pies, paint, and hands. The joke is your body, and the punchline is how wet it gets.', lust: 10,
            parts: { 'penis' => 'A painted mouth sucks your cock between punchlines.',
                     'vagina' => 'Painted fingers fuck your pussy between punchlines.' } },
          { scene: 'Finale. You are the trick that worked. The tent applauds.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The calliope winds down. You still have paint on you.',
                    condition: { key: 'act_painted', name: 'Act-Painted', floors: 2,
                                 effects: { 'appearance' => 2, 'clown_submit_lp' => 2 } } }
      },
      'halloween_rite' => {
        name: 'The Long Haunt', tag: 'halloween_scares', tracker: 'halloween_scare_events', duration: 3,
        season: :halloween,
        blurb: 'the haunt does not end at the first scream.',
        description: 'A haunted stretch of corridor. Each scare lands closer to a caress. By the end, you cannot tell which you are shaking from.',
        turns: [
          { scene: 'The first scare hits. Cold hands, a laugh, a grab that lingers.', lust: 7 },
          { scene: 'The haunt gets filthier. Fear and arousal braid together.', lust: 10,
            parts: { 'vagina' => 'Something unseen fingers your pussy in the dark.',
                     'penis' => 'Something unseen strokes your cock in the dark.' } },
          { scene: 'The last scare is a kiss with teeth. Then the corridor is only a corridor.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The haunt is over. Your pulse disagrees.',
                    condition: { key: 'haunt_shaken', name: 'Haunt-Shaken', floors: 2,
                                 effects: { 'lust_mult' => 1.1, 'flee_bonus' => -0.05 } } }
      },
      'feast_rite' => {
        name: 'The Stuffing Hour', tag: 'feast_excess', tracker: 'feast_excess_events', duration: 3,
        season: :thanksgiving,
        blurb: 'seconds are not optional.',
        description: 'A holiday stuffing. Food, gravy, and a body encouraged to take more than enough — of everything.',
        turns: [
          { scene: 'The first plate is pressed on you. Rich, hot, endless.', lust: 6 },
          { scene: 'Stuffing becomes the theme. Belly, mouth, and anything else the feast can fill.', lust: 10,
            parts: { 'anus' => 'A thick, warm course is pressed into your ass like a private serving.' } },
          { scene: 'The hour ends. You are stuffed, glazed, and holiday-drunk.', lust: 12 }
        ],
        complete: { lp: 4, lp_floor: true, log: 'The table is cleared. You are not.',
                    condition: { key: 'hour_stuffed', name: 'Hour-Stuffed', floors: 2,
                                 effects: { 'agility' => -1, 'max_hp_bonus' => 6 } } }
      },
      'naughty_rite' => {
        name: 'The Long List', tag: 'naughty_list', tracker: 'naughty_list_events', duration: 3,
        season: :christmas,
        blurb: 'your name is already written twice.',
        description: 'A holiday reckoning. The list is read aloud. Every item is demonstrated on you.',
        turns: [
          { scene: 'The first offense is named. Coal-warm hands make the point.', lust: 7 },
          { scene: 'The list continues. Each line is a use, a tease, a correction.', lust: 10,
            parts: { 'vagina' => 'A listed sin is answered in your pussy.',
                     'penis' => 'A listed sin is answered on your cock.' } },
          { scene: 'The list is finished. You are marked naughty and thoroughly handled.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The list is folded. Your name stays on it.',
                    condition: { key: 'list_kept', name: 'List-Kept', floors: 2,
                                 effects: { 'submission' => 1, 'submit_lp_bonus' => 2 } } }
      },
      'resolution_rite' => {
        name: 'The Broken Hour', tag: 'resolutions', tracker: 'resolution_events', duration: 3,
        season: :new_year,
        blurb: 'midnight is a suggestion.',
        description: 'A vow you already failed. The hour makes you fail it again, slowly, with champagne and witnesses.',
        turns: [
          { scene: 'The vow is read back to you. The first temptation arrives.', lust: 7 },
          { scene: 'You break it in detail. Champagne, mouths, and a countdown that does not help.', lust: 11 },
          { scene: 'The hour ends. The vow is in pieces. So is your composure.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'Happy new year. The vow did not survive it.',
                    condition: { key: 'hour_broken', name: 'Hour-Broken', floors: 2,
                                 effects: { 'satisfy_bonus' => 0.08, 'lust_mult' => 1.08 } } }
      },
      'heartbreak_rite' => {
        name: 'The Long Ache', tag: 'heartbreak', tracker: 'heartbreak_events', duration: 3,
        season: :valentines,
        blurb: 'portraits watch you come apart.',
        description: 'A valentine rite of wanting someone who is not here. The ache is the point. So is what the ache does to your body.',
        turns: [
          { scene: 'The portraits look like someone you want. Your chest hurts. Lower, you ache.', lust: 7 },
          { scene: 'The rite feeds the ache with touch that is almost tender and entirely cruel.', lust: 10,
            parts: { 'vagina' => 'You are fingered while the portraits watch.',
                     'penis' => 'You are stroked while the portraits watch.' } },
          { scene: 'The ache peaks and leaves you wrung out, still wanting.', lust: 12 }
        ],
        complete: { lp: 4, lp_floor: true, log: 'The portraits keep looking.',
                    condition: { key: 'ache_kept', name: 'Ache-Kept', floors: 2,
                                 effects: { 'lust_mult' => 1.12, 'resistance' => -1 } } }
      },
      'parade_rite' => {
        name: 'The Long Float', tag: 'parade_filth', tracker: 'parade_filth_events', duration: 3,
        season: :mardi_gras,
        blurb: 'beads, masks, and a moving stage.',
        description: 'A carnival float that does not stop for modesty. Beads are currency. Skin is the parade.',
        turns: [
          { scene: 'Beads for a flash. The crowd cheers. The float keeps moving.', lust: 7 },
          { scene: 'The parade gets filthier. Hands from the crowd, mouths, a public finish.', lust: 11,
            parts: { 'breasts' => 'Your breasts stay bare for the length of the street.',
                     'penis' => 'Your cock is stroked for beads and applause.',
                     'vagina' => 'Your pussy is shown, then used, for the krewe.' } },
          { scene: 'The float docks. You are beaded, glazed, and carnival-drunk.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The music fades. The beads stay.',
                    condition: { key: 'float_kept', name: 'Float-Kept', floors: 2,
                                 effects: { 'appearance' => 3, 'submit_lp_bonus' => 1 } } }
      },
      'spring_rite' => {
        name: 'The Rutting Hour', tag: 'spring_rut', tracker: 'spring_rut_events', duration: 3,
        season: :easter,
        blurb: 'the garden is in season.',
        description: 'Spring hunger. The garden wants seed, bodies, and a long hour of rutting under new leaves.',
        turns: [
          { scene: 'Pollen and musk. Hands pull you into the green.', lust: 8 },
          { scene: 'The rut is thorough. You are bred, filled, and kept in the moss.', lust: 12,
            parts: { 'vagina' => 'Spring seed floods your pussy.',
                     'anus' => 'Spring seed floods your ass.',
                     'penis' => 'You spend yourself into the garden\'s willing heat.' } },
          { scene: 'The hour ends. The garden is satisfied. You are dripping with it.', lust: 13 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The leaves settle. You do not.',
                    condition: { key: 'rut_hour', name: 'Rut Hour', floors: 3,
                                 effects: { 'plant_lust_mult' => 1.1, 'submit_lp_bonus' => 2 } } }
      },
      'prank_rite' => {
        name: 'The Long Joke', tag: 'cruel_pranks', tracker: 'cruel_prank_events', duration: 3,
        season: :april_fools,
        blurb: 'the punchline takes a while.',
        description: 'A prank with a long fuse. Every laugh costs you a little more clothing, dignity, and composure.',
        turns: [
          { scene: 'The first joke lands. Something embarrassing happens to your clothes.', lust: 7 },
          { scene: 'The joke continues. Traps, tickles, and public little humiliations.', lust: 10 },
          { scene: 'Punchline. You are the joke, flushed and used, and the room is delighted.', lust: 12 }
        ],
        complete: { lp: 4, lp_floor: true, log: 'April wins again.',
                    condition: { key: 'joke_kept', name: 'Joke-Kept', floors: 2,
                                 effects: { 'trap_avoid_bonus' => -0.08, 'appearance' => 2 } } }
      },
      'maypole_rite' => {
        name: 'The Long Dance', tag: 'maypole_bind', tracker: 'maypole_bind_events', duration: 3,
        season: :may_day,
        blurb: 'ribbons wait on the pole.',
        description: 'A maypole dance that binds as it turns. Ribbons, bodies, and a rite that ends with everyone tied to everyone.',
        turns: [
          { scene: 'You take a ribbon. The dance starts. The ribbons tighten.', lust: 7 },
          { scene: 'The dance becomes a bind. Bodies press. Hands wander under the ribbons.', lust: 11,
            parts: { 'vagina' => 'You are fingered while the ribbons hold you in the dance.',
                     'penis' => 'You are stroked while the ribbons hold you in the dance.' } },
          { scene: 'The dance ends in a knot of bodies. The ribbons loosen last.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The pole stands quiet. You are still ribbon-marked.',
                    condition: { key: 'dance_bound', name: 'Dance-Bound', floors: 2,
                                 effects: { 'agility' => -1, 'submit_lp_bonus' => 2 } } }
      },
      'fairy_rite' => {
        name: 'The Long Ring', tag: 'fairy_rings', tracker: 'fairy_ring_events', duration: 3,
        season: :midsummer,
        blurb: 'the ring is already glowing.',
        description: 'A fairy ring on the shortest night. Step in, and the revel keeps you until the ring is done with you.',
        turns: [
          { scene: 'The ring takes your feet. Music you cannot place. Hands like petals.', lust: 7 },
          { scene: 'The revel turns carnal. You are danced, kissed, and used in the ring.', lust: 11,
            parts: { 'vagina' => 'A fae cock fills your pussy under the short night.',
                     'penis' => 'You are ridden in the ring until you spill.',
                     'anus' => 'You are taken in the ring, held by petals and hands.' } },
          { scene: 'The ring releases you at the edge of dawn, dripping with revel.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The glow fades. The night does not quite let go.',
                    condition: { key: 'ring_revel', name: 'Ring-Revel', floors: 2,
                                 effects: { 'agility' => 1, 'lust_mult' => 1.08 } } }
      },
      'pride_rite' => {
        name: 'The Long Afterparty', tag: 'pride_excess', tracker: 'pride_excess_events', duration: 3,
        season: :pride,
        blurb: 'glitter, bodies, and no last call.',
        description: 'An afterparty that keeps going. Paint, pride, and a room that treats excess as the point.',
        turns: [
          { scene: 'Glitter and hands. Someone paints a stripe down your chest.', lust: 7 },
          { scene: 'The party uses you kindly and thoroughly. Bodies, mouths, celebration.', lust: 11,
            parts: { 'vagina' => 'You are fucked against a glittered wall.',
                     'penis' => 'You fuck and are fucked in the press of the party.' } },
          { scene: 'The party finally thins. You are painted, spent, and proud of the mess.', lust: 12 }
        ],
        complete: { lp: 5, lp_floor: true, log: 'The music cuts. The glitter stays.',
                    condition: { key: 'party_kept', name: 'Party-Kept', floors: 2,
                                 effects: { 'appearance' => 3, 'satisfy_bonus' => 0.05 } } }
      }
    }.freeze
  end
end
