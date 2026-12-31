# frozen_string_literal: true

module Engine
  # Climb comforts and between-climb toys: floor moods, Berry contracts,
  # practice bouts, camp, journals, and shared season goals.
  module TowerLife
    module_function

    FLOOR_MODS = [
      { key: 'beast_hall', name: 'Beast Hall', blurb: 'Beasts crowd this floor.', monsters: { beast: 2.2 } },
      { key: 'trap_floor', name: 'Trap Floor', blurb: 'The floor is thick with traps.', rooms: { trap: 1.8 } },
      { key: 'quiet_floor', name: 'Quiet Floor', blurb: 'Fewer fights, more strange rooms.', rooms: { monster: 0.7, event: 1.5 } },
      { key: 'slime_hall', name: 'Slime Hall', blurb: 'Slimes seep from the walls.', monsters: { slime: 2.2 } },
      { key: 'demon_hall', name: 'Demon Hall', blurb: 'Demons linger on this floor.', monsters: { demon: 2.0 } }
    ].freeze

    CONTRACTS = {
      'demon_kneel' => { name: 'Demon Kneeling', need: 3, reward: 45, kind: :satisfy_demon,
                         text: 'Satisfy 3 demons this climb.' },
      'deep_twenty' => { name: 'No Rest to Twenty', need: 20, reward: 55, kind: :floor_no_rest,
                         text: 'Reach floor 20 without resting.' },
      'eight_falls' => { name: 'Eight Falls', need: 8, reward: 40, kind: :kills,
                         text: 'Defeat 8 monsters this climb.' },
      'three_chests' => { name: 'Three Lids', need: 3, reward: 35, kind: :chests,
                          text: 'Open 3 chests this climb.' }
    }.freeze

    PRACTICE_BOSSES = {
      'broodmother' => 'Mimic Broodmother',
      'queen' => 'Succubus Queen',
      'king' => 'Incubus King',
      'dryad' => 'Verdant Dryad',
      'lich' => 'Lich Lord',
      'alpha' => 'Alpha Beast',
      'eros' => 'Eros'
    }.freeze

    FORM_STOCK = {
      'kitten' => ['Enchanted Whip', 'Silvered Rapier'],
      'puppy' => ['Beastbane Spear', 'Reinforced Chaps'],
      'hucow' => ['Leather Harness', 'Breast Growth Tonic'],
      'succubus' => ['Riding Crop of Mastery', 'Soul-Draining Blade'],
      'kitsune' => ['Enchanted Whip', 'Silvered Rapier']
    }.freeze

    def build_score(item)
      Hash(item.stat_modifiers).sum do |key, value|
        next 0 unless value.is_a?(Numeric)

        %w[strength agility resistance damage lust_resist].include?(key.to_s) ? value.to_f : value.to_f * 10
      end
    end

    def form_stock(player, category)
      names = FORM_STOCK[player.active_transformation_key.to_s]
      return [] unless names

      ::Equipment.where(name: names, cursed: false).all.select { |item| item.type.to_s == category.to_s || (category.to_s == 'armor' && item.type.to_s == 'armor') || (category.to_s == 'special' && item.type.to_s == 'special') }
    end

    def floor_mod(player)
      stamp = "#{player.current_cycle}:#{player.current_floor}"
      if player.tracker_hash['floor_mod_stamp'].to_s != stamp
        pick = FLOOR_MODS[(player.current_cycle.to_i * 17 + player.current_floor.to_i) % FLOOR_MODS.size]
        player.set_tracker!('floor_mod', pick[:key])
        player.set_tracker!('floor_mod_stamp', stamp)
      end
      FLOOR_MODS.find { |mod| mod[:key] == player.tracker_hash['floor_mod'].to_s } || FLOOR_MODS.first
    end

    def floor_mod_line(player)
      mod = floor_mod(player)
      "**#{mod[:name]}** — #{mod[:blurb]}"
    end

    def room_weight(player, kind, weight)
      mult = floor_mod(player).dig(:rooms, kind.to_sym) || 1.0
      [(weight * mult).round, 1].max
    end

    def monster_weight(player, type)
      floor_mod(player).dig(:monsters, type.to_sym) || 1.0
    end

    def contract(player)
      CONTRACTS[player.tracker_hash['climb_contract'].to_s]
    end

    def offer_contract!(player, key)
      spec = CONTRACTS[key.to_s]
      return { ok: false, message: 'Berry does not have that contract.' } unless spec
      return { ok: false, message: 'Finish or drop your current contract first.' } if contract(player)

      player.set_tracker!('climb_contract', key.to_s)
      player.set_tracker!('climb_contract_progress', 0)
      player.set_tracker!('climb_contract_rested', 0)
      { ok: true, message: "Berry pins a contract: **#{spec[:name]}**. #{spec[:text]}" }
    end

    def drop_contract!(player)
      player.set_tracker!('climb_contract', '')
      player.set_tracker!('climb_contract_progress', 0)
      { ok: true, message: 'Berry tears up the contract. No hard feelings. Some hard feelings.' }
    end

    def note_contract!(player, kind, log = nil, amount: 1)
      spec = contract(player)
      return unless spec && spec[:kind] == kind
      return if kind == :floor_no_rest && player.tracker('climb_contract_rested').positive?

      progress = player.tracker('climb_contract_progress') + amount
      player.set_tracker!('climb_contract_progress', progress)
      return unless progress >= spec[:need]

      player.gain_lp!(spec[:reward])
      player.bump_tracker!('climb_contracts_done')
      player.set_tracker!('climb_contract', '')
      player.set_tracker!('climb_contract_progress', 0)
      player.set_tracker!('climb_discount', 1)
      log << "Berry's contract **#{spec[:name]}** is done. **+#{spec[:reward]} LP**, and her next price is kinder." if log
    end

    def note_rest!(player)
      return unless contract(player)&.dig(:kind) == :floor_no_rest

      player.set_tracker!('climb_contract_rested', 1)
    end

    def shop_discount(player)
      player.tracker('climb_discount').positive? ? 0.9 : 1.0
    end

    def spend_discount!(player)
      player.set_tracker!('climb_discount', 0) if player.tracker('climb_discount').positive?
    end

    def practice?(enc)
      enc && (enc[:practice] || enc['practice'])
    end

    def start_practice!(player, query)
      name = PRACTICE_BOSSES[query.to_s.downcase] || PRACTICE_BOSSES.values.find { |boss| boss.downcase.include?(query.to_s.downcase) }
      return { ok: false, message: 'Name a boss you have already faced: Broodmother, Queen, King, Dryad, Lich, Alpha, or Eros.' } unless name

      seen = Array(player.tracker_hash['bosses_seen']).map(&:to_s) + Array(player.tracker_hash['relic_bosses_seen']).map(&:to_s)
      unless seen.include?(name) || player.tracker('bosses_defeated').positive? || player.tracker('cycles_completed').positive?
        return { ok: false, message: "You have not faced **#{name}** yet." }
      end

      floors = { 'Mimic Broodmother' => 5, 'Succubus Queen' => 10, 'Incubus King' => 15, 'Verdant Dryad' => 20, 'Lich Lord' => 25, 'Alpha Beast' => 30, 'Eros' => 35 }
      boss = Engine::BossFights.boss_for_floor(floors[name])
      boss = boss.merge(practice: true, is_boss: true) if boss
      return { ok: false, message: 'That practice bout could not be staged.' } unless boss

      player.store_encounter!(boss)
      { ok: true, encounter: boss, message: "**Practice** — #{name}. No LP, no curse, no defeat. Fight, flee, or submit." }
    end

    def camp?(player)
      player.tracker('camp_pending').positive? && player.current_floor.to_i == 1
    end

    def open_camp!(player)
      player.set_tracker!('camp_pending', 1)
    end

    def leave_camp!(player)
      player.set_tracker!('camp_pending', 0)
      player.bump_tracker!('camps_left')
    end

    def note_weakness!(player, type, satisfied: false)
      key = player.active_transformation_key
      return unless key
      return unless Engine::TransformationSystem.weakness_for(key).to_s == type.to_s

      player.bump_tracker!('weakness_clears')
      player.bump_tracker!('weakness_satisfies') if satisfied
    end

    def note_monster!(player, name, type, result)
      seen = player.tracker_hash['bestiary']
      seen = seen.is_a?(Hash) ? seen.dup : {}
      key = name.to_s
      row = seen[key].is_a?(Hash) ? seen[key].dup : { 'type' => type.to_s, 'met' => 0, 'killed' => 0, 'satisfied' => 0 }
      row['met'] = row['met'].to_i + 1
      row['killed'] = row['killed'].to_i + 1 if result == :killed
      row['satisfied'] = row['satisfied'].to_i + 1 if result == :satisfied
      row['type'] = type.to_s
      seen[key] = row
      player.set_tracker!('bestiary', seen)
    end

    def bestiary(player)
      Hash(player.tracker_hash['bestiary']).sort_by { |name, _| name.to_s }
    end

    def bond_cosmetic(player)
      key = player.active_transformation_key
      return nil unless key && Engine::TransformationSystem.deepen_stage(player, key) >= 10

      form = Engine::TransformationSystem.get(key)
      "Bonded #{form[:name]}"
    end

    def bond_scene(player, who)
      key = player.active_transformation_key
      return nil unless key && Engine::TransformationSystem.deepen_stage(player, key) >= 10
      return nil if player.tracker("bond_scene_#{key}").positive?

      form = Engine::TransformationSystem.get(key)
      player.set_tracker!("bond_scene_#{key}", 1)
      if who.to_s == 'eros'
        "Eros looks at your #{form[:name]} shape and smiles like a lock turning. \"Stage ten. You wore it until it wore you. Come closer.\""
      else
        "Syn studies the #{form[:name]} you have become and taps her needle once. \"Bonded all the way. Hold still. I want the line of it.\""
      end
    end

    def form_line(player, who)
      form = Engine::TransformationSystem.active(player)
      return nil unless form

      case [who.to_s, form[:name]]
      when ['berry', 'HuCow'] then 'Berry eyes your heavier, lactating breasts. "Milk run later, sugar. I brought a pail and no shame."'
      when ['berry', 'Kitsune'] then 'Berry squints at your tails. "If those illusions steal from my counter, I am billing the fox."'
      when ['covar', 'HuCow'] then 'Covar snorts. "Soft body, loud appetite. Living gear likes a cow that stands still."'
      when ['syn', 'Kitsune'] then 'Syn watches your tails and smirks. "Trick me and I will ink the lie where everyone can read it."'
      else "#{who.to_s.capitalize} notices the #{form[:name]} you are wearing."
      end
    end

    def resident_arc(player, who)
      stage = player.tracker("arc_#{who}")
      form = player.active_transformation_name || 'human'
      lines = {
        'berry' => [
          "Berry leans on the counter. \"You came back as a #{form}. Cute. Dangerous. I approve.\"",
          'Berry lowers her voice. "Syn asked if you were eating. I said you were busy being ruined. She smiled. That is worse."',
          'Berry slides you a sweet. "Between climbs, sugar. The tower can wait one breath."'
        ],
        'covar' => [
          'Covar glances at your living gear. "Still wearing what bit you. Good. Means you learned the price."',
          'Covar taps a needle. "Defeat is not the end of a fitting. Come back and I will see what stayed."',
          'Covar almost smiles. "You keep returning. The shop notices."'
        ],
        'syn' => [
          'Syn looks you over after the fall. "Broken, and still wearing the shape. Good."',
          'Syn glances at your bond. "A form that stays through defeat is a form that means it."',
          'Syn sets the needle down. "Stage ten can wait. Sit. Tell me where it hurts."'
        ]
      }
      list = lines[who.to_s]
      return nil unless list

      line = list[stage % list.size]
      player.set_tracker!("arc_#{who}", stage + 1)
      line
    end

    def unfinished_stories(player)
      lines = []
      if defined?(Engine::SaintQuest) && Engine::SaintQuest.syn_gone?(player)
        lines << 'Drowned Saint — Syn is still in that story.'
      end
      lines << 'A climb contract is still pinned at Berry\'s board.' if contract(player)
      lines << 'Floor 1 camp is waiting. Talk, spend, then begin the climb.' if camp?(player)
      if defined?(Engine::Residents)
        Engine::Residents::RESIDENTS.each_key do |id|
          next unless Engine::Residents.chain(id) && Engine::Residents.story_unlocked?(player, id)
          next if Engine::Residents.story_done?(player, id)
          next if %w[vex nectar].include?(id.to_s) && Engine::Residents.story_step(player, id).zero?

          lines << "#{Engine::Residents::RESIDENTS[id][:name]} still has a story waiting."
        end
        if Engine::Residents.chain('covar') && Engine::Residents.story_unlocked?(player, 'covar') &&
           !Engine::Residents.story_done?(player, 'covar')
          lines << 'Covar still has a story waiting.'
        end
        lines << 'Sister Lacta\'s station is still waiting on Nectar\'s blessing.' if Engine::Residents.followup_available?(player, 'nectar')
      end
      lines << 'No unfinished story is marked on this save.' if lines.empty?
      lines
    end

    def next_unlocks(player)
      lines = []
      form = Engine::TransformationSystem.visible(player).find { |key, _| !player.unlocked_transformations.include?(key) }
      if form
        lines << "**Form:** #{form[1][:name]} — #{Engine::TitleSystem.progress_text(player, form[1][:requirement])}"
      end
      title = Engine::TitleSystem.visible_titles(player).find { |key, spec| !player.earned_titles.include?(key.to_s) && spec[:requirement] }
      lines << "**Title:** #{title[1][:name]} — #{Engine::TitleSystem.progress_text(player, title[1][:requirement])}" if title
      achievement = Engine::TitleSystem.achievements_in('combat', player).find { |entry| !player.earned_achievements.include?(entry[:id]) }
      lines << "**Achievement:** #{achievement[:name]} — #{achievement[:description]}" if achievement
      quest = Engine::Quests::QUESTS.first
      lines << "**Berry:** #{quest[1][:name]} — #{quest[1][:target]} #{quest[1][:tracker].to_s.tr('_', ' ')}" if quest
      lines
    end

    def form_checklist(player, key)
      form = Engine::TransformationSystem.get(key)
      return [] unless form

      Hash(form[:requirement]).map do |req, needed|
        tag = Engine::TitleSystem::TRACKER_TAGS[req.to_sym]
        option = tag ? Engine::ContentOptions.preference(tag)&.dig(:label) || tag : nil
        gate = option && !Engine::ContentOptions.enabled?(player, tag) ? " · needs **#{option}** on" : ''
        "#{Engine::TitleSystem.progress_text(player, req => needed)}#{gate}"
      end
    end

    def save_look!(player)
      player.set_tracker!('look_title', player.selected_title.to_s)
      player.set_tracker!('look_form', player.active_transformation_key.to_s)
      { ok: true, message: 'Saved this title and form as your look.' }
    end

    def wear_look!(player)
      title = player.tracker_hash['look_title'].to_s
      form = player.tracker_hash['look_form'].to_s
      player.select_title!(title) if !title.empty? && player.respond_to?(:select_title!)
      player.select_transformation!(form.empty? ? nil : form)
      { ok: true, message: 'You put the saved look back on.' }
    end

    def pin_scene!(player, text)
      player.set_tracker!('pinned_scene', text.to_s[0, 500])
    end

    def pinned_scene(player)
      player.tracker_hash['pinned_scene'].to_s
    end

    def note_week_floor!(player)
      return unless defined?(Engine::Weekly)

      key = "week_floor_#{Engine::Weekly.week_index}"
      best = [player.tracker(key), player.current_floor.to_i].max
      player.set_tracker!(key, best)
    end

    def weekly_floors(limit = 10)
      return [] unless defined?(Engine::Weekly)

      key = "week_floor_#{Engine::Weekly.week_index}"
      Player.all.filter_map do |player|
        next if player.character_name.to_s.empty?
        next if defined?(Engine::ProfileSystem) && Engine::ProfileSystem.hidden_from_leaderboard?(player)

        floor = player.tracker(key)
        next if floor <= 0

        { player: player, floor: floor }
      end.sort_by { |row| -row[:floor] }.first(limit)
    end

    def season_goal_supported?
      DB.table_exists?(:season_goals)
    end

    def note_season!(player)
      return unless season_goal_supported?

      pack = Engine::Seasons.active
      return unless pack

      key = pack.key.to_s
      row = DB[:season_goals].where(season_key: key).first
      unless row
        DB[:season_goals].insert(season_key: key, progress: 0, target: 80, cleared: false)
        row = DB[:season_goals].where(season_key: key).first
      end
      player.set_tracker!("season_played_#{key}", 1)
      return if row[:cleared]

      DB[:season_goals].where(season_key: key, cleared: false).update(progress: Sequel[:progress] + 1)
      row = DB[:season_goals].where(season_key: key).first
      return unless row[:progress].to_i >= row[:target].to_i

      updated = DB[:season_goals].where(season_key: key, cleared: false).update(cleared: true)
      return unless updated.positive?

      Player.each do |delver|
        delver.set_tracker!("season_kept_#{key}", 1) if delver.tracker("season_played_#{key}").positive?
      end
    end

    def season_goal_line
      return nil unless season_goal_supported?

      pack = Engine::Seasons.active
      return nil unless pack

      row = DB[:season_goals].where(season_key: pack.key.to_s).first
      progress = row ? row[:progress].to_i : 0
      target = row ? row[:target].to_i : 80
      if row && row[:cleared]
        "### Season goal\nCleared. Delvers who played this season keep a mark on their profile."
      else
        "### Season goal\nThe tower is filling a shared meter: **#{progress}/#{target}** rooms."
      end
    end

    def season_cosmetic(player)
      Engine::Seasons.season_keys.filter_map do |key|
        next unless player.tracker("season_kept_#{key}").positive?

        "Kept #{key.to_s.tr('_', ' ')}"
      end.first
    end

    def ledger_lines(player, kind, extra = {})
      lines = ["**#{kind} ledger**"]
      lines << "LP this climb: **#{player.tracker('run_lp_gained')}**"
      lines << "Gear lost: #{Array(extra[:gear_lost]).join(', ')}" if extra[:gear_lost]&.any?
      lines << "Curse: **#{extra[:curse]}**" if extra[:curse]
      if (form = player.active_transformation_key)
        lines << "Form bond: stage **#{Engine::TransformationSystem.deepen_stage(player, form)}**/10"
      end
      lines << "Berry quests finished: **#{player.tracker('berry_quests_completed')}**"
      lines
    end
  end
end
