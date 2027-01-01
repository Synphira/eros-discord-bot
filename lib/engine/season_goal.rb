# frozen_string_literal: true

require_relative 'mail'
require_relative 'mail_channel'

module Engine
  # Shared season goal. While a calendar season is running, the weekly goal
  # rests and the tower fills one community meter instead. Progress is
  # tower-wide. Clearing it posts LP to every delver's mail, and delvers who
  # played the season receive a larger purse and a handful of that season's
  # treats. Treats that do not fit a full stash also wait in the mail.
  module SeasonGoal
    module_function

    GOALS = {
      'valentines' => {
        name: 'Heartstring Offering',
        description: 'Submit, finish events, eat hearts, and take the stairs while Heartstring lasts.',
        target: 160, reward: 2000, bonus: 2000, treats: 3
      },
      'mardi_gras' => {
        name: 'Carnival Tithe',
        description: 'Submit, finish events, eat cake, and take the stairs while Carnival lasts.',
        target: 160, reward: 2000, bonus: 2000, treats: 3
      },
      'easter' => {
        name: 'Hare\'s Offering',
        description: 'Submit, finish events, eat eggs, and take the stairs while the Hunt lasts.',
        target: 160, reward: 2000, bonus: 2000, treats: 3
      },
      'april_fools' => {
        name: 'Fool\'s Wager',
        description: 'Submit, finish events, eat sweets, and take the stairs while Fool\'s Trap lasts.',
        target: 80, reward: 1000, bonus: 1000, treats: 3
      },
      'may_day' => {
        name: 'Maypole Tithe',
        description: 'Submit, finish events, drink wine, and take the stairs while May Day lasts.',
        target: 100, reward: 1500, bonus: 1500, treats: 3
      },
      'midsummer' => {
        name: 'Longest Day Tithe',
        description: 'Submit, finish events, eat honey, and take the stairs while Midsummer lasts.',
        target: 120, reward: 1500, bonus: 1500, treats: 3
      },
      'pride' => {
        name: 'Parade Offering',
        description: 'Submit, finish events, eat glitter, and take the stairs while Pride lasts.',
        target: 220, reward: 2500, bonus: 2500, treats: 3
      },
      'labor_day' => {
        name: 'Field Test',
        description: 'Submit, spring traps, finish events, and take the stairs while Pip\'s Slow Spell lasts.',
        target: 140, reward: 1500, bonus: 1500, treats: 0
      },
      'halloween' => {
        name: 'All Hallows Offering',
        description: 'Submit, finish events, eat candy, and take the stairs while All Hallows lasts.',
        target: 220, reward: 2500, bonus: 2500, treats: 3
      },
      'thanksgiving' => {
        name: 'Feast Tithe',
        description: 'Submit, finish events, eat leftovers, and take the stairs while the Feast lasts.',
        target: 240, reward: 3000, bonus: 2000, treats: 3
      },
      'christmas' => {
        name: 'Yule Offering',
        description: 'Submit, finish events, eat stocking candy, and take the stairs while Yule lasts.',
        target: 220, reward: 2500, bonus: 2500, treats: 3
      },
      'new_year' => {
        name: 'Midnight Offering',
        description: 'Submit, finish events, drink bubbles, and take the stairs while Midnight Oath lasts. The whole tower fills the count.',
        target: 140, reward: 1500, bonus: 1500, treats: 3
      }
    }.freeze

    COUNTED = %i[submit event treat floor trap].freeze

    TREAT_GRANT = {
      'valentines' => ->(player, n) { Engine::Valentines.grant_hearts!(player, n) },
      'mardi_gras' => ->(player, n) { Engine::MardiGras.grant_cake!(player, n) },
      'easter' => ->(player, n) { Engine::Easter.grant_eggs!(player, n) },
      'april_fools' => ->(player, n) { Engine::AprilFools.grant_sweets!(player, n) },
      'may_day' => ->(player, n) { Engine::MayDay.grant_wine!(player, n) },
      'midsummer' => ->(player, n) { Engine::Midsummer.grant_honey!(player, n) },
      'pride' => ->(player, n) { Engine::Pride.grant_glitter!(player, n) },
      'halloween' => ->(player, n) { Engine::Halloween.grant_candy!(player, n) },
      'thanksgiving' => ->(player, n) { Engine::Thanksgiving.grant_leftovers!(player, n) },
      'christmas' => ->(player, n) { Engine::Christmas.grant_candy!(player, n) },
      'new_year' => ->(player, n) { Engine::NewYear.grant_bubbles!(player, n) }
    }.freeze

    def supported?
      DB.table_exists?(:season_goals) && DB[:season_goals].columns.include?(:paid)
    end

    def active?(now = Time.now)
      supported? && Engine::Seasons.active(now) && current_goal(now)
    end

    def current_goal(now = Time.now)
      pack = Engine::Seasons.active(now)
      return nil unless pack

      GOALS[pack.key.to_s]
    end

    def season_year(pack = Engine::Seasons.active, now = Time.now)
      return now.year unless pack

      # Midnight Oath starts on Dec 31 and finishes on Jan 2.
      return now.year - 1 if pack.key.to_s == 'new_year' && now.month == 1

      now.year
    end

    def season_key(pack = Engine::Seasons.active, now = Time.now)
      return nil unless pack

      "#{pack.key}_#{season_year(pack, now)}"
    end

    def status_line(now = Time.now)
      return nil unless supported?

      pack = Engine::Seasons.active(now)
      return nil unless pack

      goal = current_goal(now)
      return nil unless goal

      row = ensure_row!(now)
      progress = [row[:progress].to_i, row[:target].to_i].min
      if paid?(row)
        if Engine::Mail.supported?
          "### Season goal — #{goal[:name]}\nCleared. Every delver has **#{row[:reward]} LP** waiting in `/equipment` → Mail. " \
            "Delvers who played also have **#{row[:bonus]} LP**#{treat_clause(goal)}."
        else
          "### Season goal — #{goal[:name]}\nCleared. Every delver received **#{row[:reward]} LP**. " \
            "Delvers who played also received **#{row[:bonus]} LP**#{treat_clause(goal)}."
        end
      else
        "### Season goal — #{goal[:name]}\n#{goal[:description]}\n" \
          "**#{progress}/#{row[:target]}** shared deeds · clear pays **#{row[:reward]} LP** to every delver, " \
          "and **#{row[:bonus]} LP** more#{treat_clause(goal)} to those who played."
      end
    end

    def note!(action, log = nil, now: Time.now)
      return unless active?(now)
      return unless COUNTED.include?(action.to_sym)

      pack = Engine::Seasons.active(now)
      goal = current_goal(now)
      row = ensure_row!(now)
      return if paid?(row)

      DB[:season_goals].where(season_key: row[:season_key], paid: false)
                       .update(progress: Sequel[:progress] + 1, cleared: false)
      row = DB[:season_goals].where(season_key: row[:season_key]).first
      log << "_Season goal: **#{[row[:progress].to_i, row[:target].to_i].min}/#{row[:target]}**._" if log
      pay_if_cleared!(row, goal, pack, log)
    end

    def note_play!(player, now = Time.now)
      return unless player && active?(now)

      key = season_key(Engine::Seasons.active(now), now)
      player.set_tracker!("season_played_#{key}", 1)
      Engine::Badges.note_play!(player) if defined?(Engine::Badges)
    end

    def add_progress!(amount, now = Time.now)
      return nil unless active?(now)

      pack = Engine::Seasons.active(now)
      goal = current_goal(now)
      row = ensure_row!(now)
      return row if paid?(row)

      DB[:season_goals].where(season_key: row[:season_key], paid: false)
                       .update(progress: Sequel[:progress] + amount.to_i)
      row = DB[:season_goals].where(season_key: row[:season_key]).first
      pay_if_cleared!(row, goal, pack, nil)
      DB[:season_goals].where(season_key: row[:season_key]).first
    end

    def played?(player, pack = Engine::Seasons.active, now = Time.now)
      return false unless player && pack

      key = season_key(pack, now)
      player.tracker("season_played_#{key}").positive? ||
        player.tracker("season_played_#{pack.key}").positive?
    end

    def ensure_row!(now = Time.now)
      pack = Engine::Seasons.active(now)
      goal = current_goal(now)
      key = season_key(pack, now)
      row = row_for(pack, now)
      attrs = {
        season_key: key,
        target: goal[:target],
        reward: goal[:reward],
        bonus: goal[:bonus]
      }
      if row
        updates = {}
        updates[:season_key] = key if row[:season_key].to_s != key
        updates[:target] = goal[:target] if row[:target].to_i != goal[:target] && !paid?(row)
        updates[:reward] = goal[:reward] if column?(row, :reward) && row[:reward].to_i != goal[:reward] && !paid?(row)
        updates[:bonus] = goal[:bonus] if column?(row, :bonus) && row[:bonus].to_i != goal[:bonus] && !paid?(row)
        DB[:season_goals].where(season_key: row[:season_key]).update(updates) unless updates.empty?
      else
        DB[:season_goals].insert(attrs.merge(progress: 0, cleared: false, paid: false))
      end
      DB[:season_goals].where(season_key: key).first
    end

    def row_for(pack, now = Time.now)
      key = season_key(pack, now)
      row = DB[:season_goals].where(season_key: key).first
      return row if row

      legacy = DB[:season_goals].where(season_key: pack.key.to_s).first
      return nil unless legacy

      DB[:season_goals].where(season_key: pack.key.to_s).update(season_key: key)
      DB[:season_goals].where(season_key: key).first
    end

    def pay_if_cleared!(row, goal, pack, log)
      return if paid?(row) || row[:progress].to_i < row[:target].to_i

      updates = { paid: true, cleared: true, completed_at: Time.now }
      updated = DB[:season_goals].where(season_key: row[:season_key], paid: false)
                                 .where { progress >= target }
                                 .update(updates)
      return unless updated.positive?

      key = row[:season_key].to_s
      Player.each do |player|
        Engine::Mail.deliver_lp!(
          player, row[:reward].to_i,
          subject: 'Season goal',
          note: "#{goal[:name]} cleared.",
          source: 'season_goal'
        )
        next unless played?(player, pack)

        Engine::Mail.deliver_lp!(
          player, row[:bonus].to_i,
          subject: 'Season goal',
          note: "#{goal[:name]} — played bonus.",
          source: 'season_goal'
        )
        grant_treats!(player, pack, goal[:treats].to_i)
        player.set_tracker!("season_kept_#{key}", 1)
        player.bump_tracker!('season_goals_cleared')
        Engine::Badges.note_play!(player) if defined?(Engine::Badges)
      end
      extra = treat_clause(goal)
      if log
        log << if Engine::Mail.supported?
                 "The season goal is cleared. Every delver has **#{row[:reward]} LP** waiting in `/equipment` → Mail. " \
                   "Delvers who played also have **#{row[:bonus]} LP**#{extra}."
               else
                 "The season goal is cleared. Every delver gains **#{row[:reward]} LP**. " \
                   "Delvers who played gain **#{row[:bonus]} LP** more#{extra}."
               end
      end
      Engine::MailChannel.announce_season!(goal, row)
    end

    def grant_treats!(player, pack, amount)
      return if amount.to_i <= 0 || pack.nil?

      grant = TREAT_GRANT[pack.key.to_s]
      added = grant ? grant.call(player, amount.to_i).to_i : 0
      leftover = amount.to_i - added
      return if leftover <= 0
      return unless defined?(Engine::Mail) && Engine::Mail.supported?

      Engine::Mail.deliver_treat_overflow!(player, pack.key, leftover)
    end

    def paid?(row)
      return true if row[:paid]
      return true if row[:cleared] && !column?(row, :paid)

      false
    end

    def column?(row, name)
      row.respond_to?(:keys) ? row.keys.map(&:to_sym).include?(name.to_sym) : row[name]
    rescue StandardError
      false
    end

    def treat_clause(goal)
      goal[:treats].to_i.positive? ? ' and a handful of seasonal treats' : ''
    end
  end
end
