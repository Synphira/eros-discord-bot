# frozen_string_literal: true

module Engine
  module Tower
    FLOORS_PER_BOSS = 5
    FINAL_BOSS_FLOOR = 35
    BOSS_FLOORS = [5, 10, 15, 20, 25, 30, FINAL_BOSS_FLOOR].freeze

    # Monster/boss stats compound per cycle, so deep cycles out-scale even
    # heavily levelled delvers: x1.3, x1.69, x2.2, ...
    CYCLE_GROWTH = 1.3
    # LP grows faster than monster stats, so a deeper cycle is worth more
    # than the harder fights alone.
    LP_CYCLE_GROWTH = 1.5
    CLEAR_LP_PER_CYCLE = 500
    # Shop shelves, services, marks, training, and living-gear removal.
    PRICE_SCALE = 2

    module_function

    def boss_floor?(floor)
      floor = floor.to_i
      floor >= FINAL_BOSS_FLOOR || BOSS_FLOORS.include?(floor)
    end

    def final_boss_floor?(floor)
      floor.to_i >= FINAL_BOSS_FLOOR
    end

    def cycle_multiplier(cycle)
      (CYCLE_GROWTH**([cycle.to_i, 1].max - 1)).round(3)
    end

    def lp_cycle_multiplier(cycle)
      (LP_CYCLE_GROWTH**([cycle.to_i, 1].max - 1)).round(3)
    end

    def clear_reward_lp(cycle)
      cycle = [cycle.to_i, 1].max
      (CLEAR_LP_PER_CYCLE * cycle * lp_cycle_multiplier(cycle)).round
    end

    def price(base)
      amount = base.to_i
      return 0 if amount <= 0

      [(amount * PRICE_SCALE), 1].max
    end

    # Hallway and boss HP scale gently with delver level so deep levels
    # stay multi-turn fights without relying on cycle alone.
    # Lv 1 → 1.0 · Lv 100 ≈ 1.2 · Lv 400 ≈ 1.4
    def delver_hp_mult(level)
      1.0 + (0.02 * Math.sqrt([level.to_i - 1, 0].max))
    end
  end
end
