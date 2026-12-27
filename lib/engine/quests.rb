# frozen_string_literal: true

module Engine
  # Berry's quest board. Berry, the shopkeeper fairy, always has work for a
  # delver: she offers three quests at a time, you may hold up to MAX_ACTIVE,
  # and progress is measured against your lifetime trackers, so everything
  # you were already doing counts from the moment you accept. Quests are
  # repeatable — Berry never runs out of errands, or opinions about her wife.
  module Quests
    ACTIVE_TRACKER = 'berry_quests_active'
    SEED_TRACKER = 'berry_offer_seed'
    COMPLETED_TRACKER = 'berry_quests_completed'
    MAX_ACTIVE = 3
    OFFER_COUNT = 3

    QUESTS = {
      'essence_run' => {
        name: 'Essence Run', tracker: 'monsters_killed', target: 10, reward: 60,
        ask: 'Berry needs fresh monster essence for her ink thinner. "Defeat 10 monsters, sugar. And don\'t lick any ' \
             'of it on the way back — that\'s for customers."',
        done: '"There\'s my hard-working pet," Berry chirps, bottling the essence. "Syn! Look what the delver ' \
              'brought us! ...Yes, yes, I see you, put your top back on."'
      },
      'willing_pet' => {
        name: 'Willing Pet', tracker: 'submissions', target: 8, reward: 70,
        ask: '"Submit to 8 monsters for me," Berry says, far too brightly. "Syn says it builds character. I say it ' \
             'builds something else entirely, but she\'s the artist."',
        done: '"Eight times on your knees? Oh, Syn is going to be *jealous*," Berry giggles. "Don\'t tell her I ' \
              'said that. Actually — do. It\'s funnier."'
      },
      'boss_breaker' => {
        name: 'Boss Breaker', tracker: 'bosses_defeated', target: 1, reward: 100,
        ask: '"One boss, defeated or satisfied, I don\'t mind which," Berry says. "Their leftover lust makes the ' \
             'shop wards sing. And if it\'s the satisfying kind — details. I want details."',
        done: '"A boss! My hero!" Berry does a loop in the air. "Syn, did you hear? Our delver tumbled a boss! No, ' \
              'you may not ask them to demonstrate on you."'
      },
      'chest_hunter' => {
        name: 'Chest Hunter', tracker: 'treasure_found', target: 6, reward: 50,
        ask: '"Open 6 chests," Berry says. "Half of what\'s in them was mine before the mimics stole it. The other ' \
             'half is mimics. Syn says that\'s still technically inventory."',
        done: '"Six chests and still all your fingers!" Berry beams. "The mimics are getting soft. So is Syn, ' \
              'but don\'t tell her — she\'ll make that face and then I\'ll have to kiss it."'
      },
      'deep_delver' => {
        name: 'Deep Delver', tracker: 'floors_cleared', target: 10, reward: 50,
        ask: '"Walk 10 floors for me," Berry says. "Stretch those legs. Syn spends all day bent over her bench and ' \
             'look at her posture. Terrible. Gorgeous, but terrible."',
        done: '"Ten floors! Look at you, all flushed and exercised," Berry says. "Syn, darling, the delver did the ' \
              'thing with the legs. ...Walking. I meant walking."'
      },
      'sweet_release' => {
        name: 'Sweet Release', tracker: 'total_climaxes', target: 5, reward: 80,
        ask: 'Berry leans over the counter. "Orgasm 5 times in the tower. For research," she says, utterly straight-faced. ' \
             '"Syn keeps the charts. She has *so* many charts."',
        done: '"Five! The charts are updated and Syn is *thrilled*," Berry says. "She\'s doing the little hum. You ' \
              'know the hum. Of course you do, everyone knows the hum."'
      },
      'elite_hunt' => {
        name: 'Elite Hunt', tracker: 'elites_defeated', target: 3, reward: 120,
        ask: '"The big shiny ones — elites, defeat 3 of them," Berry says. "Their essence is extra spicy and Syn\'s ' \
             'inks go all swirly. Also she bets I can\'t get you to do it. Prove her wrong, sugar."',
        done: '"Three elites! I WIN THE BET!" Berry whoops, then composes herself. "Syn owes me a massage. A long ' \
              'one. With the oil. Forget I said anything."'
      },
      'elite_pet' => {
        name: 'Elite Pet', tracker: 'elites_satisfied', target: 2, reward: 120,
        ask: '"Satisfy 2 elites," Berry whispers. "Anyone can fight the big ones. It takes a special kind of delver ' \
             'to leave one of them all wobbly-kneed. Syn\'s words. She talks about you a lot, actually."',
        done: '"Two elites, satisfied!" Berry fans herself. "Syn, our delver is talented. No — Syn — put the ' \
              'sketchbook away, you have customers. ...Draw it later, then."'
      },
      'cursed_bearer' => {
        name: 'Cursed Bearer', tracker: 'curses_gained', target: 3, reward: 90,
        ask: '"Get cursed 3 times," Berry says cheerfully, like it\'s a shopping list. "New curses, old curses, ' \
             'curses you\'ve had before — Syn studies the marks they leave. Up close. While you\'re wearing them. ' \
             'She\'s very thorough, my wife."',
        done: '"Three curses! Let\'s see them," Berry sings, and Syn is already there with her sketchbook, looking ' \
              'far too awake for once. "Research," Syn murmurs. "Sure it is, darling," Berry says.'
      },
      'show_goer' => {
        name: 'Show-Goer', tracker: 'fetish_events_accepted', target: 4, reward: 60,
        ask: '"Say yes to 4 of the tower\'s little entertainments," Berry says. "Events, darling. The tower throws ' \
             'such lovely parties and Syn never wants to go. Live a little, for both of us."',
        done: '"Four parties!" Berry claps. "And you came back glowing every time. Syn, we are taking this one ' \
              'out. ...The delver, darling. Taking the delver out. Put the harness down."'
      },
      'trap_dancer' => {
        name: 'Trap Dancer', tracker: 'traps_avoided', target: 5, reward: 50,
        ask: '"Dodge 5 traps," Berry says. "Light feet, sugar. Syn set half of them, back before we had the shop. ' \
             'She calls it her early work. I call it why I do the cooking."',
        done: '"Five traps dodged!" Berry beams. "Syn is pretending not to be impressed, which is her favourite way ' \
              'of being impressed. I\'ve learned to translate."'
      },
      'boss_pet' => {
        name: 'Boss Pet', tracker: 'bosses_satisfied', target: 1, reward: 150,
        ask: 'Berry drops her voice. "Satisfy a boss. Don\'t fight it — *satisfy* it. Syn says a satisfied boss ' \
             'leaves a mark like a signature, and I want to see one. On you. For... framing."',
        done: '"You SATISFIED a boss," Berry breathes. "Syn. Syn, come here. Look at our delver. ...Yes, that\'s ' \
              'what I thought. Close your mouth, darling, you\'ll catch a slime."'
      }
    }.freeze

    module_function

    def quest(key)
      QUESTS[key.to_s]
    end

    def active(player)
      Array(player.tracker_hash[ACTIVE_TRACKER]).select { |row| row.is_a?(Hash) && QUESTS.key?(row['key'].to_s) }
    end

    def active_keys(player)
      active(player).map { |row| row['key'].to_s }
    end

    def offers(player)
      keys = QUESTS.keys - active_keys(player)
      return [] if keys.empty?

      seed = player.tracker(SEED_TRACKER)
      rotated = keys.rotate(seed % keys.size)
      rotated.first([OFFER_COUNT, rotated.size].min)
    end

    def progress(player, row)
      spec = quest(row['key']) or return [0, 0]
      current = player.progress_value(spec[:tracker].to_sym) - row['start'].to_i
      [[current, 0].max, spec[:target]].min.then { |done| [done, spec[:target]] }
    end

    def complete?(player, row)
      done, target = progress(player, row)
      done >= target
    end

    def accept!(player, key)
      if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
        return Engine::SaintQuest.shop_closed_result(player, 'berry')
      end

      spec = quest(key)
      return { ok: false, message: 'Berry has never heard of that errand.' } unless spec
      return { ok: false, message: "**#{spec[:name]}** is already on your list, sugar." } if active_keys(player).include?(key.to_s)
      if active(player).size >= MAX_ACTIVE
        return { ok: false, message: "\"Your list is full, pet,\" Berry says. \"Finish or drop one first — " \
                                      "Syn gets twitchy when my board is messy.\"" }
      end

      row = { 'key' => key.to_s, 'start' => player.progress_value(spec[:tracker].to_sym) }
      store!(player, active(player) + [row])
      bump_seed!(player)
      { ok: true, quest: spec, message: "_#{spec[:ask]}_\n**Quest accepted: #{spec[:name]}** — #{objective_text(player, row)}" }
    end

    def claim!(player, key)
      if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
        return Engine::SaintQuest.shop_closed_result(player, 'berry')
      end

      row = active(player).find { |r| r['key'].to_s == key.to_s }
      spec = row && quest(key)
      return { ok: false, message: 'That quest is not on your list.' } unless spec
      unless complete?(player, row)
        done, target = progress(player, row)
        return { ok: false, message: "**#{spec[:name]}** isn't done yet — #{done}/#{target}. Berry taps the board impatiently." }
      end

      store!(player, active(player) - [row])
      player.bump_tracker!(COMPLETED_TRACKER)
      player.gain_lp!(spec[:reward])
      bump_seed!(player)
      news = player.check_progress!
      { ok: true, quest: spec, news: news,
        message: "_#{spec[:done]}_\n**Quest complete: #{spec[:name]}** — **+#{spec[:reward]} LP** (now `#{player.lp}`)." }
    end

    def abandon!(player, key)
      row = active(player).find { |r| r['key'].to_s == key.to_s }
      spec = row && quest(key)
      return { ok: false, message: 'That quest is not on your list.' } unless spec

      store!(player, active(player) - [row])
      bump_seed!(player)
      { ok: true, quest: spec,
        message: "_\"Dropped? Fine, fine,\" Berry sighs, striking **#{spec[:name]}** off the board. \"Syn never " \
                 'finishes anything either. It\'s why the shop has a wife who can count."_' }
    end

    def objective_text(player, row)
      spec = quest(row['key'])
      done, target = progress(player, row)
      "#{spec[:name]}: **#{done}/#{target}** — reward **#{spec[:reward]} LP**"
    end

    def board_lines(player)
      list = active(player)
      return ['_Your list is empty. Berry is already writing your name on hers._'] if list.empty?

      list.map do |row|
        spec = quest(row['key'])
        done, target = progress(player, row)
        state = done >= target ? ' ✅ **ready to claim!**' : ''
        "◆ **#{spec[:name]}** — #{done}/#{target} · reward #{spec[:reward]} LP#{state}"
      end
    end

    # --- Syn's secret: a five-step surprise vow renewal ------------------
    # Syn is secretly planning to renew her vows with Berry in a second
    # wedding. The quest is hidden until a delver wears 5 of Syn's marks,
    # is accepted at her bench in /parlour, is done once, and then is gone.
    # Finishing it unlocks a sixth mark slot and the Wedding Mark.

    STORY_TRACKER = 'berry_story_step'
    STORY_START_TRACKER = 'berry_story_start'
    STORY_ACCEPTED_TRACKER = 'syn_story_accepted'
    STORY_MARKS_REQUIRED = 5
    STORY = [
      { name: 'Keep Her Distracted', tracker: 'berry_quests_completed', target: 3, reward: 80,
        text: 'Syn catches your wrist before you leave, voice low and wicked despite the shadows under her ' \
              'eyes. "Don\'t look at me like that, darling — flirting\'s free, but everything else is Berry\'s. ' \
              'Which is rather the point. I\'m renewing our vows. Second wedding, her favourite everything, ' \
              'and she suspects *nothing*. Run her errands and keep that board busy — a distracted Berry ' \
              'asks no questions." Complete 3 of Berry\'s quests.' },
      { name: 'Something Sweet', tracker: 'treasure_found', target: 8, reward: 80,
        text: '"The mimics hoard candied lust-fruit," Syn murmurs, sketching cake layers in her ledger ' \
              'instead of skin for once. "Berry\'s favourite. Open chests until we have enough. Do this well ' \
              'and I might even stay awake through the tasting — no promises, I\'m only flesh and temptation." ' \
              'Open 8 chests.' },
      { name: 'Light the Aisle', tracker: 'bosses_defeated', target: 2, reward: 120,
        text: '"I want boss-light for the lanterns," Syn says. "Beat two bosses — down, not distracted. ' \
              'I need the light, not the gossip." She yawns into her ink-stained hand. "Wake me when the ' \
              'aisle glows. Or don\'t wake me and carry me down it. Berry carries me everywhere else." ' \
              'Defeat 2 bosses.' },
      { name: 'Ink for Two', tracker: 'elites_satisfied', target: 2, reward: 120,
        text: 'Syn shows you the design hidden under her ledger: two tribal bands, made to match, meeting in ' \
              'a heart. "Matching ink. She gets one on our wedding night; family gets the other." Her smirk ' \
              'goes filthy. "I need essence with some *kick* to set it. Satisfy two elites — and darling, I ' \
              'will be imagining every second of it. Imagining is allowed." Satisfy 2 elites.' },
      { name: 'The Second Wedding', tracker: 'bosses_satisfied', target: 1, reward: 200,
        text: '"Last thing," Syn says, smoothing a dress she would never admit she bought. "Satisfy a boss. ' \
              'When the tower sings like that, even Eros looks down — and I want our goddess watching when I ' \
              'kiss my wife and ask her to marry me all over again." Satisfy 1 boss.' }
    ].freeze

    # The second wedding happens once per delver (resets on /restart, not defeat). It leaves a keepsake.
    WEDDING_KEEPSAKE = 'a pressed petal from Berry\'s second bouquet'

    def grant_wedding_keepsake!(player)
      return nil if player.keepsakes.include?(WEDDING_KEEPSAKE)

      player.add_keepsake!(WEDDING_KEEPSAKE)
      WEDDING_KEEPSAKE
    end

    # For delvers who stood at the wedding before the shelf existed.
    def backfill_wedding_keepsake!(player)
      grant_wedding_keepsake!(player) if story_done?(player)
    end

    def story_step(player)
      player.tracker(STORY_TRACKER)
    end

    def story_done?(player)
      story_step(player) >= STORY.size
    end

    def story_accepted?(player)
      player.tracker(STORY_ACCEPTED_TRACKER).positive? || story_done?(player)
    end

    # The quest only exists for delvers inked enough to be family-adjacent:
    # five of Syn's marks, not yet accepted, not yet finished.
    def story_offered?(player)
      return false if defined?(Engine::SaintQuest) && Engine::SaintQuest.syn_gone?(player)

      !story_accepted?(player) && !story_done?(player) &&
        Engine::Marks.owned(player).size >= STORY_MARKS_REQUIRED
    end

    def accept_story!(player)
      return { ok: false, message: 'Syn has nothing secret for you.' } unless story_offered?(player)

      player.set_tracker!(STORY_ACCEPTED_TRACKER, 1)
      player.set_tracker!(STORY_START_TRACKER, 0)
      { ok: true,
        message: '🖤 Syn slides her ledger over the design she was hiding and looks up at you through her ' \
                 'lashes, exhausted and shameless. "Five of my marks. So you\'re basically furniture in this ' \
                 'marriage already." Her grin turns wicked. "Good. I have a secret, a wedding to plan, and ' \
                 'exactly one wife I intend to surprise with it. Flirting\'s free, darling. Everything else ' \
                 'is hers — that\'s rather the point." **Story begun: Keep Her Distracted.**' }
    end

    def story_current(player)
      return nil if defined?(Engine::SaintQuest) && Engine::SaintQuest.syn_gone?(player)

      STORY[story_step(player)] if story_accepted?(player) && !story_done?(player)
    end

    def story_start(player, spec)
      start = player.tracker_hash[STORY_START_TRACKER]
      return start.to_i unless start.nil?

      # The first step counts everything the delver has ever done; later
      # steps are baselined by claim_story! when they become current.
      now = story_step(player).zero? ? 0 : player.progress_value(spec[:tracker].to_sym)
      player.set_tracker!(STORY_START_TRACKER, now)
      now
    end

    def story_progress(player)
      spec = story_current(player) or return nil
      done = player.progress_value(spec[:tracker].to_sym) - story_start(player, spec)
      [[done, 0].max, spec[:target]].min.then { |d| [d, spec[:target]] }
    end

    def story_complete?(player)
      progress = story_progress(player)
      progress && progress[0] >= progress[1]
    end

    def claim_story!(player)
      spec = story_current(player)
      return { ok: false, message: 'There is no secret. There was never a secret. Berry, put the ledger down.' } unless spec
      unless story_complete?(player)
        done, target = story_progress(player)
        return { ok: false, message: "**#{spec[:name]}** isn't finished yet — #{done}/#{target}. Syn taps the ledger impatiently." }
      end

      step = story_step(player)
      player.set_tracker!(STORY_TRACKER, step + 1)
      player.set_tracker!(STORY_START_TRACKER, player.progress_value(STORY[step + 1][:tracker].to_sym)) if STORY[step + 1]
      player.gain_lp!(spec[:reward])
      news = player.check_progress!
      grant_wedding_keepsake!(player) if story_done?(player)
      message =
        if story_done?(player)
          "💍 **The Second Wedding.** Berry walks in on lanterns, cake, and her exhausted wife on one knee — " \
          "and cries exactly as predicted, which is to say immediately and at full volume. Syn, for once, is " \
          "wide awake: \"Marry me again,\" she says, and kisses her wife like the tower isn't watching, " \
          "which it is. Afterwards both fairies corner you. \"Family gets the matching ink,\" Syn says, and " \
          "designs you something no one else will ever wear — **the Wedding Mark** — making room for a " \
          "**sixth mark** on your skin. Berry is already planning your chair at every anniversary. " \
          "**+#{spec[:reward]} LP**." \
          "\n_Kept, for the shelf: #{WEDDING_KEEPSAKE}._"
        else
          "🖤 **Secret kept: #{spec[:name]}** — **+#{spec[:reward]} LP**. \"Mmm. Efficient *and* pretty,\" " \
          "Syn purrs, looking you over like a sketch she intends to finish later. \"Next: **#{STORY[step + 1][:name]}**. " \
          'And darling — not a word to my wife. She\'s mine to surprise."'
        end
      { ok: true, message: message, news: news, done: story_done?(player) }
    end

    def completed(player)
      player.tracker(COMPLETED_TRACKER)
    end

    def store!(player, rows)
      player.update(trackers: player.tracker_hash.merge(ACTIVE_TRACKER => rows))
    end

    def bump_seed!(player)
      player.set_tracker!(SEED_TRACKER, player.tracker(SEED_TRACKER) + 1)
    end
  end
end
