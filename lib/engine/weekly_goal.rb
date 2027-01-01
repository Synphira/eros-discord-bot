# frozen_string_literal: true

require_relative 'mail'
require_relative 'mail_channel'

module Engine
  # Shared weekly goal for quiet weeks. A season replaces the weekly
  # modifier, and the goal rests until the season ends. Progress is
  # tower-wide. Clearing it posts the LP reward to every delver's mail.
  module WeeklyGoal
    module_function

    GOALS = {
      'heat_week' => {
        name: 'Heat Week Offering',
        description: 'Submit in fights across the tower. The halls keep count.',
        action: :submit, target: 120, reward: 40, unit: 'submits'
      },
      'hunting_season' => {
        name: 'Hunt the Elites',
        description: 'Defeat or satisfy elite monsters. The tower wants the proud ones spent.',
        action: :elite, target: 40, reward: 50, unit: 'elites'
      },
      'full_moon' => {
        name: 'Moonlit Beasts',
        description: 'Defeat or satisfy beasts.',
        action: :beast, target: 80, reward: 40, unit: 'beasts'
      },
      'mimic_season' => {
        name: 'Open the Chests',
        description: 'Open treasure chests, mimics included.',
        action: :chest, target: 60, reward: 40, unit: 'chests'
      },
      'temptation_week' => {
        name: 'Answer the Tower',
        description: 'Start random events.',
        action: :event, target: 100, reward: 40, unit: 'events'
      },
      'generous_tower' => {
        name: 'Take the Stairs',
        description: 'Descend floors.',
        action: :floor, target: 80, reward: 45, unit: 'floors'
      },
      'slime_tide' => {
        name: 'Slime Tithe',
        description: 'Defeat or satisfy slimes.',
        action: :slime, target: 80, reward: 40, unit: 'slimes'
      },
      'spring_bloom' => {
        name: 'Bloom Tithe',
        description: 'Defeat or satisfy plants.',
        action: :plant, target: 80, reward: 40, unit: 'plants'
      }
    }.freeze

    def supported?
      DB.table_exists?(:weekly_goals)
    end

    def active?(now = Time.now)
      supported? && Engine::Seasons.active(now).nil? && current_goal(now)
    end

    def current_goal(now = Time.now)
      key = Engine::Weekly.current(now)&.dig(:key).to_s
      GOALS[key]
    end

    def status_line(now = Time.now)
      return nil unless supported?
      if Engine::Seasons.active(now)
        return '_The weekly goal rests while a season is running._'
      end

      goal = current_goal(now)
      return nil unless goal

      row = ensure_row!(now)
      progress = [row[:progress].to_i, row[:target].to_i].min
      state = if row[:paid]
                Engine::Mail.supported? ? "Cleared. Every delver has **#{row[:reward]} LP** waiting in `/equipment` → Mail." : "Cleared. Every delver received **#{row[:reward]} LP**."
              else
                "**#{progress}/#{row[:target]}** #{goal[:unit]}"
              end
      "### Weekly goal — #{goal[:name]}\n#{goal[:description]}\n#{state}"
    end

    def note!(action, log = nil, type: nil, elite: false, now: Time.now)
      return unless active?(now)

      goal = current_goal(now)
      return unless counts?(goal, action, type: type, elite: elite)

      row = ensure_row!(now)
      return if row[:paid]

      DB[:weekly_goals].where(week_index: row[:week_index], paid: false)
                       .update(progress: Sequel[:progress] + 1)
      row = DB[:weekly_goals].where(week_index: row[:week_index]).first
      log << "_Weekly goal: **#{[row[:progress].to_i, row[:target].to_i].min}/#{row[:target]}** #{goal[:unit]}._" if log

      pay_if_cleared!(row, goal, log)
    end

    def add_progress!(amount, now = Time.now)
      return nil unless active?(now)

      goal = current_goal(now)
      row = ensure_row!(now)
      return row if row[:paid]

      DB[:weekly_goals].where(week_index: row[:week_index], paid: false)
                       .update(progress: Sequel[:progress] + amount.to_i)
      row = DB[:weekly_goals].where(week_index: row[:week_index]).first
      pay_if_cleared!(row, goal, nil)
      DB[:weekly_goals].where(week_index: row[:week_index]).first
    end

    def counts?(goal, action, type:, elite:)
      case goal[:action]
      when :submit then action == :submit
      when :elite then elite && %i[victory satisfy].include?(action)
      when :beast then type.to_s == 'beast' && %i[victory satisfy].include?(action)
      when :slime then type.to_s == 'slime' && %i[victory satisfy].include?(action)
      when :plant then type.to_s == 'plant' && %i[victory satisfy].include?(action)
      when :chest then action == :chest
      when :event then action == :event
      when :floor then action == :floor
      else false
      end
    end

    def ensure_row!(now = Time.now)
      index = Engine::Weekly.week_index(now)
      goal = current_goal(now)
      row = DB[:weekly_goals].where(week_index: index).first
      return row if row && row[:modifier_key].to_s == Engine::Weekly.current(now)[:key].to_s

      attrs = {
        week_index: index,
        modifier_key: Engine::Weekly.current(now)[:key].to_s,
        progress: 0,
        target: goal[:target],
        reward: goal[:reward],
        paid: false,
        completed_at: nil
      }
      if row
        DB[:weekly_goals].where(week_index: index).update(attrs)
      else
        DB[:weekly_goals].insert(attrs)
      end
      DB[:weekly_goals].where(week_index: index).first
    end

    def pay_if_cleared!(row, goal, log)
      return if row[:paid] || row[:progress].to_i < row[:target].to_i

      updated = DB[:weekly_goals].where(week_index: row[:week_index], paid: false)
                                 .where { progress >= target }
                                 .update(paid: true, completed_at: Time.now)
      return unless updated.positive?

      paid = 0
      Player.each do |player|
        Engine::Mail.deliver_lp!(
          player, row[:reward].to_i,
          subject: 'Weekly goal',
          note: "#{goal[:name]} cleared.",
          source: 'weekly_goal'
        )
        player.bump_tracker!('weekly_goals_cleared')
        paid += 1
      end
      if log
        log << if Engine::Mail.supported?
                 "The weekly goal is cleared. Every delver has **#{row[:reward]} LP** waiting in `/equipment` → Mail."
               else
                 "The weekly goal is cleared. Every delver gains **#{row[:reward]} LP**."
               end
      end
      Engine::MailChannel.announce_weekly!(goal, row)
      paid
    end
  end
end
