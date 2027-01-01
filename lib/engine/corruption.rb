# frozen_string_literal: true

module Engine
  module Corruption
    module_function

    KEY = 'corruption'
    SCALE_FLAG = 'corruption_v2'
    PEAK_KEY = 'corruption_peak'
    LAST_CLEAR_KEY = 'last_clear_corruption'
    MAX = 100
    DRINK = 15
    THEMED = 10
    SUBMIT = 5
    CONFESS = 5
    POTION = 25
    STAGES = [
      [25, 'Tainted',
       'A slow heat settles under your skin and stays there. You catch yourself staring at the next monster\'s crotch ' \
       'before you remember you are supposed to fight it.'],
      [50, 'Lewd',
       'Your body has stopped pretending. You are wet or hard almost all the time now, and every touch from the ' \
       'tower\'s creatures makes you lean in instead of pulling away.'],
      [75, 'Depraved',
       'Filthy thoughts fill every quiet moment. You find your legs parting before a monster even reaches you, ' \
       'and you have to drag yourself back to your senses.'],
      [100, 'Fully Corrupted',
       'The tower owns you now. Resisting feels foreign and begging feels natural, and every creature on the floor ' \
       'can smell how badly you want it.']
    ].freeze

    def enabled?(player)
      Engine::ContentOptions.enabled?(player, KEY)
    end

    def level(player)
      rescale!(player)
      player.tracker(KEY)
    end

    # Gameplay readers use this. A stored score stays put while the option
    # is off, and the tower treats that delver as untouched until it is on.
    def score(player)
      return 0 unless enabled?(player)

      level(player)
    end

    def peak(player)
      [player.tracker(PEAK_KEY), level(player)].max
    end

    # Saves from the 0-20 era: stretch old corruption x5 the first time it
    # is read, so a delver keeps their stage (20/20 is still Fully Corrupted).
    def rescale!(player)
      return if player.tracker_hash[SCALE_FLAG]

      old = player.tracker(KEY)
      data = player.tracker_hash.merge(SCALE_FLAG => true)
      data[KEY] = old * 5
      player.update(trackers: data)
      refresh!(player) if old.positive?
    end

    def stage(value)
      STAGES.reverse.find { |threshold, _, _| value >= threshold }
    end

    def stage_name(value)
      stage(value)&.at(1) || (value.to_i.zero? ? 'Untouched' : 'Touched')
    end

    # Corruption pays the willing and taxes the rest of you. The gifts all
    # feed pleasuring and submitting to monsters (satisfy chance, submission,
    # LP for submitting); the tolls scale just as hard the other way — lust
    # lands heavier, resistance and max defiance erode in tiers, and healing
    # works worse on a body the tower is rewriting.
    def effects(value)
      tier = value / 20
      fx = {
        'submit_lp_bonus' => value / 4,
        'satisfy_bonus' => (value * 0.002).round(3),
        'lust_mult' => (1 + (value * 0.006)).round(2),
        'healing_mult' => (1 - (value * 0.004)).round(2)
      }
      if tier.positive?
        fx['submission'] = tier
        fx['resistance'] = -tier
        fx['max_hp_bonus'] = -(tier * 5)
      end
      fx
    end

    def status_line(player)
      return nil unless enabled?(player)

      value = level(player)
      line = "**Corruption — #{stage_name(value)}** `#{value}/#{MAX}`"
      line += " _(#{FetishEvents.describe_effects(effects(value))})_" if value.positive?
      line += "\n-# +#{SUBMIT} each time you submit · corrupting rooms +#{DRINK} · themed rooms +#{THEMED} · " \
              'defeat keeps half · Potion of Purity washes it clean'
      line
    end

    def add!(player, amount, log)
      return unless enabled?(player)

      old = level(player)
      value = (old + amount).clamp(0, MAX)
      return if value == old

      player.set_tracker!(KEY, value)
      note_peak!(player, value)
      refresh!(player)
      old_stage = stage(old)
      new_stage = stage(value)
      if new_stage && new_stage != old_stage && value > old
        log << { scene: new_stage[2] }
        log << "**Corruption — #{new_stage[1]}** _(#{value}/#{MAX})_: #{FetishEvents.describe_effects(effects(value))}"
      elsif amount.abs > 1
        log << "_Corruption **#{old} → #{value}**/#{MAX}._"
      end
    end

    def refresh!(player)
      value = enabled?(player) ? level(player) : 0
      list = player.condition_list.reject { |c| c['key'] == KEY }
      player.update(conditions: list)
      return if value.zero?

      name = stage_name(value)
      fx = effects(value)
      player.add_condition!(KEY, name: "Corruption: #{name} (#{value}/#{MAX})", floors: 999, effects: fx,
                                 summary: FetishEvents.describe_effects(fx))
    end

    def sync_option!(player)
      refresh!(player)
    end

    def note_peak!(player, value = nil)
      value = level(player) if value.nil?
      return if value <= player.tracker(PEAK_KEY)

      player.set_tracker!(PEAK_KEY, value)
    end

    # Defeat keeps half the score, rounded down. Potion of Purity is the
    # full wash. The option being off clears the stored score with the run.
    def keep_after_defeat!(player, before)
      return 0 unless enabled?(player)

      kept = before.to_i / 2
      player.set_tracker!(KEY, kept)
      refresh!(player)
      kept
    end

    def defeat_line(kept)
      return nil unless kept.to_i.positive?

      value = kept.to_i
      "_Corruption settles at **#{value}/#{MAX}** — #{stage_name(value)}. Half the stain stays._"
    end

    def note_clear!(player)
      return unless enabled?(player)

      value = level(player)
      player.set_tracker!(LAST_CLEAR_KEY, value)
      player.bump_tracker!('clean_corruption_clears') if value <= 0
      player.bump_tracker!('full_corruption_clears') if value >= MAX
    end

    def last_clear(player)
      player.tracker(LAST_CLEAR_KEY)
    end

    def event_weight(player, tag)
      return 1.0 unless enabled?(player)

      value = score(player)
      if tag.to_s == KEY
        return 1.0 if value < 25
        return 1.25 if value < 50
        return 1.5 if value < 75
        return 1.75 if value < 100

        2.0
      elsif value >= 75
        0.75
      elsif value >= 50
        0.85
      else
        1.0
      end
    end

    def trap_weight(player, trap)
      event_weight(player, trap[:tag] || trap['tag'])
    end

    def combat_start!(player)
      value = score(player)
      return [] if value < 75

      lust = value >= MAX ? 5 : 3
      player.gain_lust!(lust)
      ["_Your body leans toward the fight before you do. Lust **+#{lust}** (now #{player.lust})._"]
    end

    def offer_line(player, tag)
      return nil unless tag.to_s == KEY
      return nil if score(player) < 50

      if score(player) >= 75
        '_Your body wants the corrupting choice. Walking away takes more of you than it used to._'
      else
        '_The room feels aimed at you. Giving in would be easy, and part of you already knows it._'
      end
    end

    def hallway_line(player)
      value = score(player)
      return nil if value <= 0

      case stage_name(value)
      when 'Touched'
        '_Something under your skin notices the monster before you do._'
      when 'Tainted'
        '_The heat in you answers the monster a breath before your hands do._'
      when 'Lewd'
        '_Your body is already wet, or hard, and the monster can tell._'
      when 'Depraved'
        '_Your legs want to open. You have to remind them this is a fight._'
      else
        '_The monster smells how ready you are to kneel._'
      end
    end

    def boss_line(player)
      value = score(player)
      return nil if value < 25

      "_#{stage_name(value)}. The lord of this floor can see what the climb has done to you._"
    end

    def eros_line(player)
      return nil unless enabled?(player)

      value = score(player)
      carried = last_clear(player)
      current =
        if value >= MAX
          '_She looks you over like a finished offering. "Fully corrupted. You brought me the whole of you."_'
        elsif value >= 75
          '_Her smile sharpens. "Depraved, and still climbing. I can taste how little fight you have left."_'
        elsif value >= 50
          '_"Lewd," she says, pleased. "The tower is writing on you, and you are letting it."_'
        elsif value >= 25
          '_"Tainted. Not finished. Come closer and let me see the rest."_'
        elsif value.positive?
          '_"Touched. A small stain. I notice those."_'
        else
          '_"Untouched. How careful. How unfinished."_'
        end
      memory =
        if carried >= MAX
          '_The last time you reached her, you arrived fully corrupted. She remembers._'
        elsif player.tracker('cycles_completed').positive? && carried <= 0 && player.tracker_hash.key?(LAST_CLEAR_KEY)
          '_The last time you reached her, you arrived untouched. She remembers that too._'
        end
      [current, memory].compact.join("\n")
    end

    def talk_line(player, person)
      return nil unless enabled?(player)
      return nil unless %w[syn berry].include?(person.to_s)

      value = score(player)
      name = stage_name(value)
      if person.to_s == 'berry'
        berry_line(value, name)
      else
        syn_line(value, name)
      end
    end

    def shop_line(player)
      return nil unless enabled?(player)

      value = score(player)
      if value >= 50
        '_Berry glances at the bottles, then at you. "Purity is on the shelf if you want it, sugar. Depravity too. I am not choosing for you."_'
      elsif value.positive?
        '_Berry taps the potion shelf. "That stain is showing. Purity washes it. Depravity feeds it."_'
      else
        '_Berry keeps Potion of Purity and Potion of Depravity on the shelf, and does not push either one._'
      end
    end

    def camp_line(player)
      return nil unless enabled?(player)
      return nil unless player.tracker_hash.key?(LAST_CLEAR_KEY)

      value = last_clear(player)
      "_You carried **#{stage_name(value)}** (`#{value}/#{MAX}`) out of the last clear. The next climb starts from the score you still hold._"
    end

    def resident_line(player)
      value = score(player)
      return nil if value < 50

      if value >= MAX
        '_The residents look at you the way the tower looks at a finished offering._'
      elsif value >= 75
        '_You are depraved enough that the residents stop pretending not to notice._'
      else
        '_Lewd enough that the residents can see it on you._'
      end
    end

    def berry_line(value, name)
      if value >= 75
        "_Berry's smile goes careful. \"You are **#{name}**, sugar. I still sell the wash. I also sell the other bottle. Your call.\"_"
      elsif value >= 25
        "_Berry lowers her voice. \"**#{name}**. The tower is getting into you. I noticed.\"_"
      elsif value.positive?
        '_Berry notices the first stain and does not make a speech about it._'
      else
        '_Berry looks you over and finds you untouched. She seems relieved, and a little bored._'
      end
    end

    def syn_line(value, name)
      if value >= 75
        "_Syn's eyes brighten. \"**#{name}**. Oh, the temple is doing such good work on you.\"_"
      elsif value >= 25
        "_Syn tilts her head. \"**#{name}**. I can see the offering starting to take.\"_"
      elsif value.positive?
        '_Syn notices the touch of taint and smiles like a woman who expected it._'
      else
        '_Syn looks at you, untouched, and does not pretend the tower has finished with you._'
      end
    end
  end
end
