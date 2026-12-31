# frozen_string_literal: true

module Engine
  module MonsterScenes
    module_function

    # What each texture family's body offers a scene: the words the
    # beast generators are allowed to use. Knot lines exist only where
    # the anatomy supports them.
    BEAST_TRAITS = {
      furred: { cock: 'thick, furry cock', tongue: 'rough tongue', mouth: 'muzzle', hand: 'padded paw',
                body: 'fur', knot: true },
      scaled: { cock: 'thick, scaled cock', tongue: 'long forked tongue', mouth: 'muzzle', hand: 'clawed hand',
                body: 'cool scales', knot: false },
      chitin: { cock: 'glossy, segmented shaft', tongue: 'bristled tongue', mouth: 'mouthparts', hand: 'jointed limb',
                body: 'smooth chitin', knot: false },
      feathered: { cock: 'feather-fringed shaft', tongue: 'rough tongue', mouth: 'mouth', hand: 'taloned hand',
                   body: 'feathers', knot: false },
      equine: { cock: 'long equine cock', tongue: 'broad tongue', mouth: 'muzzle', hand: 'strong hand',
                body: 'sleek hide', knot: false },
      stone: { cock: 'cold stone cock', tongue: 'stone tongue', mouth: 'stone jaws', hand: 'stone-clawed hand',
               body: 'cold stone', knot: false },
      brute: { cock: 'thick cock', tongue: 'broad tongue', mouth: 'mouth', hand: 'big hand',
               body: 'hide', knot: false }
    }.freeze

    def family_for(monster_name, monster_type = nil, base_name: nil)
      Engine::MonsterTypes.family_for(monster_name, monster_type, base_name: base_name)
    end

    def beast_traits(monster_name)
      BEAST_TRAITS.fetch(family_for(monster_name, 'beast'), BEAST_TRAITS[:brute])
    end

    UNDEAD_TRAITS = {
      corporeal: { cock: 'ice-cold cock', shaft: 'cold shaft', hand: 'bony fingers', hands: 'cold hands',
                   mouth: 'cold mouth', body: 'cold body', cum: 'chilly cum' },
      spectral: { cock: 'translucent, tingling cock', shaft: 'phantasmal shaft', hand: 'ghostly fingers',
                  hands: 'translucent hands', mouth: 'ethereal mouth', body: 'translucent body',
                  cum: 'cold, ghostly cum' }
    }.freeze

    def undead_traits(monster_name)
      UNDEAD_TRAITS.fetch(family_for(monster_name, 'undead'), UNDEAD_TRAITS[:corporeal])
    end

    DEMON_TRAITS = {
      hellish: { cock: 'scorching cock', ridged: 'burning, ridged cock', tongue: 'forked tongue', tail: 'tail',
                 hands: 'clawed hands', cum: 'scalding-hot cum', seed: 'hot infernal seed' },
      aquatic: { cock: 'smooth, scaled cock', ridged: 'sleek, scaled cock', tongue: 'sleek tongue',
                 tail: 'finned tail', hands: 'webbed hands', cum: 'cool cum', seed: 'cool seed' },
      fae: { cock: 'glamoured cock', ridged: 'glamour-slick cock', tongue: 'too-clever tongue', tail: 'tail',
             hands: 'long-fingered hands', cum: 'sparkling cum', seed: 'glittering seed' }
    }.freeze

    def demon_traits(monster_name)
      DEMON_TRAITS.fetch(family_for(monster_name, 'demon'), DEMON_TRAITS[:hellish])
    end

    def generate(player, monster_name, monster_type: nil, gender: nil)
      parts = Engine::ChastitySystem.scene_parts(player)
      scenes =
        case monster_type.to_s
        when 'beast' then generate_beast_scene(parts, monster_name)
        when 'demon' then generate_demon_scene(parts, monster_name)
        when 'slime' then generate_slime_scene(parts, monster_name)
        when 'undead' then generate_undead_scene(parts, monster_name)
        when 'plant' then generate_plant_scene(parts, monster_name)
        when 'mimic' then generate_mimic_scene(parts, monster_name)
        when 'clown' then generate_clown_scene(parts, monster_name)
        when 'fae' then generate_fae_scene(parts, monster_name)
        when 'eldritch' then generate_eldritch_scene(parts, monster_name)
        when 'human' then generate_human_scene(parts, monster_name, gender)
        else []
        end
      scenes += Engine::ChastitySystem.lines_for(player, :monster, actor: monster_name)

      fallback = monster_type.to_s == 'human' ? generic_human_scenes(monster_name) : generic_scenes(monster_name)
      Engine::ContentOptions.pick(player, scenes, fallback: fallback)
    end

    def generate_assault(player, monster_name, monster_type: nil, gender: nil)
      parts = Engine::ChastitySystem.scene_parts(player)
      scenes =
        case monster_type.to_s
        when 'beast' then generate_beast_assault(parts, monster_name)
        when 'demon' then generate_demon_assault(parts, monster_name)
        when 'slime' then generate_slime_assault(parts, monster_name)
        when 'undead' then generate_undead_assault(parts, monster_name)
        when 'plant' then generate_plant_assault(parts, monster_name)
        when 'mimic' then generate_mimic_assault(parts, monster_name)
        when 'clown' then generate_clown_assault(parts, monster_name)
        when 'fae' then generate_fae_assault(parts, monster_name)
        when 'eldritch' then generate_eldritch_assault(parts, monster_name)
        when 'human' then generate_human_assault(parts, monster_name, gender)
        else []
        end
      scenes += Engine::ChastitySystem.lines_for(player, :monster, actor: monster_name)

      fallback = monster_type.to_s == 'human' ? generic_human_assault(monster_name) : generic_assault(monster_name)
      Engine::ContentOptions.pick(player, scenes, fallback: fallback)
    end

    def generate_beast_assault(parts, monster_name)
      t = beast_traits(monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name} shoves you onto all fours and mounts you in one motion, its #{t[:cock]} spearing into your cunt and pounding you with hard, animal thrusts until you're dripping around it."
        scenes << "The #{monster_name} drags its #{t[:tongue]} up your folds before burying its cock in you, growling as your cunt clenches and squeezes around every rutting thrust."
        if t[:knot]
          scenes << 'The beast hilts itself in your pussy and its knot starts to swell, stretching you wider ' \
                    'with every grind until it pops inside and locks you together, its hot cum flooding you in thick pulses.'
        end
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} knocks you onto your back and wraps its #{t[:tongue]} around your cock, lapping from balls to tip until you're throbbing and leaking against its #{t[:mouth]}."
        scenes << "The beast wraps a #{t[:hand]} around your cock and strokes you hard and fast, huffing hot breath against your neck until your hips jerk helplessly into its grip."
        scenes << "The #{monster_name} grinds its #{t[:body]} down against your cock, rutting against you until your shaft is slick with your own precum."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} mounts you from behind and forces its #{t[:cock]} into your ass, its heavy balls slapping against you as it ruts you into the floor."
        scenes << "The #{monster_name} grips your hips and pounds your ass with short, relentless strokes, grunting with every slap of its #{t[:body]} against your cheeks."
        if t[:knot]
          scenes << 'The beast buries itself to the hilt in your ass and its knot swells against your rim, ' \
                    'stretching you until it slips inside and locks you on its cock while it pumps you full.'
        end
      end

      if parts.include?('anus') && parts.include?('penis')
        scenes << "Every thrust of the #{monster_name}'s cock grinds over your prostate, your own cock bouncing and dribbling precum untouched beneath you."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name} shoves its #{t[:mouth]} against your chest and drags its #{t[:tongue]} over your nipples again and again until they're stiff, wet and aching."
        scenes << "The beast kneads your breasts with its #{t[:hand]}s, squeezing and rolling your nipples as it grinds against you."
        scenes << "The #{monster_name} sucks a nipple into its hot mouth, tugging on it hard enough to make you arch and moan."
      end

      scenes
    end

    def generate_demon_assault(parts, monster_name)
      d = demon_traits(monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name} spreads your thighs with its #{d[:hands]} and drives its #{d[:cock]} into your cunt, the soft ridges along its shaft rippling over every inch of your inner walls."
        scenes << "The demon fucks you with slow, deep strokes, its unnatural heat soaking into you until your pussy is clenching and gushing around it."
        scenes << "The #{monster_name}'s #{d[:tail]} curls between your legs and flicks your clit while its cock pounds you, dragging you to the edge and shoving you over it."
        scenes << "A glowing sigil blooms low on your belly as the #{monster_name} cums inside you, its #{d[:seed]} spilling out of your cunt and down your thighs."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} sinks to its knees and swallows your cock to the root, its #{d[:tongue]} coiling around your shaft as its throat squeezes you."
        scenes << "The demon's #{d[:tail]} wraps around your cock and pumps you, gliding up and down your shaft while its #{d[:hands]} toy with your balls."
        scenes << "The #{monster_name} climbs into your lap and sinks down onto your cock, its body clenching hotly around you as it rides you hard."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} bends you over and pushes its #{d[:cock]} into your ass, the soft ridges along its length tugging deliciously at your rim with every pull back."
        scenes << "Shadowy hands hold your cheeks spread as the demon fucks your ass deep and slow, its heat spreading through your whole body."
        scenes << "The #{monster_name} pumps its #{d[:cum]} into your ass, holding you on its cock until you've felt every pulse."
      end

      if parts.include?('anus') && parts.include?('penis')
        scenes << "The #{monster_name} angles its #{d[:ridged]} to rake your prostate with every thrust, wringing thick strings of precum from your cock."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name} traces glowing runes around your nipples with a fingertip, and they throb with heat until the lightest touch makes you cry out."
        scenes << "The demon sucks hard on your nipples, its #{d[:tongue]} flicking each tip while its hands squeeze your breasts."
        scenes << "Shadowy hands grope your tits, pinching and pulling your nipples as the #{monster_name} watches you squirm."
      end

      scenes
    end

    def generate_slime_assault(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name} surges up your thighs and pours into your cunt, swelling until you're stretched full of cool, pulsing jelly."
        scenes << "The slime forms a thick, ribbed shaft inside your pussy and pumps it in and out while a smaller bulge sucks and wobbles over your clit."
        scenes << "The #{monster_name} churns inside you, kneading your inner walls from every direction until your cunt is spasming around it."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} swallows your cock in a slick, tight sheath and starts squeezing in rippling waves from base to tip."
        scenes << "The slime wraps your balls in cool jelly and rolls them gently while its body pumps your shaft, drawing every drop of precum into itself."
        scenes << "The #{monster_name} forms a warm, wet hole around your cock and bobs on it, getting tighter every time you twitch."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} oozes between your cheeks and pushes into your ass, flowing deeper and deeper until you feel full all the way up."
        scenes << "The slime thickens inside your ass and pumps in slow, deep waves, stretching your hole wider each time it swells."
        scenes << "The #{monster_name} fills your ass and throbs, a steady pulse inside you that leaves you gasping."
      end

      if parts.include?('vagina') && parts.include?('anus')
        scenes << "The #{monster_name} floods into your cunt and your ass at once, two thick swells of slime grinding against each other through the thin wall between them."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name} engulfs your breasts in cool jelly and sucks on both nipples at once, tugging them into stiff, sensitive peaks."
        scenes << "The slime squeezes and jiggles your tits inside its body, rolling your nipples between little gelatinous fingers."
        scenes << "The #{monster_name} forms two tiny mouths that latch onto your nipples and flutter against them without pause."
      end

      scenes
    end

    def generate_undead_assault(parts, monster_name)
      scenes = []

      u = undead_traits(monster_name)
      if parts.include?('vagina')
        scenes << "The #{monster_name}'s #{u[:cock]} pushes into your hot cunt, and the shock of the chill makes you clench around it as it fucks you with tireless, steady strokes."
        scenes << "The undead thrusts into your pussy without rhythm or rest, its #{u[:shaft]} never softening no matter how many times it cums inside you."
        scenes << "The #{monster_name} buries its face between your thighs and laps at your cunt, drinking down your warmth until you're shaking and it's flushed with stolen heat."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name}'s #{u[:mouth]} slides down your cock, the chill making you shiver while its tongue keeps working your shaft."
        scenes << "#{u[:hand].capitalize} close around your cock and pump you, cold and relentless, never slowing even when you start to twitch."
        scenes << "The #{monster_name} sinks its #{u[:body]} over your cock and squeezes you from the inside, an icy, tingling grip like nothing alive could manage."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} drives its #{u[:cock]} into your ass and holds itself deep, letting the chill spread through you before it starts pounding."
        scenes << "The undead fucks your ass with mindless, steady thrusts, its #{u[:shaft]} filling you again and again until you're gasping."
        scenes << "The #{monster_name}'s #{u[:hand]} slip into your ass and curl, stroking you from the inside with a cold that makes your hole twitch."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name}'s #{u[:hands]} cup your breasts and squeeze, the chill drawing your nipples into stiff, aching points."
        scenes << "The undead sucks a nipple into its #{u[:mouth]}, the icy suction making you arch off the ground."
        scenes << "#{u[:hand].capitalize} pinch and roll your nipples as the #{monster_name} draws the warmth out of you through every touch."
      end

      scenes
    end

    def generate_plant_assault(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name}'s vines wrap your thighs and drag them apart, and a thick, ridged stalk slides into your cunt and starts to pump."
        scenes << "The plant fucks your pussy with a nectar-slick vine while a soft bud presses against your clit and suckles."
        scenes << "The #{monster_name} puffs sweet pollen in your face, and within a breath your cunt is dripping and you're grinding down on the vine inside you."
      end

      if parts.include?('penis')
        scenes << "A flower as wide as your hand blooms around your cock and closes, its slick inner petals rippling and sucking along your shaft."
        scenes << "The #{monster_name}'s vines coil around your cock from base to tip and squeeze in slow, rolling waves, nectar dripping off your balls."
        scenes << "The plant dusts your cock with glittering pollen, and you're instantly so hard it aches, thrusting helplessly into the vine wrapped around you."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} pushes a smooth, nectar-slick vine into your ass, and it keeps sliding deeper, coiling inside you."
        scenes << "The plant fucks your ass with a thick ridged vine, each ridge popping past your rim as it thrusts."
        scenes << "The #{monster_name}'s vine swells inside your ass, pumping warm nectar into you until it leaks out around the stalk."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name}'s vines coil around your breasts and squeeze them together while two little blossoms latch onto your nipples and suck."
        scenes << "Pollen settles on your tits and they start to tingle, your nipples so sensitive that the brush of a leaf makes you moan."
        scenes << "The plant's tendrils wrap your nipples and tug them in a slow, steady rhythm until you're squirming."
      end

      scenes
    end

    def generate_mimic_assault(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name}'s lid snaps open and a long, thick tongue shoots out, lapping up your slit before plunging deep into your cunt and curling."
        scenes << "The mimic sprouts a smooth, polished shaft and pulls you down onto it, fucking your pussy while something inside it hums against your clit."
        scenes << "The #{monster_name}'s soft, wet interior grips your hips and draws you in, a dozen little tongues licking your folds at once."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} opens wide and gulps your cock into its hot, wet interior, its walls clamping down and sucking you in rhythmic pulls."
        scenes << "The mimic reshapes its insides into a tight, ribbed tunnel around your cock and squeezes you with every ridge."
        scenes << "The #{monster_name}'s long tongue coils around your shaft and pumps you while smaller tongues lick at your balls."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name}'s tongue slithers between your cheeks, lapping at your hole before pushing deep inside and wriggling."
        scenes << "The mimic sprouts a smooth shaft and drives it into your ass, its texture shifting from slick to ribbed as it pounds you."
        scenes << "Little tongues inside the #{monster_name} hold your ass open while a thicker one fucks you in long, slow strokes."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name}'s tongues wrap your breasts and squeeze, their tips flicking over your nipples."
        scenes << "A pair of soft, wet mouths opens inside the mimic's lid and latches onto your nipples, sucking hard."
        scenes << "The #{monster_name} traps your chest in its padded lid and rubs your tits against its warm, slick interior."
      end

      scenes
    end

    def generate_clown_assault(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name} honks once, flips you onto a painted crate, and drives into your cunt with slapstick rhythm — every thrust ending in a wet, ridiculous smack."
        scenes << "Greasepaint-smeared hands spread your thighs as the #{monster_name} fucks you hard, laughing through a painted smile while cream from its pie-slick cock coats your folds."
        scenes << "A squeaky balloon knot presses against your clit while the #{monster_name} hilts itself in your pussy, pumping until you're dripping carnival mess."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} drops to its knees in oversized shoes and swallows your cock with a theatrical moan, throat working like a joke that went too far."
        scenes << "Painted gloves stroke you fast while the #{monster_name} smears whipped cream down your shaft and licks it off between filthy giggles."
        scenes << "The #{monster_name} straddles you and rides, big shoes planted either side of your hips, squeezing your cock until you spill with a honk of triumph."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} bends you over, honks against your cheek, and pushes a cream-slick cock into your ass with gleeful, relentless thrusts."
        scenes << "A rubber nose digs into your back as the #{monster_name} fucks your hole, painted hands leaving sticky prints on your hips."
        scenes << "The #{monster_name} works a balloon-lubed toy into your ass first — then replaces it with itself, stretching you open for the punchline."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name} motorboats your tits with a loud, wet honk, then pinches your nipples between cream-sticky fingers."
        scenes << "Painted lips latch onto a nipple while the #{monster_name} squeezes your breasts together and laughs into your cleavage."
        scenes << "The #{monster_name} pies your chest and smears the cream in slow circles over your nipples until they're glazed and aching."
      end

      scenes
    end

    def generic_assault(monster_name)
      [
        "The #{monster_name} presses you against the wall and grinds its body against yours, its hands everywhere at once.",
        "The #{monster_name} drags you down and gropes every part of you it can reach, squeezing and rubbing until you're panting.",
        "The #{monster_name} rubs itself against you hard and fast, using your body for its pleasure until you're as worked up as it is.",
        "The #{monster_name} gets its hands on your thighs and hips and doesn't let go, stroking and rubbing until your hips jerk into its touch.",
        "The #{monster_name} kisses you hard, its tongue filling your mouth as it presses you down beneath its weight."
      ]
    end

    def generate_beast_scene(parts, monster_name)
      t = beast_traits(monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name} positions you on all fours, its #{t[:hand]}s gripping your hips as it enters with a satisfied growl."
        scenes << "The beast mounts you from behind, its #{t[:body]} against your skin as it claims you as its mate."
        scenes << "The #{monster_name} nuzzles your neck before entering, its animalistic need driving it deep inside you."
        scenes << "The beast flips you onto your back, its #{t[:body]} pressing you down as it slides into your wet cunt."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} pins you gently, its #{t[:tongue]} wrapping around your cock as it tastes your arousal."
        scenes << "The beast's #{t[:hand]}s caress your body, one stroking your length while it nibbles your neck."
        scenes << "The #{monster_name} licks your balls with its #{t[:tongue]}, the texture driving you wild with pleasure."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} mounts you with animalistic grace, its #{t[:cock]} stretching you perfectly as it enters."
        scenes << "The beast prepares you with its #{t[:tongue]}, wetting your hole before plunging deep inside with a growl."
        scenes << "The #{monster_name} takes you from behind, its heavy balls slapping against you with each thrust."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name} laps at your nipples with its #{t[:tongue]}, making them stand erect with need."
        scenes << "The beast nuzzles your breasts, its hot breath against your skin before taking a nipple in its mouth."
        scenes << "The #{monster_name}'s #{t[:hand]}s knead your tits, its touch surprisingly gentle despite its strength."
      end

      scenes
    end

    def generate_demon_scene(parts, monster_name)
      d = demon_traits(monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name} whispers dark promises as it enters, its heat filling you with unnatural desire."
        scenes << "The demon's #{d[:tail]} teases your clit as it thrusts, its touch making you gasp with pleasure."
        scenes << "The #{monster_name} marks your thigh with a glowing symbol as it claims you, the heat spreading through your body."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} summons magical tendrils that worship your cock, bringing you to heights of ecstasy."
        scenes << "The demon's hot mouth takes you deep, its tongue swirling in impossible patterns as it pleasures you."
        scenes << "The #{monster_name} wraps its wings around you, its feathers brushing against your sensitive skin as it strokes you."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} prepares you with its magical tongue, the sensations making you beg for more."
        scenes << "The demon's shadowy tendrils fill you completely, their pulsating rhythm driving you wild with pleasure."
        scenes << "The #{monster_name} enters you with impossible heat, its touch making your body tingle with anticipation."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name} traces glowing runes on your breasts, the magic making them ache with need."
        scenes << "The demon's hot mouth worships your nipples, its teeth providing just the right edge of sensation."
        scenes << "The #{monster_name}'s shadowy hands massage your tits, their touch making you moan with pleasure."
      end

      scenes
    end

    def generate_slime_scene(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name} flows into your willing cunt, its cool touch making you gasp as it fills you completely."
        scenes << "The slime forms a perfect shape to stimulate your inner walls, pulsating with pleasure as it moves."
        scenes << "The #{monster_name}'s tendrils explore your depths, finding spots that make your whole body tremble with delight."
        scenes << "The slime changes its viscosity to perfectly match your desires, becoming more liquid as you near orgasm."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} engulfs your cock in its cool body, contracting around you with perfect rhythm."
        scenes << "The slime forms additional tendrils to tease your balls while the main body pleasures your shaft."
        scenes << "The #{monster_name} changes its texture to provide the perfect stimulation, its surface becoming more ribbed as you near orgasm."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} flows into your eager ass, its cool touch making you gasp with pleasure."
        if parts.include?('penis')
          scenes << "The slime forms tendrils inside your ass that stimulate your prostate perfectly, making you see stars with each movement."
        else
          scenes << "The slime forms tendrils that press in slow, perfect waves deep inside your ass, making you see stars with each movement."
        end
        scenes << "The #{monster_name} expands and contracts inside your ass, its rhythm driving you closer to ecstasy with each pulse."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name} covers your breasts with its cool body, forming tendrils that tease your nipples."
        scenes << "The slime changes its color to match your arousal, darkening as it senses your growing need."
        scenes << "The #{monster_name} forms small appendages to worship your nipples, their touch making you gasp with pleasure."
      end

      scenes
    end

    def generate_undead_scene(parts, monster_name)
      u = undead_traits(monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name} enters you with its #{u[:cock]}, the chill making every sensation more intense."
        scenes << "The undead creature kisses your neck as it thrusts, its cold touch sending shivers through your body."
        scenes << "The #{monster_name}'s #{u[:body]} penetrates you completely, its touch making you ache with need."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} wraps its #{u[:hands]} around your cock, its touch making you harder than you've ever been."
        scenes << "The #{monster_name}'s #{u[:mouth]} takes you deep, its cold touch somehow more arousing than warmth."
        scenes << "The #{monster_name} phases through your clothes to touch you directly, its #{u[:hand]} making you gasp."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} enters you with its #{u[:cock]}, the chill heightening your pleasure with each thrust."
        scenes << "The #{monster_name} prepares you with its cold tongue, making you beg for more as it explores your depths."
        scenes << "The #{monster_name} holds you in its cold embrace as it takes you, its touch making your body tremble."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name} touches your breasts with its #{u[:hands]}, the cold making your nipples stand erect with desire."
        scenes << "The #{monster_name}'s #{u[:hand]} trace patterns on your sensitive skin, their touch sending waves of pleasure through you."
        scenes << "The #{monster_name} nips at your nipples with its cold teeth, the sensation making you gasp with delight."
      end

      scenes
    end

    def generate_mimic_scene(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name} reveals its true nature, its opening transforming into the perfect shape to pleasure you."
        scenes << "The mimic's tongue-like appendage slides into your wet cunt, its texture hitting all the right spots."
        scenes << "The #{monster_name}'s interior reveals soft, pulsating walls that grip you perfectly as it moves."
        scenes << "The mimic changes its texture to provide the perfect stimulation, becoming more ribbed as your pleasure builds."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} transforms to reveal a warm, wet opening that engulfs your cock completely."
        scenes << "The mimic's interior molds perfectly to your shape, its walls pulsating with rhythm that drives you wild."
        scenes << "The #{monster_name} forms tendrils that tease your balls while the main body pleasures your shaft."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} reveals a phallic appendage that slides into you with perfect ease."
        scenes << "The mimic changes its texture to match your desires, becoming smoother or rougher as your pleasure dictates."
        scenes << "The #{monster_name}'s appendages know exactly how to stimulate you, finding spots that make you cry out with ecstasy."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name} opens to reveal soft, wet appendages that worship your breasts."
        scenes << "The mimic's tendrils wrap around your nipples, their texture changing to provide the perfect stimulation."
        scenes << "The #{monster_name} changes its form to perfectly pleasure you, adapting to your every response."
      end

      scenes
    end

    def generate_clown_scene(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name} traces a cream-heart over your mound before easing into your cunt, painted smile never slipping as it fucks you in teasing little thrusts."
        scenes << "Balloon-slick fingers spread you open; the #{monster_name} fills your pussy while a squeaker clicks every time you clench."
        scenes << "The #{monster_name} rolls you through carnival confetti and takes you slow, greasepaint kissing your thighs with every grind."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} juggles a look of innocence, then wraps painted lips around your cock and sucks like the encore depends on it."
        scenes << "Cream-sticky gloves pump your shaft while the #{monster_name} hums a circus tune against the head."
        scenes << "The #{monster_name} sits in your lap and rides, oversized shoes bouncing, squeezing every drop out of you with a wink."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} pats your ass like a drum, then slides cream-slick fingers — and then cock — into your hole with theatrical care."
        scenes << "A rubber nose bumps your back as the #{monster_name} fucks your ass in jaunty rhythm, laugh lines cracking the paint."
        scenes << "The #{monster_name} lubes you with pie filling first, then fills you proper, leaving you sticky and open."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name} paints little stars around your nipples, then sucks them clean with warm, messy devotion."
        scenes << "Painted hands cup your tits and squeeze until cream squirts between its fingers — half joke, half worship."
        scenes << "The #{monster_name} rests its rubber nose between your breasts and motorboats until you're laughing and wet."
      end

      scenes
    end

    def generate_plant_scene(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name}'s smooth vines enter you, their natural texture stimulating your inner walls perfectly."
        scenes << "The plant monster's pollen fills the air, making your body ache with desire as it takes you."
        scenes << "The #{monster_name}'s flower-tipped tendril thrusts into your wet cunt, its nectar making you moan with pleasure."
        scenes << "The plant releases its aphrodisiac as it thrusts, your body responding eagerly to its touch."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} wraps its vines around your cock, their natural texture driving you wild with pleasure."
        scenes << "The plant's flowering sheath engulfs your shaft, its inner petals providing the perfect stimulation."
        scenes << "The #{monster_name}'s pollen-coated tendrils stroke you, the aphrodisiac making you harder than ever."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} forces its smooth vine into your eager ass, the texture making you gasp with pleasure."
        scenes << "The plant monster's root-like appendage fills you completely, its natural ridges stimulating you perfectly."
        scenes << "The #{monster_name} releases pleasure-enhancing nectar as it thrusts, your body responding with waves of ecstasy."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name}'s soft vines wrap around your breasts, their touch making your nipples ache with need."
        scenes << "The plant's flowers bloom around your nipples, sucking gently as they release their sweet nectar."
        scenes << "The #{monster_name}'s pollen covers your tits, making them tingle with heightened sensitivity and desire."
      end

      scenes
    end

    def generic_human_scenes(monster_name)
      [
        "The #{monster_name} presses their body against yours, their touch making your skin tingle with anticipation.",
        "The #{monster_name} whispers your name as they explore your body, knowing exactly how to please you.",
        "The #{monster_name} holds you close, heartbeat quickening as your bodies move together.",
        "The #{monster_name} kisses you deeply, their touch making your body respond with growing heat and desire.",
        "The #{monster_name} traces patterns on your skin, each touch sending jolts of pleasure through your body."
      ]
    end

    def generic_human_assault(monster_name)
      [
        "The #{monster_name} presses you against the wall and grinds against you, their hands everywhere at once.",
        "The #{monster_name} drags you down and gropes every part of you they can reach, squeezing and rubbing until you're panting.",
        "The #{monster_name} rubs against you hard and fast, using your body for their pleasure until you're as worked up as they are.",
        "The #{monster_name} gets their hands on your thighs and hips and doesn't let go, stroking and rubbing until your hips jerk into their touch.",
        "The #{monster_name} kisses you hard, tongue filling your mouth as they press you down beneath their weight."
      ]
    end

    def generic_scenes(monster_name)
      [
        "The #{monster_name} presses its body against yours, its touch making your skin tingle with anticipation.",
        "The #{monster_name} whispers your name as it explores your body, knowing exactly how to please you.",
        "The #{monster_name} holds you close, its heartbeat quickening as your bodies move together in perfect rhythm.",
        "The #{monster_name} kisses you deeply, its touch making your body respond with growing heat and desire.",
        "The #{monster_name} traces patterns on your skin, each touch sending jolts of pleasure through your body.",
        "The #{monster_name} grinds its hips against yours with practiced skill, kissing your neck while its hands stroke your thighs.",
        "The #{monster_name} worships your body with its hands and mouth — kisses down your chest, palms stroking your thighs and hips."
      ]
    end

    COMBAT_LINES = {
      fight: {
        'beast' => ["You shove the %<name>s's snout away from your thighs and drive your fist into its ribs, forcing it back a step.",
                    'The %<name>s rears up to mount you, but you twist out from under it and kick it off, sending it skidding across the floor.'],
        'demon' => ['The %<name>s purrs filthy promises in your ear, but you grit your teeth against the heat and strike it square across the jaw.',
                    "You wrench your eyes away from the %<name>s's body and hit it hard, breaking the spell before it can take hold."],
        'slime' => ['The %<name>s oozes up your legs, but you pull free and slam a blow into its core, splattering it across the floor.',
                    'You scrape the clinging %<name>s off your skin before it can seep anywhere it shouldn\'t, and drive it back.'],
        'undead' => ['Cold fingers creep toward your waistband, but you shove the %<name>s away and strike it hard enough to send it reeling.',
                     'You fight off the chill spreading through your body and batter the %<name>s back.'],
        'plant' => ['You hack through the vines curling between your thighs and drive the %<name>s back.',
                    "Pollen fogs your head, but you hold your breath and strike at the %<name>s's stalk, forcing it to recoil."],
        'mimic' => ["Its tongue slithers toward you, but you kick the %<name>s's lid shut and pound on it until it stops rattling.",
                    "You yank your arm out of the %<name>s's sticky interior and slam a blow into its side, denting the wood."],
        'human' => ['The %<name>s grabs for your belt, but you knock the hand aside and drive a blow into their ribs.',
                    'You catch the %<name>s reaching for you and hit them hard enough to send them stumbling back.'],
        nil => ['You grit your teeth against the heat building inside you and strike the %<name>s, forcing it back.',
                'You push its hands away from your body and land a solid blow on the %<name>s.']
      },
      dodge: {
        'human' => ["You twist out of the %<name>s's grip just before their hands reach between your legs.",
                    'The %<name>s lunges for you, but you slip away, leaving them grabbing at empty air.'],
        nil => ["You twist out of the %<name>s's grip just before its hands reach between your legs.",
                'The %<name>s lunges for you, but you slip away, leaving it grabbing at empty air and growling with frustration.']
      },
      flee: {
        'human' => ["You wriggle free of the %<name>s and bolt, flushed and dripping, their frustrated voice echoing behind you.",
                    "You slip out of the %<name>s's grasp and run, still feeling the ghost of their hands all over your body."],
        nil => ["You wriggle free of the %<name>s and bolt, flushed and dripping, its frustrated cries echoing behind you.",
                "You slip out of the %<name>s's grasp and run, still feeling the ghost of its hands all over your body."]
      },
      flee_fail: {
        'human' => ['You make a break for it, but the %<name>s catches you and drags you back against their body, grinding against you as they hold you close.',
                    'The %<name>s grabs your ankle as you run and hauls you back into their lap. "Where do you think you\'re going?"'],
        nil => ['You make a break for it, but the %<name>s catches you and drags you back against its body, grinding against you as it holds you close.',
                'The %<name>s grabs your ankle as you run and hauls you back into its lap. "Where do you think you\'re going?"']
      },
      satisfied: {
        'beast' => ['The %<name>s howls and cums, hot and thick, then flops down beside you, panting and spent.'],
        'demon' => ['The %<name>s throws its head back and cums with a cry, its seed spilling hot over you before it sinks back, sated.'],
        'slime' => ['The %<name>s quivers wildly and goes limp, its whole body rippling with afterglow before it oozes contentedly away.'],
        'undead' => ['The %<name>s shudders and spills its chilly release over you, then sighs and lets you go, a little warmer than before.'],
        'plant' => ['The %<name>s shudders from root to petal and gushes sweet nectar all over you before its vines go slack.'],
        'mimic' => ['The %<name>s rattles and shudders, its tongues going limp as it slumps open, completely spent.'],
        'human' => ['The %<name>s shudders and cums, then lets you go, flushed and spent.',
                    'The %<name>s finishes against you with a rough sound and steps back, already looking for the door.'],
        nil => ['The %<name>s shudders and cums hard, then lets you go, utterly spent.']
      },
      victory: {
        'human' => ['The %<name>s staggers back, beaten, and leaves you the hall. You catch your breath and fight down the lingering heat.',
                    'You land one last blow and the %<name>s goes down. Your body still aches with want, but you resisted.'],
        nil => ['The %<name>s staggers back and retreats into the dark, beaten. You catch your breath and fight down the lingering heat.',
                'You land one last blow and the %<name>s collapses, defeated. Your body still aches with want, but you resisted.']
      },
      broken: {
        nil => ["You cum again and again until you lose count, your body shaking and your mind melting into nothing but pleasure. You can't fight anymore. You don't want to.",
                'Wave after wave of orgasm rolls through you until your legs give out and your thoughts dissolve. You go limp, utterly and blissfully broken.']
      },
      defeated: {
        nil => ['Your last scrap of resistance gives way, and the %<name>s works you over — mouth, hands and body — until you black out from pleasure.',
                'You sink to your knees, too spent to resist, and the %<name>s keeps you there, using your mouth and hands, for what feels like hours.']
      }
    }.freeze

    def combat_line(player, key, monster_name, monster_type = nil)
      spec = COMBAT_LINES[key] or return nil
      generic = Array(spec[nil])
      pool = Array(spec[monster_type.to_s]).then { |typed| typed.empty? ? generic : typed }
      name = monster_name.to_s.delete_prefix('The ')
      Engine::ContentOptions.pick(player, pool.map { |l| format(l, name: name) },
                                  fallback: generic.map { |l| format(l, name: name) })
    end

    def generate_willing_scene(player, monster_name, monster_type: nil, gender: nil)
      parts = Engine::ChastitySystem.scene_parts(player)
      scenes =
        case monster_type.to_s
        when 'beast' then generate_beast_willing(parts, monster_name)
        when 'demon' then generate_demon_willing(parts, monster_name)
        when 'slime' then generate_slime_willing(parts, monster_name)
        when 'undead' then generate_undead_willing(parts, monster_name)
        when 'plant' then generate_plant_willing(parts, monster_name)
        when 'mimic' then generate_mimic_willing(parts, monster_name)
        when 'clown' then generate_clown_willing(parts, monster_name)
        when 'fae' then generate_fae_willing(parts, monster_name)
        when 'eldritch' then generate_eldritch_willing(parts, monster_name)
        when 'human' then generate_human_willing(parts, monster_name, gender)
        else []
        end
      scenes += Engine::ChastitySystem.lines_for(player, :willing, actor: monster_name)

      fallback = monster_type.to_s == 'human' ? generic_human_willing(monster_name) : generic_willing(monster_name)
      Engine::ContentOptions.pick(player, scenes, fallback: fallback)
    end

    PRAISE = {
      'beast' => [
        'The %<name>s rumbles a deep, satisfied growl and licks the sweat from your neck, still pressed heavily against you. Good mate.',
        'The %<name>s nuzzles along your thigh, sniffing at the mess it left on your skin with obvious pride.',
        'The %<name>s flops down beside you and drags you against its warm fur, keeping you close like a prize.'
      ],
      'demon' => [
        '"Such a greedy little mortal," the %<name>s purrs, smearing its cum across your lips with a claw. "You were made for this."',
        '"Mm, look at you, still dripping with my heat," the %<name>s whispers. "I may have to keep you."',
        'The %<name>s presses a glowing kiss to your inner thigh, leaving a warm sigil behind. "So you remember who made you feel like that."'
      ],
      'slime' => [
        'The %<name>s wobbles happily, a few warm drops of it still sliding down your thighs.',
        'The %<name>s hugs you in a warm, sticky embrace and slurps the sweat off your skin.',
        'The %<name>s glows a satisfied pink and jiggles against you, already eager for another round.'
      ],
      'undead' => [
        '"So warm... so wet," the %<name>s rasps reverently, cold fingers tracing your flushed skin. "You remind me what it was to live."',
        'The %<name>s presses a cold kiss to your belly and sighs. "Thank you, living one."',
        'The %<name>s holds you in its chilly embrace, savouring the heat still pouring off your body.'
      ],
      'plant' => [
        'The %<name>s blooms around you, drizzling sweet nectar over your spent body in a burst of grateful perfume.',
        'The %<name>s strokes your hair with a soft tendril while its sap dries sticky on your skin.',
        'The %<name>s showers you with glittering pollen, leaving you flushed and tingling. Its way of saying you did beautifully.'
      ],
      'mimic' => [
        'The %<name>s clacks its lid in delighted applause, a long tongue licking you clean. You are clearly its favourite treasure.',
        'The %<name>s shivers with pleasure, its insides still wet and warm from you.',
        'The %<name>s wraps a slick tongue around your thigh like a proud little ribbon.'
      ],
      'clown' => [
        'The %<name>s honks twice in triumph and smears a little more greasepaint across your cheek. Curtain call.',
        '"What a show!" the %<name>s crows, wiping cream off your thighs with a flourish. "Encore later, sugar."',
        'The %<name>s bows so low its wig tips, then pats your ass like a closing drumroll.'
      ],
      'fae' => [
        '"A fair bargain," the %<name>s purrs, glitter still wet on your skin. "You paid beautifully."',
        'The %<name>s tucks a stolen kiss behind your ear and smiles like the court just applauded.',
        'The %<name>s traces a glowing sigil on your thigh. "Come find me again. I collect favourites."'
      ],
      'human' => [
        'The %<name>s smirks and wipes a thumb across your lip. "Keep the change. You earned it."',
        'The %<name>s pats your cheek, still breathing hard. "Not bad for someone who walks these halls alone."',
        'The %<name>s straightens their kit and looks you over like a job well finished. "Next time, bring a better purse."'
      ],
      'eldritch' => [
        'The %<name>s folds a few of its extra angles shut and leaves you wet, shaking, and briefly sure the hallway has more corners than it did.',
        'The %<name>s hums in a register your bones understand. You were useful. That is almost praise.',
        'The %<name>s withdraws its tendrils one by one, tasting the air as if memorising the shape of you.'
      ]
    }.freeze

    GENERIC_PRAISE = [
      'The %<name>s runs its hands over your flushed, sticky body with open admiration. "Good. Very good."',
      'The %<name>s murmurs its approval, clearly delighted with how eagerly you gave yourself to it.'
    ].freeze

    DEGRADING_PRAISE = [
      'The %<name>s pats your cheek, not gently. "Good little slut. Crawl back tomorrow."',
      'The %<name>s wipes itself clean on your thigh and laughs. "Pathetic. You loved every second, didn\'t you?"',
      'The %<name>s looks down at the mess it made of you and sneers. "Filthy slut. Off you go."',
      '"That\'s all you\'re good for," the %<name>s tells you, and the worst part is how much hearing it turns you on.',
      'The %<name>s snorts as you lie there twitching. "You didn\'t even pretend to fight. Desperate little toy."',
      'The %<name>s leaves you sprawled where you are. "Thanks for the use, whore."'
    ].freeze

    BEAST_FAMILY_PRAISE = {
      scaled: [
        'The %<name>s rumbles deep in its scaled chest and drags a forked tongue over the sweat on your neck. Claimed, and kept warm under a wing.',
        'The %<name>s coils around you, cool scales against your flushed skin, and regards its work with ancient satisfaction.'
      ],
      chitin: [
        'The %<name>s chitters softly, jointed limbs folding you close against smooth chitin while it cleans you with patient mouthparts.',
        'The %<name>s preens its glossy shell, antennae still tasting the air for you, thoroughly pleased with its catch.'
      ],
      feathered: [
        'The %<name>s settles over you in a rustling canopy of feathers, preening you like the best thing in its nest.',
        'The %<name>s clicks its beak in soft approval and fans a wing over your spent body to keep you warm.'
      ],
      equine: [
        'The %<name>s stamps a hoof in deep satisfaction and noses along your neck, keeping you close against its sleek hide.',
        'The %<name>s tosses its head and all but prances, then comes back to nuzzle the mess it made of you.'
      ],
      stone: [
        'The %<name>s settles with a grinding of stone, one cold clawed hand resting possessively on your hip. Statues keep what they catch.',
        'The %<name>s regards you with glowing eyes from its perch, wings of stone half-spread in unmistakable pride.'
      ],
      brute: [
        'The %<name>s grunts in deep satisfaction and drags you close against its hide, keeping you like a prize it has no intention of sharing.',
        'The %<name>s pats your thigh with a big, pleased hand and settles in beside you, already possessive.'
      ]
    }.freeze

    def generate_praise(player, monster_name, monster_type)
      if Engine::ContentOptions.enabled?(player, 'degradation') && rand < 0.6
        return format(DEGRADING_PRAISE.sample, name: monster_name)
      end

      if monster_type.to_s == 'beast'
        family_lines = BEAST_FAMILY_PRAISE[family_for(monster_name, 'beast')]
        if family_lines
          return Engine::ContentOptions.pick(
            player, family_lines.map { |l| format(l, name: monster_name) },
            fallback: GENERIC_PRAISE.map { |l| format(l, name: monster_name) }
          )
        end
      end

      lines = PRAISE.fetch(monster_type.to_s, GENERIC_PRAISE).map { |l| format(l, name: monster_name) }
      Engine::ContentOptions.pick(player, lines, fallback: GENERIC_PRAISE.map { |l| format(l, name: monster_name) })
    end

    def generate_beast_willing(parts, monster_name)
      t = beast_traits(monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "You drop onto all fours for the #{monster_name} and reach back to hold your dripping cunt open, moaning as it mounts you and slams its #{t[:cock]} home."
        scenes << "You pull the #{monster_name} on top of you and wrap your legs around it as it ruts into your pussy and fills you with thick, hot cum."
        scenes << "You guide the beast's #{t[:mouth]} between your legs, gasping as its #{t[:tongue]} laps your folds and sinks inside you."
        if t[:knot]
          scenes << "You ride the beast's furry cock, grinding down as its knot swells and stretches you, " \
                    'until it locks inside and you cum hard around it.'
        end
      end

      if parts.include?('penis')
        scenes << "You push your cock into the #{monster_name}'s hot mouth, gripping its #{t[:body]} and fucking its #{t[:mouth]} while its #{t[:tongue]} wraps your shaft."
        scenes << "You take the beast's #{t[:hand]} and wrap it around your cock, thrusting into its grip until you're leaking all over it."
        scenes << "You grind your cock against the #{monster_name}'s warm #{t[:body]}, rutting against it until you spill across its belly."
      end

      if parts.include?('anus')
        scenes << "You bend over for the #{monster_name} and spread your cheeks, groaning as it mounts you and buries its #{t[:cock]} in your ass."
        scenes << "You let the #{monster_name} lick your hole slick with its #{t[:tongue]}, then beg for its cock until it gives it to you."
        if t[:knot]
          scenes << "You push back onto the beast's cock and take its swelling knot, gasping as it stretches " \
                    'your rim and locks inside you.'
        end
      end

      if parts.include?('anus') && parts.include?('penis')
        scenes << "You rock back on the #{monster_name}'s cock, angling it right onto your prostate until your own cock is dripping a steady string onto the floor."
      end

      if parts.include?('breasts')
        scenes << "You pull the #{monster_name}'s head to your chest, moaning as its #{t[:tongue]} drags over your nipples again and again."
        scenes << "You press the beast's #{t[:hand]}s to your breasts and make it knead them, squeezing and rolling your nipples until you're squirming."
        scenes << "You hold your tits up to the #{monster_name}'s #{t[:mouth]} and gasp as it sucks one nipple, then the other."
      end

      scenes
    end

    def generate_demon_willing(parts, monster_name)
      d = demon_traits(monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "You lie back and spread yourself open for the #{monster_name}, crying out as its #{d[:ridged]} sinks into your cunt and every ridge drags over your walls."
        scenes << "You climb onto the demon and ride its #{d[:cock]}, grinding your clit against it until your pussy is clenching and gushing."
        scenes << "You beg the #{monster_name} to cum inside you, and it does, pumping #{d[:seed]} into your cunt until it spills down your thighs."
        scenes << "You let the demon's #{d[:tail]} tease your clit while you bounce on its cock, chasing one orgasm after another."
      end

      if parts.include?('penis')
        scenes << "You feed your cock to the #{monster_name}, groaning as its bottomless throat takes you to the root and its #{d[:tongue]} coils around your shaft."
        scenes << "You thrust into the demon's body, gripping it tight as it clenches around your cock and urges you to fill it."
        scenes << "You guide the #{monster_name}'s #{d[:tail]} around your cock and fuck its smooth coils while its #{d[:hands]} tease your balls."
      end

      if parts.include?('anus')
        scenes << "You bend over and spread your cheeks for the #{monster_name}, moaning as its #{d[:cock]} pushes into your ass and its ridges ripple past your rim."
        scenes << "You sink down on the demon's cock, taking it deep in your ass and rolling your hips while its heat spreads through you."
        scenes << "You beg the #{monster_name} to fill your ass, and it obliges, pumping #{d[:cum]} deep inside you."
      end

      if parts.include?('breasts')
        scenes << "You offer your breasts to the #{monster_name} and gasp as it sucks hard on your nipples, its #{d[:tongue]} flicking each tip."
        scenes << "You let the demon trace glowing runes around your nipples, and moan as the magic makes them throb."
        scenes << "You press your tits into the #{monster_name}'s #{d[:hands]} and let it squeeze and pinch them however it likes."
      end

      scenes
    end

    def generate_slime_willing(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "You lie back and spread your legs, sighing as the #{monster_name} pours into your cunt and swells until you're stuffed full of cool, pulsing jelly."
        scenes << "You sit down into the slime and let it form a thick shaft inside your pussy, riding it while it sucks and wobbles over your clit."
        scenes << "You spread your folds open for the #{monster_name} and moan as it churns inside you, kneading every inch of your walls."
      end

      if parts.include?('penis')
        scenes << "You push your cock into the #{monster_name}, groaning as its body forms a tight, slick sheath and ripples from base to tip."
        scenes << "You fuck the slime's wobbly body, thrusting into a hole that tightens every time you pull back."
        scenes << "You let the #{monster_name} wrap your balls in cool jelly and roll them while it squeezes your shaft."
      end

      if parts.include?('anus')
        scenes << "You spread your cheeks and let the #{monster_name} ooze into your ass, moaning as it flows deeper and deeper."
        scenes << "You sit down into the slime and let it fill your ass, rocking your hips as it swells and throbs inside you."
        scenes << "You reach back and spread yourself wide, begging the #{monster_name} to stretch your hole further, and it does."
      end

      if parts.include?('vagina') && parts.include?('anus')
        scenes << "You open both your cunt and your ass for the #{monster_name}, and it fills them at once, the two swells of slime grinding together inside you."
      end

      if parts.include?('breasts')
        scenes << "You press your breasts into the #{monster_name}, moaning as it swallows them and sucks on both nipples at once."
        scenes << "You guide the slime over your tits and let it squeeze and jiggle them inside its cool body."
        scenes << "You let the #{monster_name} form two little mouths on your nipples, shivering as they flutter and suck."
      end

      scenes
    end

    def generate_undead_willing(parts, monster_name)
      u = undead_traits(monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "You spread your legs for the #{monster_name}, gasping as its #{u[:cock]} slides into your hot cunt and the chill makes you clench around it."
        scenes << "You ride the undead's #{u[:shaft]}, grinding down on it until your pussy is dripping and it fills you with #{u[:cum]}."
        scenes << "You pull the #{monster_name}'s head between your thighs and let its cold tongue drink the warmth from your cunt until you're shaking."
        scenes << "You wrap your legs around the #{monster_name} and hold it deep while it fucks you in slow, endless strokes."
      end

      if parts.include?('penis')
        scenes << "You slide your cock into the #{monster_name}'s #{u[:mouth]}, shivering as the chill makes you even harder."
        scenes << "You let #{u[:hand]} wrap your cock and pump you, cold and relentless, until you're twitching in their grip."
        scenes << "You thrust into the #{monster_name}'s #{u[:body]} and gasp as it squeezes your cock with an icy, tingling grip."
      end

      if parts.include?('anus')
        scenes << "You bend over for the #{monster_name} and take its #{u[:cock]} in your ass, moaning as the chill spreads through you."
        scenes << "You push back on the undead's tireless cock, letting it fuck your ass again and again without ever slowing."
        scenes << "You guide the #{monster_name}'s #{u[:hand]} into your ass and rock back on them as they curl inside you."
      end

      if parts.include?('breasts')
        scenes << "You press the #{monster_name}'s #{u[:hands]} to your breasts and moan as the chill draws your nipples into stiff peaks."
        scenes << "You offer a nipple to the undead's #{u[:mouth]} and arch as the icy suction pulls at it."
        scenes << "You let #{u[:hand]} pinch and roll your nipples until every touch makes you shiver."
      end

      scenes
    end

    def generate_plant_willing(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "You spread your thighs and let the #{monster_name}'s vines hold them open as a thick, ridged stalk slides into your cunt and pumps."
        scenes << "You breathe in the plant's sweet pollen on purpose, and within moments your pussy is dripping and you're riding the vine inside you hard."
        scenes << "You guide a soft bud to your clit and moan as it suckles you while a nectar-slick vine fucks you deep."
      end

      if parts.include?('penis')
        scenes << "You push your cock into one of the #{monster_name}'s blooms and groan as its slick inner petals close and suck along your shaft."
        scenes << "You let the plant's vines coil around your cock and squeeze in slow waves, nectar dripping off your balls."
        scenes << "You rub the #{monster_name}'s pollen over your cock and thrust into the vines wrapped around you, so hard it aches."
      end

      if parts.include?('anus')
        scenes << "You spread your cheeks and invite the #{monster_name}'s nectar-slick vine into your ass, moaning as it coils deeper inside you."
        scenes << "You sink back onto a thick, ridged vine, feeling each ridge pop past your rim."
        scenes << "You let the #{monster_name} pump warm nectar into your ass until it drips out around the stalk."
      end

      if parts.include?('breasts')
        scenes << "You offer your breasts to the #{monster_name} and moan as its vines squeeze them together and two blossoms latch onto your nipples."
        scenes << "You rub the plant's pollen into your tits and gasp as your nipples tingle until the slightest touch makes you moan."
        scenes << "You let the #{monster_name}'s tendrils wrap your nipples and tug them in a slow rhythm while you grind against its vines."
      end

      scenes
    end

    def generate_mimic_willing(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "You sit on the #{monster_name}'s open lid and spread your legs, crying out as its long tongue laps up your slit and plunges into your cunt."
        scenes << "You straddle the mimic's polished shaft and ride it, something deep inside it humming against your clit with every bounce."
        scenes << "You lower yourself into the #{monster_name}'s soft, wet interior and let a dozen little tongues lick your folds at once."
      end

      if parts.include?('penis')
        scenes << "You push your cock into the #{monster_name}'s hot, wet interior and groan as its walls clamp down and suck you in rhythmic pulls."
        scenes << "You fuck the mimic's ribbed insides, each ridge squeezing your cock as it reshapes itself to fit you."
        scenes << "You let the #{monster_name}'s tongue coil around your shaft and pump you while smaller tongues lick your balls."
      end

      if parts.include?('anus')
        scenes << "You bend over the #{monster_name}'s lid and let its tongue slither between your cheeks and push deep into your ass."
        scenes << "You sit back onto the mimic's smooth shaft and ride it, its texture shifting from slick to ribbed as it fills your ass."
        scenes << "You let little tongues hold your ass open while a thicker one fucks you in long, slow strokes."
      end

      if parts.include?('breasts')
        scenes << "You lean into the #{monster_name}'s open lid and moan as soft, wet mouths inside latch onto your nipples."
        scenes << "You let the mimic's tongues wrap your breasts and squeeze while their tips flick your nipples."
        scenes << "You press your tits into the #{monster_name}'s warm, slick interior and rub them against its walls."
      end

      scenes
    end

    def generate_clown_willing(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "You hitch your skirts for the #{monster_name} and pull it into your cunt, moaning when the cream-slick thrusts make a filthy slap with every bounce."
        scenes << "You sit on the #{monster_name}'s lap, guide it inside, and grind until its painted smile smears against your neck."
        scenes << "You hold a balloon knot to your clit while the #{monster_name} fucks you, laughing into its shoulder when you clench."
      end

      if parts.include?('penis')
        scenes << "You feed your cock between the #{monster_name}'s painted lips and fuck its throat while it honks encouragement."
        scenes << "You let the #{monster_name} pie your shaft and lick you clean, hips jerking into cream-sticky gloves."
        scenes << "You pull the #{monster_name} down to ride you, hands on those ridiculous hips, spilling when it squeezes and winks."
      end

      if parts.include?('anus')
        scenes << "You bend over a painted crate and beg the #{monster_name} for it — it obliges, cream-slick and relentless in your ass."
        scenes << "You back onto the #{monster_name}'s cock yourself, gasping as oversized hands steady your hips for the punchline."
        scenes << "You offer your hole with a mock curtsy; the #{monster_name} bows back and fucks you open for the crowd that isn't there."
      end

      if parts.include?('breasts')
        scenes << "You shove your tits into the #{monster_name}'s painted face and moan when it motorboats and sucks by turns."
        scenes << "You smear pie cream on your nipples and feed them to the #{monster_name}, shivering at every sticky lick."
        scenes << "You hold your breasts together for the #{monster_name}'s cock to thrust between, laughing when it honks mid-stroke."
      end

      scenes
    end

    def generate_fae_assault(parts, monster_name)
      d = demon_traits(monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name} bargains with a smile, then drives its #{d[:cock]} into your cunt before you finish saying yes."
        scenes << "Glamour-slick fingers spread you open; the #{monster_name} fills your pussy while its wings tickle your thighs."
        scenes << "The #{monster_name} pins you with a too-clever look and fucks you in teasing, glittering thrusts until you clench around it."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} kneels with courtly grace and swallows your cock, its #{d[:tongue]} working you like a stolen favour."
        scenes << "Long-fingered hands pump your shaft while the #{monster_name} hums a bargain against the head."
        scenes << "The #{monster_name} sits in your lap and rides, wings shivering, squeezing every drop out of you as if it won a wager."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} laughs softly, then slides its #{d[:cock]} into your ass with glamoured care and no intention of stopping."
        scenes << "Too-clever fingers open you first; then the #{monster_name} fucks your hole in slow, sparkling strokes."
        scenes << "The #{monster_name} holds your hips and fills your ass, whispering that this was always part of the price."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name} dusts glitter across your nipples, then sucks them clean with wicked devotion."
        scenes << "Long-fingered hands cup your tits and squeeze until you're flushed and aching."
        scenes << "The #{monster_name} kisses a glowing mark between your breasts and teases both nipples until you beg."
      end

      scenes
    end

    def generate_fae_scene(parts, monster_name)
      d = demon_traits(monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name} traces a glowing circle over your mound before easing into your cunt, smile never slipping as it fucks you in teasing little thrusts."
        scenes << "Glamour-slick fingers spread you open; the #{monster_name} fills your pussy while a stolen kiss warms your throat."
        scenes << "The #{monster_name} rolls you through drifting glitter and takes you slow, wings brushing your thighs with every grind."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} offers a courtly bow, then wraps clever lips around your cock and sucks like the bargain depends on it."
        scenes << "Glitter-sticky fingers pump your shaft while the #{monster_name} hums against the head."
        scenes << "The #{monster_name} sits in your lap and rides, wings fluttering, squeezing every drop out of you with a wink."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} kisses the small of your back, then slides glamoured fingers — and then cock — into your hole with theatrical care."
        scenes << "A wingtip brushes your spine as the #{monster_name} fucks your ass in a lazy, delighted rhythm."
        scenes << "The #{monster_name} oils you with something sweet first, then fills you proper, leaving you open and sparkling."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name} paints little stars around your nipples, then sucks them clean."
        scenes << "Clever hands cup your tits and squeeze until glitter sticks between its fingers."
        scenes << "The #{monster_name} rests its cheek between your breasts and nuzzles until you're laughing and wet."
      end

      scenes
    end

    def generate_fae_willing(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "You hitch your skirts for the #{monster_name} and pull it into your cunt, moaning when the glamoured thrusts make you clench."
        scenes << "You sit on the #{monster_name}'s lap, guide it inside, and grind until its wings shiver against your thighs."
        scenes << "You hold its clever fingers to your clit while the #{monster_name} fucks you, laughing into its shoulder when you come."
      end

      if parts.include?('penis')
        scenes << "You feed your cock between the #{monster_name}'s lips and fuck its throat while it hums a pleased little tune."
        scenes << "You let the #{monster_name} glitter your shaft and lick you clean, hips jerking into long-fingered hands."
        scenes << "You pull the #{monster_name} down to ride you, hands on those slim hips, spilling when it squeezes and winks."
      end

      if parts.include?('anus')
        scenes << "You bend over and beg the #{monster_name} for it — it obliges, glamoured and relentless in your ass."
        scenes << "You back onto the #{monster_name}'s cock yourself, gasping as clever hands steady your hips."
        scenes << "You offer your hole with a mock curtsy; the #{monster_name} bows back and fucks you open like a kept promise."
      end

      if parts.include?('breasts')
        scenes << "You shove your tits into the #{monster_name}'s face and moan when it sucks and nuzzles by turns."
        scenes << "You dust glitter on your nipples and feed them to the #{monster_name}, shivering at every lick."
        scenes << "You hold your breasts together for the #{monster_name}'s cock to thrust between, laughing when it kisses your throat mid-stroke."
      end

      scenes
    end

    def generate_eldritch_assault(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name} unfolds too many limbs and drives a slick tendril into your cunt, thrusting from an angle that should not fit."
        scenes << "Wrong-jointed hands spread your thighs; the #{monster_name} fills your pussy while smaller mouths kiss your clit."
        scenes << "The #{monster_name} holds you open and fucks you with patient, inhuman rhythm until you gush around it."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} wraps a cool tendril around your cock and pumps you, tasting every twitch."
        scenes << "A mouth that was not there a moment ago swallows your shaft; the #{monster_name} sucks until your knees fail."
        scenes << "The #{monster_name} sinks onto you from a direction the hallway does not have, clenching in pulses that drag you over the edge."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} oils you with something star-cold, then pushes a tendril into your ass and fucks you open."
        scenes << "Too many fingers hold your cheeks spread while the #{monster_name} fills your hole with slow, relentless strokes."
        scenes << "The #{monster_name} hilts itself in your ass and hums, the vibration running through you until you shake."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name} cups your breasts with suckered palms and rolls your nipples until they ache."
        scenes << "Small mouths open along a tendril and latch onto your nipples, sucking in an uneven, hungry rhythm."
        scenes << "The #{monster_name} presses you to its smooth body and kneads your tits while something else strokes between your legs."
      end

      scenes
    end

    def generate_eldritch_scene(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "The #{monster_name} traces a wrong-angled circle over your mound, then eases a tendril into your cunt and fucks you with curious, thorough care."
        scenes << "Cool suckers kiss your folds; the #{monster_name} fills your pussy and watches your face as if learning what pleasure looks like."
        scenes << "The #{monster_name} folds you against its smooth body and takes you slow, extra limbs holding you open."
      end

      if parts.include?('penis')
        scenes << "The #{monster_name} studies your cock, then wraps a tendril around it and pumps you with patient fascination."
        scenes << "A newly opened mouth slides down your shaft; the #{monster_name} sucks as if tasting a secret."
        scenes << "The #{monster_name} settles over you and rides, clenching in strange pulses until you spill."
      end

      if parts.include?('anus')
        scenes << "The #{monster_name} kisses the small of your back with something that is not a mouth, then slides a tendril into your hole."
        scenes << "Cool fingers open you; the #{monster_name} fucks your ass in a slow rhythm that never quite repeats."
        scenes << "The #{monster_name} fills you proper and holds you there, humming until the stretch turns sweet."
      end

      if parts.include?('breasts')
        scenes << "The #{monster_name} maps your nipples with careful suckers, then squeezes your breasts as if memorising them."
        scenes << "Small mouths latch onto your nipples and flutter, curious and devoted."
        scenes << "The #{monster_name} presses your tits together around a tendril and thrusts between them, pleased with the mess."
      end

      scenes
    end

    def generate_eldritch_willing(parts, monster_name)
      scenes = []

      if parts.include?('vagina')
        scenes << "You open your thighs for the #{monster_name} and pull a tendril into your cunt, moaning when the wrong angle hits exactly right."
        scenes << "You sit back onto the #{monster_name} and grind, gasping as extra limbs hold you open and fill you."
        scenes << "You guide a suckered tip to your clit while the #{monster_name} fucks you, shaking when you come around it."
      end

      if parts.include?('penis')
        scenes << "You feed your cock into a waiting mouth and fuck it while the #{monster_name} hums around your shaft."
        scenes << "You let a tendril coil your cock and pump you, hips jerking into the cool, slick grip."
        scenes << "You pull the #{monster_name} down to ride you, hands on smooth impossible flesh, spilling when it clenches."
      end

      if parts.include?('anus')
        scenes << "You bend over and beg the #{monster_name} for it — it obliges, cool and relentless in your ass."
        scenes << "You back onto a tendril yourself, gasping as extra limbs steady your hips."
        scenes << "You offer your hole; the #{monster_name} accepts like a ritual and fucks you open."
      end

      if parts.include?('breasts')
        scenes << "You press your tits into the #{monster_name}'s suckered palms and moan when it squeezes and sucks by turns."
        scenes << "You offer your nipples to those small mouths, shivering at every flutter."
        scenes << "You hold your breasts together for a tendril to thrust between, gasping when it pulses mid-stroke."
      end

      scenes
    end

    def human_pronouns(gender)
      if gender.to_s == 'female'
        { sub: 'she', obj: 'her', pos: 'her' }
      else
        { sub: 'he', obj: 'him', pos: 'his' }
      end
    end

    def generate_human_assault(parts, monster_name, gender)
      p = human_pronouns(gender)
      female = gender.to_s == 'female'
      scenes = []
      if parts.include?('vagina')
        if female
          scenes << "The #{monster_name} pins your wrists and works two fingers into your cunt, fucking you like the hall belongs to #{p[:obj]}."
          scenes << "#{p[:sub].capitalize} spreads your thighs with a knee and eats your pussy in hard, practiced strokes of #{p[:pos]} tongue."
        else
          scenes << "The #{monster_name} pins your wrists and pushes into your cunt, fucking you like the hall belongs to #{p[:obj]}."
          scenes << "#{p[:sub].capitalize} spreads your thighs with a knee and takes your pussy in hard, practiced strokes."
        end
      end
      if parts.include?('penis')
        scenes << "The #{monster_name} wraps a hand around your cock and strokes you while #{p[:sub]} laughs at how fast you leak."
        scenes << "#{p[:sub].capitalize} shoves you down and rides your shaft, using you until your knees shake."
      end
      if parts.include?('anus')
        if female
          scenes << "The #{monster_name} slicks #{p[:pos]} fingers, then fucks your ass open with no patience for begging."
          scenes << "#{p[:sub].capitalize} holds you bent and works your hole with #{p[:pos]} fingers, one hand already checking your purse."
        else
          scenes << "The #{monster_name} slicks #{p[:pos]} fingers, then fucks your ass open with no patience for begging."
          scenes << "#{p[:sub].capitalize} holds you bent and fills your hole, one hand already checking your purse."
        end
      end
      if parts.include?('breasts')
        scenes << "The #{monster_name} yanks your top aside and mouths your breasts while #{p[:pos]} other hand works between your legs."
        scenes << "#{p[:sub].capitalize} pinches your nipples and grinds against you, treating your body like loot."
      end
      scenes
    end

    def generate_human_scene(parts, monster_name, gender)
      p = human_pronouns(gender)
      female = gender.to_s == 'female'
      scenes = []
      if parts.include?('vagina')
        if female
          scenes << "The #{monster_name} kisses you hard and slides two fingers into your cunt, watching your face the whole time."
          scenes << "#{p[:sub].capitalize} eats your pussy slow, one hand braced beside your head, the other on your hip."
        else
          scenes << "The #{monster_name} kisses you hard and eases into your cunt, watching your face the whole time."
          scenes << "#{p[:sub].capitalize} fucks your pussy slow, one hand braced beside your head, the other on your hip."
        end
      end
      if parts.include?('penis')
        scenes << "The #{monster_name} strokes your cock with a thief's patience, thumb circling the head until you twitch."
        scenes << "#{p[:sub].capitalize} takes you into #{p[:pos]} mouth and sucks until your thighs shake."
      end
      if parts.include?('anus')
        if female
          scenes << "The #{monster_name} works you open with slick fingers, then fucks your ass with #{p[:pos]} hand in a steady rhythm."
          scenes << "#{p[:sub].capitalize} holds you close and fills your hole with #{p[:pos]} fingers, breath hot against your ear."
        else
          scenes << "The #{monster_name} works you open with slick fingers, then fucks your ass in a steady rhythm."
          scenes << "#{p[:sub].capitalize} holds you close and fills your hole, breath hot against your ear."
        end
      end
      if parts.include?('breasts')
        scenes << "The #{monster_name} cups your breasts and rolls your nipples while #{p[:sub]} kisses down your throat."
        scenes << "#{p[:sub].capitalize} mouths your tits and grinds against you, unhurried and sure."
      end
      scenes
    end

    def generate_human_willing(parts, monster_name, gender)
      p = human_pronouns(gender)
      female = gender.to_s == 'female'
      scenes = []
      if parts.include?('vagina')
        if female
          scenes << "You pull the #{monster_name} down and grind onto #{p[:pos]} mouth, riding until #{p[:sub]} groans."
          scenes << "You spread for #{p[:obj]} and take #{p[:pos]} fingers, begging #{p[:obj]} not to stop."
        else
          scenes << "You pull the #{monster_name} down and sink onto #{p[:obj]}, riding until #{p[:sub]} groans."
          scenes << "You spread for #{p[:obj]} and take #{p[:pos]} cock, begging #{p[:obj]} not to stop."
        end
      end
      if parts.include?('penis')
        scenes << "You guide your cock to the #{monster_name}'s mouth and let #{p[:obj]} suck you."
        scenes << "You fuck the #{monster_name}'s hand, then #{p[:pos]} mouth, until you spill."
      end
      if parts.include?('anus')
        if female
          scenes << "You bend for the #{monster_name} and push back onto #{p[:pos]} fingers, asking #{p[:obj]} to use your ass."
          scenes << "You take #{p[:pos]} fingers and moan when #{p[:sub]} fills you."
        else
          scenes << "You bend for the #{monster_name} and push back onto #{p[:obj]}, asking #{p[:obj]} to use your ass."
          scenes << "You take #{p[:pos]} fingers, then #{p[:obj]}, and moan when #{p[:sub]} fills you."
        end
      end
      if parts.include?('breasts')
        scenes << "You press your breasts into the #{monster_name}'s hands and let #{p[:obj]} play with your nipples."
        scenes << "You straddle #{p[:obj]} and rub your tits against #{p[:pos]} mouth until you shake."
      end
      scenes
    end

    def generic_human_willing(monster_name)
      [
        "You strip for the #{monster_name} and press your naked body against them, rubbing yourself on them until you're both panting.",
        "You kneel before the #{monster_name} and offer your mouth, hands and thighs, moaning at every touch.",
        "You drag the #{monster_name}'s hands to your thighs and hips and grind against them until you're shaking.",
        "You kiss the #{monster_name} deeply and climb into their lap, rocking your hips against them in a slow, needy rhythm.",
        "You beg the #{monster_name} for more, and they kiss you, grind against your hips and work you with their hands again and again until you lose count."
      ]
    end

    def generic_willing(monster_name)
      [
        "You strip for the #{monster_name} and press your naked body against it, rubbing yourself on it until you're both panting.",
        "You kneel before the #{monster_name} and offer it your mouth, hands and thighs, moaning at every touch.",
        "You drag the #{monster_name}'s hands to your thighs and hips and grind against them until you're shaking.",
        "You kiss the #{monster_name} deeply and climb into its lap, rocking your hips against it in a slow, needy rhythm.",
        "You beg the #{monster_name} for more, and it kisses you, grinds against your hips and works you with its hands again and again until you lose count."
      ]
    end
  end
end
