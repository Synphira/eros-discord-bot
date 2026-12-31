# frozen_string_literal: true

module Engine
  # Short lore doors: Talk crumbs, small errands, and named delvers who
  # sometimes turn up at a shop or resident counter after their floor story.
  module LoreLife
    CAMEO_CHANCE = 0.30

    CAMEOS = {
      'mira' => {
        name: 'Mira',
        places: %w[nectar residents shop quests],
        lines: [
          '_Mira is at the edge of the counter, cheeks warm, a vial in both hands. "Nectar let me help today. I still said no to the piercings. Syn asked again. I still said no."_',
          '_Mira smiles like someone who stayed on purpose. "The shrine is quieter than the halls. Tell Nectar I ate. She asks, the same way the Dryad asks Nerys."_'
        ]
      },
      'thomas' => {
        name: 'Thomas',
        places: %w[covar shop],
        lines: [
          '_Thomas is polishing a buckle that is not his. "Covar says I am a warning label," he sighs. "The gear still likes me. That is the embarrassing part."_',
          '_Thomas glances at your living pieces and winces. "Tear them free properly. I did not. Covar still sighs when I walk in."_'
        ]
      },
      'alex' => {
        name: 'Alex',
        places: %w[pip residents],
        lines: [
          '_Alex drifts past Pip\'s bench, dreamy and settled. "Berry tried to send me home once. I stayed. The nest is warmer than the door."_',
          '_Alex blushes at a sprung plate and does not step back. "Pip says the hinges like me now. I think that is a compliment."_'
        ]
      },
      'beekeeper' => {
        name: 'Tobin',
        places: %w[alraune residents shop],
        lines: [
          '_Tobin waits with a pot of black honey, veil pushed up like a hat. "The bees kept me. I am still waiting on a blessing. The flowers do not mind."_',
          '_Tobin nods toward Nerys\'s roots. "The Dryad knows the apiary. If you see her, tell her the hives are quiet."_'
        ]
      },
      'marcus' => {
        name: 'Marcus',
        places: %w[vex residents],
        lines: [
          '_Marcus hovers near Vex\'s door, charm in hand, trying to look claimed. "A succubus kept me. Not court. Just luck. Vex still rolls her eyes."_',
          '_Marcus whispers, "If you see a court succubus, do not tell her I said I was chosen. I was convenient."_'
        ]
      },
      'lillia' => {
        name: 'Lillia',
        places: %w[parlour],
        lines: [
          '_A living doll in the parlour corner giggles once when you pass. Lillia is not really here to talk. Syn shows the armour off anyway._'
        ]
      },
      'elara' => {
        name: 'Sister Elara',
        places: %w[parlour],
        lines: [
          '_A latex sample on Syn\'s shelf breathes a ruined prayer and goes still. Elara is material now, not a peer. The echo is enough._'
        ]
      }
    }.freeze

    QUESTS = {
      'wander' => {
        place: 'covar',
        name: "Wander's Shelf",
        unlock: :covar_rings,
        steps: [
          { name: 'Ask after the shelf', action: true, reward: 30,
            text: 'Covar taps a high shelf. "Wander came home. Velvet and Click still sulk when a delver tears them free. Bring me one living piece, properly, and I will shelve the rest of the sulk."' },
          { name: 'A piece that remembers', tracker: 'mimics_removed_count', target: 1, reward: 50,
            text: 'Covar waits with the high shelf open. "Tear one piece free, properly. Bring me the memory. The rings will hear that."' }
        ],
        finish: 'Covar shelves the memory with a sibling sigh. "One refit at Vex, on me. After that, pride still costs."'
      },
      'needlekin' => {
        place: 'covar',
        name: 'Needlekin Stays High',
        unlock: :living_seen,
        steps: [
          { name: 'The spare needle', action: true, reward: 30,
            text: 'Something on the high shelf tries to write on the air. Covar does not look up. "Needlekin. Syn\'s spare. It thinks it has ink. Keep your wrist away, and help me make sure it stays high."' },
          { name: 'Shelf it', action: true, reward: 40,
            text: 'You help Covar lift the needle back onto the high shelf. It sulks. It does not mark you.' }
        ],
        finish: 'Needlekin stays high. Syn will pretend she did not hear about it.'
      },
      'tobin' => {
        place: 'alraune',
        name: "Tobin's Blessing",
        unlock: :tobin_done,
        steps: [
          { name: 'Fruit for the hives', action: true, reward: 30,
            text: 'Tobin\'s honey is on Nerys\'s counter. "Carry fruit to the hives," she says. "Mother knows him. I can ask. Syn can ink a blessing if someone makes her drink water first."' },
          { name: 'Water, then ink', action: true, reward: 40,
            text: 'You make Syn drink water and ask for a small blessing on the apiary. She smirks, then inks it anyway.' }
        ],
        finish: 'The apiary has its blessing. For the next 3 floors, rest restores 8 extra defiance.'
      },
      'mira' => {
        place: 'nectar',
        name: "Mira's No",
        unlock: :mira_done,
        steps: [
          { name: 'Sit with Mira', action: true, reward: 30,
            text: 'Mira is helping Lacta and still saying no. Nectar asks you to sit with her once. Syn would like you to ask about the piercings again. Mira is waiting to hear which request you carry.' }
        ],
        choice: true,
        finish: nil
      },
      'pack' => {
        place: 'residents',
        name: 'Names in the Dens',
        unlock: :alpha_seen,
        steps: [
          { name: 'Ask the dens', action: true, reward: 30,
            text: 'The Alpha has been faced. The dens will give one name if you ask: Bran, who speaks when the Alpha sleeps; Lumen, who keeps the dens warm; Nettle, all affection and no speech.' },
          { name: 'Learn the three', action: true, reward: 40,
            text: 'You ask again, and the dens give the other names. The rest of the pack stays a crowd.' }
        ],
        finish: 'You know Bran, Lumen, and Nettle. The Alpha\'s floors will greet you as pack-adjacent, one line only.'
      },
      'hinge' => {
        place: 'pip',
        name: 'Who Made the Hinge',
        unlock: :pip_scholar,
        steps: [
          { name: 'Walk one trap', action: true, reward: 30,
            text: 'Pip will not discuss her past. She will walk you to one trap and name the work: Syn\'s patience, or the Queen\'s hinge. Get caught once more, for the catalogue.' },
          { name: 'Name the work', tracker: 'traps_triggered', target: 1, reward: 40,
            text: 'Let one more trap catch you, then come back and let Pip name the hinge.' }
        ],
        finish: 'Pip names the hinge and does not name herself. Your next trap will be spotted.'
      },
      'altar' => {
        place: 'parlour',
        name: 'The First Altar',
        unlock: :altar_ready,
        steps: [
          { name: 'Ask Syn', action: true, reward: 40,
            text: 'The temple has been named, and the First Altar has been seen. Syn will tell the ruined-altar story if you ask. She is embarrassed. Berry finds that cute.' }
        ],
        finish: 'Syn tells it once: love, not depravity, and a stone that still claims her. The next First Altar whisper will be clearer.'
      }
    }.freeze

    ENDINGS = {
      'mira' => {
        'protect' => { label: 'Carry Nectar\'s protection',
                       text: 'You tell Syn no on Mira\'s behalf. Nectar nods, professional and warm. "Good. The next shrine visit will leave you steadier."' },
        'ask' => { label: 'Carry Syn\'s request',
                   text: 'You ask Mira again, gently. She still says no. Syn hears that you asked and knocks 10 LP off the next mark, amused that the no held.' }
      }
    }.freeze

    module_function

    def npc_finished?(player, id)
      return false unless defined?(Engine::NPCSystem)

      Engine::NPCSystem.finished_counts(player)[id.to_s].to_i.positive?
    end

    def relic_seen?(player, name = nil)
      seen = Array(player.tracker_hash['relic_bosses_seen']).map(&:to_s)
      return seen.any? if name.nil?

      seen.include?(name.to_s)
    end

    def unlocked?(player, key)
      case key.to_sym
      when :covar_rings then player.tracker('covar_story_done').positive?
      when :living_seen then player.progress_value(:mimics_removed_count).positive?
      when :tobin_done then npc_finished?(player, 'beekeeper')
      when :mira_done then npc_finished?(player, 'mira')
      when :alpha_seen
        Array(player.tracker_hash['bosses_seen']).map(&:to_s).include?('Alpha Beast')
      when :pip_scholar then player.tracker('traps_triggered') >= 10
      when :altar_ready
        defined?(Engine::Conversations) && Engine::Conversations.temple_revealed?(player) &&
          relic_seen?(player, 'First Altar Stone')
      when :nectar_met then player.tracker('resident_met_nectar').positive? || player.tracker('nectar_met').positive?
      when :temple then defined?(Engine::Conversations) && Engine::Conversations.temple_revealed?(player)
      else
        player.tracker(key).positive?
      end
    end

    def maybe_cameo!(player, place, rng: rand)
      place = place.to_s
      stamp = "#{place}:#{player.current_cycle}:#{player.current_floor}"
      return nil if player.tracker_hash['lore_cameo_stamp'].to_s == stamp && player.tracker('lore_cameo_force').zero?

      pool = CAMEOS.select { |id, spec| spec[:places].include?(place) && npc_finished?(player, id) }
      return nil if pool.empty?
      return nil if player.tracker('lore_cameo_force').zero? && rng >= CAMEO_CHANCE

      id, spec = pool.to_a.sample
      player.set_tracker!('lore_cameo_stamp', stamp)
      player.set_tracker!('lore_cameo_force', 0)
      player.remember!('lore_cameos_seen', id)
      spec[:lines].sample
    end

    def quests_for(place)
      QUESTS.select { |_, spec| spec[:place] == place.to_s }
    end

    def quest_available?(player, id)
      spec = QUESTS[id.to_s] or return false
      unlocked?(player, spec[:unlock]) && !quest_done?(player, id)
    end

    def quest_done?(player, id)
      player.tracker("lore_#{id}_done").positive?
    end

    def quest_step(player, id)
      player.tracker("lore_#{id}_step")
    end

    def quest_current(player, id)
      spec = QUESTS[id.to_s] or return nil
      return nil unless quest_available?(player, id)

      spec[:steps][quest_step(player, id)]
    end

    def quest_start(player, id, step)
      key = "lore_#{id}_start"
      start = player.tracker_hash[key]
      return start.to_i unless start.nil?

      now = quest_step(player, id).zero? ? 0 : player.progress_value(step[:tracker].to_sym)
      player.set_tracker!(key, now)
      now
    end

    def quest_progress(player, id)
      step = quest_current(player, id) or return nil
      return [1, 1] if step[:action] || QUESTS[id.to_s][:choice] && quest_step(player, id) >= QUESTS[id.to_s][:steps].size

      quest_start(player, id, step)
      done = player.progress_value(step[:tracker].to_sym) - quest_start(player, id, step)
      [[done, 0].max, step[:target]].min.then { |d| [d, step[:target]] }
    end

    def quest_complete?(player, id)
      progress = quest_progress(player, id)
      progress && progress[0] >= progress[1]
    end

    def claim_quest!(player, id)
      spec = QUESTS[id.to_s]
      return { ok: false, message: 'That errand is not open.' } unless spec && quest_available?(player, id)
      if spec[:choice] && quest_step(player, id) >= spec[:steps].size
        return { ok: false, message: 'That ending must be chosen.' }
      end

      step = quest_current(player, id)
      return { ok: false, message: 'That errand is finished.' } unless step
      unless quest_complete?(player, id)
        done, target = quest_progress(player, id)
        return { ok: false, message: "**#{step[:name]}** isn't finished yet — #{done}/#{target}." }
      end

      nxt_index = quest_step(player, id) + 1
      player.set_tracker!("lore_#{id}_step", nxt_index)
      nxt = spec[:steps][nxt_index]
      player.set_tracker!("lore_#{id}_start", player.progress_value(nxt[:tracker].to_sym)) if nxt && nxt[:tracker]
      player.gain_lp!(step[:reward])
      extra = ''
      if nxt.nil? && !spec[:choice]
        extra = finish_quest!(player, id)
      elsif nxt.nil? && spec[:choice]
        extra = "\n_Choose what you carry._"
      end
      player.check_progress!
      { ok: true, message: "**#{step[:name]}** — done. **+#{step[:reward]} LP**.#{extra}" }
    end

    def choose_quest!(player, id, ending_key)
      spec = QUESTS[id.to_s]
      ending = ENDINGS.dig(id.to_s, ending_key.to_s)
      return { ok: false, message: 'That ending is not on offer.' } unless spec && spec[:choice] && ending
      return { ok: false, message: 'That errand is not ready to choose.' } unless quest_available?(player, id)
      return { ok: false, message: 'Sit with Mira first.' } unless quest_step(player, id) >= spec[:steps].size

      player.set_tracker!("lore_#{id}_ending", ending_key.to_s)
      extra = finish_quest!(player, id)
      { ok: true, message: "#{ending[:text]}#{extra}" }
    end

    def finish_quest!(player, id)
      player.set_tracker!("lore_#{id}_done", 1)
      case id.to_s
      when 'wander'
        player.set_tracker!('lore_free_refit', 1)
      when 'needlekin'
        player.add_keepsake!('a high-shelf tag that kept Needlekin from marking you')
      when 'tobin'
        player.set_tracker!('lore_blessed_floors', 3)
      when 'mira'
        if player.tracker_hash['lore_mira_ending'].to_s == 'protect'
          player.set_tracker!('lore_mira_steady', 1)
        else
          player.set_tracker!('lore_mira_mark_off', 1)
        end
      when 'pack'
        player.set_tracker!('lore_pack_known', 1)
      when 'hinge'
        player.set_tracker!('pip_spotting', 1)
      when 'altar'
        player.set_tracker!('lore_altar_told', 1)
        player.add_keepsake!('a chip of warmth from the First Altar story')
      end
      note = QUESTS[id.to_s][:finish]
      note ? "\n_#{note}_" : ''
    end

    def free_refit?(player)
      player.tracker('lore_free_refit').positive?
    end

    def consume_free_refit!(player)
      player.set_tracker!('lore_free_refit', 0)
    end

    def rest_bonus(player)
      player.tracker('lore_blessed_floors').positive? ? 8 : 0
    end

    def tick_blessing!(player)
      left = player.tracker('lore_blessed_floors')
      player.set_tracker!('lore_blessed_floors', left - 1) if left.positive?
    end

    def shrine_bonus(player)
      return 0 unless player.tracker('lore_mira_steady').positive?

      player.set_tracker!('lore_mira_steady', 0)
      5
    end

    def mark_discount(player)
      player.tracker('lore_mira_mark_off').positive? ? 10 : 0
    end

    def consume_mark_discount!(player)
      player.set_tracker!('lore_mira_mark_off', 0)
    end

    def pack_greeting(player)
      return nil unless player.tracker('lore_pack_known').positive?

      floor = ((player.current_floor.to_i - 1) % 35) + 1
      return nil unless (26..30).cover?(floor)

      '_The dens know your step. Bran does not speak. Lumen\'s warmth reaches the hall. Nettle barrels past and keeps going._'
    end

    def altar_whisper(player)
      return nil unless player.tracker('lore_altar_told').positive?

      '_The stone remembers the telling. The hymn is clearer than last time._'
    end

    def fairy_topics
      [
        topic('lacta', 'Sister Lacta', 'residents', { resident_met_nectar: 1 }, 'Meet Sister Nectar',
              '"Lacta keeps the station," Berry says. "Cheerful. Clinical. Nectar\'s spare, if you need a name for it. That is enough."',
              '"Nectar\'s spare," Syn says. "Lab coat, bright voice, holy dairy manners. I like her. I do not volunteer for the frame."'),
        topic('relics', 'The relics', 'clergy', { unique_relic_bosses: 1 }, 'Face a relic holding a throne',
              '"Empty thrones wake old things," Berry says. "A bride, a mirror, a cup, a stone. I do not like the glass one. Syn will not talk about it."',
              '"Relics hold a throne when a lord is away," Syn says. "The Queen finds the Bride hilarious. I deny that forever. The Dryad is fond of the Chalice. The Saint stays behind glass, and I do not discuss her."'),
        topic('pack_names', 'The named pack', 'clergy', { lore_pack_known: 1 }, 'Learn the three den names',
              '"Bran, Lumen, and Nettle," Berry says, delighted. "The rest can stay a crowd. Nettle is the one I would sneak scraps to."',
              '"Bran speaks when my pupper sleeps. Lumen keeps the dens warm. Nettle is family-dumb and perfect. The rest of the pack is weather with teeth."'),
        topic('living_minds', 'Named living minds', 'residents', { mimics_removed_count: 1 }, 'Tear free a living piece',
              '"Syn\'s older pieces have names," Berry says. "Wander walks. Velvet wants to be seen. Click likes to be asked. Drip has no dignity. Needlekin thinks it can ink. I wear none of them."',
              '"Wander, Velvet, Click, Drip, Needlekin," Syn says. "They defer to the Original. Wander left because I stopped looking. Needlekin stays high, or it tries to finish people."'),
        topic('grove_counter', 'Nerys\'s season', 'residents', { alraune_story_done: 1 }, 'Finish Nerys\'s Grove Counter',
              '"She stayed a resident either way," Berry says. "Counter or grove. I still feed her. Her mother still asks if she ate."',
              '"I wanted her near the books. The Dryad wanted a season. Nerys chose, and she still comes home smelling of fruit."'),
        topic('pip_frame', 'Pip\'s frame', 'residents', { pip_story_done: 1 }, 'Finish Pip\'s Frame',
              '"Petals and no words," Berry says. "Pip framed the silence. I will not mock that. Pants are still a separate argument."',
              '"The Queen left petals. Pip hung the note beside a trap she loves. Nobody explains the petals. Good."'),
        topic('blank_wing', 'The blank wing', 'residents', { cartographer_story_done: 1 }, 'Finish Fang\'s Blank Wing',
              '"He got one true secret and filed it," Berry says. "If he loitered at a certain door, you did not hear it from me."',
              '"I gave him one real floor secret. He filed it. What he did with the rest of the afternoon is his map, not my gossip."'),
        topic('lacta_frame', 'Lacta\'s station', 'residents', { nectar_frame_done: 1 }, 'Finish Lacta\'s Frame',
              '"The station keeps the same blessing as the shrine now," Berry says. "Smaller room. Same holiness. I still send her the tense ones."',
              '"Nectar blessed Lacta\'s frames the way she blessed the shrine. I kept the jokes for after service. Mostly."'),
        topic('runaway_rings', 'The runaway rings', 'residents', { covar_story_done: 1 }, 'Finish Covar\'s Runaway Rings',
              '"Wander came home," Berry says. "I wanted those rings stopped. I am also glad they are gone from my shelves. Both can be true."',
              '"They sulk when I stop looking. Covar shelves them. I notice. I always notice."'),
        topic('who_made', 'Who made the temple', 'temple', { temple_revealed: 1 }, 'Hear Syn name the temple',
              '"They built it together," Berry says. "Syn and the Queen made the traps. The Dryad dreamed the vines. Syn and the King made the spawning. The Lich taught the lust-work. Syn gave her pupper room to run."',
              '"I can say it plainly now. Queen and I made the traps. Dryad dreamed the vines. King and I made the spawning. Lich taught me the lust-work. I gave Alpha the wide floors. The rest of the clergy built the stone."'),
        topic('cycle_regular', 'A longer regular', 'general', { cycles_completed: 5 }, 'Complete 5 cycles',
              '"Fifth loop," Berry says, fond. "You are furniture with a pulse. Eat something. Then climb."',
              '"Fifth loop and you are still pretty. The place runs better with repeat sinners. Ask me about the battery sometime. I will hint. I will not lecture."'),
        topic('berry_stall', 'The festival stall', 'general', :always, nil,
              '"Before Syn I kept a stall and fed whoever looked hungry," Berry says, softer. "She crashed it. I remember the feeding more than the town. The hometown I forgot on purpose. Do not ask me that while she is listening."',
              '"Berry\'s old town is hers," Syn says. "I do not tell that story. She fed me. That is the part I keep."'),
        topic('first_altar', 'The first altar', 'temple', { lore_altar_told: 1 }, 'Hear Syn tell the First Altar story',
              '"She gets flustered about that stone," Berry says. "It claims her. I find that cute. She hates that I find it cute."',
              '"I knelt at a ruined altar before there was a temple. The old worshippers offered love, not depravity, and starved her. The stone still claims me. I am embarrassed. I am also flattered. Do not make me say that twice."')
      ]
    end

    def topics_for(person)
      case person.to_s
      when 'berry', 'syn' then fairy_topics
      when 'nectar'
        [{ key: 'lacta', label: 'Sister Lacta', category: 'residents', unlock: :always,
           question: 'What about Sister Lacta?',
           nectar: '"My lay sister," Nectar says. "Lacta keeps the station. Cheerful, clinical, and holy in a lab coat. Mira helps her between offerings."' }]
      when 'covar'
        [{ key: 'living_minds', label: 'Named minds', category: 'residents',
           unlock: { requirement: { mimics_removed_count: 1 } }, unlock_text: 'Tear free a living piece',
           question: 'Do the living pieces have names?',
           covar: '"The Syn-made ones do," Covar says. "Wander walks. Velvet wants eyes. Click waits to be asked. Drip has no shame. Needlekin stays high. They all defer to the Original."' }]
      when 'pip'
        [{ key: 'the_hinge', label: 'Who made the hinge', category: 'clergy',
           unlock: { requirement: { traps_triggered: 10 } }, unlock_text: 'Get caught 10 times',
           question: 'Who made this hinge?',
           pip: '"Syn\'s patience, the Queen\'s hinge-work," Pip says. "I can name the work. I cannot name where I came from. Ask about plates."' }]
      when 'queen'
        [{ key: 'mirror_queen', label: 'The Mirror Queen', category: 'clergy',
           unlock: { relic: 'Mirror Queen' }, unlock_text: 'Face the Mirror Queen',
           question: 'What about the mirror on your throne?',
           queen: '"A vanity that learned to wear guests," she says, amused. "It has always been there. Ask Syn. She dared me to hang it."' }]
      when 'dryad'
        [{ key: 'chalice', label: 'The Chalice', category: 'clergy',
           unlock: { relic: 'Chalice That Never Empties' }, unlock_text: 'Face the Chalice',
           question: 'What about the cup that never empties?',
           dryad: '"My sap-cup, remade," she says warmly. "She wants to run dry and cannot. Be gentle. Hospitality is not the same as hunger."' }]
      when 'lich'
        [{ key: 'confessional', label: 'The Confessional', category: 'clergy',
           unlock: { relic: 'Empty Confessional' }, unlock_text: 'Face the Empty Confessional',
           question: 'What about the listening booth?',
           lich: '"A gift that woke hungry," he says. "Syn built it. I will not discuss the rest. Your secrets are already loud enough."' },
         { key: 'saint_glass', label: 'The glass', category: 'clergy',
           unlock: { relic: 'Drowned Saint' }, unlock_text: 'Face the Drowned Saint',
           question: 'What is behind the glass?',
           lich: '"A seal I keep," he says. "Syn went once. She will not go again. That is all the gossip you get from me."' }]
      when 'alpha'
        [{ key: 'den_names', label: 'The dens', category: 'temple',
           unlock: { requirement: { lore_pack_known: 1 } }, unlock_text: 'Learn the three den names',
           question: 'Who keeps the dens?',
           alpha: 'He huffs the names like a greeting. *Bran. Lumen. Nettle.* Then *pack*, and the rest stay a crowd.' }]
      else
        []
      end
    end

    def topic(key, label, category, unlock, unlock_text, berry, syn)
      row = { key: key, label: label, category: category, question: "What about #{label}?",
              berry: berry, syn: syn }
      if unlock == :always
        row[:unlock] = :always
      elsif unlock.is_a?(Hash) && unlock[:temple_revealed]
        row[:unlock] = { temple: true }
        row[:unlock_text] = unlock_text
      else
        row[:unlock] = { requirement: unlock }
        row[:unlock_text] = unlock_text
      end
      row
    end
  end
end
