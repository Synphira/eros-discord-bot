# frozen_string_literal: true

require 'json'

class Player < Sequel::Model(:players)
  MAX_LP_BASE = 100
  MAX_DEFIANCE = 100

  plugin :timestamps, update_on_create: true
  plugin :serialization, :json, :body_parts, :trackers, :titles, :achievements, :preferences, :body_sizes,
         :conditions, :transformations
  set_primary_key :discord_id
  unrestrict_primary_key

  many_to_many :curses,
               left_key: :player_id,
               right_key: :curse_id,
               join_table: :player_curses

  one_to_many :player_curse_rows,
              class: :PlayerCurse,
              key: :player_id

  many_to_many :equipment,
               class: :Equipment,
               left_key: :player_id,
               right_key: :equipment_id,
               join_table: :player_equipment

  one_to_many :player_equipment_rows,
              class: :PlayerEquipment,
              key: :player_id

  plugin :validation_helpers

  def validate
    super
    validates_presence %i[discord_id hp max_hp lp current_floor gender level defiance lust]
    validates_operator(:>=, 0, :hp)
    validates_operator(:>=, 0, :lp)
    validates_operator(:>=, 0, :lust)
    validates_operator(:>=, 0, :defiance)
    validates_operator(:>=, 1, :current_floor)
    validates_operator(:>=, 1, :level)
  end

  def self.create_from_archetype!(discord_id:, archetype:, submission: 0, character_name: nil)
    player = create(
      discord_id: discord_id,
      character_name: character_name,
      gender: archetype[:gender],
      body_parts: archetype[:body_parts],
      level: 1,
      defiance: MAX_DEFIANCE,
      lust: 0,
      strength: 5,
      agility: 5,
      resistance: 5,
      submission: submission.to_i,
      pos_x: 0,
      pos_y: 0,
      hp: 100,
      max_hp: 100,
      lp: 0,
      current_floor: 1,
      highest_floor_reached: 1,
      in_combat: false
    )
    player.restore_legacy!
    player
  end

  RUN_TRACKERS = %w[run_flee_attempts run_submissions run_floors_cleared run_climaxes climax_addicted floors_since_climax
                    corruption run_kills run_rests run_shop_buys run_form_changes run_lp_gained
                    camp_pending climb_discount climb_contract climb_contract_progress climb_contract_rested
                    post_encounter clear_ledger_pending].freeze

  # Challenge and Pure counters. These belong to the current cycle, so a
  # tower clear can start a fresh attempt without waiting for a defeat.
  CYCLE_ATTEMPT_TRACKERS = %w[
    run_flee_attempts run_submissions run_floors_cleared
    run_kills run_rests run_shop_buys run_form_changes
  ].freeze
  CYCLE_ATTEMPT_STAMP = 'challenge_cycle'

  # Dropped on /restart (legacy save), kept through defeat. berry_quests_completed stays.
  CHARACTER_STORY_TRACKERS = %w[
    berry_story_step berry_story_start syn_story_accepted berry_quests_active
    covar_topics_heard
    vex_story_done nectar_story_done vex_ending nectar_ending
    pip_story_done cartographer_story_done alraune_story_done covar_story_done
    pip_ending cartographer_ending alraune_ending
    nectar_frame_done nectar_frame_step nectar_frame_start
    covar_free_tear_used pip_watch_stamp pip_watch_used
    vex_restoration_done vex_restoration_step vex_restoration_start
    nectar_met
    pip_beats_heard pip_milestones_heard pip_note_delivered pip_spotting pip_reviewed
  ].freeze

  CHARACTER_STORY_KEEPSAKES = [
    "a pressed petal from Berry's second bouquet",
    "a seam of the Original's own thread, freely given",
    'a hymn sheet from the shrine, amended in Nectar\'s hand',
    'a spare button off the restored Original',
    'a pressed petal from the Queen\'s unanswered note',
    'a torn corner from the blank wing of Fang\'s map',
    'a dried fruit from the Dryad\'s grove, still sweet',
    'a runaway ring that came home and stayed',
    'a brass tag from Sister Lacta\'s blessed station',
    'a high-shelf tag that kept Needlekin from marking you',
    'a chip of warmth from the First Altar story'
  ].freeze

  def character_story_tracker_key?(key)
    k = key.to_s
    return true if CHARACTER_STORY_TRACKERS.include?(k)
    return true if k.start_with?('saint_') || k == 'syn_taken' || k == 'drowned_saint_defeats'
    return true if k.match?(/\Aresident_(?:met_)?[a-z]+\z/)
    return true if k.match?(/\Aresident_[a-z]+_(?:step|start)\z/)
    return true if k.start_with?('lore_')

    false
  end

  # Trackers kept across /restart, with once-per-delver story quests stripped.
  # Pass a hash to sanitize a legacy blob (also covers older saves).
  def legacy_trackers(source = nil)
    data = (source || tracker_hash).reject { |k, _| RUN_TRACKERS.include?(k.to_s) || character_story_tracker_key?(k) }
    if data.key?('marks_owned')
      marks = Array(data['marks_owned']).map(&:to_s) - %w[wedding_mark]
      data = data.merge('marks_owned' => marks)
    end
    if data.key?('keepsakes')
      keeps = Array(data['keepsakes']).map(&:to_s) - CHARACTER_STORY_KEEPSAKES
      data = data.merge('keepsakes' => keeps)
      if data.key?('keepsakes_pinned')
        pins = Array(data['keepsakes_pinned']).map(&:to_s) & keeps
        data = data.merge('keepsakes_pinned' => pins)
      end
    end
    data
  end

  def save_legacy!
    row = {
      trackers: JSON.generate(legacy_trackers),
      titles: JSON.generate(earned_titles),
      achievements: JSON.generate(earned_achievements),
      selected_title: selected_title,
      highest_floor_reached: highest_floor_reached.to_i,
      preferences: JSON.generate(preferences.is_a?(Hash) ? preferences : {}),
      saved_at: Time.now
    }
    if transformations_supported?
      row[:transformations] = JSON.generate(unlocked_transformations)
      row[:active_transformation] = active_transformation
    end
    ds = DB[:legacy_progress].where(discord_id: discord_id)
    ds.update(row).zero? && DB[:legacy_progress].insert(row.merge(discord_id: discord_id))
  end

  def restore_legacy!
    row = DB[:legacy_progress].where(discord_id: discord_id).first
    return false unless row

    raw = JSON.parse(row[:trackers].to_s.empty? ? '{}' : row[:trackers])
    restored = {
      trackers: legacy_trackers(raw),
      titles: JSON.parse(row[:titles].to_s.empty? ? '[]' : row[:titles]),
      achievements: JSON.parse(row[:achievements].to_s.empty? ? '[]' : row[:achievements]),
      selected_title: row[:selected_title],
      highest_floor_reached: [row[:highest_floor_reached].to_i, 1].max,
      preferences: JSON.parse(row[:preferences].to_s.empty? ? '{}' : row[:preferences])
    }
    if transformations_supported? && row.key?(:transformations)
      restored[:transformations] = JSON.parse(row[:transformations].to_s.empty? ? '[]' : row[:transformations])
      restored[:active_transformation] = row[:active_transformation]
    end
    update(restored)
    Engine::NPCSystem.reset_finished!(self)
    DB[:legacy_progress].where(discord_id: discord_id).delete
    true
  rescue JSON::ParserError
    false
  end

  def submission_display
    CharacterArchetypes.submission_label(submission)
  end

  CHARACTER_NAME_LENGTH = (2..24)
  CHARACTER_NAME_FORMAT = /\A[\p{L}\p{N}][\p{L}\p{N} '\-]*\z/

  def self.normalize_character_name(raw)
    raw.to_s.strip.gsub(/\s+/, ' ')
  end

  # Specific people may wear the resident they're based on.
  RESERVED_NAME_OWNERS = {
    'berry' => 325_471_423_508_250_625,
    'covar' => 452_679_089_929_846_784,
    'covar zephyren' => 452_679_089_929_846_784
  }.freeze

  # Names of the tower's own — fairies, the goddess, residents, and bosses.
  # Only the developer may wear one (Syn is based on them, after all).
  def self.reserved_character_names
    names = %w[syn berry eros covar hibiki ruby] + ['covar zephyren', 'ruby awooby']
    if defined?(Engine::NPCSystem) && Engine::NPCSystem.const_defined?(:NPCS)
      names += Engine::NPCSystem::NPCS.values.map { |n| n[:name] }
    end
    if defined?(Engine::BossFights) && Engine::BossFights.const_defined?(:BOSSES)
      names += Engine::BossFights::BOSSES.values.map { |b| b[:name] }
    end
    names.compact.map { |n| normalize_character_name(n).downcase }.uniq
  end

  def self.character_name_error(name, except_id: nil)
    unless CHARACTER_NAME_LENGTH.cover?(name.length)
      return "Names must be #{CHARACTER_NAME_LENGTH.min}–#{CHARACTER_NAME_LENGTH.max} characters."
    end
    unless name.match?(CHARACTER_NAME_FORMAT)
      return 'Names may only use letters, numbers, spaces, apostrophes, and hyphens.'
    end
    if reserved_character_names.include?(name.downcase) &&
       !(defined?(Engine::Dev) && Engine::Dev.owner?(except_id)) &&
       RESERVED_NAME_OWNERS[name.downcase] != except_id.to_i
      return "**#{name}** belongs to one of the tower's own — pick another name."
    end

    taken = where(Sequel.function(:lower, :character_name) => name.downcase)
    taken = taken.exclude(discord_id: except_id) if except_id
    return "**#{name}** is already taken — pick another name." if taken.any?

    nil
  end

  def self.find_by_character_name(raw)
    name = normalize_character_name(raw)
    return nil if name.empty?

    first(Sequel.function(:lower, :character_name) => name.downcase)
  end

  def set_character_name!(raw)
    name = self.class.normalize_character_name(raw)
    error = self.class.character_name_error(name, except_id: discord_id)
    return { ok: false, message: error } if error

    update(character_name: name)
    { ok: true, message: "Your delver is now known as **#{name}**." }
  rescue Sequel::UniqueConstraintViolation
    { ok: false, message: "**#{name}** is already taken — pick another name." }
  end

  def display_name
    character_name.to_s.empty? ? 'Unnamed Delver' : character_name
  end

  def tracker_hash
    trackers.is_a?(Hash) ? trackers : {}
  end

  def tracker(key)
    tracker_hash[key.to_s].to_i
  end

  def cycle_attempt_tracker?(key)
    CYCLE_ATTEMPT_TRACKERS.include?(key.to_s)
  end

  # Align challenge counters with the current cycle. Cycle 1 saves that
  # have never been stamped keep their current climb counts. Later cycles
  # that still carry a previous cycle's counts start a clean attempt.
  def sync_cycle_attempt!
    cycle = [current_cycle.to_i, 1].max
    stamp = tracker_hash[CYCLE_ATTEMPT_STAMP].to_i
    return self if stamp == cycle

    data = tracker_hash.dup
    if stamp.zero? && cycle <= 1
      data[CYCLE_ATTEMPT_STAMP] = cycle
    else
      CYCLE_ATTEMPT_TRACKERS.each { |name| data[name] = 0 }
      data[CYCLE_ATTEMPT_STAMP] = cycle
    end
    update(trackers: data)
    self
  end

  def reset_cycle_attempt!(cycle = current_cycle)
    data = tracker_hash.dup
    CYCLE_ATTEMPT_TRACKERS.each { |name| data[name] = 0 }
    data[CYCLE_ATTEMPT_STAMP] = [cycle.to_i, 1].max
    update(trackers: data)
    self
  end

  def bump_tracker!(key, by = 1)
    sync_cycle_attempt! if cycle_attempt_tracker?(key)
    data = tracker_hash.dup
    data[key.to_s] = data[key.to_s].to_i + by
    update(trackers: data)
    Engine::Badges.note_tracker!(self, key) if defined?(Engine::Badges)
  end

  def remember!(key, value)
    list = Array(tracker_hash[key.to_s])
    return if list.include?(value)

    update(trackers: tracker_hash.merge(key.to_s => list + [value]))
  end

  def progress_value(key)
    case key.to_sym
    when :highest_floor then highest_floor_reached.to_i
    when :highest_level then highest_level_reached
    when :curses_acquired
      (Array(tracker_hash['curses_seen']) | curses_dataset.select_map(Sequel[:curses][:name])).size
    when :curses_gained
      # Lifetime curse applications (re-gaining a purged curse counts too).
      # Until the counter exists it reads as the distinct count, so quest
      # baselines recorded before it was tracked stay meaningful.
      tracker_hash.key?('curses_gained') ? tracker('curses_gained') : progress_value(:curses_acquired)
    when :unique_bosses_defeated
      Array(tracker_hash['bosses_seen']).map { |n| Engine::BossFights.canonical_name(n) }.uniq.size
    when :royal_demons_cleared
      (Array(tracker_hash['bosses_seen']) & ['Succubus Queen', 'Incubus King']).size
    when :unique_relic_bosses
      Array(tracker_hash['relic_bosses_seen']).map(&:to_s).uniq.size
    when :mimics_removed_count then cursed_shop_unlocks.size
    when :legendaries_obtained then Engine::ItemRarity.obtained_names(self).size
    when :legendary_shelf_complete
      names = Engine::ItemRarity.shelf_names(self)
      (names - Engine::ItemRarity.obtained_names(self)).empty? ? 1 : 0
    when :cursed_gear_collection_complete
      names = Engine::Treasure.all_mimic_templates.map { |t| t[:name].to_s }
      (names - cursed_shop_unlocks).empty? ? 1 : 0
    when :covar_topics_heard then Array(tracker_hash['covar_topics_heard']).map(&:to_s).uniq.size
    when :current_floor then current_floor.to_i
    when :marks_owned then Engine::Marks.owned(self).size
    when :forms_unlocked then unlocked_transformations.size
    when :chimera_fused then Engine::TransformationSystem.chimera_combo(self) ? 1 : 0
    when :admirer_kinds
      # Kinds ever won, not kinds currently following — admirers wander off
      # (and cap at 3), so the current list can no longer reach 6.
      Engine::Admirers.career_kinds(self)
    when :burdens_carried then Array(tracker_hash['cycle_burdens']).size
    when :oaths_carried then Array(tracker_hash['oath_burdens']).size
    when :is_developer then Engine::Dev.owner?(discord_id) ? 1 : 0
    when :is_bug_tester then Engine::Dev.bug_tester?(discord_id) ? 1 : 0
    when :pure_title then earned_titles.include?('pure') ? 1 : 0
    when :corruption_peak then defined?(Engine::Corruption) ? Engine::Corruption.peak(self) : tracker('corruption_peak')
    when :max_curses_simultaneous then [tracker(key), active_curse_count].max
    when :submission_to_defeat_ratio
      kills = tracker('monsters_killed')
      subs = tracker('submissions')
      kills.zero? ? subs.to_f : subs.to_f / kills
    when :bonds_stage_10
      Engine::TransformationSystem.bonded_forms_count(self)
    when :bestiary_met
      Hash(tracker_hash['bestiary']).size
    when :scenes_pinned
      tracker_hash['pinned_scene'].to_s.empty? ? 0 : 1
    when :seasons_kept
      tracker_hash.keys.count { |key| key.to_s.start_with?('season_kept_') && tracker(key).positive? }
    else tracker(key)
    end
  end

  def set_tracker!(key, value)
    sync_cycle_attempt! if cycle_attempt_tracker?(key)
    update(trackers: tracker_hash.merge(key.to_s => value))
  end

  def earned_titles
    Array(titles).map(&:to_s)
  end

  def earned_achievements
    Array(achievements).map(&:to_s)
  end

  def active_title_key
    return selected_title if selected_title && earned_titles.include?(selected_title)

    Engine::TitleSystem.best_title_key(earned_titles)
  end

  def active_title_name
    Engine::TitleSystem.title(active_title_key)&.dig(:name)
  end

  def select_title!(key)
    if key.nil?
      update(selected_title: nil)
      return { ok: true, message: 'Title cleared — your best title shows automatically.' }
    end

    entry = Engine::TitleSystem.title(key)
    return { ok: false, message: 'Unknown title.' } unless entry
    return { ok: false, message: "You haven't earned **#{entry[:name]}** yet." } unless earned_titles.include?(key.to_s)

    update(selected_title: key.to_s)
    { ok: true, message: "You now bear the title **#{entry[:name]}**." }
  end

  # Records the highest level ever reached (level resets each run, so the
  # lifetime best lives in trackers). Feeds the Highest Level leaderboard.
  def note_styled_clear!
    bump_tracker!('kneeling_clears') if tracker('run_kills').zero?
    bump_tracker!('steel_clears') if tracker('run_submissions').zero?
    bump_tracker!('restless_clears') if tracker('run_rests').zero?
    bump_tracker!('empty_purse_clears') if tracker('run_shop_buys').zero?
    bump_tracker!('human_clears') if active_transformation_key.nil?
    bump_tracker!('burdened_clears') if progress_value(:burdens_carried) >= 3
    bump_tracker!('unshifted_clears') if active_transformation_key && tracker('run_form_changes').zero?
  end

  def note_highest_level!
    set_tracker!('highest_level', level.to_i) if level.to_i > tracker('highest_level')
    Engine::ProfileSystem.note_board_level!(self, level) if defined?(Engine::ProfileSystem)
  end

  def highest_level_reached
    [tracker('highest_level'), level.to_i].max
  end

  def check_progress!
    sync_cycle_attempt!
    if defined?(Engine::Badges)
      Engine::Badges.grant_active!(self)
      Engine::Badges.grant_earned!(self)
      Engine::Badges.sync_staff!(self)
    end
    Engine::TransformationSystem.drop_inactive_bonds!(self) if defined?(Engine::TransformationSystem) && transformations_supported?
    note_highest_level!
    Engine::Corruption.note_peak!(self) if defined?(Engine::Corruption) && Engine::Corruption.enabled?(self)
    lines = []
    3.times do
      new_titles = Engine::TitleSystem::TITLES.reject { |k, t| earned_titles.include?(k) || t[:support] || t[:mail] }
                                              .select { |_, t| Engine::TitleSystem.met?(self, t[:requirement]) }
      new_achievements = Engine::TitleSystem::ACHIEVEMENTS.reject { |a| earned_achievements.include?(a[:id]) }
                                                          .select { |a| Engine::TitleSystem.met?(self, a[:requirement]) }
      break if new_titles.empty? && new_achievements.empty?

      update(titles: earned_titles + new_titles.keys, achievements: earned_achievements + new_achievements.map { |a| a[:id] })
      new_titles.each_value do |t|
        lines << "**New title unlocked:** #{t[:name]} — _#{t[:description]}_ (equip with `/titles`)"
      end
      if new_achievements.size > 3
        reward = new_achievements.sum { |a| a.dig(:reward, :lp).to_i }
        new_achievements.each do |a|
          gained = a.dig(:reward, :lp).to_i
          gain_lp!(gained) if gained.positive?
        end
        bonus = reward.positive? ? " · **+#{reward} LP**" : ''
        lines << "You unlocked **#{new_achievements.size}** achievements#{bonus}."
      else
        new_achievements.each do |a|
          reward = a.dig(:reward, :lp).to_i
          gain_lp!(reward) if reward.positive?
          bonus = reward.positive? ? " · **+#{reward} LP**" : ''
          lines << "**Achievement unlocked:** #{a[:name]} — _#{a[:description]}_#{bonus}"
        end
      end
    end
    lines.concat(check_transformations!)
  end

  def transformations_supported?
    self.class.columns.include?(:transformations)
  end

  def unlocked_transformations
    return [] unless transformations_supported?

    Array(transformations).map(&:to_s)
  end

  def active_transformation_key
    return nil unless transformations_supported?

    key = active_transformation.to_s
    if key == Engine::TransformationSystem::CHIMERA_KEY
      primary = tracker_hash[Engine::TransformationSystem::CHIMERA_PRIMARY_TRACKER].to_s
      return unlocked_transformations.include?(primary) ? primary : nil
    end

    unlocked_transformations.include?(key) ? key : nil
  end

  def active_transformation_name
    Engine::TransformationSystem.active(self)&.dig(:name)
  end

  def check_transformations!
    return [] unless transformations_supported?

    fresh = Engine::TransformationSystem::TRANSFORMATIONS.keys.reject { |k| unlocked_transformations.include?(k) }
                                                          .select { |k| Engine::TransformationSystem.eligible?(self, k) }
    return [] if fresh.empty?

    update(transformations: unlocked_transformations + fresh)
    fresh.map do |k|
      t = Engine::TransformationSystem.get(k)
      "**New hybrid form unlocked:** #{t[:name]} — _#{t[:description]}_ (take it with `/transformation`)"
    end
  end

  def select_transformation!(key)
    return { ok: false, message: 'Hybrid forms need `bundle exec rake db:migrate`.' } unless transformations_supported?

    previous = active_transformation_key
    previous_name = active_transformation_name
    previous_bond = previous && Engine::TransformationSystem.deepen_count(self, previous).positive?

    if key.nil?
      if previous
        Engine::TransformationSystem.clear_bond!(self, previous)
        bump_tracker!('run_form_changes')
      end
      update(active_transformation: nil)
      Engine::TransformationSystem.drop_inactive_bonds!(self)
      fade = previous_bond ? " The **#{previous_name}** bond fades." : ''
      return { ok: true, message: "Your body settles back into its human shape.#{fade}" }
    end

    if key.to_s == Engine::TransformationSystem::CHIMERA_KEY
      return { ok: false, message: 'Chimera forms are gone. Take one hybrid form instead.' }
    end

    entry = Engine::TransformationSystem.get(key)
    return { ok: false, message: 'Unknown transformation.' } unless entry
    return { ok: false, message: "You haven't unlocked **#{entry[:name]}** yet." } unless unlocked_transformations.include?(key.to_s)

    if previous.to_s != key.to_s
      Engine::TransformationSystem.clear_bond!(self, previous) if previous
      bump_tracker!('run_form_changes')
    end
    update(active_transformation: key.to_s)
    Engine::TransformationSystem.drop_inactive_bonds!(self)
    fade = previous_bond && previous.to_s != key.to_s ? " The **#{previous_name}** bond fades." : ''
    { ok: true, message: "Your body shifts — you are now a **#{entry[:name]}** hybrid.#{fade}" }
  end

  def cycle_multiplier
    Engine::Tower.cycle_multiplier(current_cycle)
  end

  def lp_cycle_multiplier
    Engine::Tower.lp_cycle_multiplier(current_cycle)
  end

  def depth_for(cycle, floor)
    ((cycle.to_i - 1) * Engine::Tower::FINAL_BOSS_FLOOR) + [floor.to_i, Engine::Tower::FINAL_BOSS_FLOOR].min
  end

  def deepest_depth
    [tracker('deepest_depth'), depth_for(1, highest_floor_reached)].max
  end

  def self.depth_label(depth)
    depth = [depth.to_i, 1].max
    cycle = ((depth - 1) / Engine::Tower::FINAL_BOSS_FLOOR) + 1
    floor = ((depth - 1) % Engine::Tower::FINAL_BOSS_FLOOR) + 1
    "Cycle #{cycle} · Floor #{floor}"
  end

  def complete_cycle!(deepen: true)
    cleared = current_cycle.to_i
    reward = Engine::Tower.clear_reward_lp(cleared)
    gain_lp!(reward)
    expired = tick_conditions!

    hard_clear = defined?(Engine::HardMode) && Engine::HardMode.active?(self)
    note_styled_clear!
    Engine::Corruption.note_clear!(self) if defined?(Engine::Corruption)
    data = tracker_hash.dup
    data['cycles_completed'] = data['cycles_completed'].to_i + 1
    data['hard_mode_cycles'] = data['hard_mode_cycles'].to_i + 1 if hard_clear
    data['highest_cycle'] = [data['highest_cycle'].to_i, cleared + 1].max
    data['rooms_floor_stamp'] = "#{cleared + 1}:1"
    data['rooms_on_floor'] = 0
    update(
      trackers: data,
      current_cycle: cleared + 1,
      current_floor: 1,
      pos_x: 0,
      pos_y: 0,
      highest_boss_defeated: 0,
      in_combat: false,
      active_encounter: nil,
      active_event: nil
    )
    Engine::TowerLife.note_week!(self, 'cycles') if defined?(Engine::TowerLife)
    note_floor_reached!(1)
    reset_cycle_attempt!(cleared + 1)
    Engine::SaintQuest.note_cycle!(self) if deepen && defined?(Engine::SaintQuest)
    Engine::NPCSystem.reset_finished!(self)
    Engine::Burdens.apply_branded_start!(self)
    { cleared_cycle: cleared, new_cycle: cleared + 1, lp: reward, conditions_expired: expired }
  end

  def body_parts_list
    parts = body_parts.is_a?(Array) ? body_parts.dup : []
    condition_list.each do |cond|
      parts -= Array(cond['remove_parts'])
      parts |= Array(cond['parts'])
    end
    parts
  end

  def body_parts_display
    list = body_parts_list
    list.empty? ? '_none_' : list.join(', ')
  end

  def active_curses
    curses_dataset.where(Sequel[:player_curses][:is_suppressed] => false).all
  end

  def suppressed_curses
    curses_dataset.where(Sequel[:player_curses][:is_suppressed] => true).all
  end

  def active_curse_count
    curses_dataset.where(Sequel[:player_curses][:is_suppressed] => false).count
  end

  def curse_effect_bags
    bags = Hash.new { |h, k| h[k] = [] }
    active_curses.each do |curse|
      curse.stat_modifiers.each do |key, value|
        bags[key.to_s] << value
      end
    end
    condition_list.each do |cond|
      Hash(cond['effects']).each { |key, value| bags[key.to_s] << value }
    end
    Engine::TransformationSystem.effects(self).each { |key, value| bags[key.to_s] << value }
    Engine::Burdens.effects(self).each { |key, value| bags[key.to_s] << value }
    Engine::Weekly.effects.each { |key, value| bags[key.to_s] << value }
    Engine::Marks.effects(self).each { |key, value| bags[key.to_s] << value }
    Engine::Wardrobe.effects(self).each { |key, value| bags[key.to_s] << value }
    equipped_items.each do |item|
      gear_effects_for(item).each { |key, value| bags[key.to_s] << value if gear_bag_key?(key) }
    end
    bags
  end

  # Gear keys not already read through equipment_effect_sum/product.
  GEAR_BAG_KEYS = %w[crit_chance lifesteal dodge_bonus satisfy_bonus victory_lp_bonus explore_lp treasure_lp
                     trap_avoid_bonus intimidate_chance hit_lp submit_lp_bonus].freeze
  GEAR_TYPED_KEY = /\A(beast|demon|slime|undead|plant|mimic|clown|fae|eldritch)_(thorns|lust_mult|dodge_bonus)\z/

  def gear_bag_key?(key)
    GEAR_BAG_KEYS.include?(key.to_s) || GEAR_TYPED_KEY.match?(key.to_s)
  end

  def condition_list
    return [] unless self.class.columns.include?(:conditions)

    Array(conditions).select { |c| c.is_a?(Hash) && c['floors'].to_i.positive? }
  end

  def condition?(key)
    condition_list.any? { |c| c['key'] == key.to_s }
  end

  EXCLUSIVE_CONDITIONS = [%w[towering pocket_sized], %w[climax_exhaustion climax_high],
                          %w[slime_touched demon_touched blooming]].freeze

  def add_condition!(key, name:, floors:, effects:, summary:, parts: [], remove_parts: [])
    rivals = EXCLUSIVE_CONDITIONS.select { |group| group.include?(key.to_s) }.flatten - [key.to_s]
    replaced = condition_list.select { |c| rivals.include?(c['key']) }.map { |c| c['name'] }
    list = condition_list.reject { |c| c['key'] == key.to_s || rivals.include?(c['key']) }
    entry = { 'key' => key.to_s, 'name' => name, 'floors' => floors.to_i,
              'effects' => effects.transform_keys(&:to_s), 'summary' => summary }
    entry['parts'] = parts.map(&:to_s) if parts.any?
    entry['remove_parts'] = remove_parts.map(&:to_s) if remove_parts.any?
    list << entry
    update(conditions: list)
    bump_tracker!('conditions_applied')
    clamp_defiance!
    replaced
  end

  def tick_conditions!
    list = condition_list
    return [] if list.empty?

    list = list.map { |c| c.merge('floors' => c['floors'].to_i - 1) }
    expired = list.reject { |c| c['floors'].positive? }.map { |c| c['name'] }
    update(conditions: list.select { |c| c['floors'].positive? })
    clamp_defiance!
    expired
  end

  def clear_conditions!
    update(conditions: []) if self.class.columns.include?(:conditions)
  end

  def curse_effect_sum(key)
    curse_effect_bags[key.to_s].sum { |v| v.is_a?(Numeric) ? v.to_f : 0.0 }
  end

  def curse_effect_product(key, default: 1.0)
    vals = curse_effect_bags[key.to_s].select { |v| v.is_a?(Numeric) }
    return default if vals.empty?

    product = vals.reduce(1.0) { |acc, v| acc * v.to_f }
    product <= 0 ? default : product
  end

  def curse_effect_flag?(key)
    curse_effect_bags[key.to_s].any? { |v| v == true || v.to_s == 'true' }
  end

  def effective_strength
    base = [strength + curse_effect_sum('strength').round, 1].max
    value = [base + equipment_effect_sum('strength').round, 1].max
    defined?(Engine::HardMode) ? Engine::HardMode.cap_stat(self, :strength, value) : value
  end

  def effective_agility
    base = [agility + curse_effect_sum('agility').round, 1].max
    value = [base + equipment_effect_sum('agility').round, 1].max
    defined?(Engine::HardMode) ? Engine::HardMode.cap_stat(self, :agility, value) : value
  end

  def effective_resistance
    base = [resistance + curse_effect_sum('resistance').round, 1].max
    value = [base + equipment_effect_sum('resistance').round, 1].max
    defined?(Engine::HardMode) ? Engine::HardMode.cap_stat(self, :resistance, value) : value
  end

  def effective_lust_resist
    (equipment_effect_sum('lust_resist') + curse_effect_sum('lust_resist')).round
  end

  def effective_submission
    [submission.to_i + equipment_effect_sum('submission').round + curse_effect_sum('submission').round, 0].max
  end

  def lust_damage_multiplier(monster_type: nil)
    mult = curse_effect_product('lust_mult', default: 1.0)
    mult *= equipment_effect_product('lust_mult')
    mult *= curse_effect_product('damage_reduction', default: 1.0)
    if monster_type
      mult *= curse_effect_product("#{monster_type}_lust_mult", default: 1.0)
    end
    mult *= Engine::ChastitySystem.arousal_multiplier(self)
    mult <= 0 ? 1.0 : mult
  end

  def encounter_rate_multiplier
    curse_effect_product('encounter_rate', default: 1.0) * equipment_effect_product('encounter_rate')
  end

  def flee_bonus
    equipment_effect_sum('flee_bonus') + curse_effect_sum('flee_bonus')
  end

  def trap_avoid_chance
    return 1.0 if Engine::Dev.debug?(self)
    return 0.0 if curse_effect_flag?('no_trap_dodge')

    chance = ((0.1 + (0.02 * effective_agility)).clamp(0.1, 0.6) + curse_effect_sum('trap_avoid_bonus')).clamp(0.1, 0.85)
    defined?(Engine::HardMode) ? Engine::HardMode.trap_avoid(self, chance) : chance
  end

  def event_escape_chance
    chance = (0.05 + (0.02 * effective_agility)).clamp(0.05, 0.4)
    defined?(Engine::HardMode) ? Engine::HardMode.event_escape(self, chance) : chance
  end

  def max_lp_base
    MAX_LP_BASE
  end

  DEFIANCE_SCALE = 10

  def self.calculate_max_hp(level, base_hp: MAX_DEFIANCE, scale_factor: DEFIANCE_SCALE)
    return base_hp if level.to_i <= 1

    (base_hp + (scale_factor * Math.sqrt(level.to_i - 1))).floor
  end

  def max_defiance
    # A defiance cap (Glass Defiance) is exact: bonuses cannot raise max
    # defiance past it, and reductions cannot push it below it either.
    cap = curse_effect_sum('defiance_cap').round
    return cap if cap.positive?

    bonus = curse_effect_sum('max_hp_bonus') + equipment_effect_sum('max_hp') +
            Engine::Wardrobe.effect_sum(self, 'max_hp')
    value = [self.class.calculate_max_hp(level) + bonus.round, 1].max
    defined?(Engine::HardMode) ? Engine::HardMode.cap_defiance(self, value) : value
  end

  def starting_defiance
    mult = curse_effect_product('defiance_start', default: 1.0)
    [[(max_defiance * mult).round, 1].max, max_defiance].min
  end

  def base_lust
    [[curse_effect_sum('lust_start_bonus').round, 0].max, CLIMAX_THRESHOLD - 10].min
  end

  def heal_defiance!(amount)
    scaled = (amount * curse_effect_product('healing_mult', default: 1.0)).round
    scaled = 1 if amount.positive? && scaled < 1
    before = defiance
    adjust_defiance!(scaled)
    defiance - before
  end

  def clamp_defiance!
    update(defiance: max_defiance) if defiance > max_defiance
  end

  def phylactery_max_uses
    Engine::SupportBonuses.phylactery_max_uses(self)
  end

  def phylactery_uses_count
    if self.class.columns.include?(:phylactery_uses)
      phylactery_uses.to_i
    else
      phylactery_used ? 1 : 0
    end
  end

  def phylactery_charges_left
    [phylactery_max_uses - phylactery_uses_count, 0].max
  end

  def purity_token_count
    tracker('purity_tokens')
  end

  def grant_purity_tokens!(amount = 1)
    amount = amount.to_i
    return purity_token_count if amount <= 0

    set_tracker!('purity_tokens', purity_token_count + amount)
    purity_token_count
  end

  def try_cheat_death!(lines)
    return :phylactery if try_phylactery!(lines)
    return :purity if try_purity_token!(lines)

    false
  end

  def try_phylactery!(lines)
    return false unless equipment_effect_flag?('cheat_death')
    return false if phylactery_charges_left <= 0

    restored = [(max_defiance / 2.0).round, 1].max
    used = phylactery_uses_count + 1
    attrs = { defiance: restored, lust: base_lust, phylactery_used: true }
    attrs[:phylactery_uses] = used if self.class.columns.include?(:phylactery_uses)
    update(attrs)
    left = phylactery_max_uses - used
    charge_note =
      if left.positive?
        "_(#{left} charge#{left == 1 ? '' : 's'} left this run)_"
      else
        '_(last charge this run)_'
      end
    lines << "**Lich's Phylactery** cracks and pulls your soul back! Defiance restored to **#{restored}** " \
             "#{charge_note}."
    true
  end

  def try_purity_token!(lines)
    have = purity_token_count
    return false if have <= 0

    set_tracker!('purity_tokens', have - 1)
    update(defiance: max_defiance, lust: 0)
    left = purity_token_count
    left_note = left.positive? ? " _(#{left} left)_" : ''
    lines << "**Purity Token** flares and spends itself. Defiance restored to **#{max_defiance}** · " \
             "lust cleared.#{left_note} You stay in the tower."
    true
  end

  def reset_run!
    old_level = level
    old_str = strength
    old_agi = agility
    old_res = resistance
    old_cycle = current_cycle.to_i
    corruption_before = defined?(Engine::Corruption) ? Engine::Corruption.level(self) : 0

    stripped = strip_non_cursed_equipment!
    reactivated = reactivate_suppressed_curses!

    run_reset = {
      level: 1,
      strength: 5,
      agility: 5,
      resistance: 5,
      defiance: starting_defiance,
      lust: base_lust,
      current_floor: 1,
      pos_x: 0,
      pos_y: 0,
      in_combat: false,
      active_encounter: nil,
      active_event: nil,
      highest_boss_defeated: 0,
      phylactery_used: false,
      current_cycle: 1,
      conditions: [],
      trackers: tracker_hash.merge(RUN_TRACKERS.to_h { |k| [k, 0] })
                            .merge('rooms_floor_stamp' => '1:1', 'rooms_on_floor' => 0,
                                   CYCLE_ATTEMPT_STAMP => 1)
    }
    run_reset[:phylactery_uses] = 0 if self.class.columns.include?(:phylactery_uses)
    update(run_reset)
    update(defiance: starting_defiance)
    bump_tracker!('defeats')
    Engine::NPCSystem.reset_finished!(self)
    corruption_kept = if defined?(Engine::Corruption)
                        Engine::Corruption.keep_after_defeat!(self, corruption_before)
                      else
                        0
                      end

    {
      level_lost: [old_level - 1, 0].max,
      str_lost: [old_str - 5, 0].max,
      agi_lost: [old_agi - 5, 0].max,
      res_lost: [old_res - 5, 0].max,
      gear_lost: stripped,
      curses_reactivated: reactivated,
      cycle_lost: old_cycle > 1 ? old_cycle : nil,
      corruption_kept: corruption_kept
    }
  end

  def note_floor_reached!(floor = current_floor)
    floor = floor.to_i
    return current_floor if floor < 1

    best = [highest_floor_reached.to_i, floor].max
    attrs = {}
    attrs[:current_floor] = floor if floor != current_floor
    attrs[:highest_floor_reached] = best if best > highest_floor_reached.to_i
    depth = depth_for(current_cycle, floor)
    attrs[:trackers] = tracker_hash.merge('deepest_depth' => depth) if depth > tracker('deepest_depth')
    update(attrs) unless attrs.empty?
    Engine::ProfileSystem.note_board_depth!(self, depth) if defined?(Engine::ProfileSystem)
    Engine::TowerLife.note_week_floor!(self) if defined?(Engine::TowerLife)
    Engine::TowerLife.note_contract!(self, :floor_no_rest, nil, amount: 20) if defined?(Engine::TowerLife) && floor >= 20
    current_floor
  end

  def advance_floor!
    bump_tracker!('floors_cleared')
    Engine::WeeklyGoal.note!(:floor) if defined?(Engine::WeeklyGoal)
    if defined?(Engine::SeasonGoal)
      Engine::SeasonGoal.note_play!(self)
      Engine::SeasonGoal.note!(:floor)
    end
    bump_tracker!('run_floors_cleared')
    bump_tracker!('floors_since_climax')
    streak = tracker('floors_since_climax')
    set_tracker!('best_climax_free_floors', streak) if streak > tracker('best_climax_free_floors')
    explore_lp = curse_effect_sum('explore_lp').round
    gain_lp!(explore_lp) if explore_lp.positive?
    expired = tick_conditions!
    note_floor_reached!(current_floor + 1)
    # The stair search starts fresh on the new floor — zeroed explicitly,
    # not just left for the floor stamp to invalidate.
    set_tracker!('rooms_floor_stamp', "#{current_cycle}:#{current_floor}")
    set_tracker!('rooms_on_floor', 0)
    Engine::Residents.carry_sketch_on_descent!(self) if defined?(Engine::Residents)
    Engine::LoreLife.tick_blessing!(self) if defined?(Engine::LoreLife)
    expired
  end

  def self.worn_off_line(names)
    return nil if names.nil? || names.empty?

    "_#{names.map { |n| "**#{n}**" }.join(', ')} #{names.size == 1 ? 'has' : 'have'} worn off._"
  end

  def encounter_data
    raw = self[:active_encounter]
    return nil if raw.nil? || raw.to_s.strip.empty?

    data = JSON.parse(raw)
    data.is_a?(Hash) ? data.transform_keys(&:to_sym) : nil
  rescue JSON::ParserError
    nil
  end

  def store_encounter!(snapshot)
    payload = snapshot.is_a?(Hash) ? snapshot : snapshot.to_h
    stamp = tracker('combat_stamp') + 1
    update(in_combat: true, active_encounter: JSON.generate(payload),
           trackers: tracker_hash.merge('combat_stamp' => stamp))
  end

  def clear_encounter!
    update(in_combat: false, active_encounter: nil)
  end

  def event_data
    raw = self[:active_event]
    return nil if raw.nil? || raw.to_s.strip.empty?

    data = JSON.parse(raw)
    data.is_a?(Hash) ? data.transform_keys(&:to_sym) : nil
  rescue JSON::ParserError
    nil
  end

  def active_event?
    !event_data.nil?
  end

  def store_event!(snapshot)
    payload = snapshot.is_a?(Hash) ? snapshot : snapshot.to_h
    update(active_event: JSON.generate(payload.transform_keys(&:to_s)))
  end

  def clear_event!
    update(active_event: nil)
  end

  # The keepsake shelf on /profile: small, display-only mementos from
  # admirers, finished NPC stories, and first boss meetings.
  def keepsakes
    saved = tracker_hash['keepsakes']
    list = saved.is_a?(Array) ? saved.map(&:to_s) : []
    uniq = list.uniq
    # Self-heal duplicate shelves from older add_keepsake! paths.
    if uniq.size != list.size
      data = tracker_hash.merge('keepsakes' => uniq)
      if data.key?('keepsakes_pinned')
        data = data.merge('keepsakes_pinned' => Array(data['keepsakes_pinned']).map(&:to_s) & uniq)
      end
      update(trackers: data)
    end
    uniq
  end

  def add_keepsake!(text)
    text = text.to_s
    return text if text.empty?

    list = keepsakes
    return text if list.include?(text)

    list << text
    set_tracker!('keepsakes', list)
    text
  end

  KEEPSAKE_PIN_LIMIT = 3

  # The profile shelf shows icons, not sentences: one emoji per
  # keepsake, matched by its most telling word (first match wins).
  KEEPSAKE_EMOJI = [
    ['second bouquet', '💐'], ['bouquet', '🌸'], ['black honey', '🍯'], ['honey', '🍯'],
    ['cream', '🥛'], ['pink ribbon', '🎀'], ['court ribbon', '🎀'], ['cold to the touch', '❄️'],
    ['ribbon', '🎀'], ['latex', '🕯️'], ['spare charms', '🧿'], ['buckle', '🔗'],
    ['spare button', '🪡'],
    ['thread', '🧵'], ['hymn sheet', '🎶'], ['polish cloth', '🧽'], ['signet', '💍'],
    ['pressed leaf', '🍃'], ['library card', '📖'], ['shed fang', '🦷'], ['sucker-mark', '🐙'],
    ['mirror', '🪞'], ['tassel', '🎐'], ['cork', '🍾'], ['warm grit', '🪨'],
    ['grave-cold coin', '🌑'], ['coin', '🪙'], ['dark water', '💧'], ['tuft of fur', '🐾'],
    ['black scale', '🐉'], ['shed scale', '🦎'], ['shell fragment', '🐚'], ['feather', '🪶'],
    ['tail-hair', '🐴'], ['stone chip', '🪨'], ['bone bead', '🦴'], ['pearl', '🦪'],
    ['never wilts', '🌹'], ['glowing jelly', '🧪'], ['black petal', '🥀'], ['brass key', '🗝️'],
    ['river stone', '🌊']
  ].freeze

  def self.keepsake_emoji(text)
    pair = KEEPSAKE_EMOJI.find { |needle, _| text.to_s.downcase.include?(needle) }
    pair ? pair[1] : '✨'
  end

  # The three keepsakes pinned to the profile shelf (chosen on the
  # Collections page). Pins for keepsakes no longer owned are ignored.
  def keepsake_pins
    saved = tracker_hash['keepsakes_pinned']
    pins = saved.is_a?(Array) ? saved.map(&:to_s) : []
    pins & keepsakes
  end

  def toggle_keepsake_pin!(text)
    text = text.to_s
    return { ok: false, message: 'That keepsake is not in your collection.' } unless keepsakes.include?(text)

    pins = keepsake_pins
    if pins.include?(text)
      pins -= [text]
      set_tracker!('keepsakes_pinned', pins)
      { ok: true, pinned: false, message: "**#{text}** comes off the shelf." }
    elsif pins.size >= KEEPSAKE_PIN_LIMIT
      { ok: false, message: "Your shelf holds **#{KEEPSAKE_PIN_LIMIT}** — unpin one before pinning another." }
    else
      pins += [text]
      set_tracker!('keepsakes_pinned', pins)
      { ok: true, pinned: true, message: "**#{text}** goes on the shelf. (#{pins.size}/#{KEEPSAKE_PIN_LIMIT})" }
    end
  end

  # What the profile actually shows: your pins, or — before you've
  # chosen — the three most recent arrivals.
  def displayed_keepsakes
    pins = keepsake_pins
    (pins.any? ? pins : keepsakes.last(KEEPSAKE_PIN_LIMIT)).first(KEEPSAKE_PIN_LIMIT)
  end

  def reconcile_encounter!
    data = encounter_data
    if data
      update(in_combat: true) unless in_combat
      return data
    end

    clear_encounter! if in_combat
    nil
  end

  alias die! reset_run!

  def dead?
    defiance <= 0
  end

  def take_damage!(amount)
    adjust_defiance!(-amount)
    if dead?
      return :survived if try_cheat_death!([])

      reset_run!
      :died
    else
      :survived
    end
  end

  def restore_defiance!(amount)
    heal_defiance!(amount)
  end

  # Picks a curse the player does not already bear: first from the given
  # monster type's pool, then from any pool. Nil once every curse is borne.
  def curse_candidate_entry(monster_type = nil)
    return nil if monster_type.to_s == 'human'

    owned = curses.map(&:name)
    pool = Engine::CurseCatalog.for_type(monster_type)
    unowned = pool.reject { |c| owned.include?(c[:name]) }
    return unowned.sample if unowned.any?

    Engine::CurseCatalog::CURSES.values.flatten.reject { |c| owned.include?(c[:name]) }.sample
  end

  # Chance-based curse (combat orgasms, satisfied monsters, victories).
  # Returns the same shape as apply_defeat_curse!, or nil when the roll
  # fails or the player already bears every curse in the catalogue.
  def apply_curse!(monster_type: nil, chance: 1.0)
    return nil if monster_type.to_s == 'human'
    return nil if chance < 1.0 && rand >= chance

    Engine::CurseCatalog.sync_to_db!
    entry = curse_candidate_entry(monster_type)
    return nil unless entry

    curse = Curse.first(name: entry[:name])
    curse ||= Curse.create(
      name: entry[:name],
      category: Engine::CurseCatalog::CATEGORY_FOR_TYPE.fetch(monster_type.to_s, 'Abyssal'),
      description: entry[:description],
      stat_modifier_json: JSON.generate(entry[:effects])
    )
    afflicted = afflict!(curse)
    { curse: curse, entry: entry, newly_afflicted: afflicted }
  end

  def apply_defeat_curse!(monster_type: nil)
    apply_curse!(monster_type: monster_type, chance: 1.0) ||
      { curse: nil, entry: nil, newly_afflicted: false }
  end

  # Booster 10% off — use for UI quotes. spend_lp! applies the same by default.
  def lp_price(base)
    Engine::SupportBonuses.lp_price(self, base)
  end

  # Pass already_priced: true when `cost` came from lp_price / Shop.price_for.
  def spend_lp!(cost, already_priced: false)
    amount = already_priced ? cost.to_i : lp_price(cost)
    return false if amount.positive? && lp < amount

    if amount.positive?
      update(lp: lp - amount, trackers: tracker_hash.merge('lp_spent' => tracker('lp_spent') + amount))
    end
    true
  end

  # A shared weekly-goal gift. Flat LP, without climb multipliers.
  def grant_weekly_goal_lp!(amount)
    amount = amount.to_i
    return if amount <= 0

    update(lp: lp + amount, trackers: tracker_hash.merge('lp_earned' => tracker('lp_earned') + amount))
    Engine::TowerLife.note_week!(self, 'lp', amount) if defined?(Engine::TowerLife)
  end

  def gain_lp!(amount)
    amount = amount.to_i
    if amount.positive?
      amount = (amount * Engine::Burdens.lp_multiplier(self)).round
      # Being looked at pays: a provocative or depraved presentation
      # earns a quiet cut of everything the tower hands out.
      amount = (amount * Engine::ThreatCalculator.lp_multiplier(self)).round
      # Support-server tag / booster — small cut for the devoted.
      amount = (amount * Engine::SupportBonuses.lp_multiplier(self)).round
      amount = Engine::HardMode.lp_gain(self, amount) if defined?(Engine::HardMode)
    end
    attrs = { lp: lp + amount }
    if amount.positive?
      attrs[:trackers] = tracker_hash.merge(
        'lp_earned' => tracker('lp_earned') + amount,
        'run_lp_gained' => tracker('run_lp_gained') + amount
      )
    end
    update(attrs)
    Engine::TowerLife.note_week!(self, 'lp', amount) if amount.positive? && defined?(Engine::TowerLife)
  end

  # --- Saved outfits ---------------------------------------------------
  # Up to three named-by-number sets of currently-worn gear, saved from
  # the equipment menu and loaded back on the fly. The trophy never
  # takes part: an outfit is what you wear, not what you display.

  OUTFIT_SLOT_COUNT = 3

  def outfit_slots
    saved = tracker_hash['outfit_slots']
    return {} unless saved.is_a?(Hash)

    saved.transform_keys(&:to_s).transform_values { |ids| Array(ids).map(&:to_i) }
  end

  def saved_outfit(slot)
    ids = outfit_slots[slot.to_s]
    return nil if ids.nil? || ids.empty?

    owned = equipment_dataset.all.to_h { |item| [item.id, item] }
    ids.filter_map { |id| owned[id] }
  end

  def save_outfit!(slot)
    worn = equipped_items.reject { |item| item.slot.to_s == TROPHY_SLOT }
    return { ok: false, message: 'You are not wearing anything worth saving as an outfit.' } if worn.empty?

    slots = outfit_slots.merge(slot.to_s => worn.map(&:id))
    set_tracker!('outfit_slots', slots)
    { ok: true, message: "Saved **Outfit #{slot}**: #{worn.map(&:name).join(', ')}." }
  end

  def delete_outfit!(slot)
    slots = outfit_slots
    ids = slots[slot.to_s]
    return { ok: false, message: "Outfit #{slot} is already empty." } if ids.nil? || ids.empty?

    slots.delete(slot.to_s)
    set_tracker!('outfit_slots', slots)
    { ok: true, message: "Outfit #{slot} is cleared. The gear itself stays in your pack." }
  end

  # Cursed pieces that loading this outfit would have to tear off: worn
  # living gear whose slot the outfit covers with something else. Each
  # costs its usual tear-free removal price, destroyed as usual.
  def outfit_swap_conflicts(slot)
    target = saved_outfit(slot)
    return [] unless target

    target_by_slot = target.to_h { |item| [item.slot.to_s, item] }
    equipped_items.select do |item|
      next false unless item.cursed

      replacement = target_by_slot[item.slot.to_s]
      replacement && replacement.id != item.id
    end
  end

  def outfit_swap_cost(slot)
    free = defined?(Engine::Residents) && Engine::Residents.covar_free_tear?(self)
    outfit_swap_conflicts(slot).each_with_index.sum do |item, index|
      next 0 if free && index.zero?

      lp_price(cursed_removal_cost(item))
    end
  end

  def load_outfit!(slot)
    target = saved_outfit(slot)
    return { ok: false, message: "Outfit #{slot} is empty — save what you are wearing into it first." } if target.nil?

    conflicts = outfit_swap_conflicts(slot)
    cost = outfit_swap_cost(slot)
    if cost.positive? && lp < cost
      names = conflicts.map { |item| "**#{item.name}** (#{cursed_removal_cost(item)} LP)" }.join(', ')
      return { ok: false, error: :insufficient_lp, cost: cost,
               message: "Loading Outfit #{slot} means tearing off #{names} — **#{cost} LP** in all, " \
                        "and you have #{lp}." }
    end

    if target.any? { |item| Engine::ItemRarity.legendary?(item.name) }
      worn = equipped_legendary
      if worn&.cursed && target.none? { |item| item.id == worn.id }
        return {
          ok: false,
          error: :legendary_limit,
          message: "Outfit #{slot} includes a legendary, and **#{worn.name}** is still bound. " \
                   "Tear it off first with `e,remove #{worn.name}`."
        }
      end
    end

    spent = 0
    conflicts.each do |item|
      result = remove_cursed_equipment!(item.id)
      spent += cursed_removal_cost(item) if result[:ok]
      refresh
    end

    if target.any? { |item| Engine::ItemRarity.legendary?(item.name) }
      worn = equipped_legendary
      if worn && target.none? { |item| item.id == worn.id }
        unequip_item(worn.id)
        refresh
      end
    end

    worn_now = equipped_items.reject { |item| item.slot.to_s == TROPHY_SLOT }
    target_ids = target.map(&:id)
    worn_now.each do |item|
      next if target_ids.include?(item.id)
      next unless target.any? { |t| t.slot.to_s == item.slot.to_s }

      unequip_item(item.id) unless item.cursed
    end
    target.each { |item| equip_item(item.id) }
    refresh

    note = spent.positive? ? " The living gear in the way was torn off and destroyed (**#{spent} LP**)." : ''
    { ok: true, cost: spent,
      message: "You change into **Outfit #{slot}**: #{target.map(&:name).join(', ')}.#{note}" }
  end

  def refund_lp!(amount)
    update(lp: lp + amount.to_i)
  end

  UPGRADE_STATS = %i[strength agility resistance].freeze
  LEVEL_DISCOUNT = 0.8

  def stat_upgrade_cost(stat)
    Engine::Tower.price(5 + public_send(stat.to_sym).to_i)
  end

  def level_upgrade_cost
    (UPGRADE_STATS.sum { |s| stat_upgrade_cost(s) } * LEVEL_DISCOUNT).round
  end

  def upgrade_stat!(stat)
    stat = stat.to_sym
    unless UPGRADE_STATS.include?(stat)
      return { ok: false, error: :unknown_stat, message: 'Unknown stat.' }
    end

    cost = lp_price(stat_upgrade_cost(stat))
    unless spend_lp!(cost, already_priced: true)
      return { ok: false, error: :insufficient_lp, message: "You need **#{cost}** LP to raise #{stat} (you have `#{lp}`)." }
    end

    new_value = public_send(stat) + 1
    update(stat => new_value)
    {
      ok: true,
      stat: stat,
      value: new_value,
      message: "Your #{stat} increased to **#{new_value}** for #{cost} LP! (LP left: #{lp})"
    }
  end

  def upgrade_level!(base_cost: nil)
    cost = lp_price(base_cost.nil? ? level_upgrade_cost : base_cost)
    unless spend_lp!(cost, already_priced: true)
      return { ok: false, error: :insufficient_lp, message: "You need **#{cost}** LP to level up (you have `#{lp}`)." }
    end

    old_max = max_defiance
    update(
      level: level + 1,
      strength: strength + 1,
      agility: agility + 1,
      resistance: resistance + 1
    )
    note_highest_level!
    update(defiance: max_defiance)
    gained = max_defiance - old_max
    max_note = gained.positive? ? "Max defiance +#{gained} → **#{max_defiance}**" : "Max defiance **#{max_defiance}**"
    {
      ok: true,
      level: level,
      message: "You leveled up to **#{level}** for #{cost} LP! All stats +1 " \
               "(STR #{strength} · AGI #{agility} · RES #{resistance}). #{max_note}, fully restored. LP left: #{lp}"
    }
  end

  CLIMAX_THRESHOLD = 100
  CLIMAX_DEFIANCE_LOSS = 20
  DENIAL_DEFIANCE_LOSS = 6

  def climax_denied?
    curse_effect_flag?('deny_climax') || equipment_effect_flag?('deny_climax')
  end

  def gain_lust!(amount)
    update(lust: lust + amount)
  end

  def try_climax!(monster_type: nil, brief: false)
    return nil if lust < CLIMAX_THRESHOLD

    lines = []
    type = monster_type&.to_s

    if climax_denied?
      if Engine::ChastitySystem.belt_breaks?(self)
        lines << "_#{Engine::ChastitySystem.break_belt!(self)}_"
      end
    end

    if climax_denied?
      update(lust: CLIMAX_THRESHOLD - 5)
      adjust_defiance!(-DENIAL_DEFIANCE_LOSS)
      gain_lp!(Engine::ChastitySystem::DENIAL_LP)
      bump_tracker!('denied_climaxes')
      if brief
        lines << "_Denied again, right at the edge._ **-#{DENIAL_DEFIANCE_LOSS}** defiance (now #{defiance}/#{max_defiance}) · " \
                 "**+#{Engine::ChastitySystem::DENIAL_LP} LP** · lust held at #{lust}."
      else
        lines.concat(Engine::ChastitySystem.denial_lines(self))
        lines << "Your orgasm is **denied**. The frustration costs **#{DENIAL_DEFIANCE_LOSS}** defiance " \
                 "(now #{defiance}/#{max_defiance}), but your devotion earns **+#{Engine::ChastitySystem::DENIAL_LP} LP**. " \
                 "Lust held at the edge (#{lust})."
      end
    else
      overflow = lust - CLIMAX_THRESHOLD
      lines.concat(brief ? ['_You cum again, oversensitive and shaking._'] : climax_flavour(overflow))
      update(lust: base_lust)
      climax_lp = type ? curse_effect_sum("#{type}_climax_lp").round : 0
      if climax_lp.positive?
        gain_lp!(climax_lp)
        lines << "You gain **#{climax_lp}** Lust Points from orgasming!"
      end

      adjust_defiance!(-CLIMAX_DEFIANCE_LOSS)
      lines << "You orgasm! Your defiance drops by **#{CLIMAX_DEFIANCE_LOSS}**! (now #{defiance}/#{max_defiance})"
      aftermath = []
      record_climax!(overflow, aftermath)
      lines.concat(brief ? aftermath.reject { |l| l.start_with?('_') } : aftermath)
    end

    broken = defiance <= 0
    bump_tracker!('climaxes_survived') unless broken

    { lines: lines, broken: broken }
  end

  CLIMAX_ADDICTION_AT = 10
  CLIMAX_AFTERMATH_FLOORS = 2

  def climax_addicted?
    tracker('climax_addicted').positive?
  end

  def climax_flavour(overflow)
    opening, aftermath =
      if overflow >= 30
        ['Your orgasm slams through you so hard your legs give out, your body convulsing with wave after wave of pleasure ' \
         'as your cry echoes down the corridor.',
         'You lie twitching in a sticky puddle of your own release, vision still white at the edges, ' \
         'aftershocks rolling through you every few breaths.']
      elsif overflow >= 15
        ['Pleasure erupts through you. Your back arches, your toes curl, and every muscle clenches and releases with each hard pulse.',
         'You slump against the wall panting, sweat-slick and sticky, your mind blank and your body still twitching.']
      elsif overflow >= 5
        ['The heat finally breaks and you cum with a gasp, hips bucking as pleasure spills through you.',
         'You come down slowly, flushed and damp, the warmth lingering between your legs.']
      else
        ['A quick, sharp orgasm shivers through you, just enough to take the edge off.',
         'It leaves you sticky and calmer, though your body is already aching for more.']
      end
    [opening, climax_body_line(overflow >= 15), aftermath].compact.map { |t| "_#{t}_" }
  end

  ORGASM_LINES = {
    both: ['Your cock jerks and spurts thick ropes of cum while your cunt clenches and gushes beneath it, both of them throbbing in time until you are dripping and spent.',
           'Your cock erupts in thick, heavy ropes across your belly while your pussy convulses and squirts beneath it, both of them pulsing together until you are soaked.'],
    vagina: ['Your cunt clenches and spasms around nothing, wetness gushing down your thighs as your clit throbs with every pulse.',
             'Your pussy convulses so hard you squirt, slick spraying down your thighs as your clit pulses again and again.'],
    penis: ['Your cock jerks and spurts thick ropes of cum, pulse after pulse, until you are dripping and spent.',
            'Your cock erupts, cum shooting in thick, heavy ropes across your belly and chest until your balls ache from emptying.'],
    caged_penis: ['Your locked cock strains against its cage, cum dribbling out through the tip in a slow, ruined trickle while it throbs uselessly.'],
    caged_vagina: ['Your pussy spasms beneath the locked shield, slick seeping out around the metal while you cannot so much as touch yourself.']
  }.freeze

  def climax_body_line(intense)
    parts = Engine::ChastitySystem.scene_parts(self)
    caged = Engine::ChastitySystem.caged_parts(self)
    pick = ->(key) { ORGASM_LINES[key][intense ? -1 : 0] }
    keys =
      if parts.include?('vagina') && parts.include?('penis') then [:both]
      else
        [(:vagina if parts.include?('vagina')), (:penis if parts.include?('penis')),
         (:caged_penis if caged.include?('penis')), (:caged_vagina if caged.include?('vagina'))].compact
      end
    lines = keys.map(&pick).select { |l| Engine::ContentOptions.allowed_text?(self, l) }
    lines.empty? ? nil : lines.join(' ')
  end

  def record_climax!(overflow, lines)
    bump_tracker!('total_climaxes')
    bump_tracker!('run_climaxes')
    set_tracker!('floors_since_climax', 0)
    set_tracker!('max_climax_overflow', overflow) if overflow > tracker('max_climax_overflow')

    if !climax_addicted? && tracker('run_climaxes') >= CLIMAX_ADDICTION_AT
      set_tracker!('climax_addicted', 1)
      bump_tracker!('climax_addictions')
      lines << '**Orgasm Addict** — your body has grown used to constant release, and now it *craves* it. ' \
               'From now until your next defeat, orgasming leaves you stronger instead of drained.'
    end

    if climax_addicted?
      add_condition!('climax_high', name: 'Orgasm High', floors: CLIMAX_AFTERMATH_FLOORS,
                                    effects: { 'strength' => 1, 'satisfy_bonus' => 0.05, 'submit_lp_bonus' => 2 },
                                    summary: 'STR +1, satisfy +5%, +2 LP on submit')
      lines << "_The rush of release sharpens you — **Orgasm High** (STR +1, satisfy +5%, +2 LP on submit) for #{CLIMAX_AFTERMATH_FLOORS} floors._"
    else
      add_condition!('climax_exhaustion', name: 'Afterglow Exhaustion', floors: CLIMAX_AFTERMATH_FLOORS,
                                          effects: { 'strength' => -1, 'agility' => -1 },
                                          summary: 'STR -1, AGI -1')
      lines << "_Afterglow exhaustion sets in — **STR -1, AGI -1** for #{CLIMAX_AFTERMATH_FLOORS} floors._"
    end
  end

  def adjust_defiance!(delta)
    update(defiance: [[defiance + delta, 0].max, max_defiance].min)
  end

  CURSE_REMOVE_COST = 75
  CURSE_SUPPRESS_COST = 120
  CURSE_UNSUPPRESS_COST = 40

  def active_curses_ordered
    active_curses.sort_by { |c| [Engine::CurseCatalog.type_for(c.name).to_s, c.name] }
  end

  def curses_grouped_by_type
    groups = Hash.new { |h, k| h[k] = [] }
    active_curses_ordered.each_with_index do |curse, index|
      type = Engine::CurseCatalog.type_for(curse.name)
      groups[type] << { index: index, curse: curse }
    end
    groups
  end

  def drop_curse!(name)
    curse = active_curses.find { |c| c.name == name.to_s }
    return false unless curse

    DB[:player_curses].where(player_id: discord_id, curse_id: curse.id).delete.positive?
  end

  def curse_ledger_locked_result
    return nil unless defined?(Engine::SaintQuest) && Engine::SaintQuest.syn_gone?(self)

    {
      ok: false,
      error: :syn_gone,
      message: '**Berry** keeps the ledger shut. _"She is not here to take your coin, sugar. ' \
               'I am not smothering or stripping a blessing while she is gone."_'
    }
  end

  def remove_curse_at!(index)
    return locked if (locked = curse_ledger_locked_result)

    list = active_curses_ordered
    curse = list[index]
    return { ok: false, error: :invalid_index, message: 'That curse number is invalid.' } unless curse

    cost = lp_price(CURSE_REMOVE_COST)
    unless spend_lp!(cost, already_priced: true)
      return {
        ok: false,
        error: :insufficient_lp,
        message: "You don't have enough Lust Points! You need #{cost} LP."
      }
    end

    deleted = DB[:player_curses].where(player_id: discord_id, curse_id: curse.id).delete
    if deleted.zero?
      refund_lp!(cost)
      return { ok: false, error: :curse_not_found, message: 'Curse not found.' }
    end

    {
      ok: true,
      curse: curse,
      message: "You've removed the curse: **#{curse.name}**! (LP left: #{lp})"
    }
  end

  # Total LP to purge every active curse at once (suppressed curses stay).
  def remove_all_curses_cost
    active_curse_count * CURSE_REMOVE_COST
  end

  # Total LP to smother every active curse at once. Already smothered curses stay.
  def suppress_all_curses_cost
    active_curse_count * CURSE_SUPPRESS_COST
  end

  def remove_all_curses!
    return curse_ledger_locked_result if curse_ledger_locked_result

    list = active_curses_ordered
    return { ok: false, error: :no_curses, message: "You don't have any curses to remove!" } if list.empty?

    cost = lp_price(list.size * CURSE_REMOVE_COST)
    unless spend_lp!(cost, already_priced: true)
      return {
        ok: false,
        error: :insufficient_lp,
        count: list.size,
        cost: cost,
        message: "You don't have enough Lust Points! Purging all #{list.size} curses costs " \
                 "**#{cost} LP** (you have #{lp})."
      }
    end

    deleted = DB[:player_curses]
              .where(player_id: discord_id, curse_id: list.map(&:id), is_suppressed: false)
              .delete
    if deleted.zero?
      refund_lp!(cost)
      return { ok: false, error: :curse_not_found, message: 'Curse not found.' }
    end
    if deleted < list.size
      refund_lp!(lp_price((list.size - deleted) * CURSE_REMOVE_COST))
    end
    paid = lp_price(deleted * CURSE_REMOVE_COST)

    {
      ok: true,
      count: deleted,
      cost: paid,
      curses: list,
      message: "You've purged **all #{deleted} curses** in one rite — " \
               "#{paid} LP spent. (LP left: #{lp})"
    }
  end

  def suppress_all_curses!
    return curse_ledger_locked_result if curse_ledger_locked_result
    if condition?('ink_unbound')
      return {
        ok: false,
        error: :ink_unbound,
        message: 'The ink will not hold. **Ink Unbound** keeps every curse awake, and Syn cannot smother one until it wears off.'
      }
    end

    list = active_curses_ordered
    return { ok: false, error: :no_curses, message: "You don't have any curses to suppress!" } if list.empty?

    cost = lp_price(list.size * CURSE_SUPPRESS_COST)
    unless spend_lp!(cost, already_priced: true)
      return {
        ok: false,
        error: :insufficient_lp,
        count: list.size,
        cost: cost,
        message: "You don't have enough Lust Points! Smothering all #{list.size} curses costs " \
                 "**#{cost} LP** (you have #{lp})."
      }
    end

    updated = DB[:player_curses]
              .where(player_id: discord_id, curse_id: list.map(&:id), is_suppressed: false)
              .update(is_suppressed: true)
    if updated.zero?
      refund_lp!(cost)
      return { ok: false, error: :curse_not_found, message: 'Curse not found.' }
    end
    if updated < list.size
      refund_lp!(lp_price((list.size - updated) * CURSE_SUPPRESS_COST))
    end
    paid = lp_price(updated * CURSE_SUPPRESS_COST)

    {
      ok: true,
      count: updated,
      cost: paid,
      curses: list,
      message: "You've smothered **all #{updated} curses** until your next defeat — " \
               "#{paid} LP spent. (LP left: #{lp})"
    }
  end

  def suppress_curse_at!(index)
    return curse_ledger_locked_result if curse_ledger_locked_result

    curse = active_curses_ordered[index]
    return { ok: false, error: :invalid_index, message: 'That curse number is invalid.' } unless curse

    result = suppress_curse!(curse.id, cost: CURSE_SUPPRESS_COST)
    return result.merge(curse: curse, message: "**#{curse.name}** is now **suppressed** until you are defeated. (LP left: #{lp})") if result[:ok]

    message =
      if result[:error] == :insufficient_lp
        "You don't have enough Lust Points! You need #{lp_price(CURSE_SUPPRESS_COST)} LP."
      elsif result[:error] == :ink_unbound
        result[:message]
      else
        'That curse is already suppressed.'
      end
    result.merge(message: message)
  end

  # Same fee as suppression. Wakes one smothered curse immediately.
  def unsuppress_curse!(curse_id)
    return curse_ledger_locked_result if curse_ledger_locked_result

    curse = suppressed_curses.find { |c| c.id.to_i == curse_id.to_i }
    return { ok: false, error: :stale, message: 'That curse is not smothered.' } unless curse

    priced = lp_price(CURSE_UNSUPPRESS_COST)
    unless spend_lp!(priced, already_priced: true)
      return {
        ok: false,
        error: :insufficient_lp,
        message: "You don't have enough Lust Points! You need #{priced} LP."
      }
    end

    updated = DB[:player_curses]
              .where(player_id: discord_id, curse_id: curse.id, is_suppressed: true)
              .update(is_suppressed: false)
    if updated.zero?
      refund_lp!(priced)
      return { ok: false, error: :stale, message: 'That curse is not smothered.' }
    end

    count = active_curse_count
    set_tracker!('max_curses_simultaneous', count) if count > tracker('max_curses_simultaneous')

    {
      ok: true,
      curse: curse,
      message: "**#{curse.name}** is awake again. (LP left: #{lp})"
    }
  end

  def reactivate_suppressed_curses!
    names = suppressed_curses.map(&:name)
    DB[:player_curses].where(player_id: discord_id, is_suppressed: true).update(is_suppressed: false) if names.any?
    names
  end

  def purge_curse!(curse_id, cost: CURSE_REMOVE_COST)
    priced = lp_price(cost)
    return { ok: false, error: :insufficient_lp } unless spend_lp!(priced, already_priced: true)

    deleted = DB[:player_curses].where(player_id: discord_id, curse_id: curse_id).delete
    if deleted.zero?
      refund_lp!(priced)
      return { ok: false, error: :curse_not_found }
    end

    { ok: true, action: :purged, curse_id: curse_id, lp_spent: priced }
  end

  def suppress_curse!(curse_id, cost:)
    return curse_ledger_locked_result if curse_ledger_locked_result
    if condition?('ink_unbound')
      return {
        ok: false,
        error: :ink_unbound,
        message: 'The ink will not hold. **Ink Unbound** keeps every curse awake, and Syn cannot smother one until it wears off.'
      }
    end

    priced = lp_price(cost)
    return { ok: false, error: :insufficient_lp } unless spend_lp!(priced, already_priced: true)

    updated = DB[:player_curses]
              .where(player_id: discord_id, curse_id: curse_id, is_suppressed: false)
              .update(is_suppressed: true)

    if updated.zero?
      refund_lp!(cost)
      return { ok: false, error: :curse_not_found_or_already_suppressed }
    end

    { ok: true, action: :suppressed, curse_id: curse_id, lp_spent: cost }
  end

  # Counts one more curse actually landing on the player. The first time it
  # runs it seeds itself from the distinct-curses count, so lifetime totals
  # (and quest baselines recorded against that count) stay sensible.
  def note_curse_gained!
    base = tracker_hash.key?('curses_gained') ? tracker('curses_gained') : progress_value(:curses_acquired)
    set_tracker!('curses_gained', base + 1)
  end

  def afflict!(curse)
    return false if curses_dataset.where(curse_id: curse.id).any?

    note_curse_gained!
    DB[:player_curses].insert(
      player_id: discord_id,
      curse_id: curse.id,
      is_suppressed: false,
      acquired_at: Time.now
    )
    remember!('curses_seen', curse.name)
    count = active_curse_count
    set_tracker!('max_curses_simultaneous', count) if count > tracker('max_curses_simultaneous')
    true
  end

  TROPHY_SLOT = 'trophy'

  def apply_combat_start_effects!(monster_type)
    lines = []
    regen = curse_effect_sum("#{monster_type}_defiance_regen").round
    if regen.positive?
      gained = heal_defiance!(regen)
      lines << "Photosynthesis: you regain **#{gained}** defiance! (now #{defiance}/#{max_defiance})" if gained.positive?
    end
    rooted = curse_effect_sum('combat_start_regen').round
    if rooted.positive?
      gained = heal_defiance!(rooted)
      lines << "Your roots drink in the tower's light — **+#{gained}** defiance. (now #{defiance}/#{max_defiance})" if gained.positive?
    end
    lines.concat(Engine::Corruption.combat_start!(self)) if defined?(Engine::Corruption)
    lines
  end

  def owns_equipment?(equipment_id)
    DB[:player_equipment].where(player_id: discord_id, equipment_id: equipment_id).count.positive?
  end

  # Owner-only. While on, cursed grants stay in the pack, and the Syn
  # set is left alone when a defeat strips ordinary gear.
  def syn_locked?
    Engine::Dev.owner?(discord_id) && tracker('syn_lock').positive?
  end

  def grant_equipment!(item, auto_equip: false)
    item = ::Equipment[item] unless item.is_a?(::Equipment)
    return { ok: false, error: :not_found, message: 'Item not found.' } unless item

    if item.stat_modifiers.is_a?(Hash) && item.stat_modifiers['dev_only'] && !Engine::Dev.owner?(discord_id)
      return { ok: false, error: :dev_only,
               message: "**#{item.name}** stirs, recognises that you are not its maker, and will not " \
                        'be worn. Some things have exactly one owner.' }
    end

    if owns_equipment?(item.id)
      return { ok: false, error: :duplicate, message: "You already own **#{item.name}**." }
    end

    begin
      DB[:player_equipment].insert(
        player_id: discord_id,
        equipment_id: item.id,
        is_equipped: false,
        acquired_at: Time.now
      )
    rescue Sequel::UniqueConstraintViolation
      return { ok: false, error: :duplicate, message: "You already own **#{item.name}**." }
    end

    note_holiday_outfit!(item.name)
    remember!('legendaries_obtained', item.name) if Engine::ItemRarity.legendary?(item.name)

    # A locked owner keeps every cursed grant in the pack, even when the
    # caller also asked to auto-equip. Uncursed auto-equip still binds.
    bind = item.cursed ? !syn_locked? : auto_equip
    if bind
      equip_result = equip_item(item.id)
      if equip_result[:ok]
        return {
          ok: true,
          message: "You bind **#{item.name}** to your body. #{Engine::Treasure.format_stat_changes(item.stat_modifiers)}"
        }
      end

      return {
        ok: true,
        message: "Added **#{item.name}** to your pack, but it couldn't auto-equip — #{equip_result[:message]}"
      }
    end

    { ok: true, message: "Added **#{item.name}** to your inventory." }
  end

  def equipped_mimics
    equipment_dataset
      .where(Sequel[:player_equipment][:is_equipped] => true)
      .where(Sequel[:equipment][:cursed] => true)
      .all
  end

  def equipment_for_slot(slot)
    equipment_dataset.where(
      Sequel[:player_equipment][:is_equipped] => true,
      Sequel[:equipment][:slot] => slot
    ).first
  end

  def equipped_legendary
    equipped_items.find { |piece| Engine::ItemRarity.legendary?(piece.name) }
  end

  def enforce_one_legendary!
    worn = equipped_items.select { |piece| Engine::ItemRarity.legendary?(piece.name) }
    return if worn.size <= 1

    worn.drop(1).each do |piece|
      next if piece.cursed

      DB[:player_equipment]
        .where(player_id: discord_id, equipment_id: piece.id)
        .update(is_equipped: false)
    end
  end

  def equip_item(equipment_id)
    item = equipment_dataset.where(Sequel[:equipment][:id] => equipment_id).first
    return { ok: false, error: :not_found, message: 'Item not found.' } unless item

    if item.stat_modifiers['dev_only'] && !Engine::Dev.owner?(discord_id)
      return { ok: false, error: :dev_only,
               message: "**#{item.name}** stirs, recognises that you are not its maker, and will not " \
                        'be worn. Some things have exactly one owner.' }
    end

    current = equipment_for_slot(item.slot)
    if current && current.cursed && current.id != item.id
      return {
        ok: false,
        error: :cursed_slot,
        message: "Your **#{current.name}** won't come off normally. Use `e,remove #{current.name}` (costs LP)."
      }
    end

    if Engine::ItemRarity.legendary?(item.name)
      worn = equipped_legendary
      if worn && worn.id != item.id
        if worn.cursed
          return {
            ok: false,
            error: :legendary_limit,
            message: "You can wear only one legendary at a time. Tear off **#{worn.name}** first " \
                     "with `e,remove #{worn.name}`."
          }
        end
        DB[:player_equipment]
          .where(player_id: discord_id, equipment_id: worn.id)
          .update(is_equipped: false)
      end
    end

    if current && current.id != item.id
      DB[:player_equipment]
        .where(player_id: discord_id, equipment_id: current.id)
        .update(is_equipped: false)
    end

    DB[:player_equipment]
      .where(player_id: discord_id, equipment_id: equipment_id)
      .update(is_equipped: true)
    clamp_defiance!
    Engine::ChastitySystem.reset_belt_denials!(self) if item.name.to_s == Engine::ChastitySystem::BELT_NAME

    { ok: true, message: "Equipped **#{item.name}**!" }
  end

  def unequip_item(equipment_id)
    item = equipment_dataset.where(Sequel[:equipment][:id] => equipment_id).first
    return { ok: false, error: :not_found, message: 'Item not found.' } unless item

    if item.cursed
      return {
        ok: false,
        error: :cursed,
        message: "**#{item.name}** is living gear — spend LP with `e,remove #{item.name}` to destroy it."
      }
    end

    DB[:player_equipment]
      .where(player_id: discord_id, equipment_id: equipment_id)
      .update(is_equipped: false)
    clamp_defiance!

    { ok: true, message: "Unequipped **#{item.name}**!" }
  end

  # While Madame Vex is exiled from his back room (her story's
  # mannequin ending, before the dress is restored), Covar's grief is
  # priced in: tear-free removal costs double. The restoration of the
  # dress lifts the grudge and prices return to normal.
  def vex_exiled_for_pricing?
    tracker_hash['vex_ending'].to_s == 'mannequin' && !tracker('vex_restoration_done').positive?
  end

  def cursed_removal_cost(item)
    cost = item.removal_cost.to_i
    vex_exiled_for_pricing? ? cost * 2 : cost
  end

  def remove_cursed_equipment!(equipment_id)
    item = equipment_dataset.where(Sequel[:equipment][:id] => equipment_id).first
    return { ok: false, error: :not_found, message: 'Item not found.' } unless item
    return { ok: false, error: :not_cursed, message: "**#{item.name}** isn't cursed — use `e,unequip`." } unless item.cursed

    surcharge = vex_exiled_for_pricing?
    free_tear = defined?(Engine::Residents) && Engine::Residents.covar_free_tear?(self)
    cost = free_tear ? 0 : lp_price(cursed_removal_cost(item))
    unless spend_lp!(cost, already_priced: true)
      return {
        ok: false,
        error: :insufficient_lp,
        message: "You need **#{cost}** LP to remove **#{item.name}** (you have `#{lp}`)."
      }
    end

    DB[:player_equipment].where(player_id: discord_id, equipment_id: item.id).delete
    clamp_defiance!
    Engine::ChastitySystem.reset_belt_denials!(self) if item.name.to_s == Engine::ChastitySystem::BELT_NAME
    first_time = !cursed_shop_unlocked?(item.name)
    remember!('mimics_removed', item.name)
    set_tracker!('covar_free_tear_used', 1) if free_tear
    unlock = first_time ? "\n_**#{item.name}** is now available for free in the Cursed Shop (`/cursedshop`)._" : ''
    spent = free_tear ? 'Covar tears it free for nothing, once, as thanks for the rings.' : "You spend **#{cost}** LP."
    {
      ok: true,
      message: "#{spent} **#{item.name}** turns to dust as it is torn free.#{unlock}" \
               "#{surcharge && !free_tear ? "\n_That's Covar's grief pricing — double, while Vex sits exiled from his back room and her dress stands empty. Restore the dress and he'll forgive the arithmetic._" : ''}"
    }
  end

  def cursed_shop_unlocks
    Array(tracker_hash['mimics_removed']).map(&:to_s)
  end

  def cursed_shop_unlocked?(name)
    cursed_shop_unlocks.include?(name.to_s)
  end

  def holiday_outfits
    Array(tracker_hash['holiday_outfits']).map(&:to_s).uniq
  end

  def note_holiday_outfit!(name)
    name = name.to_s
    return name if name.empty? || !Engine::Seasons.holiday_piece?(name)

    list = holiday_outfits
    return name if list.include?(name)

    set_tracker!('holiday_outfits', list + [name])
    Engine::Badges.note_play!(self) if defined?(Engine::Badges)
    Engine::SeasonGoal.note_play!(self) if defined?(Engine::SeasonGoal)
    name
  end

  def strip_non_cursed_equipment!
    rows = DB[:player_equipment]
           .join(:equipment, id: :equipment_id)
           .where(player_id: discord_id)
           .where(Sequel[:equipment][:cursed] => false)
           .select(Sequel[:equipment][:name], Sequel[:equipment][:stat_modifier_json],
                   Sequel[:player_equipment][:id])
           .all

    # Holiday souvenirs stay — earned in-season, kept forever (also reclaimable free at Vex).
    # The owner's locked Syn set stays worn too.
    keep = Engine::Seasons.holiday_outfit_names
    locked = syn_locked?
    lost = rows.reject { |r| keep.include?(r[:name].to_s) || (locked && dev_only_gear?(r[:stat_modifier_json])) }
    ids = lost.map { |r| r[:id] }
    DB[:player_equipment].where(id: ids).delete unless ids.empty?
    # Still record ownership for anything we kept, in case the tracker lagged.
    rows.each { |r| note_holiday_outfit!(r[:name]) if keep.include?(r[:name].to_s) }
    lost.map { |r| r[:name] }
  end

  def dev_only_gear?(raw)
    mods = raw.is_a?(Hash) ? raw : JSON.parse(raw.to_s)
    mods.is_a?(Hash) && mods['dev_only']
  rescue JSON::ParserError
    false
  end

  MIMIC_CHORUS = [
    'The rest of your cursed gear joins in, squeezing, rubbing and teasing every inch of you at once until your knees shake.',
    'Everything else you are wearing comes alive with it, groping and grinding against you from every side until you can barely think.',
    'Your other cursed pieces follow its lead, a dozen greedy touches working you over together until you are panting and dripping.'
  ].freeze

  def check_mimic_violations!(log)
    chance = ((0.1 + (current_floor * 0.02)).clamp(0.1, 0.35) * Engine::Weekly.special('mimic_chance')).clamp(0.1, 0.5)
    triggered = equipped_mimics.reject { rand > chance }
    return if triggered.empty?

    lust_hit = (5 + current_floor).round * triggered.size
    gain_lust!(lust_hit)
    lead = triggered.sample
    names = triggered.map { |i| "**#{i.name}**" }
    names = names.size > 1 ? "#{names[0..-2].join(', ')} and #{names[-1]}" : names.first
    verb = triggered.size > 1 ? 'come to life at once' : 'comes to life'

    log << "Your #{names} #{verb}! _(lust +#{lust_hit}, now #{lust})_"
    log << { scene: Engine::MimicScenes.generate(lead.violation_type, self, lead.name) }
    log << { scene: MIMIC_CHORUS.sample } if triggered.size > 1
  end

  def equipped_items
    equipment_dataset.where(Sequel[:player_equipment][:is_equipped] => true).all
  end

  # A living piece Madame Vex has renegotiated carries this delver's own
  # temperament, stored per-player — the shared template keeps its own.
  def gear_effects_for(item)
    base = item.stat_modifiers
    if item.name.to_s == 'Angel Feather' && defined?(Engine::Aurelle)
      return Engine::Aurelle.feather_effects(self)
    end
    return base unless item.cursed

    overrides = tracker_hash['gear_refits']
    return base unless overrides.is_a?(Hash) && overrides[item.name].is_a?(Hash)

    overrides[item.name]
  end

  def equipment_effect_values(key)
    equipped_items.map { |item| gear_effects_for(item)[key.to_s] }.compact
  end

  def equipment_effect_sum(key)
    equipment_effect_values(key).sum { |v| v.is_a?(Numeric) ? v.to_f : 0.0 }
  end

  def equipment_effect_product(key)
    vals = equipment_effect_values(key).select { |v| v.is_a?(Numeric) && v.positive? }
    vals.reduce(1.0) { |acc, v| acc * v.to_f }
  end

  def equipment_effect_flag?(key)
    equipment_effect_values(key).any? { |v| v == true || v.to_s == 'true' }
  end
end

class PlayerCurse < Sequel::Model(:player_curses)
  many_to_one :player, key: :player_id, primary_key: :discord_id
  many_to_one :curse
end

class PlayerEquipment < Sequel::Model(:player_equipment)
  many_to_one :player, key: :player_id, primary_key: :discord_id
  many_to_one :equipment
end
