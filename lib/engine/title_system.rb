# frozen_string_literal: true

module Engine
  module TitleSystem
    TITLES = {
      'novice' => {
        name: 'Novice Explorer',
        requirement: { floors_cleared: 3 },
        description: "You've begun your journey into the tower"
      },
      'experienced' => {
        name: 'Dungeon Delver',
        requirement: { floors_cleared: 10 },
        description: "You're growing familiar with the tower's dangers"
      },
      'survivor' => {
        name: 'Tower Survivor',
        requirement: { floors_cleared: 20 },
        description: "You've endured what few can withstand"
      },
      'master' => {
        name: 'Tower Master',
        requirement: { cycles_completed: 1 },
        description: "You've conquered the entire tower and returned victorious"
      },
      'legendary' => {
        name: 'Legendary Hero',
        requirement: { cycles_completed: 3 },
        description: 'Your name is whispered throughout the land as a tower conqueror'
      },
      'mythic' => {
        name: 'Mythic Champion',
        requirement: { cycles_completed: 5 },
        description: "You've achieved what was thought impossible"
      },
      'lustful' => {
        name: 'Lustful',
        requirement: { lp_earned: 500 },
        description: "You've embraced the tower's carnal pleasures"
      },
      'submissive' => {
        name: 'Willing Prey',
        requirement: { submissions: 20 },
        description: "You've learned to find pleasure in submission"
      },
      'cursed' => {
        name: 'Cursed Collector',
        requirement: { curses_acquired: 10 },
        description: 'You wear many curses with pride'
      },
      'rich' => {
        name: 'Treasure Hunter',
        requirement: { treasure_found: 100 },
        description: "You've amassed great wealth in your adventures"
      },

      # Discord support-server perks — granted/revoked by SupportBonuses.sync_titles!
      'support_tag' => {
        name: 'Tagged Devotee',
        support: true,
        hidden: true,
        requirement: {},
        description: 'You wear the support server tag for the tower'
      },
      'support_boost' => {
        name: 'Tower Patron',
        support: true,
        hidden: true,
        requirement: {},
        description: 'You boost the support server that shelters the tower'
      },
      'support_beloved' => {
        name: 'Beloved of the Tower',
        support: true,
        hidden: true,
        requirement: {},
        description: 'You wear the tag and boost — the tower keeps your name warm'
      },

      'beast_breeder' => {
        name: 'Beast Breeder',
        requirement: { beast_submissions: 15 },
        description: "You've willingly offered yourself to beasts many times"
      },
      'demon_consort' => {
        name: 'Demon Consort',
        requirement: { demon_submissions: 15 },
        description: "You've pleased demons enough to earn their favor"
      },
      'slime_vessel' => {
        name: 'Slime Vessel',
        requirement: { slime_submissions: 15 },
        description: 'Your body has become a home for slime creatures'
      },
      'undead_paramour' => {
        name: 'Undead Paramour',
        requirement: { undead_submissions: 15 },
        description: 'Even the dead desire your touch'
      },
      'plant_pollinated' => {
        name: 'Plant Pollinated',
        requirement: { plant_submissions: 15 },
        description: "You've been fertilized by the tower's flora"
      },
      'depraved_one' => {
        name: 'Depraved One',
        requirement: { depraved_tower_clears: 7 },
        description: 'You conquered Eros seven times with every desire laid bare'
      },
      'mimic_seedbed' => {
        name: 'Mimic Seedbed',
        requirement: { mimic_broodmother_cursed: true },
        description: "You defeated or satisfied the Broodmother while fully cursed, earning the mimics' respect"
      },
      'succubus_bane' => {
        name: 'Succubus Bane',
        requirement: { succubus_defeats: 10 },
        description: 'Ten succubi have fallen to you — their sisters whisper your name in fear'
      },
      'succubus_pet' => {
        name: "Succubus's Pet",
        requirement: { succubus_submissions: 8 },
        description: 'Succubi have claimed you as their favourite plaything'
      },
      'incubus_bane' => {
        name: 'Incubus Bane',
        requirement: { incubus_defeats: 10 },
        description: 'Ten incubi have fallen to you — their charm no longer works'
      },
      'incubus_toy' => {
        name: "Incubus's Plaything",
        requirement: { incubus_submissions: 8 },
        description: 'Incubi seek you out, knowing how eagerly you yield'
      },
      'fae_bane' => {
        name: 'Fae Bane',
        requirement: { fae_defeats: 10 },
        description: 'Ten fae have fallen to you — the court has started using your name as a warning'
      },
      'fae_favourite' => {
        name: 'Fae Favourite',
        requirement: { fae_submissions: 15 },
        description: "You've offered yourself to the glamoured court until they started leaving gifts"
      },
      'depth_hunter' => {
        name: 'Depth Hunter',
        requirement: { eldritch_defeats: 10 },
        description: 'Ten lesser eldritch things have fallen to you, and the wrong angles remember'
      },
      'deep_consort' => {
        name: 'Deep Consort',
        requirement: { eldritch_submissions: 15 },
        description: "You've knelt for things that should not have mouths, and they kept you"
      },
      'clown_bane' => {
        name: 'Clown Bane',
        requirement: { clown_defeats: 10 },
        description: 'Ten carnival pests have fallen to you — the calliope plays a little quieter'
      },
      'hard_climber' => {
        name: 'Hard Climber',
        requirement: { hard_mode_cycles: 1 },
        description: 'You cleared the tower with Hard Mode on — caps, cruel fights, and all'
      },
      'what_lingered' => {
        name: 'What Lingered',
        requirement: { lingering_sin_clears: 1 },
        description: 'You beat or satisfied the leftover that still walks the halls after a certain deep errand'
      },
      'downstairs_appointment' => {
        name: 'Downstairs Appointment',
        requirement: { syn_roaming_clears: 1 },
        description: 'Syn came downstairs herself, and you sent her back up spent'
      },
      'the_returned' => {
        name: 'The Returned',
        requirement: { saint_quest_done: true },
        description: 'You finished the hidden Saint story and brought what was drowning back'
      },
      'legendary_shelf' => {
        name: 'Legendary Shelf',
        requirement: { legendary_shelf_complete: true },
        description: 'Every legendary still open to you has passed through your hands'
      },
      'well_taught' => {
        name: 'Well Taught',
        requirement: { trainers_met: 1 },
        description: 'Hibiki and Ruby found you in the halls and offered their training'
      },
      'clicker_trained' => {
        name: 'Clicker-Trained',
        requirement: { trainers_stances: 1 },
        description: 'You paid Hibiki to rewrite your stance, and Ruby held still so you could watch'
      },
      'feathered' => {
        name: 'Feathered',
        requirement: { feather_arrays_survived: 3 },
        description: 'You lasted the Feather Array through to the last turn, more than once'
      },
      'tea_guest' => {
        name: 'Tea Guest',
        requirement: { tea_ceremonies: 3 },
        description: 'You sat for the tower tea until the cup started pouring back'
      },
      'bonded_shape' => {
        name: 'Bonded Shape',
        requirement: { bonds_stage_10: 1 },
        description: 'You wore one form until the bond reached stage 10'
      },
      'weakness_faced' => {
        name: 'Faced the Weakness',
        requirement: { weakness_clears: 1 },
        description: 'You beat or satisfied the monster kind your form fears'
      },
      'week_kept' => {
        name: 'Week Kept',
        requirement: { weekly_goals_cleared: 1 },
        description: 'You were in the tower when a weekly goal was cleared'
      },
      'contract_hand' => {
        name: 'Contract Hand',
        requirement: { climb_contracts_done: 1 },
        description: "You finished one of Berry's climb contracts"
      },
      'practice_hand' => {
        name: 'Practice Hand',
        requirement: { practice_bouts: 1 },
        description: 'You finished a practice bout and left with nothing but the lesson'
      },
      'season_kept' => {
        name: 'Season Kept',
        requirement: { seasons_kept: 1 },
        description: 'You played through a season goal until the tower marked you'
      },
      'bestiary_hand' => {
        name: 'Bestiary Hand',
        requirement: { bestiary_met: 10 },
        description: 'Ten different monsters have a line in your journal'
      },
      'scene_kept' => {
        name: 'Scene Kept',
        requirement: { scenes_pinned: 1 },
        description: 'You pinned a scene to the journal and kept it'
      },
      'camp_begun' => {
        name: 'Camp Begun',
        requirement: { camps_left: 1 },
        description: 'You left the floor-1 camp and started the next climb'
      },
      'five_bonds' => {
        name: 'Five Bonds',
        requirement: { bonds_stage_10: 5 },
        description: 'Five forms stayed with you until the bond reached stage 10'
      },
      'contract_regular' => {
        name: 'Contract Regular',
        requirement: { climb_contracts_done: 10 },
        description: "Berry keeps a pin with your name on it"
      },
      'bestiary_shelf' => {
        name: 'Bestiary Shelf',
        requirement: { bestiary_met: 25 },
        description: 'Twenty-five monsters have a line in your journal'
      },
      'kneeling_clear' => {
        name: 'Kneeling Clear',
        requirement: { kneeling_clears: 1 },
        description: 'You cleared the tower without defeating a monster'
      },
      'open_book_earned' => {
        name: 'The Open Book',
        requirement: { alraune_story_done: 1, kneeling_clears: 1 },
        description: 'You finished The Grove Counter and cleared the tower without defeating a monster'
      },
      'framed_hinge_earned' => {
        name: 'The Framed Hinge',
        requirement: { pip_frame_done: 1, traps_triggered: 100 },
        description: 'You finished Pip\'s Frame and were caught by 100 traps'
      },
      'carried_page_earned' => {
        name: 'The Carried Page',
        requirement: { cartographer_frame_done: 1, sketches_bought: 15 },
        description: 'You finished The Blank Wing and bought 15 sketches'
      },
      'queen_petal_earned' => {
        name: 'The Unanswered Petal',
        requirement: { pip_note_delivered: 1, queen_satisfied: 1, submissions: 40 },
        description: 'You delivered the Queen\'s note, satisfied her, and submitted 40 times'
      },
      'kept_pour_earned' => {
        name: 'The Kept Pour',
        requirement: { nectar_frame_done: 1, nectar_milkings: 25 },
        description: 'You finished Lacta\'s Frame and were milked 25 times'
      },
      'season_fruit_earned' => {
        name: 'The Season Fruit',
        requirement: { grove_ending: 1, dryad_faced: 1 },
        description: 'You chose the grove and faced the Verdant Dryad'
      },
      'corrected_page_earned' => {
        name: 'The Corrected Page',
        requirement: { lich_satisfied: 1, curses_acquired: 15 },
        description: 'You satisfied the Lich Lord and acquired 15 different curses'
      },
      'borrowed_scent_earned' => {
        name: 'The Borrowed Scent',
        requirement: { alpha_satisfied: 1, flees_succeeded: 25 },
        description: 'You satisfied the Alpha Beast and fled 25 fights'
      },
      'warm_chip_earned' => {
        name: 'The Warm Chip',
        requirement: { lore_altar_told: 1, altar_attention: 1, first_altar_faced: 1 },
        description: 'You heard the First Altar story, drew Eros\'s attention, and faced the First Altar Stone'
      },
      'returned_thread_earned' => {
        name: 'The Returned Thread',
        requirement: { eros_faced: 1, cycles_completed: 3 },
        description: 'You faced Eros and finished 3 cycles'
      },
      'steel_clear' => {
        name: 'Steel Clear',
        requirement: { steel_clears: 1 },
        description: 'You cleared the tower without submitting'
      },
      'restless_clear' => {
        name: 'Restless Clear',
        requirement: { restless_clears: 1 },
        description: 'You cleared the tower without resting'
      },
      'human_clear' => {
        name: 'Human Clear',
        requirement: { human_clears: 1 },
        description: 'You cleared the tower in your own skin, with no hybrid form worn'
      },
      'burdened_clear' => {
        name: 'Burdened Clear',
        requirement: { burdened_clears: 1 },
        description: 'You cleared the tower while carrying all 3 burdens'
      },
      'royal_consort' => {
        name: 'Royal Consort',
        requirement: { royal_demons_cleared: 2, succubus_submissions: 3, incubus_submissions: 3 },
        description: 'You have known both the Succubus Queen and the Incubus King — and their kin'
      },

      'pure' => {
        name: 'Pure',
        requirement: { run_floors_cleared: 30, run_submissions: { max: 0 } },
        description: 'Clear 30 floors in a single run without ever submitting'
      },
      'broken' => {
        name: 'Broken',
        requirement: { submissions: 100 },
        description: "You've completely surrendered to your desires"
      },
      'addicted' => {
        name: 'Lust Addict',
        requirement: { lp_earned: 2000, submissions: 50 },
        description: 'You crave the touch of monsters more than anything'
      },
      'pit_survivor' => {
        name: 'Pit Survivor',
        requirement: { tentacle_pit_survived: 5 },
        description: "You've been claimed by the pit and survived"
      },
      'glory_hole_veteran' => {
        name: 'Glory Hole Veteran',
        requirement: { glory_hole_encounters: 20 },
        description: "You've serviced many unseen partners through the wall"
      },
      'trap_springer' => {
        name: 'Trap Expert',
        requirement: { traps_triggered: 50 },
        description: "You've experienced every trap the tower has to offer"
      },
      'berrys_favourite' => {
        name: "Berry's Favourite",
        requirement: { berry_quests_completed: 25 },
        description: "Berry has claimed you as her favourite errand-pet — Syn drew the collar, Berry picked it"
      },
      'fairy_family' => {
        name: 'Fairy Family',
        requirement: { berry_story_step: 5 },
        description: "You secretly planned Syn's surprise vow renewal for Berry, and both fairies declared you family"
      },
      'mimic_favourite' => {
        name: "Mimic's Favourite",
        requirement: { mimic_submissions: 15 },
        description: 'The living furniture of the tower knows your shape by heart'
      },
      'throne_breaker' => {
        name: 'Throne Breaker',
        requirement: { bosses_defeated: 10 },
        description: 'Bosses fall before you with satisfying regularity'
      },
      'boss_pet' => {
        name: "Boss's Pet",
        requirement: { bosses_satisfied: 5 },
        description: 'Five bosses have left your company purring'
      },
      'deep_delver' => {
        name: 'Deep Delver',
        requirement: { highest_floor: 35 },
        description: "You've stood at the very top of the tower"
      },
      'eternal' => {
        name: 'Eternal Delver',
        requirement: { cycles_completed: 8 },
        description: 'Eight towers conquered. The stairs know your step by sound'
      },
      'second_wind' => {
        name: 'Second Wind',
        requirement: { cycles_completed: 2 },
        description: 'You beat the tower, and came back for seconds'
      },
      'tower_regular' => {
        name: 'Tower Regular',
        requirement: { cycles_completed: 4 },
        description: 'Four towers down. The monsters save your usual seat'
      },
      'cycle_adept' => {
        name: 'Cycle Adept',
        requirement: { cycles_completed: 6 },
        description: 'Six towers conquered, and the resets barely slow you anymore'
      },
      'tenfold' => {
        name: 'Tenfold Conqueror',
        requirement: { cycles_completed: 10 },
        description: 'Ten towers. Eros has stopped pretending to be surprised'
      },
      'dozen_delver' => {
        name: 'Twelvefold Delver',
        requirement: { cycles_completed: 12 },
        description: 'A dozen towers lie behind you, and still you descend'
      },
      'cycle_sovereign' => {
        name: 'Sovereign of Cycles',
        requirement: { cycles_completed: 15 },
        description: 'Fifteen towers conquered. The cycle itself bows when you enter'
      },
      'endless_legend' => {
        name: 'Endless Legend',
        requirement: { cycles_completed: 20 },
        description: 'Twenty towers. At this point the ruins are simply your home'
      },
      'silver_delver' => {
        name: 'Twenty-Five Towers',
        requirement: { cycles_completed: 25 },
        description: 'Twenty-five towers conquered. Eros keeps a silver throne warm for you'
      },
      'trap_toy' => {
        name: 'Trap Toy',
        requirement: { traps_triggered: 100 },
        description: "A hundred traps have had their way with you — some even by accident"
      },
      'untouchable' => {
        name: 'Untouchable',
        requirement: { traps_avoided: 50 },
        description: 'Fifty traps snapped shut on empty air behind you'
      },
      'chest_goblin' => {
        name: 'Chest Goblin',
        requirement: { treasure_found: 250 },
        description: 'Two hundred and fifty chests opened. The tower restocks in fear'
      },
      'hoarder' => {
        name: 'Lust Hoarder',
        requirement: { lp_earned: 10_000 },
        description: "You've earned a fortune in desire and spent it all becoming worse"
      },
      'unbroken' => {
        name: 'Unbroken',
        requirement: { climaxes_survived: 50 },
        description: 'Fifty orgasms weathered without surrendering the run'
      },
      'denial_royal' => {
        name: 'Denial Royalty',
        requirement: { denied_climaxes: 50 },
        description: 'Denied fifty times and still begging at the lock'
      },
      'errand_pet' => {
        name: "Berry's Errand Pet",
        requirement: { berry_quests_completed: 50 },
        description: "Fifty of Berry's errands run. She barely lets Syn lend you out anymore"
      },
      'adored' => {
        name: 'Adored',
        requirement: { admirer_kinds: 3 },
        description: 'Three kinds of monster now fight over who adores you most'
      },
      'two_in_one' => {
        name: 'Two-in-One Flesh',
        requirement: { chimera_fused: true },
        description: 'Two hybrid shapes, one body, no regrets'
      },
      'many_shaped' => {
        name: 'Many-Shaped',
        requirement: { forms_unlocked: 10 },
        description: 'Ten hybrid forms sleep in your skin, waiting their turn'
      },
      'every_shape' => {
        name: 'Walking Menagerie',
        requirement: { forms_unlocked: 20 },
        description: 'Twenty forms unlocked — the tower has made a zoo of you'
      },
      'devotee_of_eros' => {
        name: "Eros's Devotee",
        requirement: { eros_attention: 75 },
        description: "The goddess's Attention has rested heavily on you"
      },
      'tower_socialite' => {
        name: 'Tower Socialite',
        requirement: { npc_stories_finished: 5 },
        description: "Five of the tower's residents have shared their whole story with you"
      },
      'burden_bearer' => {
        name: 'Burden Bearer',
        requirement: { burdens_carried: 3 },
        description: 'You carry every burden the cycle offers, and smile about it'
      },
      'living_curator' => {
        name: 'Living Curator',
        requirement: { mimics_removed_count: 15 },
        description: 'Fifteen living pieces have worn you, been torn free, and been catalogued by Covar'
      },
      'living_archivist' => {
        name: 'Living Archivist',
        requirement: { mimics_removed_count: 20 },
        description: 'Twenty living pieces remember your body well enough to find it again'
      },
      'covars_favourite_customer' => {
        name: "Covar's Favourite Customer",
        requirement: { cursed_gear_collection_complete: true },
        description: 'All 24 living pieces have been unlocked at the Cursed Shop — Covar keeps your shelf polished'
      },
      'covars_confidant' => {
        name: "Covar's Confidant",
        requirement: { covar_topics_heard: 8 },
        description: 'You have heard eight of the stories Covar tells across his counter'
      },
      'covars_regular' => {
        name: "Covar's Regular",
        requirement: { covar_trysts: 10 },
        description: 'Ten visits behind the bead curtain — Covar leaves the bed made up for you'
      },

      'original_syn' => {
        name: 'The Original Syn',
        requirement: { is_developer: true },
        description: 'Before the parlour, before the ink — Syn was you first. The fairy is the reflection; you are the source'
      },
      'sin_sculptor' => {
        name: 'Sin Sculptor',
        requirement: { is_developer: true },
        description: 'Shaper of the Endless Ruins — every sin here was carved by your hand'
      },
      'climax_checker' => {
        name: 'Climax Checker',
        requirement: { is_bug_tester: true },
        description: 'Bug tester — you have endured the tower\'s flaws so others can endure its pleasures'
      }
    }.merge(
      {
        'bimbo' => ['Bimbo', :bimbo_transformations, 5, "You've embraced the simple pleasure of being pretty and desirable"],
        'inflated' => ['Living Balloon', :inflation_events, 5, 'Your body has learned to enjoy the pleasure of swelling'],
        'clothing_host' => ['Clothing Host', :living_clothing_acquired, 3, 'You willingly wear things that wear you back'],
        'pet' => ['Good Pet', :petplay_events, 5, "You've found contentment in submission and service to beasts"],
        'rubberized' => ['Rubber Doll', :latex_events, 5, 'Your body is encased in the tight embrace of synthetic pleasure'],
        'broodmother' => ['Broodmother', :oviposition_events, 3, "You've carried the young of creatures within you"],
        'chaste' => ['Chaste Slave', :chastity_events, 5, 'Your pleasure is denied so you may serve others better'],
        'chastity_denied' => ['Eternally Denied', :denied_climaxes, 25, 'Locked away and denied so often that release is only a memory'],
        'empty_head' => ['Empty Head', :mind_control_events, 5, "You've found freedom in giving up your thoughts"],
        'cumslut' => ['Cum Covered', :bukkake_events, 5, 'You wear the essence of many creatures like a badge of honor'],
        'public_display' => ['Public Display', :exhibitionism_events, 5, 'Your body is a gift to be seen by all'],
        'macrophile' => ['Giant', :body_growth_events, 3, "You've experienced the pleasure of growing to immense size"],
        'microphile' => ['Miniature', :body_reduction_events, 3, "You've experienced the pleasure of becoming tiny and vulnerable"],
        'futanari' => ['Complete Being', :futanari_events, 3, "You've experienced the pleasure of having both male and female anatomy"],
        'objectified' => ['Human Furniture', :objectification_events, 3, "You've experienced the pleasure of being used as an object"],
        'gender_fluid' => ['Gender Bender', :gender_bending_events, 3, "You've experienced the pleasure of changing your physical form"],
        'milked' => ['Dairy Cow', :being_milked_events, 3, "You've experienced the pleasure of being milked like livestock"],
        'bred' => ['Mother', :impregnation_events, 3, "You've experienced the pleasure of being bred and carrying offspring"],
        'lactating' => ['Nourishing', :lactation_events, 3, "You've experienced the pleasure of producing milk"],
        'marked' => ['Marked Territory', :watersports_events, 3, "You've experienced the pleasure of being marked"],
        'bound' => ['Tightly Bound', :bondage_events, 3, "You've experienced the pleasure of complete restraint"],
        'disciplined' => ['Punished', :discipline_events, 3, "You've experienced the pleasure of discipline and punishment"],
        'shamed' => ['Public Shame', :humiliation_events, 3, "You've experienced the pleasure of public humiliation"],
        'blank_slate' => ['Blank Slate', :mindbreak_events, 3, "You've experienced the pleasure of having your mind completely broken"],
        'deprived' => ['Sensory Void', :sensory_deprivation_events, 3, "You've experienced the pleasure of sensory deprivation"],
        'owned' => ['Property', :slavery_events, 3, "You've experienced the pleasure of being completely owned"],
        'strapped' => ['Penetrator', :strap_on_events, 3, "You've experienced the pleasure of strap-on play"],
        'cum_covered' => ['Facialized', :facial_events, 3, "You've experienced the pleasure of being covered in essence"],
        'foot_worshipper' => ['Footservant', :foot_fetish_events, 3, "You've experienced the pleasure of worshipping feet"],
        'groupie' => ['Groupie', :group_sex_events, 3, "You've experienced the pleasure of group encounters"],
        'performer' => ['Crowd Pleaser', :public_play_events, 3, "You've experienced the pleasure of public display"],
        'voyeur' => ['Watcher', :voyeurism_events, 3, "You've experienced the pleasure of watching without being seen"],
        'well_fed' => ['Feeder', :weight_gain_events, 3, "You've experienced the pleasure of gaining weight and size"],
        'beastkin' => ['Beastkin', :furry_events, 3, "You've experienced the pleasure of taking on animal traits"],
        'overstimulated' => ['Overstimulated', :overstim_events, 3, 'You have been made to orgasm far past the point of mercy'],
        'giggle_toy' => ['Giggle Toy', :tickling_events, 3, 'You squirm, shriek, and drip under every feather'],
        'sissy' => ['Pretty Sissy', :sissy_events, 3, 'Lace, lipstick, and a perfect curtsy'],
        'corrupted' => ['Corrupted', :corruption_events, 3, 'You drank the taint willingly, again and again'],
        'living_canvas' => ['Living Canvas', :body_writing_events, 3, 'Your skin has been written on by every imp in the tower'],
        'scent_hound' => ['Scent Hound', :musk_events, 3, 'One breath of musk and you are on your knees'],
        'fire_and_ice' => ['Fire & Ice', :temperature_events, 3, 'Frost and warm wax have both had their way with you'],
        'size_queen' => ['Size Queen', :size_events, 3, 'The bigger they are, the better'],
        'cum_drenched' => ['Cum-Drenched', :cum_play_events, 3, 'You have bathed in it, drunk it, and worn it proudly'],
        'degraded' => ['Degraded', :degradation_events, 3, 'You answer to every filthy name they call you'],
        'shapeshifted' => ['Monstrous', :monster_form_events, 3, 'You have worn the bodies of the tower\'s creatures'],
        'head_maid' => ['Head Maid', :maid_events, 3, 'The house has never been served so thoroughly'],
        'show_pony' => ['Show Pony', :pony_events, 3, 'Harnessed, bridled, and ridden'],
        'silenced' => ['Silenced', :gag_events, 3, 'Gagged and hooded, and better for it'],
        'wide_open' => ['Wide Open', :gaping_events, 3, "You've been fisted and left gaping, and loved every inch of it"],
        'carnival_slut' => ['Carnival Slut', :clown_events, 3, 'Pies, balloons, and painted smiles — you kept coming back'],
        'clown_consort' => ['Clown Consort', :clown_submissions, 15, "You've offered yourself to the tower's carnival pests"],
        'open_mouth' => ['Open Mouth', :oral_events, 3, 'Your mouth has learned the tower by taste'],
        'taken' => ['Taken', :vaginal_events, 3, 'You have been opened and used until the halls knew the shape'],
        'slow_press' => ['Slow Press', :anal_events, 3, 'You took the long way in, and asked for more'],
        'handled' => ['Handled', :breast_play_events, 3, 'Hands, mouths, and mills have all had their turn'],
        'knotted' => ['Knotted', :knotting_events, 3, 'You have been tied in place by something that would not pull free'],
        'breathless' => ['Breathless', :breath_play_events, 3, 'The tower has held your breath and given it back smiling'],
        'well_used_toys' => ['Well Used', :toy_events, 3, 'The toy mill knows your measurements now'],
        'sweet_heat' => ['Sweet Heat', :aphrodisiac_events, 3, 'You drank, breathed, or stepped into the heat and stayed'],
        'coiled' => ['Coiled', :tentacle_events, 3, 'Tentacles have found you outside the pit as well'],
        'ridden' => ['Ridden', :possession_events, 3, 'Something else has worn you and liked the fit'],
        'floor_show' => ['Floor Show', :bunny_events, 3, 'Cuffs, tray, and a smile that stayed on after the shift'],
        'swelling' => ['Swelling', :part_growth_events, 3, 'Parts of you have grown past polite, and you kept them'],
        'on_the_brink' => ['On the Brink', :denial_events, 3, 'You have been held at the edge until the edge was the point'],
        'hanger' => ['On the Hanger', :living_clothing_events, 3, 'Clothes that walk have dressed you and refused to come off'],
        # All Hallows' souvenirs — earned only in-season (trackers only bump then), kept forever.
        'masquerade_meat' => ['Masquerade Meat', :halloween_submits, 10,
                              'Ten submissions during All Hallows — the mask never really came off'],
        'sweet_tooth' => ['Sweet Tooth', :halloween_candy_eaten, 8,
                          'You saved the candy and ate it when you wanted — season or not'],
        'door_to_door' => ['Door-to-Door', :trick_or_treat_events, 3,
                           'You knocked. Treats, tricks, and sticky fingers followed'],
        'easily_spooked' => ['Easily Spooked', :halloween_scare_events, 3,
                             'You opted into the fright — and came back for more'],
        # Feast of the Willing souvenirs — earned in-season, kept forever.
        'feast_meat' => ['Feast Meat', :thanksgiving_submits, 10,
                         'Ten submissions during the feast — you were always on the menu'],
        'seconds_please' => ['Seconds, Please', :thanksgiving_leftovers_eaten, 8,
                             'You saved the leftovers and ate them when you wanted — season or not'],
        'place_set' => ['Place Set', :feast_table_events, 3,
                        'You sat. You carved. The temple set a plate with your name on it'],
        'stuffed_silly' => ['Stuffed Silly', :feast_excess_events, 3,
                            'You opted into seconds — and came back softer for more'],
        # Yule / Midnight souvenirs — earned in-season, kept forever.
        'ribbon_meat' => ['Ribbon Meat', :christmas_submits, 10,
                          'Ten submissions during Yule — the bow never really came off'],
        'stocking_stuffer' => ['Stocking Stuffer', :christmas_candy_eaten, 8,
                              'You saved the candy and ate it when you wanted — season or not'],
        'mistletoe_slut' => ['Mistletoe Slut', :mistletoe_events, 3,
                            'You stood under the sprig. Kisses and ribbon followed'],
        'on_the_naughty_list' => ['On the Naughty List', :naughty_list_events, 3,
                                 'You opted into coal and confession — and came back for more'],
        'oathbound_meat' => ['Oathbound Meat', :new_year_submits, 10,
                            'Ten submissions at midnight — the year started on your knees'],
        'bubble_drunk' => ['Bubble-Drunk', :new_year_bubbles_eaten, 8,
                          'You saved the champagne light and drank it when you wanted'],
        'kissed_in' => ['Kissed In', :midnight_events, 3,
                       'You waited for twelve. The temple took its toast'],
        'beautifully_failed' => ['Beautifully Failed', :resolution_events, 3,
                                'You opted into broken vows — and failed them on purpose'],
        # Heartstring Claim souvenirs — earned in-season, kept forever.
        'arrow_meat' => ['Arrow Meat', :valentines_submits, 10,
                         'Ten submissions during Heartstring — the claim never really came off'],
        'sweet_heart' => ['Sweet Heart', :valentines_hearts_eaten, 8,
                          'You saved the chocolate and ate it when you wanted — season or not'],
        'be_mine' => ['Be Mine', :valentine_events, 3,
                      'You knocked. Claims, arrows, and sticky fingers followed'],
        'beautifully_broken' => ['Beautifully Broken', :heartbreak_events, 3,
                                 'You opted into heartbreak — and came back for more'],
        # Carnival of Beads souvenirs — earned in-season, kept forever.
        'bead_meat' => ['Bead Meat', :mardi_gras_submits, 10,
                        'Ten submissions during Carnival — the mask never really came off'],
        'king_cake_crumb' => ['King Cake Crumb', :mardi_gras_cake_eaten, 8,
                             'You saved the cake and ate it when you wanted — season or not'],
        'krewe_favourite' => ['Krewe Favourite', :carnival_events, 3,
                              'You flashed. You sliced. Beads and sugar followed'],
        'float_trash' => ['Float Trash', :parade_filth_events, 3,
                          'You opted into the parade filth — and came back for more'],
        # Hare's Hunt souvenirs — earned in-season, kept forever.
        'hare_meat' => ['Hare Meat', :easter_submits, 10,
                        'Ten submissions during Hare\'s Hunt — the nest never really emptied'],
        'egg_tooth' => ['Egg Tooth', :easter_eggs_eaten, 8,
                        'You saved the chocolate and ate it when you wanted — season or not'],
        'prize_egg' => ['Prize Egg', :easter_hunt_events, 3,
                        'You hunted. You hid. Sticky fingers followed'],
        'spring_seeded' => ['Spring-Seeded', :spring_rut_events, 3,
                            'You opted into the rut — and came back softer for more'],
        # Fool's Trap souvenirs — earned in-season, kept forever.
        'punchline_meat' => ['Punchline Meat', :april_fools_submits, 10,
                             'Ten submissions on April 1 — the joke never really landed without you'],
        'sweet_fool' => ['Sweet Fool', :april_fools_sweets_eaten, 8,
                         'You saved the sweets and ate them when you wanted — season or not'],
        'gotcha' => ['Gotcha', :april_prank_events, 3,
                     'You opened. You crossed. Sticky punchlines followed'],
        'catalogue_fooled' => ['Catalogue-Fooled', :cruel_prank_events, 3,
                               'You opted into Pip\'s meaner bits — and came back for ratings'],
        # Maypole Raising souvenirs — earned in-season, kept forever.
        'ribbon_meat_may' => ['Maypole Meat', :may_day_submits, 10,
                              'Ten submissions during Maypole — the ribbons never really came off'],
        'wine_lipped' => ['Wine-Lipped', :may_day_wine_eaten, 8,
                          'You saved the May wine and drank it when you wanted — season or not'],
        'may_crowned' => ['May-Crowned', :maypole_events, 3,
                          'You danced. You knelt. Petals and ribbons followed'],
        'pretty_bound' => ['Pretty-Bound', :maypole_bind_events, 3,
                           'You opted into the bindings — and came back wound for more'],
        # Longest Day souvenirs — earned in-season, kept forever.
        'solstice_meat' => ['Solstice Meat', :midsummer_submits, 10,
                            'Ten submissions during Longest Day — the gold never really came off'],
        'honey_lipped' => ['Honey-Lipped', :midsummer_honey_eaten, 8,
                           'You saved the sun honey and ate it when you wanted — season or not'],
        'ring_stepped' => ['Ring-Stepped', :midsummer_events, 3,
                           'You circled. You knelt. Golden hour followed'],
        'fairy_taken' => ['Fairy-Taken', :fairy_ring_events, 3,
                          'You opted into the rings — and came back gilded for more'],
        # Pride Parade souvenirs — earned in-season, kept forever.
        'parade_meat' => ['Parade Meat', :pride_submits, 10,
                          'Ten submissions during Pride Parade — the glitter never really came off'],
        'glitter_tongued' => ['Glitter-Tongued', :pride_glitter_eaten, 8,
                              'You saved the foil glitter and ate it when you wanted — season or not'],
        'float_favourite' => ['Float Favourite', :pride_events, 3,
                              'You marched. You toasted. Rainbow foil followed'],
        'afterparty_mess' => ['Afterparty Mess', :pride_excess_events, 3,
                              'You opted into the excess — and came back painted for more']
      }.transform_values do |name, tracker, count, desc|
        { name: name, requirement: { tracker => count }, description: desc }
      end
    ).freeze

    TITLE_PRIORITY = %w[
      original_syn sin_sculptor climax_checker depraved_one silver_delver endless_legend cycle_sovereign tenfold eternal mythic legendary master royal_consort covars_favourite_customer mimic_seedbed
      hard_climber legendary_shelf the_returned downstairs_appointment what_lingered
      support_beloved support_boost support_tag
      survivor experienced novice cursed lustful submissive rich
      broken addicted pure succubus_bane incubus_bane succubus_pet incubus_toy beast_breeder demon_consort
      slime_vessel undead_paramour plant_pollinated pit_survivor glory_hole_veteran trap_springer
      masquerade_meat sweet_tooth door_to_door easily_spooked
      feast_meat seconds_please place_set stuffed_silly
      ribbon_meat stocking_stuffer mistletoe_slut on_the_naughty_list
      oathbound_meat bubble_drunk kissed_in beautifully_failed
      arrow_meat sweet_heart be_mine beautifully_broken
      bead_meat king_cake_crumb krewe_favourite float_trash
      hare_meat egg_tooth prize_egg spring_seeded
      punchline_meat sweet_fool gotcha catalogue_fooled
      ribbon_meat_may wine_lipped may_crowned pretty_bound
      solstice_meat honey_lipped ring_stepped fairy_taken
      parade_meat glitter_tongued float_favourite afterparty_mess
      carnival_slut clown_consort clown_bane
      fae_bane fae_favourite depth_hunter deep_consort
      well_taught clicker_trained feathered tea_guest
      open_mouth taken slow_press handled knotted breathless well_used_toys
      sweet_heat coiled ridden floor_show swelling on_the_brink hanger
    ].freeze

    ACHIEVEMENT_CATEGORIES = {
      'combat' => 'Combat',
      'submission' => 'Submission',
      'exploration' => 'Exploration',
      'cycles' => 'Cycles',
      'events' => 'Events',
      'residents' => 'Residents',
      'curses' => 'Curses',
      'cursed_shop' => 'Cursed Shop',
      'lust' => 'Lust',
      'marks' => 'Marks',
      'fortune' => 'Fortune',
      'kinks' => 'Kinks',
      'forms' => 'Forms',
      'challenges' => 'Challenges'
    }.freeze

    KINK_ACHIEVEMENTS = [
      ['first_bimbo', 'Airheaded', 'Experience your first bimbo transformation', :bimbo_transformations, 1, 15],
      ['inflation_veteran', 'Full of Air', 'Experience inflation 3 times', :inflation_events, 3, 25],
      ['clothing_collector', 'Wardrobe', 'Acquire 3 living clothing items', :living_clothing_acquired, 3, 30],
      ['pet_trained', 'Trained Pet', 'Submit to being a pet 5 times', :petplay_events, 5, 35],
      ['rubber_addict', 'Rubber Addict', 'Experience rubber latex events 5 times', :latex_events, 5, 30],
      ['broodmother', 'Broodmother', 'Experience oviposition 3 times', :oviposition_events, 3, 40],
      ['chastity_veteran', 'Denial Expert', 'Wear chastity 5 times', :chastity_events, 5, 35],
      ['mind_controlled', 'Empty Mind', 'Experience mind control 3 times', :mind_control_events, 3, 30],
      ['bukkake_star', 'Bukkake Star', 'Experience group facial events 3 times', :bukkake_events, 3, 40],
      ['exhibitionist', 'Public Display', 'Expose yourself 5 times', :exhibitionism_events, 5, 30],
      ['body_growth_veteran', 'Growing Pains', 'Experience body growth 3 times', :body_growth_events, 3, 25],
      ['body_reduction_veteran', 'Mini Me', 'Experience body reduction 3 times', :body_reduction_events, 3, 25],
      ['futanari_veteran', 'Complete Being', 'Experience futanari transformation 3 times', :futanari_events, 3, 30],
      ['objectification_veteran', 'Objectified', 'Experience objectification 3 times', :objectification_events, 3, 25],
      ['gender_bending_veteran', 'Shapeshifter', 'Experience gender bending 3 times', :gender_bending_events, 3, 25],
      ['being_milked_veteran', 'Dairy', 'Experience being milked 3 times', :being_milked_events, 3, 25],
      ['impregnation_veteran', 'Breeder', 'Experience impregnation 3 times', :impregnation_events, 3, 30],
      ['lactation_veteran', 'Nourishing', 'Experience lactation 3 times', :lactation_events, 3, 25],
      ['watersports_veteran', 'Marked', 'Experience watersports 3 times', :watersports_events, 3, 25],
      ['bondage_veteran', 'Restrained', 'Experience bondage 3 times', :bondage_events, 3, 25],
      ['discipline_veteran', 'Disciplined', 'Experience discipline 3 times', :discipline_events, 3, 25],
      ['humiliation_veteran', 'Shamed', 'Experience humiliation 3 times', :humiliation_events, 3, 25],
      ['mindbreak_veteran', 'Mindless', 'Experience mindbreak 3 times', :mindbreak_events, 3, 30],
      ['sensory_deprivation_veteran', 'Deprived', 'Experience sensory deprivation 3 times', :sensory_deprivation_events, 3, 25],
      ['slavery_veteran', 'Owned', 'Experience slavery 3 times', :slavery_events, 3, 30],
      ['strap_on_veteran', 'Strapped', 'Experience strap-on encounters 3 times', :strap_on_events, 3, 25],
      ['facial_veteran', 'Facialized', 'Experience facial encounters 3 times', :facial_events, 3, 25],
      ['foot_fetish_veteran', 'Footservant', 'Experience foot worship 3 times', :foot_fetish_events, 3, 25],
      ['group_sex_veteran', 'Groupie', 'Experience group sex 3 times', :group_sex_events, 3, 30],
      ['public_play_veteran', 'Exhibitionist', 'Experience public play 3 times', :public_play_events, 3, 25],
      ['voyeurism_veteran', 'Watcher', 'Experience voyeurism 3 times', :voyeurism_events, 3, 25],
      ['weight_gain_veteran', 'Well Fed', 'Experience weight gain 3 times', :weight_gain_events, 3, 25],
      ['furry_veteran', 'Beastkin', 'Experience furry transformation 3 times', :furry_events, 3, 25],
      ['overstim_veteran', 'Too Much', 'Survive the overstimulation engine 3 times', :overstim_events, 3, 35],
      ['tickling_veteran', 'Ticklish', 'Get tickled senseless 3 times', :tickling_events, 3, 20],
      ['sissy_veteran', 'Pretty in Pink', 'Get dolled up 3 times', :sissy_events, 3, 25],
      ['corruption_veteran', 'Tainted', 'Drink from the corrupting font 3 times', :corruption_events, 3, 30],
      ['body_writing_veteran', 'Labelled', 'Get written on 3 times', :body_writing_events, 3, 20],
      ['musk_veteran', 'Musk-Drunk', 'Roll in a musk den 3 times', :musk_events, 3, 25],
      ['temperature_veteran', 'Hot and Cold', 'Play with ice or wax 3 times', :temperature_events, 3, 20],
      ['size_veteran', 'Stretched', 'Take something huge 3 times', :size_events, 3, 30],
      ['cum_play_veteran', 'Cum Fountain', 'Bathe in or drink from the cum fountain 3 times', :cum_play_events, 3, 25],
      ['degradation_veteran', 'No Pride Left', 'Visit the jeering gallery 3 times', :degradation_events, 3, 25],
      ['monster_form_veteran', 'Becoming', 'Wade into the pool of becoming 3 times', :monster_form_events, 3, 30],
      ['maid_veteran', 'At Your Service', 'Serve the monster manor 3 times', :maid_events, 3, 25],
      ['pony_veteran', 'Well Trained', 'Get harnessed in the stables 3 times', :pony_events, 3, 25],
      ['clown_veteran', 'In the Act', 'Survive carnival clownery 3 times', :clown_events, 3, 25],
      ['clown_submit_veteran', 'Honked Into Submission', 'Submit to clowns 10 times', :clown_submissions, 10, 35],
      ['halloween_submit_veteran', 'Masquerade Meat', 'Submit 10 times during All Hallows\' Heat', :halloween_submits, 10, 40],
      ['halloween_candy_veteran', 'Sweet Tooth', 'Eat 8 pieces of Halloween candy', :halloween_candy_eaten, 8, 25],
      ['trick_or_treat_veteran', 'Door-to-Door', 'Finish 3 trick-or-treat All Hallows events', :trick_or_treat_events, 3, 30],
      ['halloween_scare_veteran', 'Easily Spooked', 'Survive 3 Halloween scare rooms', :halloween_scare_events, 3, 30],
      ['thanksgiving_submit_veteran', 'Feast Meat', 'Submit 10 times during Feast of the Willing', :thanksgiving_submits, 10, 40],
      ['thanksgiving_leftovers_veteran', 'Seconds, Please', 'Eat 8 feast leftovers', :thanksgiving_leftovers_eaten, 8, 25],
      ['feast_table_veteran', 'Place Set', 'Finish 3 feast-table Thanksgiving events', :feast_table_events, 3, 30],
      ['feast_excess_veteran', 'Stuffed Silly', 'Survive 3 Feast Excess rooms', :feast_excess_events, 3, 30],
      ['christmas_submit_veteran', 'Ribbon Meat', 'Submit 10 times during Yule of Surrender', :christmas_submits, 10, 40],
      ['christmas_candy_veteran', 'Stocking Stuffer', 'Eat 8 pieces of Stocking Candy', :christmas_candy_eaten, 8, 25],
      ['mistletoe_veteran', 'Mistletoe Slut', 'Finish 3 mistletoe/Yule gift events', :mistletoe_events, 3, 30],
      ['naughty_list_veteran', 'On the Naughty List', 'Survive 3 Naughty List rooms', :naughty_list_events, 3, 30],
      ['new_year_submit_veteran', 'Oathbound Meat', 'Submit 10 times during Midnight Oath', :new_year_submits, 10, 40],
      ['new_year_bubbles_veteran', 'Bubble-Drunk', 'Drink 8 Champagne Bubbles', :new_year_bubbles_eaten, 8, 25],
      ['midnight_veteran', 'Kissed In', 'Finish 3 midnight/New Year events', :midnight_events, 3, 30],
      ['resolution_veteran', 'Beautifully Failed', 'Survive 3 Broken Resolution rooms', :resolution_events, 3, 30],
      ['valentines_submit_veteran', 'Arrow Meat', 'Submit 10 times during Heartstring Claim', :valentines_submits, 10, 40],
      ['valentines_hearts_veteran', 'Sweet Heart', 'Eat 8 Chocolate Hearts', :valentines_hearts_eaten, 8, 25],
      ['valentine_events_veteran', 'Be Mine', 'Finish 3 Valentine / Cupid events', :valentine_events, 3, 30],
      ['heartbreak_veteran', 'Beautifully Broken', 'Survive 3 Heartbreak rooms', :heartbreak_events, 3, 30],
      ['mardi_gras_submit_veteran', 'Bead Meat', 'Submit 10 times during Carnival of Beads', :mardi_gras_submits, 10, 40],
      ['mardi_gras_cake_veteran', 'King Cake Crumb', 'Eat 8 pieces of King Cake', :mardi_gras_cake_eaten, 8, 25],
      ['carnival_events_veteran', 'Krewe Favourite', 'Finish 3 Carnival bead/cake events', :carnival_events, 3, 30],
      ['parade_filth_veteran', 'Float Trash', 'Survive 3 Parade Filth rooms', :parade_filth_events, 3, 30],
      ['easter_submit_veteran', 'Hare Meat', 'Submit 10 times during Hare\'s Hunt', :easter_submits, 10, 40],
      ['easter_eggs_veteran', 'Egg Tooth', 'Eat 8 Chocolate Eggs', :easter_eggs_eaten, 8, 25],
      ['easter_hunt_veteran', 'Prize Egg', 'Finish 3 Easter hunt / warren events', :easter_hunt_events, 3, 30],
      ['spring_rut_veteran', 'Spring-Seeded', 'Survive 3 Spring Rut rooms', :spring_rut_events, 3, 30],
      ['april_fools_submit_veteran', 'Punchline Meat', 'Submit 10 times during Fool\'s Trap', :april_fools_submits, 10, 40],
      ['april_fools_sweets_veteran', 'Sweet Fool', 'Eat 8 Fool\'s Sweets', :april_fools_sweets_eaten, 8, 25],
      ['april_prank_veteran', 'Gotcha', 'Finish 3 April Fool prank events', :april_prank_events, 3, 30],
      ['cruel_prank_veteran', 'Catalogue-Fooled', 'Survive 3 Cruel Prank rooms', :cruel_prank_events, 3, 30],
      ['may_day_submit_veteran', 'Maypole Meat', 'Submit 10 times during Maypole Raising', :may_day_submits, 10, 40],
      ['may_day_wine_veteran', 'Wine-Lipped', 'Drink 8 May Wine', :may_day_wine_eaten, 8, 25],
      ['maypole_events_veteran', 'May-Crowned', 'Finish 3 Maypole dance / crowning events', :maypole_events, 3, 30],
      ['maypole_bind_veteran', 'Pretty-Bound', 'Survive 3 Maypole Binding rooms', :maypole_bind_events, 3, 30],
      ['midsummer_submit_veteran', 'Solstice Meat', 'Submit 10 times during Longest Day', :midsummer_submits, 10, 40],
      ['midsummer_honey_veteran', 'Honey-Lipped', 'Eat 8 Sun Honey', :midsummer_honey_eaten, 8, 25],
      ['midsummer_events_veteran', 'Ring-Stepped', 'Finish 3 Longest Day circle / crowning events', :midsummer_events, 3, 30],
      ['fairy_ring_veteran', 'Fairy-Taken', 'Survive 3 Fairy Ring rooms', :fairy_ring_events, 3, 30],
      ['pride_submit_veteran', 'Parade Meat', 'Submit 10 times during Pride Parade', :pride_submits, 10, 40],
      ['pride_glitter_veteran', 'Glitter-Tongued', 'Eat 8 Pride Glitter', :pride_glitter_eaten, 8, 25],
      ['pride_events_veteran', 'Float Favourite', 'Finish 3 Pride float / toast events', :pride_events, 3, 30],
      ['pride_excess_veteran', 'Afterparty Mess', 'Survive 3 Parade Excess rooms', :pride_excess_events, 3, 30],
      ['gag_veteran', 'Mmmph', 'Wear a gag or hood 3 times', :gag_events, 3, 25],
      ['gaping_veteran', 'Wide Open', 'Experience fisting 3 times', :gaping_events, 3, 30],
      ['oral_veteran', 'Open Mouth', 'Experience oral play 3 times', :oral_events, 3, 25],
      ['vaginal_veteran', 'Taken', 'Experience vaginal play 3 times', :vaginal_events, 3, 25],
      ['anal_veteran', 'Slow Press', 'Experience anal play 3 times', :anal_events, 3, 25],
      ['breast_play_veteran', 'Handled', 'Experience breast play 3 times', :breast_play_events, 3, 25],
      ['knotting_veteran', 'Knotted', 'Experience knotting 3 times', :knotting_events, 3, 30],
      ['breath_play_veteran', 'Breathless', 'Experience breath play 3 times', :breath_play_events, 3, 25],
      ['toy_veteran', 'Well Used', 'Experience toy play 3 times', :toy_events, 3, 25],
      ['aphrodisiac_veteran', 'Sweet Heat', 'Experience aphrodisiacs 3 times', :aphrodisiac_events, 3, 25],
      ['tentacle_veteran', 'Coiled', 'Experience tentacle play 3 times', :tentacle_events, 3, 30],
      ['possession_veteran', 'Ridden', 'Experience possession 3 times', :possession_events, 3, 30],
      ['bunny_veteran', 'Floor Show', 'Serve as a bunny 3 times', :bunny_events, 3, 25],
      ['part_growth_veteran', 'Swelling', 'Experience part growth 3 times', :part_growth_events, 3, 25],
      ['denial_veteran', 'On the Brink', 'Experience denial play 3 times', :denial_events, 3, 25],
      ['living_clothing_events_veteran', 'On the Hanger', 'Experience living clothing events 3 times', :living_clothing_events, 3, 25],
      ['denied_frustrated', 'Frustrated', 'Have an orgasm denied by chastity 5 times', :denied_climaxes, 5, 20],
      ['denied_desperate', 'Desperate', 'Have an orgasm denied by chastity 10 times', :denied_climaxes, 10, 40],
      ['denied_broken', 'Broken by Denial', 'Have an orgasm denied by chastity 25 times', :denied_climaxes, 25, 80],
    ].map do |id, name, desc, tracker, count, lp|
      { id: id, category: 'kinks', name: name, description: desc, requirement: { tracker => count }, reward: { lp: lp } }
    end.freeze

    ACHIEVEMENTS = [
      { id: 'first_kill', category: 'combat', name: 'First Blood', description: 'Defeat your first monster',
        requirement: { monsters_killed: 1 }, reward: { lp: 10 } },
      { id: 'slayer', category: 'combat', name: 'Monster Slayer', description: 'Defeat 50 monsters',
        requirement: { monsters_killed: 50 }, reward: { lp: 50 } },
      { id: 'champion', category: 'combat', name: 'Tower Champion', description: 'Defeat 200 monsters',
        requirement: { monsters_killed: 200 }, reward: { lp: 150 } },
      { id: 'elite_hunter', category: 'combat', name: 'Elite Hunter', description: 'Defeat 10 elite monsters',
        requirement: { elites_defeated: 10 }, reward: { lp: 60 } },
      { id: 'elite_pleaser', category: 'submission', name: 'Elite Pleaser', description: 'Satisfy 10 elite monsters',
        requirement: { elites_satisfied: 10 }, reward: { lp: 60 } },
      { id: 'chest_resister', category: 'exploration', name: 'Iron Will', description: 'Walk away from 25 treasure chests',
        requirement: { chests_ignored: 25 }, reward: { lp: 40 } },
      { id: 'inked', category: 'marks', name: 'Inked', description: "Wear 3 marks from Syn's bench at Syn & Berry's",
        requirement: { marks_owned: 3 }, reward: { lp: 40 } },
      { id: 'berry_favourite', category: 'residents', name: "Berry's Favourite", description: 'Complete 10 of Berry\'s quests',
        requirement: { berry_quests_completed: 10 }, reward: { lp: 100 } },
      { id: 'vex_story', category: 'residents', name: "The Original's Confidante", description: "See Madame Vex's story through to its choice",
        requirement: { vex_story_done: 1 }, reward: { lp: 150 } },
      { id: 'vex_refits', category: 'residents', name: 'New Temperaments', description: 'Have Madame Vex refit 5 living pieces',
        requirement: { vex_refits: 5 }, reward: { lp: 100 } },
      { id: 'pip_milestones', category: 'residents', name: "The Queen's Courier", description: "Hear all of Pip's trap milestones (10, 25, and 50 catches)",
        requirement: { pip_milestones_heard: 3 }, reward: { lp: 100 } },
      { id: 'nectar_story', category: 'residents', name: "The Shrine's Future", description: "Decide what Sister Nectar's shrine becomes",
        requirement: { nectar_story_done: 1 }, reward: { lp: 150 } },
      { id: 'nectar_regular', category: 'residents', name: 'Shrine Regular', description: 'Be milked with Sister Nectar present 25 times',
        requirement: { nectar_milkings: 25 }, reward: { lp: 120 } },
      { id: 'cartographer_sketches', category: 'residents', name: 'Dream-Reader', description: "Buy 10 of the Pale Cartographer's sketches",
        requirement: { sketches_bought: 10 }, reward: { lp: 100 } },
      { id: 'masterpiece', category: 'marks', name: 'Walking Masterpiece', description: 'Wear 5 marks at once',
        requirement: { marks_owned: 5 }, reward: { lp: 80 } },
      { id: 'first_boss', category: 'combat', name: 'Boss Slayer', description: 'Defeat or satisfy your first boss',
        requirement: { bosses_defeated: 1 }, reward: { lp: 30 } },
      { id: 'all_bosses', category: 'combat', name: 'Boss Conqueror', description: 'Clear all 7 tower bosses',
        requirement: { unique_bosses_defeated: 7 }, reward: { lp: 200 } },
      { id: 'relic_first', category: 'combat', name: 'Empty Throne', description: 'Defeat or satisfy your first relic boss',
        requirement: { relic_bosses_defeated: 1 }, reward: { lp: 50 } },
      { id: 'relic_hunter', category: 'combat', name: 'Relic Hunter', description: 'Clear 5 relic bosses',
        requirement: { relic_bosses_defeated: 5 }, reward: { lp: 150 } },
      { id: 'relic_keeper', category: 'challenges', name: 'Keeper of Relics', description: 'Face 2 different relic bosses',
        requirement: { unique_relic_bosses: 2 }, reward: { lp: 150 } },
      { id: 'succubus_hunter', category: 'combat', name: 'Succubus Hunter', description: 'Defeat 5 succubi',
        requirement: { succubus_defeats: 5 }, reward: { lp: 30 } },
      { id: 'incubus_hunter', category: 'combat', name: 'Incubus Hunter', description: 'Defeat 5 incubi',
        requirement: { incubus_defeats: 5 }, reward: { lp: 30 } },

      { id: 'willing_sub', category: 'submission', name: 'Willing Participant', description: 'Submit to monsters 50 times',
        requirement: { submissions: 50 }, reward: { lp: 75 } },
      { id: 'beast_lover', category: 'submission', name: 'Beast Lover', description: 'Submit to 10 beast-type monsters',
        requirement: { beast_submissions: 10 }, reward: { lp: 30 } },
      { id: 'demon_follower', category: 'submission', name: 'Demon Follower', description: 'Submit to 10 demon-type monsters',
        requirement: { demon_submissions: 10 }, reward: { lp: 35 } },
      { id: 'slime_filled', category: 'submission', name: 'Slime Filled', description: 'Submit to 10 slime-type monsters',
        requirement: { slime_submissions: 10 }, reward: { lp: 25 } },
      { id: 'undead_lover', category: 'submission', name: 'Undead Lover', description: 'Submit to 10 undead-type monsters',
        requirement: { undead_submissions: 10 }, reward: { lp: 30 } },
      { id: 'plant_fertilized', category: 'submission', name: 'Plant Fertilized', description: 'Submit to 10 plant-type monsters',
        requirement: { plant_submissions: 10 }, reward: { lp: 25 } },
      { id: 'succubus_charmed', category: 'submission', name: 'Succubus Charmed', description: 'Submit to 5 succubi',
        requirement: { succubus_submissions: 5 }, reward: { lp: 30 } },
      { id: 'incubus_charmed', category: 'submission', name: 'Incubus Charmed', description: 'Submit to 5 incubi',
        requirement: { incubus_submissions: 5 }, reward: { lp: 30 } },
      { id: 'monster_friend', category: 'submission', name: 'Monster Friend',
        description: 'Submit 50+ times, at least 1.5× as often as you defeat monsters',
        requirement: { submissions: 50, submission_to_defeat_ratio: 1.5 }, reward: { lp: 60 } },
      { id: 'boss_satisfier', category: 'submission', name: 'Throne Warmer', description: 'Satisfy 3 bosses through submission',
        requirement: { bosses_satisfied: 3 }, reward: { lp: 75 } },

      { id: 'survivor', category: 'exploration', name: 'True Survivor', description: 'Reach floor 20',
        requirement: { highest_floor: 20 }, reward: { lp: 100 } },
      { id: 'master', category: 'cycles', name: 'Tower Master', description: 'Complete a full cycle',
        requirement: { cycles_completed: 1 }, reward: { lp: 300 } },
      { id: 'trap_expert', category: 'exploration', name: 'Trap Expert', description: 'Trigger 25 traps',
        requirement: { traps_triggered: 25 }, reward: { lp: 35 } },
      { id: 'nimble', category: 'exploration', name: 'Light on Your Feet', description: 'Sidestep 10 traps with your agility',
        requirement: { traps_avoided: 10 }, reward: { lp: 30 } },

      { id: 'curse_collector', category: 'curses', name: 'Curse Collector', description: 'Acquire 5 different curses',
        requirement: { curses_acquired: 5 }, reward: { lp: 25 } },
      { id: 'curse_addict', category: 'curses', name: 'Curse Addict', description: 'Have 10 curses active simultaneously',
        requirement: { max_curses_simultaneous: 10 }, reward: { lp: 80 } },
      { id: 'mimic_tamer', category: 'cursed_shop', name: 'Mimic Tamer', description: 'Tear free 3 different living items',
        requirement: { mimics_removed_count: 3 }, reward: { lp: 40 } },

      { id: 'lust_monger', category: 'fortune', name: 'Lust Monger', description: 'Earn 1000 LP total',
        requirement: { lp_earned: 1000 }, reward: { lp: 100 } },
      { id: 'survival_expert', category: 'lust', name: 'Survival Expert', description: 'Orgasm 20 times without breaking',
        requirement: { climaxes_survived: 20 }, reward: { lp: 100 } },
      { id: 'first_orgasm', category: 'lust', name: 'First Release', description: 'Experience your first orgasm',
        requirement: { total_climaxes: 1 }, reward: { lp: 10 }, hidden: true },
      { id: 'frequent_climax', category: 'lust', name: 'Frequent Flyer', description: 'Orgasm 10 times',
        requirement: { total_climaxes: 10 }, reward: { lp: 25 }, hidden: true },
      { id: 'orgasm_addict', category: 'lust', name: 'Release Addict', description: 'Become addicted to orgasming (10 orgasms in one run)',
        requirement: { climax_addictions: 1 }, reward: { lp: 50 }, hidden: true },
      { id: 'climax_master', category: 'lust', name: 'Orgasm Master', description: 'Orgasm 50 times',
        requirement: { total_climaxes: 50 }, reward: { lp: 100 }, hidden: true },
      { id: 'overwhelming_pleasure', category: 'lust', name: 'Overwhelming Pleasure',
        description: 'Orgasm with lust 15 or more past the limit',
        requirement: { max_climax_overflow: 15 }, reward: { lp: 30 }, hidden: true },
      { id: 'release_denied', category: 'lust', name: 'Denial Tolerant', description: 'Go 3 floors in a row without orgasming',
        requirement: { best_climax_free_floors: 3 }, reward: { lp: 20 }, hidden: true },

      { id: 'pit_veteran', category: 'events', name: 'Pit Veteran', description: 'Survive the tentacle pit 5 times',
        requirement: { tentacle_pit_survived: 5 }, reward: { lp: 50 } },
      { id: 'glory_hole_regular', category: 'events', name: 'Glory Hole Regular', description: 'Use the glory hole 10 times',
        requirement: { glory_hole_encounters: 10 }, reward: { lp: 40 } },
      { id: 'dildo_collector', category: 'events', name: 'Dildo Collector', description: 'Spring the dildo trap 10 times',
        requirement: { dildo_traps_encountered: 10 }, reward: { lp: 30 } },
      { id: 'escape_artist', category: 'events', name: 'Escape Artist', description: 'Wriggle free of 5 multi-turn events early',
        requirement: { events_escaped: 5 }, reward: { lp: 40 } },

      { id: 'mimic_broodmother_cursed', category: 'challenges', name: 'Mimic Seedbed',
        description: 'Defeat or satisfy the Mimic Broodmother while wearing 5 or more cursed items',
        requirement: { mimic_broodmother_cursed: true }, reward: { lp: 500 } },
      { id: 'no_escape', category: 'challenges', name: 'No Escape', description: 'Reach floor 20 in a single run without trying to flee',
        requirement: { current_floor: 20, run_flee_attempts: { max: 0 } }, reward: { lp: 75 } },
      { id: 'kneeling_road', category: 'challenges', name: 'Kneeling Road', description: 'Reach floor 15 without defeating a monster',
        requirement: { current_floor: 15, run_kills: { max: 0 }, run_submissions: 1 }, reward: { lp: 60 } },
      { id: 'steel_road', category: 'challenges', name: 'Steel Road', description: 'Reach floor 15 without submitting',
        requirement: { current_floor: 15, run_submissions: { max: 0 }, run_kills: 1 }, reward: { lp: 60 } },
      { id: 'kneeling_clear', category: 'challenges', name: 'Kneeling Clear', description: 'Clear the tower without defeating a monster',
        requirement: { kneeling_clears: 1 }, reward: { lp: 150 } },
      { id: 'steel_clear', category: 'challenges', name: 'Steel Clear', description: 'Clear the tower without submitting',
        requirement: { steel_clears: 1 }, reward: { lp: 150 } },
      { id: 'restless_clear', category: 'challenges', name: 'Restless Clear', description: 'Clear the tower without resting',
        requirement: { restless_clears: 1 }, reward: { lp: 120 } },
      { id: 'empty_purse', category: 'challenges', name: 'Empty Purse', description: "Clear the tower without buying from Berry",
        requirement: { empty_purse_clears: 1 }, reward: { lp: 100 } },
      { id: 'human_clear', category: 'challenges', name: 'Human Clear', description: 'Clear the tower with no hybrid form worn',
        requirement: { human_clears: 1 }, reward: { lp: 100 } },
      { id: 'one_shape', category: 'challenges', name: 'One Shape', description: 'Clear the tower without changing the form you wore',
        requirement: { unshifted_clears: 1 }, reward: { lp: 80 } },
      { id: 'burdened_clear', category: 'challenges', name: 'Burdened Clear', description: 'Clear the tower while carrying 3 burdens',
        requirement: { burdened_clears: 1 }, reward: { lp: 140 } },
      { id: 'depraved_one', category: 'challenges', name: 'Depraved One',
        description: 'Clear Eros, Goddess of Lust 7 times with every content theme enabled as you face her',
        requirement: { depraved_tower_clears: 7 }, reward: { lp: 1000 } },
      { id: 'royal_court', category: 'challenges', name: 'Royal Court', description: 'Clear both the Succubus Queen and the Incubus King',
        requirement: { royal_demons_cleared: 2 }, reward: { lp: 100 } },

      { id: 'giant_slayer', category: 'combat', name: 'Giant Slayer', description: 'Defeat 500 monsters',
        requirement: { monsters_killed: 500 }, reward: { lp: 250 } },
      { id: 'apex_predator', category: 'combat', name: 'Apex Predator', description: 'Defeat 1,000 monsters',
        requirement: { monsters_killed: 1000 }, reward: { lp: 400 } },
      { id: 'elite_breaker', category: 'combat', name: 'Elite Breaker', description: 'Defeat 25 elite monsters',
        requirement: { elites_defeated: 25 }, reward: { lp: 100 } },
      { id: 'boss_legend', category: 'combat', name: 'Boss Legend', description: 'Defeat 25 bosses',
        requirement: { bosses_defeated: 25 }, reward: { lp: 200 } },
      { id: 'succubus_scourge', category: 'combat', name: 'Succubus Scourge', description: 'Defeat 15 succubi',
        requirement: { succubus_defeats: 15 }, reward: { lp: 60 } },
      { id: 'incubus_scourge', category: 'combat', name: 'Incubus Scourge', description: 'Defeat 15 incubi',
        requirement: { incubus_defeats: 15 }, reward: { lp: 60 } },

      { id: 'elite_masseuse', category: 'submission', name: 'Elite Masseuse', description: 'Satisfy 25 elite monsters',
        requirement: { elites_satisfied: 25 }, reward: { lp: 100 } },
      { id: 'boss_whisperer', category: 'submission', name: 'Boss Whisperer', description: 'Satisfy 10 bosses through submission',
        requirement: { bosses_satisfied: 10 }, reward: { lp: 150 } },
      { id: 'mimic_mattress', category: 'submission', name: 'Mimic Mattress', description: 'Submit to 25 mimic-type monsters',
        requirement: { mimic_submissions: 25 }, reward: { lp: 60 } },
      { id: 'beast_royalty', category: 'submission', name: 'Beast Royalty', description: 'Submit to 30 beast-type monsters',
        requirement: { beast_submissions: 30 }, reward: { lp: 60 } },
      { id: 'demon_devotion', category: 'submission', name: 'Demon Devotion', description: 'Submit to 30 demon-type monsters',
        requirement: { demon_submissions: 30 }, reward: { lp: 70 } },
      { id: 'slime_bath', category: 'submission', name: 'Slime Bath', description: 'Submit to 30 slime-type monsters',
        requirement: { slime_submissions: 30 }, reward: { lp: 50 } },
      { id: 'grave_lover', category: 'submission', name: 'Grave Lover', description: 'Submit to 30 undead-type monsters',
        requirement: { undead_submissions: 30 }, reward: { lp: 60 } },
      { id: 'garden_party', category: 'submission', name: 'Garden Party', description: 'Submit to 30 plant-type monsters',
        requirement: { plant_submissions: 30 }, reward: { lp: 50 } },
      { id: 'total_surrender', category: 'submission', name: 'Total Surrender', description: 'Submit to monsters 250 times',
        requirement: { submissions: 250 }, reward: { lp: 200 } },
      { id: 'monster_magnet', category: 'submission', name: 'Monster Magnet',
        description: 'Submit 100+ times, at least twice as often as you defeat monsters',
        requirement: { submissions: 100, submission_to_defeat_ratio: 2.0 }, reward: { lp: 100 } },

      { id: 'trap_ghost', category: 'exploration', name: 'Trap Ghost', description: 'Sidestep 50 traps with your agility',
        requirement: { traps_avoided: 50 }, reward: { lp: 60 } },
      { id: 'trap_magnet', category: 'exploration', name: 'Trap Magnet', description: 'Trigger 100 traps',
        requirement: { traps_triggered: 100 }, reward: { lp: 75 } },
      { id: 'chest_master', category: 'exploration', name: 'Chest Master', description: 'Open 250 treasure chests',
        requirement: { treasure_found: 250 }, reward: { lp: 100 } },
      { id: 'walked_away_rich', category: 'exploration', name: 'Walked Away Rich', description: 'Walk away from 50 treasure chests',
        requirement: { chests_ignored: 50 }, reward: { lp: 60 } },
      { id: 'cartographer', category: 'exploration', name: 'Tower Cartographer', description: 'Clear 200 floors',
        requirement: { floors_cleared: 200 }, reward: { lp: 150 } },
      { id: 'deep_roots', category: 'exploration', name: 'Deep Roots', description: 'Reach floor 35, the top of the tower',
        requirement: { highest_floor: 35 }, reward: { lp: 150 } },
      { id: 'second_home', category: 'cycles', name: 'Second Home', description: 'Complete 3 full cycles',
        requirement: { cycles_completed: 3 }, reward: { lp: 200 } },
      { id: 'seventh_heaven', category: 'cycles', name: 'Seventh Heaven', description: 'Complete 7 full cycles',
        requirement: { cycles_completed: 7 }, reward: { lp: 400 } },
      { id: 'confidant', category: 'residents', name: 'Tower Confidant', description: "Hear out 3 of the tower's residents",
        requirement: { npc_stories_finished: 3 }, reward: { lp: 100 } },

      { id: 'curse_magnet', category: 'curses', name: 'Curse Magnet', description: 'Acquire 15 different curses',
        requirement: { curses_acquired: 15 }, reward: { lp: 60 } },
      { id: 'curse_connoisseur', category: 'curses', name: 'Curse Connoisseur', description: 'Acquire 25 different curses',
        requirement: { curses_acquired: 25 }, reward: { lp: 120 } },
      { id: 'living_wardrobe', category: 'curses', name: 'Living Wardrobe', description: 'Have 15 curses active simultaneously',
        requirement: { max_curses_simultaneous: 15 }, reward: { lp: 150 } },
      { id: 'mimic_liberator', category: 'cursed_shop', name: 'Mimic Liberator', description: 'Tear free 5 different living items',
        requirement: { mimics_removed_count: 5 }, reward: { lp: 80 } },
      { id: 'mimic_collector', category: 'cursed_shop', name: 'Mimic Collector', description: 'Tear free 10 different living items',
        requirement: { mimics_removed_count: 10 }, reward: { lp: 150 } },

      { id: 'lp_tycoon', category: 'fortune', name: 'Lust Tycoon', description: 'Earn 5,000 LP total',
        requirement: { lp_earned: 5000 }, reward: { lp: 200 } },
      { id: 'lp_legend', category: 'fortune', name: 'Lust Legend', description: 'Earn 25,000 LP total',
        requirement: { lp_earned: 25_000 }, reward: { lp: 500 } },
      { id: 'orgasm_veteran', category: 'lust', name: 'Release Veteran', description: 'Orgasm 100 times',
        requirement: { total_climaxes: 100 }, reward: { lp: 150 }, hidden: true },
      { id: 'orgasm_legend', category: 'lust', name: 'Release Legend', description: 'Orgasm 250 times',
        requirement: { total_climaxes: 250 }, reward: { lp: 300 }, hidden: true },
      { id: 'denied_forever', category: 'kinks', name: 'Denied Forever', description: 'Have an orgasm denied by chastity 50 times',
        requirement: { denied_climaxes: 50 }, reward: { lp: 100 } },
      { id: 'iron_willpower', category: 'lust', name: 'Iron Willpower', description: 'Go 10 floors in a row without orgasming',
        requirement: { best_climax_free_floors: 10 }, reward: { lp: 75 }, hidden: true },
      { id: 'sixth_canvas', category: 'marks', name: 'Sixfold Canvas', description: 'Wear 6 marks at once',
        requirement: { marks_owned: 6 }, reward: { lp: 120 } },

      { id: 'event_veteran', category: 'events', name: 'Event Veteran', description: 'Accept 50 fetish events',
        requirement: { fetish_events_accepted: 50 }, reward: { lp: 75 } },
      { id: 'glory_hole_legend', category: 'events', name: 'Glory Hole Legend', description: 'Use the glory hole 25 times',
        requirement: { glory_hole_encounters: 25 }, reward: { lp: 75 } },
      { id: 'pit_master', category: 'events', name: 'Pit Master', description: 'Survive the tentacle pit 15 times',
        requirement: { tentacle_pit_survived: 15 }, reward: { lp: 100 } },
      { id: 'master_wriggler', category: 'events', name: 'Master Wriggler', description: 'Wriggle free of 15 multi-turn events early',
        requirement: { events_escaped: 15 }, reward: { lp: 75 } },
      { id: 'dildo_diploma', category: 'events', name: 'Dildo Diploma', description: 'Spring the dildo trap 25 times',
        requirement: { dildo_traps_encountered: 25 }, reward: { lp: 60 } },
      { id: 'altar_devotion', category: 'residents', name: 'Altar Devotion', description: "Raise Eros's Attention to 50",
        requirement: { eros_attention: 50 }, reward: { lp: 75 } },

      { id: 'chimera_born', category: 'forms', name: 'Chimera Born', description: 'Fuse two hybrid forms into a chimera',
        requirement: { chimera_fused: true }, reward: { lp: 150 }, hidden: true, retired: true },
      { id: 'bonded_shape', category: 'forms', name: 'Bonded Shape', description: 'Raise one form bond to stage 10',
        requirement: { bonds_stage_10: 1 }, reward: { lp: 120 } },
      { id: 'five_bonds', category: 'forms', name: 'Five Bonds', description: 'Raise 5 form bonds to stage 10',
        requirement: { bonds_stage_10: 5 }, reward: { lp: 250 } },
      { id: 'weakness_faced', category: 'forms', name: 'Faced the Weakness', description: "Defeat or satisfy a monster of your form's weakness",
        requirement: { weakness_clears: 1 }, reward: { lp: 60 } },
      { id: 'weakness_kept', category: 'forms', name: 'Weakness Kept', description: "Satisfy your form's weakness 10 times",
        requirement: { weakness_satisfies: 10 }, reward: { lp: 80 }, hidden: true },
      { id: 'shapeshifter', category: 'forms', name: 'Shapeshifter', description: 'Unlock 10 hybrid forms',
        requirement: { forms_unlocked: 10 }, reward: { lp: 150 } },
      { id: 'menagerie', category: 'forms', name: 'Walking Menagerie', description: 'Unlock 20 hybrid forms',
        requirement: { forms_unlocked: 20 }, reward: { lp: 300 } },
      { id: 'full_menagerie', category: 'forms', name: 'The Whole Zoo', description: 'Unlock all 30 hybrid forms',
        requirement: { forms_unlocked: 30 }, reward: { lp: 500 } },
      { id: 'adored_by_all', category: 'challenges', name: 'Adored By All', description: 'Win admirers of 3 different monster kinds',
        requirement: { admirer_kinds: 3 }, reward: { lp: 150 } },
      { id: 'fully_burdened', category: 'challenges', name: 'Fully Burdened', description: 'Carry all 3 cycle burdens at once',
        requirement: { burdens_carried: 3 }, reward: { lp: 100 } },
      { id: 'burden_gambler', category: 'challenges', name: "Fate's Gambler", description: 'Reroll a cycle burden 5 times in total',
        requirement: { burden_rerolls_total: 5 }, reward: { lp: 75 } },
      { id: 'oathkeeper', category: 'challenges', name: 'Oathkeeper', description: 'Swear 2 oaths at once, beyond your burdens',
        requirement: { oaths_carried: 2 }, reward: { lp: 100 } },
      { id: 'gorgon_diplomat', category: 'challenges', name: 'Serpent Diplomat', description: 'Buy a civilised contest from the Gorgon Matron 3 times',
        requirement: { gorgon_bargains: 3 }, reward: { lp: 60 } },
      { id: 'choir_member', category: 'challenges', name: 'In the Arrangement', description: 'Join the Choir Loft harmony 3 times',
        requirement: { choir_joins: 3 }, reward: { lp: 50 } },
      { id: 'brother_confess', category: 'challenges', name: 'Known to Brother Confess', description: 'Confess 5 times, until the voice gives you his name',
        requirement: { brother_confess: 1 }, reward: { lp: 40 } },
      { id: 'quest_machine', category: 'residents', name: 'Quest Machine', description: "Complete 50 of Berry's quests",
        requirement: { berry_quests_completed: 50 }, reward: { lp: 200 } },
      { id: 'fairy_favoured', category: 'residents', name: 'Fairy Favoured', description: "See Syn's secret through to the second wedding",
        requirement: { berry_story_step: 5 }, reward: { lp: 250 } },

      { id: 'encore', category: 'cycles', name: 'Encore', description: 'Complete 2 full cycles',
        requirement: { cycles_completed: 2 }, reward: { lp: 150 } },
      { id: 'fourth_verse', category: 'cycles', name: 'Fourth Verse', description: 'Complete 4 full cycles',
        requirement: { cycles_completed: 4 }, reward: { lp: 200 } },
      { id: 'fivefold', category: 'cycles', name: 'Fivefold', description: 'Complete 5 full cycles',
        requirement: { cycles_completed: 5 }, reward: { lp: 250 } },
      { id: 'sixth_sense', category: 'cycles', name: 'Sixth Sense', description: 'Complete 6 full cycles',
        requirement: { cycles_completed: 6 }, reward: { lp: 300 } },
      { id: 'eighth_layer', category: 'cycles', name: 'Eighth Layer', description: 'Complete 8 full cycles',
        requirement: { cycles_completed: 8 }, reward: { lp: 400 } },
      { id: 'decade_delver', category: 'cycles', name: 'Decade of Delving', description: 'Complete 10 full cycles',
        requirement: { cycles_completed: 10 }, reward: { lp: 500 } },
      { id: 'twelve_towers', category: 'cycles', name: 'Twelve Towers', description: 'Complete 12 full cycles',
        requirement: { cycles_completed: 12 }, reward: { lp: 600 } },
      { id: 'fifteenfold', category: 'cycles', name: 'Fifteenfold', description: 'Complete 15 full cycles',
        requirement: { cycles_completed: 15 }, reward: { lp: 800 } },
      { id: 'endless_encore', category: 'cycles', name: 'Endless Encore', description: 'Complete 20 full cycles',
        requirement: { cycles_completed: 20 }, reward: { lp: 1000 } },
      { id: 'quarter_century', category: 'cycles', name: 'Quarter Century of Sin', description: 'Complete 25 full cycles',
        requirement: { cycles_completed: 25 }, reward: { lp: 1500 } },

      { id: 'first_elite', category: 'combat', name: 'Elite Encounter', description: 'Defeat your first elite monster',
        requirement: { elites_defeated: 1 }, reward: { lp: 25 } },
      { id: 'monster_menace', category: 'combat', name: 'Monster Menace', description: 'Defeat 750 monsters',
        requirement: { monsters_killed: 750 }, reward: { lp: 300 } },
      { id: 'legendary_slayer', category: 'combat', name: 'Legendary Slayer', description: 'Defeat 2,000 monsters',
        requirement: { monsters_killed: 2000 }, reward: { lp: 750 } },
      { id: 'elite_ender', category: 'combat', name: 'Elite Ender', description: 'Defeat 50 elite monsters',
        requirement: { elites_defeated: 50 }, reward: { lp: 200 } },
      { id: 'boss_executioner', category: 'combat', name: 'Boss Executioner', description: 'Defeat 50 bosses',
        requirement: { bosses_defeated: 50 }, reward: { lp: 400 } },
      { id: 'succubus_nightmare', category: 'combat', name: 'Succubus Nightmare', description: 'Defeat 25 succubi',
        requirement: { succubus_defeats: 25 }, reward: { lp: 120 } },

      { id: 'surrender_artist', category: 'submission', name: 'Surrender Artist', description: 'Submit to monsters 500 times',
        requirement: { submissions: 500 }, reward: { lp: 400 } },
      { id: 'beast_devotion', category: 'submission', name: 'Beast Devotion', description: 'Submit to 50 beast-type monsters',
        requirement: { beast_submissions: 50 }, reward: { lp: 100 } },
      { id: 'demon_royalty', category: 'submission', name: 'Demon Royalty', description: 'Submit to 50 demon-type monsters',
        requirement: { demon_submissions: 50 }, reward: { lp: 120 } },
      { id: 'slime_sovereign', category: 'submission', name: 'Slime Sovereign', description: 'Submit to 50 slime-type monsters',
        requirement: { slime_submissions: 50 }, reward: { lp: 90 } },
      { id: 'grave_devotion', category: 'submission', name: 'Grave Devotion', description: 'Submit to 50 undead-type monsters',
        requirement: { undead_submissions: 50 }, reward: { lp: 100 } },
      { id: 'garden_devotion', category: 'submission', name: 'Garden Devotion', description: 'Submit to 50 plant-type monsters',
        requirement: { plant_submissions: 50 }, reward: { lp: 90 } },
      { id: 'living_mattress', category: 'submission', name: 'Living Mattress', description: 'Submit to 50 mimic-type monsters',
        requirement: { mimic_submissions: 50 }, reward: { lp: 110 } },

      { id: 'hundred_floors', category: 'exploration', name: 'Hundred Floors', description: 'Clear 100 floors',
        requirement: { floors_cleared: 100 }, reward: { lp: 100 } },
      { id: 'thousand_floors', category: 'exploration', name: 'Thousand Floors', description: 'Clear 1,000 floors',
        requirement: { floors_cleared: 1000 }, reward: { lp: 500 } },
      { id: 'treasure_tracker', category: 'exploration', name: 'Treasure Tracker', description: 'Open 100 treasure chests',
        requirement: { treasure_found: 100 }, reward: { lp: 75 } },
      { id: 'trap_survivor', category: 'exploration', name: 'Trap Survivor', description: 'Trigger 50 traps',
        requirement: { traps_triggered: 50 }, reward: { lp: 50 } },
      { id: 'nimble_hands', category: 'exploration', name: 'Nimble Hands', description: 'Sidestep 25 traps with your agility',
        requirement: { traps_avoided: 25 }, reward: { lp: 45 } },
      { id: 'friendly_face', category: 'residents', name: 'Friendly Face', description: "Meet 10 of the tower's residents",
        requirement: { npc_encounters: 10 }, reward: { lp: 50 } },
      { id: 'all_stories', category: 'residents', name: 'Every Story', description: "Hear out all 8 of the tower's residents",
        requirement: { npc_stories_finished: 8 }, reward: { lp: 200 } },

      { id: 'every_brand', category: 'curses', name: 'Every Brand', description: 'Acquire all 30 different curses',
        requirement: { curses_acquired: 30 }, reward: { lp: 300 } },
      { id: 'walking_catastrophe', category: 'curses', name: 'Walking Catastrophe', description: 'Have 20 curses active simultaneously',
        requirement: { max_curses_simultaneous: 20 }, reward: { lp: 250 } },
      { id: 'first_tear', category: 'cursed_shop', name: 'First Tear', description: 'Tear free your first living item',
        requirement: { mimics_removed_count: 1 }, reward: { lp: 20 } },
      { id: 'first_legendary', category: 'cursed_shop', name: 'First Legendary', description: 'Obtain 1 legendary item',
        requirement: { legendaries_obtained: 1 }, reward: { lp: 75 } },
      { id: 'mimic_curator', category: 'cursed_shop', name: 'Mimic Curator',
        description: 'Tear free 15 different living items for Covar to catalogue',
        requirement: { mimics_removed_count: 15 }, reward: { lp: 250 } },
      { id: 'mimic_archivist', category: 'cursed_shop', name: 'Mimic Archivist',
        description: 'Tear free 20 different living items for the Cursed Shop',
        requirement: { mimics_removed_count: 20 }, reward: { lp: 350 } },
      { id: 'complete_living_collection', category: 'cursed_shop', name: 'Every Piece Remembers You',
        description: 'Unlock all 24 different living items at the Cursed Shop',
        requirement: { cursed_gear_collection_complete: true }, reward: { lp: 500 } },
      { id: 'properly_courted', category: 'cursed_shop', name: 'Properly Courted',
        description: 'Hear out 5 of Covar\'s conversations and earn his invitation behind the curtain',
        requirement: { covar_topics_heard: 5 }, reward: { lp: 50 } },
      { id: 'covar_confidant', category: 'cursed_shop', name: 'Shop Confidant',
        description: 'Hear 8 of Covar\'s conversations at the Cursed Shop counter',
        requirement: { covar_topics_heard: 8 }, reward: { lp: 100 } },
      { id: 'behind_the_curtain', category: 'cursed_shop', name: 'Behind the Curtain',
        description: 'Take Covar to bed for the first time',
        requirement: { covar_trysts: 1 }, reward: { lp: 40 } },
      { id: 'covar_counter_regular', category: 'cursed_shop', name: 'Counter Regular',
        description: 'Take Covar to bed 5 times',
        requirement: { covar_trysts: 5 }, reward: { lp: 100 } },
      { id: 'covars_devotion', category: 'cursed_shop', name: "Covar's Devotion",
        description: 'Take Covar to bed 10 times',
        requirement: { covar_trysts: 10 }, reward: { lp: 200 } },

      { id: 'lp_mountain', category: 'fortune', name: 'Lust Mountain', description: 'Earn 10,000 LP total',
        requirement: { lp_earned: 10_000 }, reward: { lp: 300 } },
      { id: 'orgasm_myth', category: 'lust', name: 'Release Myth', description: 'Orgasm 500 times',
        requirement: { total_climaxes: 500 }, reward: { lp: 500 }, hidden: true },
      { id: 'unshakable', category: 'lust', name: 'Unshakable', description: 'Orgasm 100 times without breaking',
        requirement: { climaxes_survived: 100 }, reward: { lp: 200 } },
      { id: 'eternal_denial', category: 'kinks', name: 'Eternal Denial', description: 'Have an orgasm denied by chastity 100 times',
        requirement: { denied_climaxes: 100 }, reward: { lp: 200 } },
      { id: 'monastic', category: 'lust', name: 'Monastic', description: 'Go 20 floors in a row without orgasming',
        requirement: { best_climax_free_floors: 20 }, reward: { lp: 150 }, hidden: true },
      { id: 'overflowing', category: 'lust', name: 'Overflowing', description: 'Orgasm with lust 25 or more past the limit',
        requirement: { max_climax_overflow: 25 }, reward: { lp: 60 }, hidden: true },

{ id: 'kink_explorer', category: 'events', name: 'Kink Explorer', description: 'Accept 25 fetish events',
  requirement: { fetish_events_accepted: 25 }, reward: { lp: 50 } },
{ id: 'kink_connoisseur', category: 'events', name: 'Connoisseur of Sin', description: 'Accept 100 fetish events',
  requirement: { fetish_events_accepted: 100 }, reward: { lp: 150 } },
      { id: 'event_legend', category: 'events', name: 'Event Legend', description: 'Accept 200 fetish events',
        requirement: { fetish_events_accepted: 200 }, reward: { lp: 300 } },
      { id: 'glory_hole_myth', category: 'events', name: 'Glory Hole Myth', description: 'Use the glory hole 40 times',
        requirement: { glory_hole_encounters: 40 }, reward: { lp: 125 } },
      { id: 'pit_royalty', category: 'events', name: 'Pit Royalty', description: 'Survive the tentacle pit 25 times',
        requirement: { tentacle_pit_survived: 25 }, reward: { lp: 200 } },
      { id: 'escape_legend', category: 'events', name: 'Escape Legend', description: 'Wriggle free of 30 multi-turn events early',
        requirement: { events_escaped: 30 }, reward: { lp: 150 } },
      { id: 'noticed_by_eros', category: 'residents', name: 'Noticed', description: "Raise Eros's Attention to 25",
        requirement: { eros_attention: 25 }, reward: { lp: 40 } },

      { id: 'shape_collector', category: 'forms', name: 'Shape Collector', description: 'Unlock 15 hybrid forms',
        requirement: { forms_unlocked: 15 }, reward: { lp: 200 } },
      { id: 'harem_keeper', category: 'challenges', name: 'Adored By Everything', description: 'Win admirers of all 6 monster kinds',
        requirement: { admirer_kinds: 6 }, reward: { lp: 300 } },
      { id: 'quest_legend', category: 'residents', name: 'Quest Legend', description: "Complete 100 of Berry's quests",
        requirement: { berry_quests_completed: 100 }, reward: { lp: 400 } },
      { id: 'depraved_disciple', category: 'challenges', name: 'Depraved Disciple',
        description: 'Clear Eros, Goddess of Lust 3 times with every content theme enabled as you face her',
        requirement: { depraved_tower_clears: 3 }, reward: { lp: 500 } },
      { id: 'purist', category: 'challenges', name: 'Purist', description: 'Earn the Pure title',
        requirement: { pure_title: true }, reward: { lp: 150 } },
      { id: 'boss_magnet', category: 'submission', name: 'Boss Magnet', description: 'Satisfy 25 bosses through submission',
        requirement: { bosses_satisfied: 25 }, reward: { lp: 300 } },

      { id: 'fae_hunter', category: 'combat', name: 'Fae Hunter', description: 'Defeat 5 fae',
        requirement: { fae_defeats: 5 }, reward: { lp: 30 } },
      { id: 'fae_scourge', category: 'combat', name: 'Fae Scourge', description: 'Defeat 15 fae',
        requirement: { fae_defeats: 15 }, reward: { lp: 60 } },
      { id: 'eldritch_hunter', category: 'combat', name: 'Depth Hunter', description: 'Defeat 5 eldritch hallway pests',
        requirement: { eldritch_defeats: 5 }, reward: { lp: 30 } },
      { id: 'eldritch_scourge', category: 'combat', name: 'Depth Scourge', description: 'Defeat 15 eldritch hallway pests',
        requirement: { eldritch_defeats: 15 }, reward: { lp: 60 } },
      { id: 'clown_hunter', category: 'combat', name: 'Clown Hunter', description: 'Defeat 5 clowns',
        requirement: { clown_defeats: 5 }, reward: { lp: 30 } },
      { id: 'clown_scourge', category: 'combat', name: 'Clown Scourge', description: 'Defeat 15 clowns',
        requirement: { clown_defeats: 15 }, reward: { lp: 60 } },

      { id: 'fae_charmed', category: 'submission', name: 'Fae Charmed', description: 'Submit to 10 fae',
        requirement: { fae_submissions: 10 }, reward: { lp: 30 } },
      { id: 'fae_court', category: 'submission', name: 'Court Favourite', description: 'Submit to 30 fae',
        requirement: { fae_submissions: 30 }, reward: { lp: 60 } },
      { id: 'eldritch_offered', category: 'submission', name: 'Deep Offering', description: 'Submit to 10 eldritch hallway pests',
        requirement: { eldritch_submissions: 10 }, reward: { lp: 30 } },
      { id: 'eldritch_court', category: 'submission', name: 'Wrong-Angle Devotion', description: 'Submit to 30 eldritch hallway pests',
        requirement: { eldritch_submissions: 30 }, reward: { lp: 60 } },

      { id: 'hard_mode_clear', category: 'challenges', name: 'The Hard Way',
        description: 'Complete a cycle with Hard Mode on',
        requirement: { hard_mode_cycles: 1 }, reward: { lp: 200 } },
      { id: 'hard_mode_veteran', category: 'challenges', name: 'Still Standing',
        description: 'Complete 3 cycles with Hard Mode on',
        requirement: { hard_mode_cycles: 3 }, reward: { lp: 400 } },
      { id: 'lingering_sin', category: 'challenges', name: 'What the Glass Left',
        description: 'Defeat or satisfy Lingering Sin',
        requirement: { lingering_sin_clears: 1 }, reward: { lp: 150 } },
      { id: 'syn_downstairs', category: 'challenges', name: 'Parlour Downstairs',
        description: 'Defeat or satisfy Syn when she comes downstairs herself',
        requirement: { syn_roaming_clears: 1 }, reward: { lp: 200 } },
      { id: 'saint_returned', category: 'challenges', name: 'Brought Her Back',
        description: 'Finish the hidden Saint story',
        requirement: { saint_quest_done: true }, reward: { lp: 250 } },
      { id: 'new_courts', category: 'challenges', name: 'Adored by the New Courts',
        description: 'Win a fae admirer and an eldritch admirer',
        requirement: { admirer_fae: 3, admirer_eldritch: 3 }, reward: { lp: 200 } },

      { id: 'legendary_shelf', category: 'cursed_shop', name: 'The Full Shelf',
        description: 'Obtain every legendary still open to you',
        requirement: { legendary_shelf_complete: true }, reward: { lp: 250 } },

      { id: 'trainers_met', category: 'residents', name: 'Hired Help',
        description: 'Meet Hibiki and Ruby in the halls',
        requirement: { trainers_met: 1 }, reward: { lp: 40 } },
      { id: 'trainers_retrained', category: 'residents', name: 'Retrained',
        description: 'Buy a stance rewrite from Hibiki and Ruby',
        requirement: { trainers_stances: 1 }, reward: { lp: 50 } },
      { id: 'trainers_levels', category: 'residents', name: 'Discounted Climb',
        description: 'Buy 5 discounted levels from Hibiki and Ruby',
        requirement: { trainers_levels: 5 }, reward: { lp: 80 } },

      { id: 'feather_array', category: 'events', name: 'Feathered',
        description: 'Survive the Feather Array through to the last turn 3 times',
        requirement: { feather_arrays_survived: 3 }, reward: { lp: 40 } },
      { id: 'tea_guest', category: 'events', name: 'Tea Guest',
        description: 'Finish 3 tea ceremonies',
        requirement: { tea_ceremonies: 3 }, reward: { lp: 40 } },
      { id: 'false_exit', category: 'events', name: 'Wrong Door',
        description: 'Open a false exit',
        requirement: { false_exits_opened: 1 }, reward: { lp: 30 } },
      { id: 'week_kept', category: 'challenges', name: 'Week Kept', description: 'Be in the tower when a weekly goal is cleared',
        requirement: { weekly_goals_cleared: 1 }, reward: { lp: 40 } },
      { id: 'contract_hand', category: 'residents', name: 'Contract Hand', description: "Finish a Berry climb contract",
        requirement: { climb_contracts_done: 1 }, reward: { lp: 40 } },
      { id: 'contract_regular', category: 'residents', name: 'Contract Regular', description: 'Finish 10 Berry climb contracts',
        requirement: { climb_contracts_done: 10 }, reward: { lp: 120 } },
      { id: 'practice_hand', category: 'combat', name: 'Practice Hand', description: 'Finish a practice bout',
        requirement: { practice_bouts: 1 }, reward: { lp: 20 } },
      { id: 'season_kept', category: 'challenges', name: 'Season Kept', description: 'Play through a shared season goal',
        requirement: { seasons_kept: 1 }, reward: { lp: 50 } },
      { id: 'bestiary_hand', category: 'exploration', name: 'Bestiary Hand', description: 'Record 10 different monsters in the bestiary',
        requirement: { bestiary_met: 10 }, reward: { lp: 40 } },
      { id: 'bestiary_shelf', category: 'exploration', name: 'Bestiary Shelf', description: 'Record 25 different monsters in the bestiary',
        requirement: { bestiary_met: 25 }, reward: { lp: 90 } },
      { id: 'scene_kept', category: 'exploration', name: 'Scene Kept', description: 'Pin a scene to the journal',
        requirement: { scenes_pinned: 1 }, reward: { lp: 20 } },
      { id: 'camp_begun', category: 'cycles', name: 'Camp Begun', description: 'Leave the floor-1 camp and start the next climb',
        requirement: { camps_left: 1 }, reward: { lp: 25 } },
      { id: 'three_seasons', category: 'challenges', name: 'Three Seasons Kept', description: 'Keep 3 season goals',
        requirement: { seasons_kept: 3 }, reward: { lp: 150 }, hidden: true },
      { id: 'open_book_earned', category: 'challenges', name: 'The Open Book',
        description: 'Finish The Grove Counter and clear the tower without defeating a monster',
        requirement: { alraune_story_done: 1, kneeling_clears: 1 }, reward: { lp: 120 } },
      { id: 'framed_hinge_earned', category: 'challenges', name: 'The Framed Hinge',
        description: 'Finish Pip\'s Frame and be caught by 100 traps',
        requirement: { pip_frame_done: 1, traps_triggered: 100 }, reward: { lp: 120 } },
      { id: 'carried_page_earned', category: 'challenges', name: 'The Carried Page',
        description: 'Finish The Blank Wing and buy 15 sketches',
        requirement: { cartographer_frame_done: 1, sketches_bought: 15 }, reward: { lp: 120 } },
      { id: 'queen_petal_earned', category: 'challenges', name: 'The Unanswered Petal',
        description: 'Deliver the Queen\'s note, satisfy the Succubus Queen, and submit 40 times',
        requirement: { pip_note_delivered: 1, queen_satisfied: 1, submissions: 40 }, reward: { lp: 140 } },
      { id: 'kept_pour_earned', category: 'challenges', name: 'The Kept Pour',
        description: 'Finish Lacta\'s Frame and be milked 25 times',
        requirement: { nectar_frame_done: 1, nectar_milkings: 25 }, reward: { lp: 120 } },
      { id: 'season_fruit_earned', category: 'challenges', name: 'The Season Fruit',
        description: 'Choose Nerys\'s grove ending and face the Verdant Dryad',
        requirement: { grove_ending: 1, dryad_faced: 1 }, reward: { lp: 120 } },
      { id: 'corrected_page_earned', category: 'challenges', name: 'The Corrected Page',
        description: 'Satisfy the Lich Lord and acquire 15 different curses',
        requirement: { lich_satisfied: 1, curses_acquired: 15 }, reward: { lp: 140 } },
      { id: 'borrowed_scent_earned', category: 'challenges', name: 'The Borrowed Scent',
        description: 'Satisfy the Alpha Beast and flee 25 fights',
        requirement: { alpha_satisfied: 1, flees_succeeded: 25 }, reward: { lp: 120 } },
      { id: 'warm_chip_earned', category: 'challenges', name: 'The Warm Chip',
        description: 'Hear the First Altar story, draw Eros\'s attention, and face the First Altar Stone',
        requirement: { lore_altar_told: 1, altar_attention: 1, first_altar_faced: 1 }, reward: { lp: 140 } },
      { id: 'returned_thread_earned', category: 'challenges', name: 'The Returned Thread',
        description: 'Face Eros and finish 3 cycles',
        requirement: { eros_faced: 1, cycles_completed: 3 }, reward: { lp: 180 } }
    ].concat(KINK_ACHIEVEMENTS).freeze

    TRACKER_LABELS = {
      floors_cleared: 'floors cleared',
      run_floors_cleared: 'floors cleared this run',
      monsters_killed: 'monsters defeated',
      bosses_defeated: 'bosses cleared',
      bosses_satisfied: 'bosses satisfied',
      unique_bosses_defeated: 'different bosses cleared',
      relic_bosses_defeated: 'relic bosses cleared',
      unique_relic_bosses: 'different relic bosses faced',
      lp_earned: 'LP earned',
      submissions: 'submissions',
      run_submissions: 'submissions this run',
      curses_acquired: 'different curses acquired',
      curses_gained: 'curses gained',
      treasure_found: 'chests opened',
      highest_floor: 'deepest floor',
      highest_level: 'highest level reached',
      cycles_completed: 'cycles completed',
      current_floor: 'current floor',
      beast_submissions: 'beast submissions',
      demon_submissions: 'demon submissions',
      slime_submissions: 'slime submissions',
      undead_submissions: 'undead submissions',
      plant_submissions: 'plant submissions',
      mimic_submissions: 'mimic submissions',
      clown_submissions: 'clown submissions',
      clown_defeats: 'clowns defeated',
      clown_events: 'carnival clown events',
      fae_defeats: 'fae defeated',
      fae_submissions: 'fae submissions',
      eldritch_defeats: 'eldritch pests defeated',
      eldritch_submissions: 'eldritch submissions',
      admirer_fae: 'fae admirers won',
      admirer_eldritch: 'eldritch admirers won',
      hard_mode_cycles: 'Hard Mode cycles completed',
      roaming_bosses_cleared: 'roaming bosses cleared',
      roaming_bosses_satisfied: 'roaming bosses satisfied',
      lingering_sin_clears: 'Lingering Sin cleared',
      syn_roaming_clears: 'roaming Syn cleared',
      saint_quest_done: 'hidden Saint story finished',
      legendary_shelf_complete: 'every legendary obtained',
      trainers_met: 'Hibiki and Ruby met',
      trainers_stances: 'stance rewrites bought',
      trainers_levels: 'discounted trainer levels bought',
      feather_arrays_survived: 'Feather Arrays survived',
      tea_ceremonies: 'tea ceremonies finished',
      false_exits_opened: 'false exits opened',
      bonds_stage_10: 'forms bonded to stage 10',
      weakness_clears: 'weakness fights cleared',
      weakness_satisfies: 'weakness monsters satisfied',
      weekly_goals_cleared: 'weekly goals cleared',
      climb_contracts_done: 'climb contracts finished',
      practice_bouts: 'practice bouts finished',
      seasons_kept: 'season goals kept',
      bestiary_met: 'monsters recorded',
      scenes_pinned: 'scenes pinned',
      camps_left: 'camps left',
      run_kills: 'monsters defeated this run',
      kneeling_clears: 'tower clears with no defeats',
      steel_clears: 'tower clears with no submissions',
      restless_clears: 'tower clears with no rests',
      empty_purse_clears: 'tower clears with no shop buys',
      human_clears: 'tower clears with no form worn',
      unshifted_clears: 'tower clears without changing form',
      burdened_clears: 'tower clears with 3 burdens',
      oral_events: 'oral events',
      vaginal_events: 'vaginal events',
      anal_events: 'anal events',
      breast_play_events: 'breast play events',
      knotting_events: 'knotting events',
      breath_play_events: 'breath play events',
      toy_events: 'toy events',
      aphrodisiac_events: 'aphrodisiac events',
      tentacle_events: 'tentacle events',
      possession_events: 'possession events',
      part_growth_events: 'part growth events',
      denial_events: 'denial events',
      living_clothing_events: 'living clothing events',
      halloween_submits: 'All Hallows submissions',
      halloween_candy_eaten: 'Halloween candy eaten',
      trick_or_treat_events: 'trick-or-treat events',
      halloween_scare_events: 'Halloween scare events',
      thanksgiving_submits: 'Feast of the Willing submissions',
      thanksgiving_leftovers_eaten: 'feast leftovers eaten',
      feast_table_events: 'feast-table events',
      feast_excess_events: 'Feast Excess events',
      christmas_submits: 'Yule of Surrender submissions',
      christmas_candy_eaten: 'Stocking Candy eaten',
      mistletoe_events: 'mistletoe / Yule gift events',
      naughty_list_events: 'Naughty List events',
      new_year_submits: 'Midnight Oath submissions',
      new_year_bubbles_eaten: 'Champagne Bubbles drunk',
      midnight_events: 'midnight / New Year events',
      resolution_events: 'Broken Resolution events',
      valentines_submits: 'Heartstring Claim submissions',
      valentines_hearts_eaten: 'Chocolate Hearts eaten',
      valentine_events: 'Valentine / Cupid events',
      heartbreak_events: 'Heartbreak events',
      mardi_gras_submits: 'Carnival of Beads submissions',
      mardi_gras_cake_eaten: 'King Cake eaten',
      carnival_events: 'Carnival bead / cake events',
      parade_filth_events: 'Parade Filth events',
      easter_submits: "Hare's Hunt submissions",
      easter_eggs_eaten: 'Chocolate Eggs eaten',
      easter_hunt_events: 'Easter hunt / warren events',
      spring_rut_events: 'Spring Rut events',
      april_fools_submits: "Fool's Trap submissions",
      april_fools_sweets_eaten: "Fool's Sweets eaten",
      april_prank_events: 'April Fool prank events',
      cruel_prank_events: 'Cruel Prank events',
      may_day_submits: 'Maypole Raising submissions',
      may_day_wine_eaten: 'May Wine drunk',
      maypole_events: 'Maypole dance / crowning events',
      maypole_bind_events: 'Maypole Binding events',
      midsummer_submits: 'Longest Day submissions',
      midsummer_honey_eaten: 'Sun Honey eaten',
      midsummer_events: 'Longest Day circle / crowning events',
      fairy_ring_events: 'Fairy Ring events',
      pride_submits: 'Pride Parade submissions',
      pride_glitter_eaten: 'Pride Glitter eaten',
      pride_events: 'Pride float / toast events',
      pride_excess_events: 'Parade Excess events',
      demon_defeats: 'demons defeated by force',
      succubus_defeats: 'succubi defeated',
      incubus_defeats: 'incubi defeated',
      bunny_events: 'bunny service events',
      succubus_submissions: 'succubus submissions',
      incubus_submissions: 'incubus submissions',
      royal_demons_cleared: 'demon royals cleared',
      mimic_broodmother_cursed: 'Broodmother cleared while wearing 5 cursed items',
      depraved_tower_clears: 'Eros clears with every content theme on',
      mimics_removed_count: 'living items torn free',
      legendaries_obtained: 'legendary items obtained',
      cursed_gear_collection_complete: 'complete living-gear collection',
      covar_topics_heard: 'Covar conversations heard',
      covar_trysts: 'Covar trysts',
      tentacle_pit_survived: 'tentacle pits survived',
      glory_hole_encounters: 'glory hole uses',
      traps_triggered: 'traps triggered',
      sketches_bought: 'sketches bought',
      flees_succeeded: 'fights fled',
      nectar_milkings: 'times milked',
      alraune_story_done: 'Grove Counter finished',
      pip_frame_done: 'Pip\'s Frame finished',
      cartographer_frame_done: 'Blank Wing finished',
      nectar_frame_done: 'Lacta\'s Frame finished',
      pip_note_delivered: 'Queen\'s note delivered',
      queen_satisfied: 'Succubus Queen satisfied',
      lich_satisfied: 'Lich Lord satisfied',
      alpha_satisfied: 'Alpha Beast satisfied',
      dryad_faced: 'Verdant Dryad faced',
      eros_faced: 'Eros faced',
      grove_ending: 'grove ending chosen',
      first_altar_faced: 'First Altar Stone faced',
      altar_attention: 'Eros\'s attention drawn',
      lore_altar_told: 'First Altar story heard',
      traps_avoided: 'traps avoided',
      events_escaped: 'events escaped early',
      dildo_traps_encountered: 'dildo traps sprung',
      flee_attempts: 'flee attempts',
      run_flee_attempts: 'flee attempts this run',
      submission_to_defeat_ratio: 'submit-to-kill ratio',
      max_curses_simultaneous: 'curses at once',
      climaxes_survived: 'orgasms survived',
      total_climaxes: 'orgasms',
      denied_climaxes: 'orgasms denied by chastity',
      climax_addictions: 'times addicted to orgasming',
      max_climax_overflow: 'lust past the limit at orgasm',
      best_climax_free_floors: 'floors in a row without orgasming',
      bimbo_transformations: 'bimbo transformations',
      living_clothing_acquired: 'living outfits bound',
      fetish_events_accepted: 'fetish events accepted',
      brother_confess: 'Brother Confess known',
      indulgences_taken: 'indulgences taken',
      confessions_made: 'confessions made',
      choir_listens: 'choir listenings',
      choir_joins: 'choir joinings',
      gorgon_bargains: 'gorgon bargains',
      gorgon_negotiations: 'gorgon negotiations',
      elites_defeated: 'elites defeated',
      elites_satisfied: 'elites satisfied',
      marks_owned: 'marks worn',
      forms_unlocked: 'hybrid forms unlocked',
      chimera_fused: 'chimera fused',
      admirer_kinds: 'monster kinds that adore you',
      burdens_carried: 'cycle burdens carried',
      oaths_carried: 'oaths sworn at once',
      eros_attention: "Eros's Attention",
      npc_encounters: 'residents met',
      npc_stories_finished: 'resident stories finished',
      berry_quests_completed: "Berry's quests completed",
      berry_story_step: "Syn & Berry story steps",
      chests_ignored: 'chests left closed',
      is_developer: 'developer',
      is_bug_tester: 'bug tester',
      pure_title: 'Pure title earned',
      body_growth_events: 'giant growths',
      body_reduction_events: 'shrinkings',
      being_milked_events: 'milkings',
      impregnation_events: 'breedings'
    }.freeze

    TRACKER_TAGS = {
      bimbo_transformations: 'bimbofication', inflation_events: 'inflation', living_clothing_acquired: 'living_clothing',
      petplay_events: 'petplay', latex_events: 'latex', oviposition_events: 'oviposition', chastity_events: 'chastity',
      mind_control_events: 'mind_control', bukkake_events: 'bukkake', exhibitionism_events: 'exhibitionism',
      body_growth_events: 'giant', body_reduction_events: 'shrinking', futanari_events: 'futanari',
      objectification_events: 'objectification', gender_bending_events: 'gender_bending', being_milked_events: 'lactation',
      impregnation_events: 'breeding', lactation_events: 'lactation', watersports_events: 'watersports',
      bondage_events: 'bondage', discipline_events: 'spanking', humiliation_events: 'humiliation',
      mindbreak_events: 'mindbreak', sensory_deprivation_events: 'sensory_deprivation', slavery_events: 'slavery',
      strap_on_events: 'pegging', facial_events: 'facials', foot_fetish_events: 'feet', group_sex_events: 'group_sex',
      public_play_events: 'exhibitionism', voyeurism_events: 'voyeurism', weight_gain_events: 'weight_gain',
      furry_events: 'furry', denied_climaxes: 'chastity',
      overstim_events: 'overstimulation', tickling_events: 'tickling', sissy_events: 'sissification',
      corruption_events: 'corruption', body_writing_events: 'body_writing', musk_events: 'musk',
      temperature_events: 'temperature', size_events: 'size_difference', cum_play_events: 'cum_play',
      degradation_events: 'degradation', monster_form_events: 'monster_transformation', maid_events: 'maid_service',
      bunny_events: 'bunny_service',
      pony_events: 'pony_play', gag_events: 'gags_hoods', gaping_events: 'gaping',
      clown_events: 'clowns', clown_submissions: 'clowns', clown_defeats: 'clowns',
      oral_events: 'oral', vaginal_events: 'vaginal', anal_events: 'anal',
      breast_play_events: 'breast_play', knotting_events: 'knotting',
      breath_play_events: 'choking', toy_events: 'toys',
      aphrodisiac_events: 'aphrodisiacs', tentacle_events: 'tentacles',
      possession_events: 'possession', part_growth_events: 'growth',
      denial_events: 'denial', living_clothing_events: 'living_clothing',
      halloween_scare_events: 'halloween_scares',
      feast_excess_events: 'feast_excess',
      naughty_list_events: 'naughty_list',
      resolution_events: 'resolutions',
      heartbreak_events: 'heartbreak',
      parade_filth_events: 'parade_filth',
      spring_rut_events: 'spring_rut',
      cruel_prank_events: 'cruel_pranks',
      maypole_bind_events: 'maypole_bind',
      fairy_ring_events: 'fairy_rings',
      pride_excess_events: 'pride_excess'
    }.freeze

    module_function

    ROLE_KEYS = %i[is_developer is_bug_tester].freeze

    def countable_achievements(player)
      done = player.earned_achievements
      ACHIEVEMENTS.select { |a| !a[:retired] && (a[:hidden] || done.include?(a[:id]) || visible?(player, a)) }
    end

    def unnamed_secrets(player)
      done = player.earned_achievements
      countable_achievements(player).count { |a| a[:hidden] && !done.include?(a[:id]) }
    end

    def visible?(player, entry)
      return false if entry[:hidden] || entry[:retired]

      Hash(entry[:requirement]).keys.all? do |key|
        next player.progress_value(key).positive? if ROLE_KEYS.include?(key.to_sym)

        tag = TRACKER_TAGS[key.to_sym]
        tag.nil? || Engine::ContentOptions.enabled?(player, tag)
      end
    end

    def title(key)
      TITLES[key.to_s]
    end

    def achievement(id)
      ACHIEVEMENTS.find { |a| a[:id] == id.to_s }
    end

    def achievements_in(category, player = nil)
      list = ACHIEVEMENTS.select { |a| a[:category] == category.to_s }
      return list unless player

      done = player.earned_achievements
      list.select { |a| done.include?(a[:id]) || visible?(player, a) }
    end

    def visible_titles(player)
      earned = player.earned_titles
      TITLES.select { |key, t| earned.include?(key) || visible?(player, t) }
    end

    def visible_achievements(player)
      done = player.earned_achievements
      ACHIEVEMENTS.select { |a| done.include?(a[:id]) || visible?(player, a) }
    end

    def label_for(key)
      TRACKER_LABELS.fetch(key.to_sym, key.to_s.tr('_', ' '))
    end

    def requirement_met?(player, key, needed)
      have = player.progress_value(key)
      case needed
      when true then have.positive?
      when Hash then have <= needed[:max]
      else have >= needed
      end
    end

    def met?(player, requirement)
      requirement.all? { |key, needed| requirement_met?(player, key, needed) }
    end

    def progress_text(player, requirement)
      requirement.map do |key, needed|
        have = player.progress_value(key)
        case needed
        when true then "#{label_for(key)}: #{have.positive? ? 'done' : 'not yet'}"
        when Hash then "#{have} #{label_for(key)} (must stay ≤ #{needed[:max]})"
        when Float then "#{[have, needed].min.round(2)}/#{needed} #{label_for(key)}"
        else "#{[have, needed].min}/#{needed} #{label_for(key)}"
        end
      end.join(', ')
    end

    def best_title_key(earned)
      earned = Array(earned).map(&:to_s)
      TITLE_PRIORITY.find { |k| earned.include?(k) } || earned.find { |k| TITLES.key?(k) }
    end
  end
end
