# frozen_string_literal: true

module Engine
  # The tower's settled residents: delvers and keepers who stopped
  # wandering and took up a trade. Unlike the NPCSystem's passing
  # encounters, these five keep panels of their own — reached from the
  # Shops menu — with talk, services, and (for some of them) a story.
  module Residents
    RESIDENTS = {
      'vex' => {
        name: 'Madame Vex', title: 'the Listener', tag: 'living_clothing',
        blurb: 'Syn\'s first living dress — the Original — chose her decades ago. She learned gear-language ' \
               'in self-defence. Covar sends her the difficult cases. Easy. She\'s listening.',
        intro: '_Cedar, warm leather, pins within reach. Madame Vex sits Listener-still while the living ' \
               'gown breathes against her ribs — older than polite history, patient as debt. "Sit," she ' \
               'says. "You don\'t have to perform. Your gear has been talking. I only translate."_'
      },
      'pip' => {
        name: 'Pip', title: 'Self-Appointed Trapwright', tag: nil,
        blurb: 'Goblin delver who got caught too often and stayed to worship Syn and the Queen\'s hinge-work. ' \
               'Self-appointed Trapwright. Dresses for field testing. Origin questions redirect to traps.',
        intro: '_Goggles askew, tool-belt of scavenged springs, no pants in sight. Pip looks up from a sprung ' \
               'plate. "Mind the second tile. And the fourth. The third\'s just showing off." All teeth. ' \
               '"Pip. Trapwright. Ask me something with hinges."_'
      },
      'nectar' => {
        name: 'Sister Nectar', title: 'Keeper of the Milking Shrine', tag: 'lactation',
        blurb: 'Keeper of the milking shrine — and somehow every milking room you find. Thin nectar means a ' \
               'tired tower. Milking is holy. Treat it like holy.',
        intro: '_Brass cups on hooks; pumps breathing like something asleep. Sister Nectar wipes her hands ' \
               'on her apron with shrine-professional warmth. "Arrive tense, leave drained — that\'s the ' \
               'liturgy. Milking is holy. Then ask, darling."_'
      },
      'cartographer' => {
        name: 'The Pale Cartographer', title: 'Reader of the Dreaming Land', tag: nil,
        blurb: 'Fang does not map geography — the land re-dreams too fast. He reads the next three rooms and ' \
               'sells the dream. (He redraws one counter more often than the maps require.)',
        intro: '_White ink on black paper; rooms that do not exist yet. The Pale Cartographer does not look ' \
               'up. "The room moved again. Hold this corner — or ask. You walk a place that dreams itself. ' \
               'I take dictation."_'
      },
      'alraune' => {
        name: 'Nerys', title: 'Alraune Witch', tag: nil,
        blurb: 'An Alraune who practices as a witch. She sells lust magic at a staggering price. Her books do not wound. ' \
               'They stack a willingness to be satisfied. Her vestments soften lust, ease a kneel, and pay a submit. ' \
               'Legendaries wait on her special tab.',
        intro: '_Roots in the floor, briar at her wrists, petal-pale skin, a robe open on purpose. Nerys looks up ' \
               'from a book that is breathing and smiles like she already likes you. "Alraune is what I am. Witch ' \
               'is the work. Come closer, sweet thing. Steel is Berry\'s habit. I sell the softer road — and I ' \
               'charge what a kneel is worth."_'
      }
    }.freeze

    TOPICS = {
      'vex' => [
        { key: 'the_piece', label: 'Her piece',
          text: '"It chose me in the reign of the first clergy, before Covar, before the shop had a counter. ' \
                'Syn made it with her own hands — she still looks at it the way you look at handwriting you ' \
                'don\'t remember writing." Vex smooths the gown where it rests. "It is old, and proud, and ' \
                'terrified of being catalogued into retirement. So am I, some mornings."' },
        { key: 'the_language', label: 'The language of gear',
          text: '"Creaks are complaints. Tugs are requests. A piece that goes quiet is not content — it is ' \
                'planning." She tilts her head, listening to something under the floor. "Yours hum when you ' \
                'are near what they want. Most people call that a curse. I call it a conversation they ' \
                'weren\'t invited to."' },
        { key: 'covar', label: 'Covar',
          text: '"The boy collects strays and calls it a shop." Something almost fond crosses her face. ' \
                '"When a piece won\'t be catalogued — too old, too proud, too frightened — he sends it to ' \
                'my back room and pretends he hasn\'t. I am the Cursed Shop\'s conscience, darling. It ' \
                'pays terribly."' }
      ],
      'pip' => [
        { key: 'the_designers', label: 'The designers',
          text: '"Syn and the Succubus Queen, every plate of it. Syn\'s patience, the Queen\'s hinge-work — ' \
                'and the Dryad talked them into the vine pieces, you can tell by the manners." Pip presses ' \
                'her ear to the floor like it owes her gossip. "Nobody maintains them. The land re-dreams ' \
                'them. I just take notes before it changes its mind."' },
        { key: 'her_notes', label: 'Her notes',
          text: '"Folded into sprung plates, where the Queen will step." Pip produces a note written in ' \
                'handwriting so eager it leans. "\'Third variation, Feather Array: hinge sings in F. Adoringly, ' \
                'P.\'" She shrugs, ears pink. "Whether she\'s read one... a scholar doesn\'t ask. A scholar ' \
                'documents."' },
        { key: 'staying', label: 'Why she stays',
          text: '"Got caught once too often, didn\'t I? Eleventh time, I stopped cursing and started ' \
                'watching." Her grin goes almost gentle. "Everyone else down here worships the goddess, or ' \
                'the fairies, or their own reflection. I worship the workmanship. Berry thinks that\'s weird. ' \
                'Syn thinks it\'s flattering. Syn is right."' }
      ],
      'nectar' => [
        { key: 'the_shrine', label: 'The shrine',
          text: '"Older than the machinery," Nectar says, patting a pump like a pet. "The tower wanted a ' \
                'place where giving was the whole point, so it grew one, and then it grew me to keep it. ' \
                'The nectar thins when the tower is tired. You can taste the tower\'s mood, if you know how."' },
        { key: 'the_rooms', label: 'Every milking room',
          text: '"Station, chamber, shrine — one room, really. The tower just moves it to where it\'s ' \
                'needed." She says this the way other people discuss weather. "Don\'t ask how I get around. ' \
                'A keeper\'s mystery. Also there are service ducts, but that ruins it."' },
        { key: 'regulars', label: 'Her regulars',
          text: '"The tower sends me the tense ones." Her smile is warm and entirely professional. "I keep ' \
                'a list, you know. Names, preferences, how long they hold out. Yours is a short entry, ' \
                'darling — but there\'s room. There\'s always room."' }
      ],
      'cartographer' => [
        { key: 'the_dreaming', label: 'The dreaming land',
          text: '"Rooms are rolled out of the domain\'s sleep, one at a time, as you walk." His pen never ' \
                'stops. "But sleep leans before it falls. Three rooms ahead, the lean is legible: a hunger, ' \
                'a mechanism, a gleam — and what I draw is what you meet. Only the floor lords keep their ' \
                'own counsel and override me without apology. I find that honest of them."' },
        { key: 'the_margins', label: 'The margins',
          text: '"The maps have margins, and the margins have you in them." For the first time he looks up, ' \
                'and his eyes are the grey of pencil lead. "Everyone I sketch goes in the margin. It is not ' \
                'vanity. The land dreams delvers too, and I am thorough." He returns to his pen. You do not ' \
                'feel complimented. You feel documented.' },
        { key: 'the_prices', label: 'His prices',
          text: '"Deeper floors dream louder; dictation costs more where the dreaming is dense." He shrugs ' \
                'one pale shoulder. "And descent voids the page. A sketch is for this floor, this cycle. ' \
                'The land does not honour yesterday\'s dreams, and neither do I."' }
      ],
      'alraune' => [
        { key: 'what_she_is', label: 'What she is',
          text: '"Alraune is the species. Witch is the trade." She says it sweetly, and the roots under her ' \
                'shift as if pleased to be named properly. "I am not a flower that learned a trick, darling. ' \
                'I am an Alraune, and I keep a witch\'s counter."' },
        { key: 'her_mother', label: 'Her mother',
          text: '"The Dryad." Soft, proud, a little homesick. "She grew me in the grove and then let me root ' \
                'here, because a daughter who sells kneeling still comes home smelling of fruit. Tell her I ' \
                'ate. She asks."' },
        { key: 'the_fairies', label: 'Syn and Berry',
          text: '"Syn is the closest thing I have to a second mother, and Berry feeds me like I might wilt." ' \
                'Her smile goes fond and wicked at once. "They call me niece. Syn and I are closer than that ' \
                'word likes to admit. Do not make her worry. She will pretend she is not."' },
        { key: 'the_books', label: 'Her books',
          text: '"A blade ends a fight by emptying a body. My books end it by emptying a refusal." She turns ' \
                'a page that sighs, and her voice stays sweet. "Each cast stacks. The foe grows easier to ' \
                'satisfy. You will not kill with my ink. You will make kneeling the shorter road — and I will ' \
                'be so pleased when you do."' },
        { key: 'the_price', label: 'Her prices',
          text: '"Lust magic is not a bargain bin, love." The briar at her wrist tightens, pleased. "Berry ' \
                'sells steel a new delver can afford. I sell a road that pays when you submit, and I charge ' \
                'like the tower taught me to. Sweet does not mean cheap."' },
        { key: 'the_shelf', label: 'The legendary tab',
          text: '"The rare pieces used to sit on other counters." She smiles, slow. "Stories still unlock ' \
                'them. I keep the shelf. One legendary worn at a time — the tower is greedy, not stupid."' }
      ]
    }.freeze

    CHAINS = {
      'vex' => [
        { name: 'A Stray to Interview', tracker: 'mimics_removed_count', target: 1, reward: 60,
          text: '"A piece only tells the truth once it has been worn and torn free — that is when it decides ' \
                'what it thinks of people." Vex folds her hands. "Tear one free, anywhere in the tower, and ' \
                'come back. I will interview it through you." Tear free 1 living piece.' },
        { name: 'Teach It Manners', tracker: 'vex_refits', target: 1, reward: 60,
          text: '"Temperaments are habits, and habits can be renegotiated." Her gown shifts, listening. ' \
                '"Bring me a piece you are wearing and I will talk it into a kinder shape of itself — once. ' \
                'A piece only renegotiates once; pride, again." Refit 1 worn piece at her bench.' },
        { name: 'The Fitting', action: true, reward: 40,
          text: '"Sit. Still. There." The fitting is mostly her hands at your seams and her voice low, ' \
                'translating creak by creak — but halfway through, the gown she wears reaches a slow seam ' \
                'of itself toward your wrist, curious as a cat, and she lets it. "It does not do that," she ' \
                'says, very quietly, "for customers."' },
        { name: 'What It Asks For', tracker: 'curses_gained', target: 2, reward: 80,
          text: '"It is lonely, if a thing made to be worn can be. It asks — through me, politely — for ' \
                'company its own age: marks with history." She counts on gloved fingers. "Bear two more ' \
                'curses somewhere in the tower and return. Old things collect each other."' },
        { name: "Her Maker", action: true, reward: 60,
          text: 'Syn arrives with her ledger and stops in the doorway. "Oh," she says, to the gown. "Oh, ' \
                'it\'s you." Her hands hover the way hands do over early work — proud, appalled, tender. ' \
                '"I made that before I knew what I was making. It\'s been worn by exactly one person long ' \
                'enough to become someone." Vex, for once, says nothing at all.' },
        { name: "The Original's Choice", choice: true, reward: 200,
          text: '"It has decided to be decided about," Vex says, steady only in the voice. "Persuade it onto ' \
                'the tailor\'s mannequin — worn forever, honoured forever, and me finally out of it. Or ' \
                'persuade me to stop apologising for keeping it. Yours is the voice it will hear, delver. ' \
                'Choose like you mean it."' }
      ],
      'nectar' => [
        { name: 'First Taste', tracker: 'nectar_milkings', target: 1, reward: 50,
          text: '"Business first, liturgy second." Nectar pats the nearest frame. "Let the shrine provide ' \
                'once — properly, with me keeping it — and then we will talk about the taste of the tower\'s ' \
                'mood." Be milked by Sister Nectar 1 time.' },
        { name: 'Thinning Nectar', tracker: 'treasure_found', target: 6, reward: 60,
          text: '"The nectar is thinning, and thin nectar means a tired tower." She writes a list on the ' \
                'back of a hymn sheet: wax, brass polish, three things that are definitely not ingredients. ' \
                '"The mimics hoard all of it. Open chests until I have what I need." Open 6 chests.' },
        { name: 'What Nests Below', tracker: 'monsters_killed', target: 5, reward: 80,
          text: '"Something has nested in the service ducts and it drinks from the lines." Her professional ' \
                'warmth cools by degrees. "I will not have the shrine nibbled. Whatever finds you down there, ' \
                'put five of them down." Defeat 5 monsters.' },
        { name: 'Full Flow', tracker: 'nectar_milkings', target: 5, reward: 80,
          text: '"Better. Fuller. Almost the old pour." She watches the tubes like weather. "Five sessions ' \
                'with me keeping the shrine while I watch the pour, and I will believe it is back." Be milked ' \
                'by Sister Nectar 5 times.' },
        { name: 'Second Pour', action: true, reward: 60,
          text: 'The taste-test is a ceremony of two glasses and absolute seriousness. "First pour: the ' \
                'tower, tired. Second pour—" she fills from the warmed line and watches your face over the ' \
                'rim, "—the tower, attended to. Taste the difference. That difference is you, darling. I ' \
                'intend to keep you."' },
        { name: 'What the Shrine Becomes', choice: true, reward: 180,
          text: '"The shrine is well again, which means it can become something on purpose." Nectar dries ' \
                'the glasses one final time. "A place of worship, where the giving is sacred and slow — or ' \
                'a place of plenty, where nobody leaves wanting and nobody pretends otherwise. You kept it. ' \
                'You choose."' }
      ],
      'pip' => [
        { name: 'Petals and No Words', action: true, reward: 40,
          text: '"She left petals. No words." Pip turns one over like a hinge she is not allowed to oil. ' \
                '"A scholar does not ask what that means. A scholar frames the note beside a trap she loves, ' \
                'and lets the Queen keep her silence. Will you help me hang it?"' },
        { name: 'A Favourite Mechanism', tracker: 'traps_triggered', target: 3, reward: 60,
          text: '"The frame wants a wall that already sings." She points you back into the works. "Get caught ' \
                'three more times. For the catalogue. Then we pick the hinge." Get caught by 3 more traps.' },
        { name: 'The Frame', choice: true, reward: 140,
          text: '"Two ways to keep it," Pip says, ears pink and chin up. "Frame the note where I can see it, ' \
                'and I will Queen-watch for you more often. Or leave the catalogue first, and my wedges stay ' \
                'at the scholar price even if the tower forgets how often you have been caught. Choose, scholar."' }
      ],
      'cartographer' => [
        { name: 'One Real Secret', action: true, reward: 50,
          text: 'Syn finally gives him one real floor secret, and he files it with both hands. "A blank wing," ' \
                'he says, almost to himself. "She did not tease. She told me. I do not know what to do with a ' \
                'true thing except draw it."' },
        { name: 'The Blank Wing', tracker: 'sketches_bought', target: 2, reward: 60,
          text: '"The margin will not hold it." His pen hovers. "Buy two more sketches. Let me see whether the ' \
                'land leans toward the blank, or only toward you." Buy 2 more sketches.' },
        { name: 'The Almost', action: true, reward: 50,
          text: 'He walks you as far as Covar\'s door and stops. The map is under his arm. His ears are pink. ' \
                '"Purely cartographic," he says, and does not knock. "Tell me what the page is for."' },
        { name: 'Knock, or the Map', choice: true, reward: 140,
          text: '"You can tell me to knock," he says, very quietly, "or you can tell me the map is enough. ' \
                'If I knock, the next sketch may survive a descent. If the map is enough, each sketch will ' \
                'show four rooms instead of three. I will file whichever you choose."' }
      ],
      'alraune' => [
        { name: 'Fruit for the Grove', action: true, reward: 50,
          text: '"Mother sent fruit, and asked if I ate." Nerys smiles, sweet and homesick. "Carry a basket ' \
                'home for me, darling. Tell her I did. She believes couriers more than daughters."' },
        { name: 'Water for Syn', action: true, reward: 50,
          text: '"And make Syn drink water." The briar at her wrist tightens, fond. "She forgets. I cannot ' \
                'leave the books long enough to stand over her. You can."' },
        { name: 'Two Hungers', action: true, reward: 60,
          text: 'The Dryad wants her daughter in the grove for a season. Syn wants Nerys where the books are. ' \
                'Nerys listens to both and looks at you. "I will stay a resident either way. I only need to ' \
                'know which hunger you think I should feed."' },
        { name: 'The Grove Counter', choice: true, reward: 180,
          text: '"Stay at the counter," she says, "and my prices will climb more slowly when the cycles deepen. ' \
                'Spend a season in the grove, and the plants on her floors will touch you more softly. Choose, ' \
                'sweet thing. I will root where you point, and I will still come home smelling of fruit."' }
      ],
      'covar' => [
        { name: 'Rings in the Bins', action: true, reward: 50,
          text: 'Covar holds up a sulking ring that was not on the shelf this morning. "Syn\'s runaways. Nested ' \
                'in my cursed bins again. Berry wants them stopped. Berry is also glad they are gone. Help me ' \
                'walk them home before they start a family in the accessory drawer."' },
        { name: 'A Piece That Remembers', tracker: 'mimics_removed_count', target: 1, reward: 60,
          text: '"Living things listen to living things." He nods at your gear. "Tear one piece free, properly, ' \
                'and bring me the memory of a seam that still wants a home. The rings will hear that." Tear free ' \
                '1 living piece.' },
        { name: 'Bring Them Home', action: true, reward: 120,
          text: 'The rings come back sulky and shining. Covar shelves them with a sibling sigh. "One free tear, ' \
                'once," he says. "Call it thanks. After that, the pieces still cost what leaving costs."' }
      ]
    }.freeze

    FOLLOWUPS = {
      'nectar' => [
        { name: "Lacta's Request", action: true, reward: 50,
          text: 'Sister Lacta wipes a frame and does not look up. "The shrine got a future. The station still ' \
                'gets whoever the tower sends." Nectar folds her hands. "Walk both, darling. If the shrine is ' \
                'worship or plenty, the station should know which prayer it is keeping."' },
        { name: 'The Station Frame', tracker: 'being_milked_events', target: 1, reward: 60,
          text: '"Be milked at Sister Lacta\'s station once, properly." Nectar\'s voice stays professional. ' \
                '"Then come back and tell me whether the pour felt like the shrine." Be milked at the Milking ' \
                'Station 1 time.' },
        { name: "Lacta's Frame", action: true, reward: 120,
          text: 'Nectar blesses the station the way she blessed the shrine: slowly, with both hands on the ' \
                'brass. "Same liturgy, smaller room. Worship will steady them. Plenty will pay them. Lacta ' \
                'will keep the cups warm either way."' }
      ]
    }.freeze

    ENDINGS = {
      'vex' => {
        'mannequin' => { label: 'Persuade it to the mannequin',
                         text: 'It takes an hour of her voice, low and unhurried, and your hands at the seams. ' \
                               'In the end the gown steps — there is no other word — onto the tailor\'s ' \
                               'mannequin and settles, displayed and breathing, honoured as temple history. ' \
                               'Vex stands in her shift with her arms around herself, free for the first ' \
                               'time in decades, laughing like a dropped glass. "It can still see the door ' \
                               'from there. It\'ll watch the customers. It always did like watching."' },
        'keep' => { label: 'Persuade her to keep it',
                    text: '"Stop apologising," you tell her, and the gown stills like a held breath. Vex ' \
                          'looks down at it — at decades of being worn, and wearing — and her shoulders come ' \
                          'down out of her ears for the first time since you met her. "We stay together, ' \
                          'then," she tells it, and it settles against her ribs like a decision. "It fits, ' \
                          'you know. It always did. That was the part I wasn\'t saying."' }
      },
      'nectar' => {
        'worship' => { label: 'A place of worship',
                       text: '"Worship, then." Nectar lights the tall candles herself. "Slow, sacred, and ' \
                             'kept. The giving is the prayer; the drained are the blessed." The pumps slow ' \
                             'to a hymn\'s tempo behind her. "Come tense, darling. Leave absolved."' },
        'plenty' => { label: 'A place of plenty',
                      text: '"Plenty, then." Her grin goes gloriously unprofessional. "Nobody leaves ' \
                            'wanting, nobody pretends otherwise, and the ducts get a second line by winter." ' \
                            'She chalks it on the board in a keeper\'s hand: ALL ARE FED HERE. "Come tense, ' \
                            'darling. Leave ruined. That\'s also a liturgy."' }
      },
      'pip' => {
        'frame' => { label: 'Frame the note',
                     text: 'Pip hangs the signed note beside a trap she loves, petals tucked into the corner. ' \
                           'The Queen still has not written. Pip does not ask. "Queen-watching, twice a floor, ' \
                           'no charge," she says, pink to the ears. "For the catalogue. Obviously."' },
        'scholar' => { label: 'Keep the catalogue first',
                       text: '"Scholar price, then." Pip presses a wedge into your palm like a diploma. "Even if ' \
                             'the tower forgets your catches, the wedges stay cheap. A catalogue is a promise. ' \
                             'I keep promises about hinges."' }
      },
      'cartographer' => {
        'knock' => { label: 'Tell him to knock',
                     text: 'He knocks. Whatever happens behind Covar\'s door stays behind it. When Fang comes ' \
                           'back, the map is still under his arm and his voice is steadier. "The next sketch ' \
                           'will survive one descent," he says. "I asked the land. It agreed, once."' },
        'map' => { label: 'Tell him the map is enough',
                   text: '"The map is enough," you tell him, and something in his shoulders eases. He files the ' \
                         'blank wing and does not knock. "Four rooms," he says. "If I cannot finish the wing, ' \
                         'I can at least see farther down the hall."' }
      },
      'alraune' => {
        'counter' => { label: 'Stay at the counter',
                       text: '"The counter, then." Nerys roots a little deeper into the floorboards and smiles. ' \
                             '"Syn can keep me near the books. Mother can keep sending fruit. When the cycles ' \
                             'deepen, my prices will climb more slowly for you. Sweet does not mean cheap. It ' \
                             'means I remember who stayed."' },
        'grove' => { label: 'Spend a season in the grove',
                     text: '"A season in the grove." She kisses the fruit basket and does not leave the counter ' \
                           'for good. "I will visit. The plants on her floors will know you carried me home. ' \
                           'Their touch will land softer, darling. Tell Mother I ate."' }
      }
    }.freeze

    # --- Restore the Dress: Covar's exile of Vex, and the way back -----
    # When Vex's story ends with the Original on the mannequin, Covar
    # kicks her out of his back room in grief and salvages the dress
    # himself. While she is exiled, her bench is closed and his own
    # tear-free prices double. A six-step restoration — salvage, counsel
    # from the two clergy who know Syn's magic best, a distraction, an
    # essence, and a fitting — ends with Covar wearing the dress, Syn
    # seeing it on her little brother, prices made whole, and Vex back
    # in business in a rundown room at double her old fees (rent).

    module_function

    def vex_mannequin?(player)
      player.tracker_hash['vex_ending'].to_s == 'mannequin'
    end

    def vex_restored?(player)
      player.tracker('vex_restoration_done').positive?
    end

    # Either ending of Vex's story opens the fuller rack. The mannequin
    # path still has to finish the restoration first, because she is
    # exiled until then. Choosing to let her keep the dress opens it
    # as soon as the story is done, so that choice does not lock the
    # pieces away.
    def vex_kept_dress?(player)
      player.tracker_hash['vex_ending'].to_s == 'keep'
    end

    def vex_expanded_rack?(player)
      vex_restored?(player) || vex_kept_dress?(player)
    end

    def vex_exiled?(player)
      vex_mannequin?(player) && !vex_restored?(player)
    end

    RESTORATION = [
      { name: 'Salvage What Remains', tracker: 'mimics_removed_count', target: 2, reward: 80,
        text: 'Covar has the Original on a stand in the back, under every light he owns, and his hands ' \
              'shake when he works. "The seams remember her shape. I can re-teach them a shape — but I ' \
              'need to study how living seams forgive. Tear free 2 living pieces, anywhere, and bring me ' \
              'the memory of it." Tear free 2 living pieces.' },
      { name: 'An Audience with the Queen', flag: 'queen_dress_counsel', reward: 100,
        text: '"The Queen knew Syn before there was a temple," Covar says. "Her court runs on the oldest ' \
              'version of her magic there is. Beat her or satisfy her — then, on her victory screen, ask ' \
              'her about the dress. She\'ll remember being asked. Queens do." Ask the Succubus Queen ' \
              'about the dress after defeating or satisfying her.' },
      { name: "The Lich Lord's Ledger", flag: 'lich_dress_counsel', reward: 100,
        text: '"And the Lich Lord keeps the archive," Covar says. "Syn\'s first notations are in his ' \
              'stacks — how the early pieces were bound, named, sung shut. Defeat or satisfy him, then ' \
              'ask him about the dress on his victory screen." Ask the Lich Lord about the dress after ' \
              'defeating or satisfying him.' },
      { name: 'Keep Her Distracted', tracker: 'berry_quests_completed', target: 3, reward: 100,
        text: '"Syn cannot know," Covar says, with the air of a man planning a jewel theft. "If she finds ' \
              'a half-restored first work, she\'ll take it home to finish it herself, and it will never ' \
              'be worn again — she keeps things. So: chaos at the parlour. Run 3 of Berry\'s quests. A ' \
              'frazzled Berry is a distracted household." Complete 3 of Berry\'s quests.' },
      { name: 'Essence with a Kick', tracker: 'elites_satisfied', target: 2, reward: 120,
        text: '"The Queen\'s stitch forgives; the Lich\'s stitch remembers; but the thread has to want ' \
              'to live in a body again." Covar threads a needle with something that glows faintly. ' \
              '"Essence with a kick. Satisfy 2 elites and carry it back on you." Satisfy 2 elites.' },
      { name: 'The Fitting', finale: true, reward: 250,
        text: 'Everything is gathered: salvage, a forgiving stitch, a remembering stitch, a distracted ' \
              'maker, and thread that wants a body. All that is left is for somebody to be brave in a ' \
              'dress. Covar has opinions about who.' }
    ].freeze

    def restoration_step(player)
      player.tracker('vex_restoration_step')
    end

    def restoration_done?(player)
      vex_restored?(player) || restoration_step(player) >= RESTORATION.size
    end

    def restoration_available?(player)
      vex_exiled?(player) && !restoration_done?(player)
    end

    def restoration_current(player)
      RESTORATION[restoration_step(player)] if restoration_available?(player)
    end

    def restoration_start(player, spec)
      start = player.tracker_hash['vex_restoration_start']
      return start.to_i unless start.nil?

      now = restoration_step(player).zero? ? 0 : player.progress_value(spec[:tracker].to_sym)
      player.set_tracker!('vex_restoration_start', now)
      now
    end

    def restoration_progress(player)
      spec = restoration_current(player) or return nil
      return [player.tracker(spec[:flag]).positive? ? 1 : 0, 1] if spec[:flag]
      return [1, 1] if spec[:finale]

      done = player.progress_value(spec[:tracker].to_sym) - restoration_start(player, spec)
      [[done, 0].max, spec[:target]].min.then { |d| [d, spec[:target]] }
    end

    def restoration_complete?(player)
      progress = restoration_progress(player)
      progress && progress[0] >= progress[1]
    end

    def claim_restoration!(player)
      return Engine::SaintQuest.shop_closed_result(player, 'covar') if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)

      spec = restoration_current(player)
      return { ok: false, message: 'There is no dress to restore.' } unless spec
      return { ok: false, message: 'That part of the work is the fitting — begin it when you are ready.' } if spec[:finale]
      unless restoration_complete?(player)
        done, target = restoration_progress(player)
        return { ok: false, message: "**#{spec[:name]}** isn't finished yet — #{done}/#{target}." }
      end

      step = restoration_step(player)
      player.set_tracker!('vex_restoration_step', step + 1)
      nxt = RESTORATION[step + 1]
      player.set_tracker!('vex_restoration_start', player.progress_value(nxt[:tracker].to_sym)) if nxt && nxt[:tracker]
      player.gain_lp!(spec[:reward])
      player.check_progress!
      { ok: true, message: "**#{spec[:name]}** — done. **+#{spec[:reward]} LP**. Covar looks at the dress " \
                           "like a man reading a letter he's answering. \"Next: **#{RESTORATION[step + 1][:name]}**.\"" }
    end

    DRESS_COUNSEL = {
      'queen' => {
        boss: 'Succubus Queen', flag: 'queen_dress_counsel',
        text: 'You ask, with the court\'s ruin settling around you both, about a dress — Syn\'s first ' \
              'work, decades on one woman, now standing empty on a mannequin. The Succubus Queen goes ' \
              'very still. "I knew her before the temple," she says at last. "Before the ledger, before ' \
              'the marks. She made that dress in a rented room with stolen silk and sang every seam shut ' \
              'because she could not afford thread that would hold." Her smile is the oldest thing you ' \
              'have seen in this tower. "Her first magic was not binding, little tailor\'s courier. It ' \
              'was *forgiving* — seams that let the wearer change. Tell Covar: a seam that forgives can ' \
              'be re-taught any shape at all. Even his. Especially his — the dress always did prefer ' \
              'being looked at, and nobody looks like family."'
      },
      'lich' => {
        boss: 'Lich Lord', flag: 'lich_dress_counsel',
        text: 'You ask the Lich Lord about a dress, and the archive itself seems to lean closer. "Shelf ' \
              'nine," he says, "her first notations. She was seventeen kinds of careless and one kind of ' \
              'genius." A page turns itself somewhere in the stacks. "The early pieces were not bound ' \
              'shut, child. They were *named* shut. Every seam a name, every name a promise the silk ' \
              'agreed to keep. The dress has not forgotten its names — it is waiting to be addressed ' \
              'properly." His voice dries into something almost warm. "Tell my sister\'s little ' \
              'matchmaker: speak to it as she did. By name, and without apology. It will know the ' \
              'pronunciation. It taught *her* the pronunciation."'
      }
    }.freeze

    def dress_counsel_available?(player, encounter_name)
      return false unless vex_exiled?(player)

      spec = DRESS_COUNSEL.values.find { |s| s[:boss] == encounter_name.to_s } or return false
      !player.tracker(spec[:flag]).positive?
    end

    # Floor whose domain lord must appear in person for the current
    # Restore-the-Dress counsel step (Succubus Queen = 10, Lich Lord = 25).
    # While that step is active, relics may not hold that throne.
    DRESS_COUNSEL_FLOORS = {
      'queen_dress_counsel' => 10,
      'lich_dress_counsel' => 25
    }.freeze

    def blocks_relic_for_dress_counsel?(player, floor)
      spec = restoration_current(player)
      return false unless spec && spec[:flag]

      DRESS_COUNSEL_FLOORS[spec[:flag]].to_i == floor.to_i
    end

    def dress_counsel!(player, who)
      spec = DRESS_COUNSEL[who.to_s]
      return { ok: false, message: 'They have nothing to say about any dress.' } unless spec
      return { ok: false, message: 'The dress is already whole again.' } if vex_restored?(player)
      return { ok: false, message: 'You have already had that counsel.' } if player.tracker(spec[:flag]).positive?

      player.set_tracker!(spec[:flag], 1)
      player.check_progress!
      { ok: true, message: spec[:text] }
    end

    def finish_restoration!(player)
      return Engine::SaintQuest.shop_closed_result(player, 'covar') if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)

      spec = restoration_current(player)
      unless spec && spec[:finale] && restoration_complete?(player)
        return { ok: false, message: 'The fitting is not ready. Finish the work first.' }
      end

      player.set_tracker!('vex_restoration_done', 1)
      player.set_tracker!('vex_restoration_step', RESTORATION.size)
      player.gain_lp!(spec[:reward])
      player.add_keepsake!('a spare button off the restored Original')
      player.check_progress!
      { ok: true,
        message: "🪡 **The Fitting.** Covar closes the shop, which he has never once done, and steps behind " \
                 "the bead curtain with the Original in his arms like a bride. Half an hour of muffled " \
                 "swearing, one torn seam forgiven and re-taught, and he comes out wearing Syn's first work " \
                 "— and the dress, given a body that *wants* to be looked at, comes alive on him: seams " \
                 "singing shut in a new key, silk arranging itself around horns and tail and that impossible " \
                 "chest like it had opinions all along and finally a wearer who agrees with them.\n\n" \
                 "That is when the door chime goes, and **Syn** walks in with her ledger — and stops. For " \
                 "three full seconds the tower's most exhausted fairy is wide, wide awake. \"That's—\" she " \
                 "says. \"Oh. Oh, that's *mine*. That's my first—\" She crosses the shop like weather. \"It " \
                 "died. Vex wrote me it had settled on a stand, I mourned it *professionally*—\" Her hands " \
                 "hover, proud, appalled, tender, exactly as they once hovered over it on Vex. \"It hasn't " \
                 "died. It's *better*. The seams forgive more than I ever taught them. Who—\" Then she looks " \
                 "up, properly, at the incubus wearing her first masterpiece like it was cut for him, and her " \
                 "voice goes soft enough to hurt: \"Oh, little brother. Look at you. My first work, on my " \
                 "favourite disaster.\"\n\n" \
                 "\"It's a masterpiece, Syn,\" Covar says, turning once, shameless and radiant, while the " \
                 "dress turns with him like a dance partner. \"It always was. It just needed a body that " \
                 "would show it off properly.\" Syn laughs like she's been caught, kisses his cheek, and " \
                 "buys three things she doesn't need on her way out — family rates, which she refuses.\n\n" \
                 "**+#{spec[:reward]} LP.** The grief tax is lifted: Covar's prices are his own again, and " \
                 "he wears the Original at the counter from now on. Across the tower, in a rundown room " \
                 "with a kettle and strong opinions, Madame Vex has put her sign back up — her fees are " \
                 "doubled now, and she will tell you exactly whose rent is responsible.\n" \
                 "Nerys has set out **Covar's Seam Ripper** on her legendary tab — a living " \
                 "tailor's blade she will sell only to the delver who put the dress on him.\n" \
                 '_Kept, for the shelf: a spare button off the restored Original._' }
    end

    NEGOTIATE_MIN = 40
    REFIT_COST = 75
    WEDGE_COST = 60
    SCHOLAR_WEDGE_COST = 40
    MAX_WEDGES = 3
    REFIT_MULTS = [0.8, 0.85, 0.9, 1.1, 1.15, 1.25].freeze

    module_function

    def resident(id)
      RESIDENTS[id.to_s]
    end

    def topics(id)
      TOPICS[id.to_s] || []
    end

    def met?(player, id)
      player.tracker("resident_met_#{id}").positive?
    end

    def mark_met!(player, id)
      player.set_tracker!("resident_met_#{id}", 1)
      player.set_tracker!('nectar_met', 1) if id.to_s == 'nectar'
    end

    # --- story chains (Berry-quest shape, per-resident trackers) --------

    def chain(id)
      CHAINS[id.to_s]
    end

    def story_step(player, id)
      player.tracker("resident_#{id}_step")
    end

    def story_unlocked?(player, id)
      case id.to_s
      when 'vex', 'nectar' then true
      when 'pip' then player.tracker('pip_note_delivered').positive?
      when 'cartographer' then player.tracker('sketches_bought') >= 5
      when 'alraune'
        met?(player, 'alraune') && Array(player.tracker_hash['bosses_seen']).map(&:to_s).include?('Verdant Dryad')
      when 'covar'
        defined?(Engine::Conversations) && Engine::Conversations.covar_topics_heard(player).size >= 5
      else
        false
      end
    end

    def story_done?(player, id)
      steps = chain(id)
      steps.nil? || story_step(player, id) >= steps.size
    end

    def story_current(player, id)
      return nil unless story_unlocked?(player, id)

      steps = chain(id) or return nil
      steps[story_step(player, id)]
    end

    def followup(id)
      FOLLOWUPS[id.to_s]
    end

    def followup_step(player, id)
      player.tracker("#{id}_frame_step")
    end

    def followup_done?(player, id)
      steps = followup(id)
      steps.nil? || player.tracker("#{id}_frame_done").positive? || followup_step(player, id) >= steps.size
    end

    def followup_available?(player, id)
      followup(id) && story_done?(player, id) && !followup_done?(player, id)
    end

    def followup_current(player, id)
      return nil unless followup_available?(player, id)

      followup(id)[followup_step(player, id)]
    end

    def followup_start(player, id, spec)
      key = "#{id}_frame_start"
      start = player.tracker_hash[key]
      return start.to_i unless start.nil?

      now = followup_step(player, id).zero? ? 0 : player.progress_value(spec[:tracker].to_sym)
      player.set_tracker!(key, now)
      now
    end

    def followup_progress(player, id)
      spec = followup_current(player, id) or return nil
      return [1, 1] if spec[:action] || spec[:choice]

      followup_start(player, id, spec)
      done = player.progress_value(spec[:tracker].to_sym) - followup_start(player, id, spec)
      [[done, 0].max, spec[:target]].min.then { |d| [d, spec[:target]] }
    end

    def followup_complete?(player, id)
      progress = followup_progress(player, id)
      progress && progress[0] >= progress[1]
    end

    def story_start(player, id, spec)
      key = "resident_#{id}_start"
      start = player.tracker_hash[key]
      return start.to_i unless start.nil?

      now = story_step(player, id).zero? ? 0 : player.progress_value(spec[:tracker].to_sym)
      player.set_tracker!(key, now)
      now
    end

    def story_progress(player, id)
      spec = story_current(player, id) or return nil
      return [1, 1] if spec[:action] || spec[:choice]

      story_start(player, id, spec)
      done = player.progress_value(spec[:tracker].to_sym) - story_start(player, id, spec)
      [[done, 0].max, spec[:target]].min.then { |d| [d, spec[:target]] }
    end

    def story_complete?(player, id)
      progress = story_progress(player, id)
      progress && progress[0] >= progress[1]
    end

    # A finished Resident story is once-ever; it leaves a keepsake.
    STORY_KEEPSAKES = {
      'vex' => 'a seam of the Original\'s own thread, freely given',
      'nectar' => 'a hymn sheet from the shrine, amended in Nectar\'s hand',
      'pip' => 'a pressed petal from the Queen\'s unanswered note',
      'cartographer' => 'a torn corner from the blank wing of Fang\'s map',
      'alraune' => 'a dried fruit from the Dryad\'s grove, still sweet',
      'covar' => 'a runaway ring that came home and stayed',
      'nectar_frame' => 'a brass tag from Sister Lacta\'s blessed station'
    }.freeze

    STORY_UNLOCKS = {
      'pip' => 'Deliver Pip\'s signed note first.',
      'cartographer' => 'Buy 5 of the Cartographer\'s sketches first.',
      'alraune' => 'Meet Nerys, then defeat or satisfy the Verdant Dryad.',
      'covar' => 'Hear 5 of Covar\'s conversations first.'
    }.freeze

    def grant_story_keepsake!(player, id)
      keepsake = STORY_KEEPSAKES[id.to_s] or return nil
      return nil if player.keepsakes.include?(keepsake)

      player.add_keepsake!(keepsake)
      keepsake
    end

    # For delvers who finished before the shelf existed.
    def backfill_story_keepsakes!(player)
      STORY_KEEPSAKES.each_key do |id|
        done_key = id.to_s == 'nectar_frame' ? 'nectar_frame_done' : "#{id}_story_done"
        grant_story_keepsake!(player, id) if player.tracker(done_key).positive?
      end
    end

    def advance_story!(player, id, spec)
      step = story_step(player, id)
      player.set_tracker!("resident_#{id}_step", step + 1)
      nxt = chain(id)[step + 1]
      player.set_tracker!("resident_#{id}_start", player.progress_value(nxt[:tracker].to_sym)) if nxt && nxt[:tracker]
      player.gain_lp!(spec[:reward])
      if story_done?(player, id)
        player.set_tracker!("#{id}_story_done", 1)
        player.bump_tracker!('npc_stories_finished')
        grant_story_keepsake!(player, id)
      end
      player.check_progress!
    end

    def claim_story!(player, id)
      shop_id = id.to_s == 'covar' ? 'covar' : id
      return Engine::SaintQuest.shop_closed_result(player, shop_id) if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
      return claim_followup!(player, id) if followup_available?(player, id)

      unless story_unlocked?(player, id)
        return { ok: false, message: STORY_UNLOCKS[id.to_s] || 'That story is not open yet.' }
      end

      spec = story_current(player, id)
      return { ok: false, message: 'That story is finished.' } unless spec
      return { ok: false, message: 'That ending must be chosen, not claimed.' } if spec[:choice]
      unless story_complete?(player, id)
        done, target = story_progress(player, id)
        return { ok: false, message: "**#{spec[:name]}** isn't finished yet — #{done}/#{target}." }
      end

      advance_story!(player, id, spec)
      extra = story_finish_note(player, id)
      { ok: true, message: "**#{spec[:name]}** — done, and witnessed. **+#{spec[:reward]} LP**.#{extra}" }
    end

    def claim_followup!(player, id)
      spec = followup_current(player, id)
      return { ok: false, message: 'That story is finished.' } unless spec
      return { ok: false, message: 'That ending must be chosen, not claimed.' } if spec[:choice]
      unless followup_complete?(player, id)
        done, target = followup_progress(player, id)
        return { ok: false, message: "**#{spec[:name]}** isn't finished yet — #{done}/#{target}." }
      end

      step = followup_step(player, id)
      player.set_tracker!("#{id}_frame_step", step + 1)
      nxt = followup(id)[step + 1]
      player.set_tracker!("#{id}_frame_start", player.progress_value(nxt[:tracker].to_sym)) if nxt && nxt[:tracker]
      player.gain_lp!(spec[:reward])
      extra = ''
      if followup_done?(player, id)
        player.set_tracker!("#{id}_frame_done", 1)
        player.bump_tracker!('npc_stories_finished')
        grant_story_keepsake!(player, "#{id}_frame")
        extra = "\n#{station_blessing_note(player)}"
        extra += "\n_Kept, for the shelf: #{STORY_KEEPSAKES["#{id}_frame"]}._" if STORY_KEEPSAKES["#{id}_frame"]
      end
      player.check_progress!
      { ok: true, message: "**#{spec[:name]}** — done, and witnessed. **+#{spec[:reward]} LP**#{extra}" }
    end

    def choose_ending!(player, id, ending_key)
      shop_id = id.to_s == 'covar' ? 'covar' : id
      return Engine::SaintQuest.shop_closed_result(player, shop_id) if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
      unless story_unlocked?(player, id)
        return { ok: false, message: STORY_UNLOCKS[id.to_s] || 'That story is not open yet.' }
      end

      spec = story_current(player, id)
      ending = ENDINGS.dig(id.to_s, ending_key.to_s)
      return { ok: false, message: 'That ending is not on offer.' } unless spec && spec[:choice] && ending

      player.set_tracker!("#{id}_ending", ending_key.to_s)
      advance_story!(player, id, spec)
      shelf = STORY_KEEPSAKES[id.to_s] ? "\n_Kept, for the shelf: #{STORY_KEEPSAKES[id.to_s]}._" : ''
      name = id.to_s == 'covar' ? 'Covar' : RESIDENTS[id.to_s][:name]
      { ok: true, message: "#{ending[:text]}\n\n**Story finished: #{name}.** **+#{spec[:reward]} LP**.
#{story_finish_note(player, id)}#{shelf}" }
    end

    def story_finish_note(player, id)
      return '' unless story_done?(player, id)

      case id.to_s
      when 'pip'
        player.tracker_hash['pip_ending'].to_s == 'scholar' ?
          "\n_Wedges stay at the scholar price._" :
          "\n_Queen-watching is free twice each floor._"
      when 'cartographer'
        player.tracker_hash['cartographer_ending'].to_s == 'map' ?
          "\n_Each sketch now shows 4 rooms._" :
          "\n_The next sketch survives one descent._"
      when 'alraune'
        player.tracker_hash['alraune_ending'].to_s == 'grove' ?
          "\n_Plant lust lands softer on floors 16–20._" :
          "\n_Nerys's prices climb more slowly on later cycles._"
      when 'covar'
        "\n_One living piece can be torn free for free, once._"
      else
        ''
      end
    end

    def station_blessing_note(player)
      case nectar_ending(player)
      when 'worship'
        '_The station keeps a smaller worship: less lust, more defiance back, and a longer, kinder Milked Dry._'
      when 'plenty'
        '_The station keeps a smaller plenty: more LP, more lust, and a harder Milked Dry._'
      else
        '_The station remembers the shrine._'
      end
    end

    # --- Madame Vex: negotiation and refits ------------------------------

    # Negotiation is the expensive mercy: the piece comes off intact
    # and stays yours, so it always costs more than tearing it free —
    # twice the tear-free price, with a floor. After the restoration
    # Vex works out of her own rundown room, and rent is merciless:
    # her fee doubles, permanently, and she will itemise whose fault
    # that is. While she is exiled the bench is simply closed.
    # --- Madame Vex's outfit counter -------------------------------------
    # Mundane (not living) clothes cut by the tower's own seamstress,
    # sold from beside her bench. Every piece dresses the delver down
    # the tower's favourite road: it raises their appearance — and so
    # their threat — and pays them for submitting in it. The counter is
    # open whenever Vex is receiving. The fuller rack opens after either
    # ending of her story: at once if she keeps the dress, and after the
    # restoration if the dress went to Covar.

    VEX_OUTFITS = [
      { name: 'Ribbon-Bound Harness', slot: 'chest', type: 'armor', cost: 60, tier: :basic,
        description: 'Ribbons where armour ought to be. It holds nothing back and promises everything.',
        stat_modifiers: { 'appearance' => 10, 'satisfy_bonus' => 0.05, 'submit_lp_bonus' => 1, 'lust_mult' => 1.05 } },
      { name: 'Bell Collar of the Willing', slot: 'accessory', type: 'accessory', cost: 45, tier: :basic,
        description: 'A collar with a small, bright bell. Everyone will hear what you are.',
        stat_modifiers: { 'appearance' => 7, 'submission' => 1, 'submit_lp_bonus' => 1 } },
      { name: 'Split-Skirt Silks', slot: 'legs', type: 'armor', cost: 55, tier: :basic,
        description: 'Silk split to the hip on both sides. Walking is a statement; running is a confession.',
        stat_modifiers: { 'appearance' => 10, 'satisfy_bonus' => 0.04, 'submit_lp_bonus' => 1, 'lust_mult' => 1.05 } },
      { name: 'Barefoot Anklets', slot: 'feet', type: 'armor', cost: 35, tier: :basic,
        description: 'Fine chains for bare feet. Shoes are for people with somewhere respectable to be.',
        stat_modifiers: { 'appearance' => 6, 'submit_lp_bonus' => 1, 'explore_lp' => 1 } },
      { name: 'Veil of Display', slot: 'head', type: 'armor', cost: 40, tier: :basic,
        description: 'A veil that covers nothing that matters. It frames; it does not hide.',
        stat_modifiers: { 'appearance' => 7, 'satisfy_bonus' => 0.03, 'victory_lp_bonus' => 1 } },
      { name: "The Devotee's Habit", slot: 'chest', type: 'armor', cost: 110, tier: :restored,
        description: 'Cut like a nun\'s habit by someone who had read the scripture and chosen the other side.',
        stat_modifiers: { 'appearance' => 14, 'satisfy_bonus' => 0.08, 'submit_lp_bonus' => 2,
                          'lust_mult' => 1.10, 'submission' => 1 } },
      { name: 'Gilded Offering Collar', slot: 'accessory', type: 'accessory', cost: 90, tier: :restored,
        description: 'Gold, heavy, and engraved with a price the whole corridor can read.',
        stat_modifiers: { 'appearance' => 11, 'submit_lp_bonus' => 2, 'victory_lp_bonus' => 2 } },
      { name: 'Confession Heels', slot: 'feet', type: 'armor', cost: 70, tier: :restored,
        description: 'Heels tall enough to change your posture and your intentions. Every step announces you.',
        stat_modifiers: { 'appearance' => 10, 'satisfy_bonus' => 0.05, 'submit_lp_bonus' => 2, 'agility' => -1 } },
      { name: 'Crown of Petals and Chains', slot: 'head', type: 'armor', cost: 85, tier: :restored,
        description: 'Flowers threaded through fine chain. A crown for being looked at in.',
        stat_modifiers: { 'appearance' => 11, 'submission' => 1, 'satisfy_bonus' => 0.05, 'victory_lp_bonus' => 1 } },
      { name: "Nurse's Cap", slot: 'head', type: 'armor', cost: 50, tier: :basic,
        description: 'A crisp little cap, starched to within an inch of its life. The uniform does the rest.',
        stat_modifiers: { 'appearance' => 7, 'submit_lp_bonus' => 1 } },
      { name: 'Naughty Nurse Uniform', slot: 'chest', type: 'armor', cost: 85, tier: :basic,
        description: 'White, tight, and hemmed at a length no hospital would survive. Bedside manner sold separately.',
        stat_modifiers: { 'appearance' => 11, 'satisfy_bonus' => 0.05, 'submit_lp_bonus' => 1, 'lust_mult' => 1.05 } },
      { name: "Nurse's Stockings", slot: 'legs', type: 'armor', cost: 55, tier: :basic,
        description: 'White stockings with a red seam up the back. For taking temperatures, among other things.',
        stat_modifiers: { 'appearance' => 8, 'submit_lp_bonus' => 1, 'agility' => 1 } },
      { name: "Maid's Lace Cap", slot: 'head', type: 'armor', cost: 45, tier: :basic,
        description: 'A frilled cap that announces service before you say a word.',
        stat_modifiers: { 'appearance' => 6, 'explore_lp' => 1 } },
      { name: 'Satin Maid Dress', slot: 'chest', type: 'armor', cost: 80, tier: :basic,
        description: 'Black satin, white apron, and a skirt built for bending over in. Dusting not included.',
        stat_modifiers: { 'appearance' => 10, 'victory_lp_bonus' => 1, 'submit_lp_bonus' => 1 } },
      { name: 'Service Heels', slot: 'feet', type: 'armor', cost: 50, tier: :basic,
        description: 'Heels polished to a shine you could check your reflection in. Service with a click.',
        stat_modifiers: { 'appearance' => 7, 'submit_lp_bonus' => 1 } },
      { name: "Fallen Nun's Veil", slot: 'head', type: 'armor', cost: 60, tier: :restored,
        description: 'A veil that has slipped, and keeps slipping. The tower reads devotion as an invitation.',
        stat_modifiers: { 'appearance' => 9, 'satisfy_bonus' => 0.03 } },
      { name: 'Penitent Habit', slot: 'chest', type: 'armor', cost: 95, tier: :restored,
        description: 'A habit cut by a seamstress with no respect whatsoever for the cloth\'s original purpose.',
        stat_modifiers: { 'appearance' => 12, 'satisfy_bonus' => 0.05, 'submit_lp_bonus' => 2, 'lust_mult' => 1.05 } },
      { name: 'Confession Garter', slot: 'legs', type: 'armor', cost: 65, tier: :restored,
        description: 'A garter worn where only confessors and monsters will ever see it. That is the point.',
        stat_modifiers: { 'appearance' => 9, 'submit_lp_bonus' => 1, 'submission' => 1 } },
      { name: 'Velvet Bunny Ears', slot: 'head', type: 'armor', cost: 55, tier: :restored,
        description: 'Tall velvet ears, one flopped. Prey, presented properly.',
        stat_modifiers: { 'appearance' => 8, 'agility' => 1 } },
      { name: 'Velvet Bunny Suit', slot: 'chest', type: 'armor', cost: 90, tier: :restored,
        description: 'Crushed velvet, a bow tie, and a tail placed with intent. The warren approves.',
        stat_modifiers: { 'appearance' => 12, 'satisfy_bonus' => 0.04, 'victory_lp_bonus' => 1 } },
      { name: 'Fishnet Tights', slot: 'legs', type: 'armor', cost: 60, tier: :restored,
        description: 'Fishnets worn over bare skin and under no illusions.',
        stat_modifiers: { 'appearance' => 9, 'submit_lp_bonus' => 1 } },
      # Seasonal racks (halloween, labor_day, …): in-season stock; once earned,
      # pieces stay forever and reclaim free at Vex (defeat/restart safe).
      { name: 'Masquerade Domino', slot: 'head', type: 'armor', cost: 55, tier: :halloween,
        description: 'A black lace half-mask. The temple loves a face that admits it came to play.',
        stat_modifiers: { 'appearance' => 9, 'satisfy_bonus' => 0.03, 'submit_lp_bonus' => 1 } },
      { name: 'Pumpkin-Cut Bodice', slot: 'chest', type: 'armor', cost: 95, tier: :halloween,
        description: 'Orange silk laced obscenely tight, carved like a jack-o\'-lantern\'s grin across the bust.',
        stat_modifiers: { 'appearance' => 13, 'lust_mult' => 1.08, 'submit_lp_bonus' => 2, 'satisfy_bonus' => 0.05 } },
      { name: 'Cobweb Stockings', slot: 'legs', type: 'armor', cost: 65, tier: :halloween,
        description: 'Sheer black webs for thighs. Something always seems to catch in them.',
        stat_modifiers: { 'appearance' => 10, 'agility' => 1, 'submit_lp_bonus' => 1 } },
      # Labor Day — Pip-inspired field kit (delvers only; tower folk stay undressed for this one).
      { name: 'Askew Field Goggles', slot: 'head', type: 'armor', cost: 50, tier: :labor_day,
        description: 'Pip\'s signature goggles, one lens smudged, strap never quite even. You look like you ' \
                     'came to measure hinges — and stayed to be measured.',
        stat_modifiers: { 'appearance' => 8, 'explore_lp' => 1 } },
      { name: "Trapwright's Open Harness", slot: 'chest', type: 'armor', cost: 90, tier: :labor_day,
        description: 'Scavenged straps and sprung-plate panels that cover collarbones, ribs, and back — and ' \
                     'leave both breasts bare, framed like samples for the catalogue.',
        stat_modifiers: { 'appearance' => 12, 'lust_mult' => 1.06, 'submit_lp_bonus' => 1, 'satisfy_bonus' => 0.03 } },
      { name: 'Seatless Tool Chaps', slot: 'legs', type: 'armor', cost: 70, tier: :labor_day,
        description: 'Heavy chaps for thigh and shin, tool loops clinking — and nothing whatsoever over the ' \
                     'ass. Pip swears the airflow helps her think. The traps agree.',
        stat_modifiers: { 'appearance' => 10, 'agility' => 1, 'submit_lp_bonus' => 1 } },
      { name: 'Catalogue Crotch Window', slot: 'groin', type: 'armor', cost: 75, tier: :labor_day,
        description: 'A reinforced ring and short apron that cover hips and nothing that matters. Cock or ' \
                     'cunt sits framed, labeled only by how eager the next plate will be to test it.',
        stat_modifiers: { 'appearance' => 11, 'lust_mult' => 1.08, 'submit_lp_bonus' => 2 } },
      # Thanksgiving — Feast of the Willing harvest rack.
      { name: 'Cornucopia Circlet', slot: 'head', type: 'armor', cost: 55, tier: :thanksgiving,
        description: 'A circlet of gilt horn and silk leaves. It says you came to be served — and to serve.',
        stat_modifiers: { 'appearance' => 9, 'satisfy_bonus' => 0.03, 'explore_lp' => 1 } },
      { name: 'Basting-String Bodice', slot: 'chest', type: 'armor', cost: 95, tier: :thanksgiving,
        description: 'Lace and kitchen twine that frames the chest like a roast worth staring at. Warm butter fantasy.',
        stat_modifiers: { 'appearance' => 13, 'lust_mult' => 1.07, 'submit_lp_bonus' => 2, 'satisfy_bonus' => 0.04 } },
      { name: 'Gravy-Silk Stockings', slot: 'legs', type: 'armor', cost: 65, tier: :thanksgiving,
        description: 'Sheer stockings the colour of good gravy — sticky implication, elegant lie.',
        stat_modifiers: { 'appearance' => 10, 'agility' => 1, 'submit_lp_bonus' => 1 } },
      # Christmas — Yule of Surrender ribbon rack.
      { name: 'Antler Circlet', slot: 'head', type: 'armor', cost: 55, tier: :christmas,
        description: 'Gilt antlers and a velvet bow. You look like you came to be hunted under the tree.',
        stat_modifiers: { 'appearance' => 9, 'satisfy_bonus' => 0.03, 'submit_lp_bonus' => 1 } },
      { name: 'Ribbon-Wrapped Bodice', slot: 'chest', type: 'armor', cost: 95, tier: :christmas,
        description: 'Scarlet ribbon that frames the chest like a gift mid-unwrap. The bow is a suggestion.',
        stat_modifiers: { 'appearance' => 13, 'lust_mult' => 1.08, 'submit_lp_bonus' => 2, 'satisfy_bonus' => 0.05 } },
      { name: 'Mistletoe Stockings', slot: 'legs', type: 'armor', cost: 65, tier: :christmas,
        description: 'Sheer evergreen silk with berry embroidery at the thigh. Standing under anything becomes a dare.',
        stat_modifiers: { 'appearance' => 10, 'agility' => 1, 'submit_lp_bonus' => 1 } },
      # New Year — Midnight Oath glitter rack.
      { name: 'Countdown Tiara', slot: 'head', type: 'armor', cost: 55, tier: :new_year,
        description: 'Glitter and a tiny clock face. You look like a resolution that already failed beautifully.',
        stat_modifiers: { 'appearance' => 9, 'satisfy_bonus' => 0.03, 'explore_lp' => 1 } },
      { name: 'Midnight Lace Bodice', slot: 'chest', type: 'armor', cost: 95, tier: :new_year,
        description: 'Black lace for the last hour of the year — cut to make every toast a confession.',
        stat_modifiers: { 'appearance' => 13, 'lust_mult' => 1.08, 'submit_lp_bonus' => 2, 'satisfy_bonus' => 0.05 } },
      { name: 'Champagne Sheer Hose', slot: 'legs', type: 'armor', cost: 65, tier: :new_year,
        description: 'Hose the colour of good bubbles. Standing for the countdown becomes a pose.',
        stat_modifiers: { 'appearance' => 10, 'agility' => 1, 'submit_lp_bonus' => 1 } },
      # Valentines — Heartstring Claim rose rack.
      { name: 'Rose Circlet', slot: 'head', type: 'armor', cost: 55, tier: :valentines,
        description: 'Fresh roses and a silk bow. You look like you came to be aimed at.',
        stat_modifiers: { 'appearance' => 9, 'satisfy_bonus' => 0.03, 'submit_lp_bonus' => 1 } },
      { name: 'Heart-Cut Bodice', slot: 'chest', type: 'armor', cost: 95, tier: :valentines,
        description: 'Crimson silk cut in a heart over the chest — a target painted as fashion.',
        stat_modifiers: { 'appearance' => 13, 'lust_mult' => 1.1, 'submit_lp_bonus' => 2, 'satisfy_bonus' => 0.05 } },
      { name: 'Arrow-Silk Stockings', slot: 'legs', type: 'armor', cost: 65, tier: :valentines,
        description: 'Sheer rose silk with tiny embroidered arrows climbing the thigh. Standing still becomes a dare.',
        stat_modifiers: { 'appearance' => 10, 'agility' => 1, 'submit_lp_bonus' => 1 } },
      # Mardi Gras — Carnival of Beads mask rack.
      { name: 'Feathered Domino', slot: 'head', type: 'armor', cost: 55, tier: :mardi_gras,
        description: 'A half-mask of gilt and plumes. You look like you came to be thrown beads at — and to catch them.',
        stat_modifiers: { 'appearance' => 9, 'satisfy_bonus' => 0.03, 'submit_lp_bonus' => 1 } },
      { name: 'Bead-Draped Bodice', slot: 'chest', type: 'armor', cost: 95, tier: :mardi_gras,
        description: 'Purple-gold-green silk under a cascade of cheap beads that somehow look expensive on you.',
        stat_modifiers: { 'appearance' => 13, 'lust_mult' => 1.08, 'submit_lp_bonus' => 2, 'satisfy_bonus' => 0.05 } },
      { name: 'Parade Sheer Hose', slot: 'legs', type: 'armor', cost: 65, tier: :mardi_gras,
        description: 'Sheer hose the colour of parade dusk. Standing on a float becomes a pose.',
        stat_modifiers: { 'appearance' => 10, 'agility' => 1, 'submit_lp_bonus' => 1 } },
      # Easter — Hare's Hunt warren rack.
      { name: 'Bunny-Ear Circlet', slot: 'head', type: 'armor', cost: 55, tier: :easter,
        description: 'Soft ears and a silk bow. You look like you came to be hunted in the garden.',
        stat_modifiers: { 'appearance' => 9, 'satisfy_bonus' => 0.03, 'submit_lp_bonus' => 1 } },
      { name: 'Pastel Nest Bodice', slot: 'chest', type: 'armor', cost: 95, tier: :easter,
        description: 'Pastel silk cut to frame the chest like a nest worth filling. Spring fantasy, temple honesty.',
        stat_modifiers: { 'appearance' => 13, 'lust_mult' => 1.08, 'submit_lp_bonus' => 2, 'satisfy_bonus' => 0.05 } },
      { name: 'Spring-Silk Stockings', slot: 'legs', type: 'armor', cost: 65, tier: :easter,
        description: 'Sheer stockings the colour of new leaves — delicate lie, fertile implication.',
        stat_modifiers: { 'appearance' => 10, 'agility' => 1, 'submit_lp_bonus' => 1 } },
      # April Fools — Fool's Trap jester rack.
      { name: 'Askew Jester Cap', slot: 'head', type: 'armor', cost: 55, tier: :april_fools,
        description: 'Bells that never quite hang even. You look like you came to be the joke — and to enjoy it.',
        stat_modifiers: { 'appearance' => 8, 'explore_lp' => 1, 'submit_lp_bonus' => 1 } },
      { name: 'Whoopee Harness', slot: 'chest', type: 'armor', cost: 90, tier: :april_fools,
        description: 'Straps and a cushion panel that sighs when squeezed. Pip swears it is art. The traps agree.',
        stat_modifiers: { 'appearance' => 12, 'lust_mult' => 1.06, 'submit_lp_bonus' => 2, 'satisfy_bonus' => 0.03 } },
      { name: 'Striped Fool Hose', slot: 'legs', type: 'armor', cost: 65, tier: :april_fools,
        description: 'Loud stripes for thighs. Standing still becomes a punchline.',
        stat_modifiers: { 'appearance' => 10, 'agility' => 1, 'submit_lp_bonus' => 1 } },
      # May Day — Maypole Raising ribbon rack.
      { name: 'Flower Crown', slot: 'head', type: 'armor', cost: 55, tier: :may_day,
        description: 'Fresh blooms and a ribbon bow. You look like you came to be crowned — and claimed.',
        stat_modifiers: { 'appearance' => 9, 'satisfy_bonus' => 0.03, 'submit_lp_bonus' => 1 } },
      { name: 'Maypole Ribbon Bodice', slot: 'chest', type: 'armor', cost: 95, tier: :may_day,
        description: 'Streaming ribbons that frame the chest like a pole worth dancing around. Soft bondage fantasy.',
        stat_modifiers: { 'appearance' => 13, 'lust_mult' => 1.08, 'submit_lp_bonus' => 2, 'satisfy_bonus' => 0.05 } },
      { name: 'Petal-Silk Stockings', slot: 'legs', type: 'armor', cost: 65, tier: :may_day,
        description: 'Sheer stockings the colour of crushed petals. Standing still becomes a dance.',
        stat_modifiers: { 'appearance' => 10, 'agility' => 1, 'submit_lp_bonus' => 1 } },
      # Midsummer — Longest Day sun rack.
      { name: 'Sun Halo', slot: 'head', type: 'armor', cost: 55, tier: :midsummer,
        description: 'A thin gold circlet that catches every lamp. You look like you came to be worshipped — and kept.',
        stat_modifiers: { 'appearance' => 9, 'satisfy_bonus' => 0.03, 'submit_lp_bonus' => 1 } },
      { name: 'Honey-Gold Bodice', slot: 'chest', type: 'armor', cost: 95, tier: :midsummer,
        description: 'Sheer gold silk that frames the chest like a fairy ring worth stepping into. Soft midsummer fantasy.',
        stat_modifiers: { 'appearance' => 13, 'lust_mult' => 1.08, 'submit_lp_bonus' => 2, 'satisfy_bonus' => 0.05 } },
      { name: 'Glow-Silk Stockings', slot: 'legs', type: 'armor', cost: 65, tier: :midsummer,
        description: 'Sheer stockings the colour of late sunlight. Standing still becomes golden hour.',
        stat_modifiers: { 'appearance' => 10, 'agility' => 1, 'submit_lp_bonus' => 1 } },
      # Pride — Pride Parade glitter rack.
      { name: 'Rainbow Bandana', slot: 'head', type: 'armor', cost: 55, tier: :pride,
        description: 'Cheap silk in every colour, knotted like a claim. You look like you came to march — and be marched on.',
        stat_modifiers: { 'appearance' => 9, 'satisfy_bonus' => 0.03, 'submit_lp_bonus' => 1 } },
      { name: 'Flag-Draped Bodice', slot: 'chest', type: 'armor', cost: 95, tier: :pride,
        description: 'A flag worn as fashion — cut to show what the parade is celebrating. Soft bondage of found-family pride.',
        stat_modifiers: { 'appearance' => 13, 'lust_mult' => 1.08, 'submit_lp_bonus' => 2, 'satisfy_bonus' => 0.05 } },
      { name: 'Glitter Parade Hose', slot: 'legs', type: 'armor', cost: 65, tier: :pride,
        description: 'Sheer hose dusted with edible-looking glitter. Standing on a float becomes a dare.',
        stat_modifiers: { 'appearance' => 10, 'agility' => 1, 'submit_lp_bonus' => 1 } }
    ].freeze

    def vex_outfit_stock(player)
      Engine::Seasons.reconcile_holiday_outfits!(player)
      expanded = vex_expanded_rack?(player)
      earned = Array(player.tracker_hash['holiday_outfits']).map(&:to_s)
      VEX_OUTFITS.select do |spec|
        if Engine::Seasons.seasonal_tier?(spec[:tier])
          # In-season rack, or forever once you've earned that souvenir.
          Engine::Seasons.active?(spec[:tier].to_s) || earned.include?(spec[:name].to_s)
        elsif spec[:tier] == :basic
          true
        else
          expanded
        end
      end
    end

    def sync_vex_outfits!
      VEX_OUTFITS.each do |spec|
        record = ::Equipment.find_or_create(name: spec[:name]) do |e|
          e.type = spec[:type]
          e.slot = spec[:slot]
        end
        record.type = spec[:type]
        record.slot = spec[:slot]
        record.description = spec[:description]
        record.stat_modifiers = spec[:stat_modifiers]
        record.cost = Engine::Tower.price(spec[:cost])
        record.rarity = 3
        record.cursed = false
        record.violation_type = nil
        record.removal_cost = 0
        record.save_changes
      end
    end
    module_function :sync_vex_outfits!

    def vex_outfit_record(spec)
      ::Equipment.where(name: spec[:name], cursed: false).first
    end

    def vex_outfit_price(player, spec)
      # Holiday souvenirs you've already earned are always free to reclaim.
      if Engine::Seasons.seasonal_tier?(spec[:tier]) &&
         Array(player.tracker_hash['holiday_outfits']).map(&:to_s).include?(spec[:name].to_s)
        return 0
      end

      raw = [(Engine::Tower.price(spec[:cost]) * Engine::ThreatCalculator.price_multiplier(player)).round, 1].max
      player.lp_price(raw)
    end

    def buy_vex_outfit!(player, equipment_id)
      return Engine::SaintQuest.shop_closed_result(player, 'vex') if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)

      if vex_exiled?(player)
        return { ok: false,
                 message: 'There is no counter. Vex is exiled, and her rack stands empty under the same ' \
                          'sheet as her bench.' }
      end

      sync_vex_outfits!
      item = ::Equipment[equipment_id.to_i]
      spec = item && VEX_OUTFITS.find { |s| s[:name] == item.name }
      return { ok: false, message: 'Vex does not sell that. Her eyebrow says so.' } unless spec
      unless vex_outfit_stock(player).include?(spec)
        return { ok: false, message: '"Not yet, delver. That rack opens when my story with the Original ' \
                                     'is finished." She does not elaborate. The kettle does, at length.' }
      end
      return { ok: false, message: "You already own **#{item.name}**." } if player.owns_equipment?(item.id)

      price = vex_outfit_price(player, spec)
      if price.positive? && !player.spend_lp!(price, already_priced: true)
        return { ok: false, message: "\"Cash first, poetry later. **#{price} LP**, delver — you have " \
                                     "#{player.lp}.\"" }
      end

      grant = player.grant_equipment!(item, auto_equip: false)
      unless grant[:ok]
        player.refund_lp!(price) if price.positive?
        return grant
      end

      player.bump_tracker!('vex_outfits_bought')
      if price.zero?
        { ok: true,
          message: "Vex hands **#{item.name}** back without looking up from the kettle. " \
                   '"Holiday piece. You earned it — it stays on my rack for you, free, forever. ' \
                   "Don't lose the story.\" _(equip from `e,equipment`.)_" }
      else
        { ok: true,
          message: "Vex fits **#{item.name}** to you with a tailor's hands and a listener's silence. " \
                   "\"There,\" she says at last. \"Now the tower can read you properly.\" " \
                   "_(**#{price} LP** — equip it from `e,equipment`.)_" }
      end
    end

    def resident_intro(id, _player = nil)
      spec = resident(id)
      return nil unless spec

      if id.to_s == 'pip' && Engine::LaborDay.active?
        return Engine::LaborDay.pip_trap_intro
      end

      spec[:intro]
    end

    def negotiate_cost(player, item)
      base = [Engine::Tower.price(NEGOTIATE_MIN), item.removal_cost.to_i * 2].max
      base *= 2 if vex_restored?(player)
      base = (base * 0.75).round if defined?(Engine::Legendaries) && Engine::Legendaries.mantle_listen?(player)
      [base, 1].max
    end

    def negotiate_off!(player, equipment_id)
      return Engine::SaintQuest.shop_closed_result(player, 'vex') if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)

      if vex_exiled?(player)
        return { ok: false,
                 message: 'Vex is not receiving anyone. Covar threw her out of the back room, and her ' \
                          'bench stands empty under a sheet. He might forgive the situation — for a ' \
                          'certain value of *help him fix the dress*.' }
      end

      item = player.equipped_mimics.find { |i| i.id == equipment_id.to_i }
      return { ok: false, message: 'That piece is not being worn.' } unless item

      cost = player.lp_price(negotiate_cost(player, item))
      unless player.spend_lp!(cost, already_priced: true)
        return { ok: false, message: "Negotiation costs **#{cost} LP** — you have #{player.lp}." }
      end

      surcharge = vex_restored?(player)
      DB[:player_equipment].where(player_id: player.discord_id, equipment_id: item.id).update(is_equipped: false)
      player.clamp_defiance!
      { ok: true,
        message: "_Vex listens at the seams for a long moment, murmuring. The **#{item.name}** sighs — " \
                 'actually sighs — and lets go of you, intact. It goes back in your pack, negotiated off ' \
                 "for **#{cost} LP** instead of torn free._" \
                 "#{surcharge ? "\n_Her fee is doubled in the new room, and she itemises the reason without being asked: rent, kettle, and one (1) incubus landlord she declines to call a landlord._" : ''}" }
    end

    def refitted_names(player)
      Array(player.tracker_hash['gear_refitted']).map(&:to_s)
    end

    def refit!(player, equipment_id)
      return Engine::SaintQuest.shop_closed_result(player, 'vex') if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)

      if vex_exiled?(player)
        return { ok: false,
                 message: 'There is no bench to refit at. Vex is exiled, and the sheet over her worktable ' \
                          'has not moved in days.' }
      end

      item = player.equipped_mimics.find { |i| i.id == equipment_id.to_i }
      return { ok: false, message: 'That piece is not being worn.' } unless item
      if refitted_names(player).include?(item.name)
        return { ok: false, message: "The **#{item.name}** has already renegotiated once. Pride, again." }
      end
      free_refit = defined?(Engine::LoreLife) && Engine::LoreLife.free_refit?(player)
      refit_price = free_refit ? 0 : player.lp_price(Engine::Tower.price(REFIT_COST))
      unless player.spend_lp!(refit_price, already_priced: true)
        return { ok: false, message: "A refit costs **#{refit_price} LP** — you have #{player.lp}." }
      end
      Engine::LoreLife.consume_free_refit!(player) if free_refit

      mods = player.gear_effects_for(item).transform_keys(&:to_s).dup
      numeric = mods.select { |_, v| v.is_a?(Numeric) }
      return { ok: false, message: "The **#{item.name}** has no temperament Vex can renegotiate." } if numeric.empty?

      key = numeric.keys.sample
      old = numeric[key]
      new_value =
        if key.end_with?('_mult') || %w[damage_reduction healing_mult encounter_rate].include?(key)
          (REFIT_MULTS - [old]).sample
        else
          [[old.to_i + [-2, -1, 1, 2].sample, -3].max, 5].min
        end
      new_value = old + 1 if new_value == old
      mods[key] = new_value

      overrides = player.tracker_hash['gear_refits']
      overrides = overrides.is_a?(Hash) ? overrides.dup : {}
      overrides[item.name] = mods
      player.set_tracker!('gear_refits', overrides)
      player.set_tracker!('gear_refitted', refitted_names(player) + [item.name])
      player.bump_tracker!('vex_refits')
      { ok: true,
        message: "Vex talks the **#{item.name}** around, seam by seam. Its temperament shifts: " \
                 "**#{Engine::FetishEvents.describe_effect(key, old)}** becomes " \
                 "**#{Engine::FetishEvents.describe_effect(key, new_value)}**. _(Refit once; it will not renegotiate again.)_" }
    end

    # --- Pip: Queen-watching, wedges, reviews ----------------------------

    def spotting_price(player)
      return 0 if free_watch_available?(player)

      Engine::Tower.price(player.tracker('traps_triggered') >= 25 ? 20 : 40)
    end

    def free_watch_limit(player)
      return 2 if player.tracker_hash['pip_ending'].to_s == 'frame'
      return 1 if player.tracker('pip_note_delivered').positive?

      0
    end

    def free_watch_used(player)
      return 0 unless player.tracker_hash['pip_watch_stamp'].to_s == shrine_stamp(player)

      player.tracker('pip_watch_used')
    end

    def free_watch_available?(player)
      free_watch_used(player) < free_watch_limit(player)
    end

    def wedge_cost(player)
      scholar = player.tracker('traps_triggered') >= 10 || player.tracker_hash['pip_ending'].to_s == 'scholar'
      scholar ? SCHOLAR_WEDGE_COST : WEDGE_COST
    end

    def buy_spotting!(player)
      return Engine::SaintQuest.shop_closed_result(player, 'pip') if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
      return { ok: false, message: 'Pip is already Queen-watching for you — the next trap will be spotted.' } if player.tracker('pip_spotting').positive?

      price = player.lp_price(spotting_price(player))
      if price.positive? && !player.spend_lp!(price, already_priced: true)
        return { ok: false, message: "Queen-watching costs **#{price} LP** — you have #{player.lp}." }
      end

      if price.zero?
        player.set_tracker!('pip_watch_stamp', shrine_stamp(player))
        player.set_tracker!('pip_watch_used', free_watch_used(player) + 1)
      end
      player.set_tracker!('pip_spotting', 1)
      fee = price.zero? ? '_Free, for this floor._' : "**(#{price} LP)**"
      { ok: true,
        message: "Pip walks the next stretch with her ear to the floor. \"There. Hear that? The land's " \
                 "dreaming a mechanism.\" _The next trap you meet will be spotted in time._ #{fee}" }
    end

    def buy_wedge!(player)
      return Engine::SaintQuest.shop_closed_result(player, 'pip') if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)

      if player.tracker('traps_triggered') < 10
        return { ok: false, message: 'Pip shakes her head. "Not yet. Get caught ten times so I can study your technique. For science."' }
      end
      if player.tracker('pip_wedges') >= MAX_WEDGES
        return { ok: false, message: "You already carry **#{MAX_WEDGES}** of Pip's wedges. Jam something first." }
      end
      wedge_price = player.lp_price(Engine::Tower.price(wedge_cost(player)))
      return { ok: false, message: "A wedge costs **#{wedge_price} LP** — you have #{player.lp}." } unless player.spend_lp!(wedge_price, already_priced: true)

      player.bump_tracker!('pip_wedges')
      { ok: true,
        message: 'Pip whittles a wedge from sprung plate-scrap and jams it into your palm. "One use. The ' \
                 'land grows around it after. So will you, probably." _Your next sprung trap will be jammed harmless._' }
    end

    PIP_MILESTONES = {
      10 => { label: 'Ten catches',
              text: '"Ten!" Pip counts your bruises like credentials. "You spot the hinge-work yet? No? ' \
                    'Course not. That\'s the Queen — her mechanisms don\'t perform, they *decide*." She ' \
                    'presses a wedge of plate-scrap on you. "Scholar\'s discount applies to my wedges now. ' \
                    'Get caught more. For the catalogue."' },
      25 => { label: 'Twenty-five catches',
              text: '"Twenty-five catches and still walking into them beautifully." Pip adjusts your ' \
                    'posture with a stick. "Your reads are scholar-grade now, so my Queen-watching gets ' \
                    'cheaper — pattern\'s half-memorised." Her voice drops. "One day I\'ll leave a *signed* ' \
                    'note where she\'ll certainly step. One day."' },
      50 => { label: 'Fifty catches',
              text: '"Fifty. Fifty!" Pip is standing on her workbench. "The catalogue is done, the nerve ' \
                    'is gathered—" she produces a note written in handwriting trying very hard to be calm, ' \
                    'signed, for the first time, in full — "and I need a courier she won\'t catch. That\'s ' \
                    'you, scholar. That\'s always been you."' }
    }.freeze

    def pip_beat_available?(player, threshold)
      player.tracker('traps_triggered') >= threshold.to_i
    end

    def read_pip_beat!(player, threshold)
      beat = PIP_MILESTONES[threshold.to_i]
      return { ok: false, message: 'Pip has nothing new for you yet.' } unless beat && pip_beat_available?(player, threshold)

      heard = Array(player.tracker_hash['pip_beats_heard']).map(&:to_i)
      unless heard.include?(threshold.to_i)
        player.set_tracker!('pip_beats_heard', heard + [threshold.to_i])
        player.set_tracker!('pip_milestones_heard', (heard + [threshold.to_i]).size)
      end
      { ok: true, message: "_#{beat[:text]}_" }
    end

    def deliver_pip_note!(player)
      return Engine::SaintQuest.shop_closed_result(player, 'pip') if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
      return { ok: false, message: 'There is no note yet. Fifty catches, scholar.' } unless pip_beat_available?(player, 50)
      return { ok: false, message: 'The note is delivered. Whatever answers, answers to Pip.' } if player.tracker('pip_note_delivered').positive?

      player.set_tracker!('pip_note_delivered', 1)
      player.gain_lp!(120)
      { ok: true,
        message: 'You fold the note into the next sprung plate you find, exactly where a queen would ' \
                 'step. Three rooms later the plate is empty and there are petals on it that were not ' \
                 'there before. Pip, told this, goes very quiet and very pink. "+120 LP. Scholar\'s fee. ' \
                 'Queen-watching is free once a floor now. Don\'t — don\'t make it a thing."' }
    end

    def review_line(player)
      last = player.tracker_hash['last_trap_name'].to_s
      return nil if last.empty? || player.tracker_hash['pip_reviewed'].to_s == last

      "_\"#{last},\" Pip says, the moment you arrive, not looking up. \"Third variation, if it's the " \
      'one I\'m thinking of. The Queen\'s hinge-work. Syn\'s patience. You never stood a chance — and ' \
      'neither would I. That\'s a compliment, scholar."_'
    end

    # --- Sister Nectar: the shrine service --------------------------------

    def shrine_stamp(player)
      "#{player.current_cycle}:#{player.current_floor}"
    end

    def nectar_ending(player)
      player.tracker_hash['nectar_ending'].to_s
    end

    def shrine_visit_limit(player)
      nectar_ending(player) == 'plenty' ? 2 : 1
    end

    def shrine_visits_used(player)
      return 0 unless player.tracker_hash['nectar_stamp'].to_s == shrine_stamp(player)

      [player.tracker('nectar_shrine_visits'), 1].max
    end

    def shrine_rite(player)
      case nectar_ending(player)
      when 'worship'
        { lp_bonus: 0, lust: 15, defiance: 20, floors: 3,
          effects: { 'submission' => 1, 'submit_lp_bonus' => 1, 'lust_resist' => 1 },
          note: 'Worship keeps the pour slow. Less lust, more defiance back, and Milked Dry holds for 3 floors.' }
      when 'plenty'
        { lp_bonus: 10, lust: 35, defiance: 10, floors: 2,
          effects: { 'submission' => 2, 'submit_lp_bonus' => 4 },
          note: 'Plenty pays more and takes more. Milked Dry leans harder into submission, and the shrine allows a second visit this floor.' }
      else
        { lp_bonus: 0, lust: 25, defiance: 10, floors: 2,
          effects: { 'submission' => 1, 'submit_lp_bonus' => 2 },
          note: nil }
      end
    end

    def shrine_visit!(player)
      return Engine::SaintQuest.shop_closed_result(player, 'nectar') if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)

      unless Engine::ContentOptions.enabled?(player, 'lactation')
        return { ok: false, message: 'The shrine stands quiet and dark. (Enable the lactation theme in `/options` to wake it.)' }
      end

      parts = player.body_parts_list.map(&:to_s)
      unless (parts & %w[breasts penis]).any?
        return { ok: false, message: 'Nectar looks you over kindly. "The shrine provides, darling, but it needs something to provide *to* — breasts or a cock. Come back shaped for it."' }
      end
      used = shrine_visits_used(player)
      limit = shrine_visit_limit(player)
      if used >= limit
        line = if limit > 1
                 'Nectar shakes her head, fond. "Twice a floor, darling. Plenty is not the same as endless."'
               else
                 'Nectar shakes her head, fond. "Once a floor, darling. The shrine provides; it does not spoil."'
               end
        return { ok: false, message: line }
      end

      mark_met!(player, 'nectar')
      regular = player.tracker('nectar_milkings') >= 3
      rite = shrine_rite(player)
      player.set_tracker!('nectar_stamp', shrine_stamp(player))
      player.set_tracker!('nectar_shrine_visits', used + 1)
      lp = 15 + player.current_floor.to_i + rite[:lp_bonus]
      player.gain_lp!(lp)
      player.gain_lust!(rite[:lust])
      extra_steady = defined?(Engine::LoreLife) ? Engine::LoreLife.shrine_bonus(player) : 0
      pour = defined?(Engine::Legendaries) ? Engine::Legendaries.shrine_heal_bonus(player) : 0
      player.heal_defiance!(rite[:defiance] + extra_steady + pour)
      floors = rite[:floors] + (defined?(Engine::Legendaries) ? Engine::Legendaries.shrine_floors_bonus(player) : 0)
      Engine::FetishEvents.apply_condition!(
        player,
        { key: 'milked_dry', name: 'Milked Dry', floors: floors, effects: rite[:effects] },
        []
      )
      player.bump_tracker!('being_milked_events')
      player.bump_tracker!('lactation_events')
      player.bump_tracker!('nectar_milkings')
      player.check_progress!
      scene =
        if regular
          "Nectar doesn't bother with the intake questions any more. \"My regular,\" she says, and the " \
          'frame is already warm. The pumps find their rhythm and she keeps one hand resting steady at ' \
          'the small of your back while the shrine takes its tithe of you, unhurried and thorough.'
        else
          'Nectar straps you in herself, adjusting the frame with a keeper\'s fussiness. "Breathe out ' \
          'when it pulls," she instructs, and the cups seal and begin: a slow, rhythmic insistence that ' \
          'works you over until you are drained, flushed, and entirely hers until the humming stops.'
        end
      extra = rite[:note] ? "\n_#{rite[:note]}_" : ''
      steady = extra_steady.positive? ? " · Mira's no left you steadier (**+#{extra_steady}**)" : ''
      { ok: true, message: "#{scene}\n**+#{lp} LP** · Lust **+#{rite[:lust]}** · Defiance **+#{rite[:defiance] + extra_steady}**#{steady} · **Milked Dry** for #{rite[:floors]} floors.#{extra}" }
    end

    # --- The Pale Cartographer: sketches ----------------------------------

    SKETCH_ICONS = { 'monster' => '⚔️', 'trap' => '🪤', 'treasure' => '🧰', 'stairs' => '🪜', 'empty' => '○' }.freeze
    SKETCH_LABELS = { 'monster' => 'teeth', 'trap' => 'a mechanism', 'treasure' => 'a gleam',
                      'stairs' => 'descent', 'empty' => 'quiet' }.freeze

    def sketch_price(player)
      Engine::Tower.price(20 + (3 * player.current_floor.to_i))
    end

    def sketch_rooms(player)
      base = player.tracker_hash['cartographer_ending'].to_s == 'map' ? 4 : 3
      base + (defined?(Engine::Legendaries) ? Engine::Legendaries.sketch_room_bonus(player) : 0)
    end

    def active_sketch(player)
      saved = player.tracker_hash['cartographer_sketch']
      return nil unless saved.is_a?(Hash) && saved['stamp'].to_s == shrine_stamp(player)

      queue = Array(saved['queue']).map(&:to_s)
      queue.empty? ? nil : queue
    end

    def carry_sketch_on_descent!(player)
      knock = player.tracker_hash['cartographer_ending'].to_s == 'knock'
      kept = defined?(Engine::Legendaries) && Engine::Legendaries.keeps_sketch?(player)
      return unless knock || kept

      saved = player.tracker_hash['cartographer_sketch']
      return unless saved.is_a?(Hash)
      return if saved['carried'] && !kept

      queue = Array(saved['queue']).map(&:to_s)
      return if queue.empty?

      player.set_tracker!('cartographer_sketch',
                          { 'stamp' => shrine_stamp(player), 'queue' => queue, 'carried' => true })
    end

    def buy_sketch!(player)
      return Engine::SaintQuest.shop_closed_result(player, 'cartographer') if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)

      price = player.lp_price(sketch_price(player))
      unless player.spend_lp!(price, already_priced: true)
        return { ok: false, message: "A sketch costs **#{price} LP** — you have #{player.lp}." }
      end

      rooms = sketch_rooms(player)
      queue = Engine::Exploration.new(player).projected_pool_kinds(rooms)
      player.set_tracker!('cartographer_sketch', { 'stamp' => shrine_stamp(player), 'queue' => queue })
      player.bump_tracker!('sketches_bought')
      player.check_progress!
      hold = player.tracker_hash['cartographer_ending'].to_s == 'knock' ? 'the next descent can keep it, once' : 'this floor, this cycle'
      { ok: true, queue: queue,
        message: "He draws without looking at the page. \"#{rooms} rooms of lean,\" he says. " \
                 "#{queue.map { |k| SKETCH_LABELS[k] }.join(', then ')}. Exactly.\" " \
                 "_(#{price} LP — the sketch holds for #{hold}.)_" }
    end

    def consume_sketch!(player)
      queue = active_sketch(player) or return nil

      kind = queue.first
      rest = queue.drop(1)
      if rest.empty?
        player.set_tracker!('cartographer_sketch', { 'stamp' => shrine_stamp(player), 'queue' => [] })
      else
        player.set_tracker!('cartographer_sketch', { 'stamp' => shrine_stamp(player), 'queue' => rest })
      end
      kind
    end

    def sketch_strip(player)
      queue = active_sketch(player) or return nil

      "🗺️ _Sketch: #{queue.map { |k| SKETCH_ICONS[k] }.join(' ')}_"
    end

    def rapport_line(player)
      cycles = player.tracker('cycles_completed')
      if cycles >= 5
        '_"Five cycles of margins," he says, and turns a page covered, indefensibly, in sketches of you. ' \
        '"The land dreams you often now. So do I. It is not vanity. It is thoroughness."_'
      elsif cycles >= 3
        '_"You persist," the Cartographer observes, with what might be warmth. "The dreaming has started ' \
        'leaning toward you before I read it. Flattering, or habit. The land does not say."_'
      elsif cycles >= 1
        '_"A returner," he notes, and his pen resumes. "The land dreams returners in longer strokes. ' \
        'Yours, I confess, I have started to recognise."_'
      else
        '_"First cycle," he says, without looking up. "The dreaming is shallow here. Walk. Deepen it. ' \
        'My sketches will thicken as you do."_'
      end
    end

    def wrapped_floor(player)
      ((player.current_floor.to_i - 1) % 35) + 1
    end

    def grove_plant_mult(player, monster_type)
      return 1.0 unless player.tracker_hash['alraune_ending'].to_s == 'grove'
      return 1.0 unless monster_type.to_s == 'plant'
      return 1.0 unless (16..20).cover?(wrapped_floor(player))

      0.75
    end

    def counter_price_mult(player)
      return 1.0 unless player.tracker_hash['alraune_ending'].to_s == 'counter'

      cycle = [player.current_cycle.to_i, 1].max
      off = [0.06 * cycle, 0.30].min
      1.0 - off
    end

    def covar_free_tear?(player)
      player.tracker('covar_story_done').positive? && player.tracker('covar_free_tear_used').zero?
    end

    def station_rite(player)
      return nil unless player.tracker('nectar_frame_done').positive?

      case nectar_ending(player)
      when 'worship'
        { lp_bonus: 0, lust: 15, defiance: 10, floors: 3,
          effects: { 'submission' => 1, 'submit_lp_bonus' => 1, 'lust_resist' => 1 },
          note: 'The blessed station keeps a smaller worship: less lust, more defiance back, and Milked Dry holds for 3 floors.' }
      when 'plenty'
        { lp_bonus: 8, lust: 35, defiance: 0, floors: 2,
          effects: { 'submission' => 2, 'submit_lp_bonus' => 4 },
          note: 'The blessed station keeps a smaller plenty: more LP, more lust, and a harder Milked Dry.' }
      end
    end

    def boss_warning(player)
      wrapped = ((player.current_floor.to_i - 1) % 35) + 1
      nxt = Engine::Tower::BOSS_FLOORS.find { |f| f > wrapped }
      return nil unless nxt && (nxt - wrapped) <= 3 && player.tracker('cycles_completed') >= 5

      "_\"Dictation, gratis,\" the Cartographer says. \"A lord's floor is **#{nxt - wrapped}** room(s) of " \
      'descent above you. She dreams louder than I draw. Go prepared, or go willing."_'
    end
  end
end
