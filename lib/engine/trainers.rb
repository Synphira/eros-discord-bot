# frozen_string_literal: true

require_relative '../character_archetypes'

module Engine
  # Hibiki and Ruby: former delvers Syn hired to sell training in the halls.
  # They are a wandering service, not a story NPC and not a settled resident.
  module Trainers
    COLOUR = 0xc47a3a
    EVENT_TYPE = 'trainers'
    PERSON = 'trainers'
    NAME = 'Hibiki & Ruby'
    FIRST_FLOOR = 26
    REPEAT_CHANCE = 0.06
    SUBMISSION_COST = 50
    LEVEL_DISCOUNT = 0.75
    MET_KEY = 'trainers_met'
    CYCLE_KEY = 'trainers_met_cycle'

    STANCES = CharacterArchetypes::SUBMISSION_CHOICES.transform_values { |entry| entry[:value] }.freeze

    module_function

    def maybe_start!(player)
      return nil unless eligible_floor?(player)
      return nil if player.active_event? || player.in_combat || player.encounter_data
      return start!(player) unless met_this_cycle?(player)
      return start!(player) if rand < REPEAT_CHANCE

      nil
    end

    def start!(player)
      mark_met!(player)
      player.store_event!(
        type: EVENT_TYPE,
        level: player.current_floor.to_i,
        mode: 'choice',
        name: NAME,
        menu: 'main'
      )
      {
        ok: true,
        mode: :choice,
        name: NAME,
        colour: COLOUR,
        log: intro_log(player),
        choices: choices(player, menu: 'main')
      }
    end

    def event?(type)
      type.to_s == EVENT_TYPE
    end

    def choices(player, data = nil)
      menu = (data && (data[:menu] || data['menu'])).to_s
      menu = 'main' if menu.empty?
      shop_shut = shop_closed?(player)
      if menu == 'stances'
        stance_choices(player, shop_shut)
      else
        main_choices(player, shop_shut)
      end
    end

    def choose!(player, data, key, log)
      key = key.to_s
      menu = data[:menu].to_s
      menu = 'main' if menu.empty?

      case key
      when 'leave'
        log << { scene: leave_scene }
        player.clear_event!
        return done(player, log)
      when 'talk'
        return stay(player, data, log, menu)
      when 'train'
        return open_stances(player, data, log)
      when 'back'
        return show_main(player, data, log, '_Hibiki tips the clicker once. "Back to the offer, then."_')
      when 'level'
        return buy_level(player, data, log)
      else
        return buy_stance(player, data, key, log) if STANCES.key?(key)
      end

      stay(player, data, ['Pick another option.'], menu)
    end

    def met?(player)
      player.tracker(MET_KEY).positive?
    end

    def met_this_cycle?(player)
      player.tracker(CYCLE_KEY).to_i == player.current_cycle.to_i
    end

    def submission_price(player)
      player.lp_price(Engine::Tower.price(SUBMISSION_COST))
    end

    def level_price(player)
      player.lp_price(discounted_level_cost(player))
    end

    def discounted_level_cost(player)
      [(player.level_upgrade_cost * LEVEL_DISCOUNT).round, 1].max
    end

    def eligible_floor?(player)
      floor = player.current_floor.to_i
      floor >= FIRST_FLOOR && !Engine::Tower.boss_floor?(floor)
    end

    def shop_closed?(player)
      defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
    end

    def mark_met!(player)
      player.set_tracker!(MET_KEY, 1)
      player.set_tracker!(CYCLE_KEY, player.current_cycle.to_i)
    end

    def intro_log(player)
      [
        "**Floor #{player.current_floor}** — two former delvers have set up in the hall.",
        { scene: intro_scene },
        "_Hibiki sells training. Base Submission can be rewritten, and a whole level costs less than `/levelup`. Talk if you want the rest._",
        price_line(player)
      ]
    end

    def intro_scene
      'Hibiki leans on the wall like the corridor belongs to him — bunny ears tipped in gold rings, ' \
        'a heavy chest and a heavier cock barely kept by a cropped harness, hips and ass filling out ' \
        'tight trousers. A clicker sits in his palm. At his heel, Ruby Awooby kneels in a collar, ' \
        'wolf ears pricked, tail sweeping the stone. She is built like a prize: full breasts, a thick ' \
        'ass, and eyes that wait for the next click. "Training," Hibiki says. "Stance, or levels. ' \
        'Syn pays us to catch delvers before the Beast does. Ruby already knows her place. You can ' \
        'buy yours." Ruby\'s tail thumps once. She does not speak until he nods.'
    end

    def leave_scene
      'Hibiki clicks once, and Ruby rises with him. "Hall\'s still here when you are," he says. ' \
        'They take the side passage like people who used to climb it for a living.'
    end

    def price_line(player)
      stance = player.submission_display
      "Your base Submission is **#{stance}** (`#{player.submission}`). " \
        "Retraining costs **#{submission_price(player)} LP**. " \
        "A level here is **#{level_price(player)} LP** _(standard #{player.lp_price(player.level_upgrade_cost)} LP)_ · " \
        "you have `#{player.lp}` LP."
    end

    def main_choices(player, shop_shut)
      [
        { key: 'train', label: "Retrain stance (#{submission_price(player)} LP)",
          text: 'Pay Hibiki to rewrite your base Submission', disabled: shop_shut },
        { key: 'level', label: "Buy a level (#{level_price(player)} LP)",
          text: 'Take their discount on a whole level', disabled: shop_shut },
        { key: 'talk', label: 'Talk', text: 'Ask Hibiki and Ruby about themselves and their friends' },
        { key: 'leave', label: 'Walk away', text: 'Leave them to the hall', style: :secondary }
      ]
    end

    def stance_choices(player, shop_shut)
      list = CharacterArchetypes::SUBMISSION_CHOICES.map do |key, entry|
        current = player.submission.to_i == entry[:value]
        {
          key: key,
          label: current ? "#{entry[:label]} (now)" : "#{entry[:label]} (#{submission_price(player)} LP)",
          text: entry[:text],
          disabled: shop_shut || current,
          style: current ? :secondary : :primary
        }
      end
      list << { key: 'back', label: 'Back', text: 'Return to the offer', style: :secondary }
      list
    end

    def open_stances(player, data, log)
      if shop_closed?(player)
        log << refusal(player)
        return show_main(player, data, log)
      end

      log << { scene: '_Hibiki turns the clicker over. "Pick the stance you want written in. Ruby holds still so you can see what finished training looks like."_' }
      show_menu(player, data, log, 'stances')
    end

    def buy_stance(player, data, key, log)
      if shop_closed?(player)
        log << refusal(player)
        return show_main(player, data, log)
      end

      value = STANCES[key]
      if player.submission.to_i == value
        log << '_Hibiki clicks, unimpressed. "You already stand like that."_'
        return show_menu(player, data, log, 'stances')
      end

      cost = submission_price(player)
      unless player.spend_lp!(cost, already_priced: true)
        log << "You need **#{cost} LP** for that (you have #{player.lp})."
        return show_menu(player, data, log, 'stances')
      end

      player.update(submission: value)
      player.bump_tracker!('trainers_stances')
      label = CharacterArchetypes.submission_label(value)
      log << "You hand over **#{cost} LP** (now #{player.lp})."
      log << { scene: stance_scene(label) }
      log << "Base Submission is now **#{label}** (`#{value}`). Gear and curses still add on top."
      show_main(player, data, log)
    end

    def buy_level(player, data, log)
      if shop_closed?(player)
        log << refusal(player)
        return show_main(player, data, log)
      end

      base = discounted_level_cost(player)
      result = player.upgrade_level!(base_cost: base)
      unless result[:ok]
        log << result[:message]
        return show_main(player, data, log)
      end

      player.bump_tracker!('trainers_levels')

      log << { scene: level_scene }
      log << result[:message]
      log << "_Their price was the discount. `/levelup` would have charged more._"
      show_main(player, data, log)
    end

    def stance_scene(label)
      "Hibiki sets two fingers under Ruby's chin until she looks at you, then clicks. She drops, " \
        'presents, and holds. "Watch," he tells you. "That is a finished stance. Yours is going to ' \
        "be #{label}.\" He works you through the drill with the same clicker — posture, breath, the " \
        'exact moment you stop arguing with your own body. Ruby pants approval against his thigh. ' \
        "When he is done, the new lean sits in you like a collar that fits. \"#{label},\" he says. " \
        '"Wear it."'
    end

    def level_scene
      'Ruby drops to all fours at a click and braces so you can use her back as a bench. Hibiki ' \
        'walks you through the old delver drills they still remember: breath, hips, the ugly work ' \
        'that makes a body keep more of itself. "Syn likes her climbers harder to break," he says, ' \
        'counting reps against Ruby\'s flank. "We just make it cheaper than doing it alone."'
    end

    def refusal(player)
      if defined?(Engine::SaintQuest)
        Engine::SaintQuest.refusal(player, 'trainers')
      else
        '_They will talk. They will not train you. Not while the tower is like this._'
      end
    end

    def show_main(player, data, log, extra = nil)
      log << extra if extra
      show_menu(player, data, log, 'main')
    end

    def show_menu(player, data, log, menu)
      player.store_event!(data.merge(menu: menu, mode: 'choice', type: EVENT_TYPE, name: NAME))
      log << price_line(player) if menu == 'main'
      stay(player, data.merge(menu: menu), log, menu)
    end

    def stay(player, data, log, menu)
      {
        ok: true,
        mode: :choice,
        name: NAME,
        colour: COLOUR,
        log: log,
        choices: choices(player, data.merge(menu: menu))
      }
    end

    def done(player, log)
      finish = Engine::RandomEvents.finalize_lust!(player, log)
      colour = finish[:broken] ? 0x444444 : COLOUR
      finish.merge(ok: true, mode: :done, name: NAME, colour: colour, choices: [])
    end
  end
end
