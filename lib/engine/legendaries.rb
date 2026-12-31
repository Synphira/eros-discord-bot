# frozen_string_literal: true

module Engine
  # Quest-tied legendary pieces. Nerys, the Alraune witch, sells them from
  # her legendary tab, and only after the long story or hard clear that
  # earns each piece.
  module Legendaries
    ITEMS = [
      {
        name: 'The Returned Needle',
        vendor: :alraune,
        unlock: :saint,
        hint: 'Buy it from Nerys after the hidden Saint story is finished.',
        type: 'accessory',
        slot: 'trophy',
        cost: 220,
        rarity: 5,
        description: 'Syn\'s needle, brought back with her. It still remembers the water, and it keeps your will from going under with it.',
        stat_modifiers: { 'lust_mult' => 0.82, 'lust_resist' => 3, 'max_hp' => 12, 'resistance' => 2, 'appearance' => 3 }
      },
      {
        name: 'Vow of the Second Wedding',
        vendor: :alraune,
        unlock: :wedding,
        hint: 'Buy it from Nerys after Syn\'s second wedding.',
        type: 'accessory',
        slot: 'accessory',
        cost: 200,
        rarity: 5,
        description: 'A matching band from the vows Syn renewed with Berry. The tower pays better when it sees you wearing a promise.',
        stat_modifiers: { 'victory_lp_bonus' => 4, 'submit_lp_bonus' => 2, 'lust_resist' => 2, 'max_hp' => 8, 'appearance' => 4 }
      },
      {
        name: 'Crown of the Seven Sins',
        vendor: :alraune,
        unlock: :sins,
        hint: 'Buy it from Nerys after beating Lust at the end of the seven-sin climb.',
        type: 'armor',
        slot: 'head',
        cost: 240,
        rarity: 5,
        description: 'A crown Eros had Berry keep for the delver who beat her sins given form. It sits warm, and the tower pays attention.',
        stat_modifiers: { 'max_hp' => 14, 'resistance' => 2, 'lust_resist' => 2, 'victory_lp_bonus' => 3, 'appearance' => 4 }
      },
      {
        name: "Listener's Mantle",
        vendor: :alraune,
        unlock: :vex_keep,
        hint: 'Buy it from Nerys after Madame Vex keeps the Original.',
        type: 'armor',
        slot: 'chest',
        cost: 210,
        rarity: 5,
        description: 'A lesser sister of the Original. It listens to living gear and makes that gear speak louder. Vex\'s negotiations cost less while it is worn.',
        stat_modifiers: { 'resistance' => 5, 'max_hp' => 10, 'lust_mult' => 0.94, 'submit_lp_bonus' => 3,
                          'appearance' => 5, 'mantle_listen' => true }
      },
      {
        name: "Nerys's Open Book",
        vendor: :alraune,
        unlock: :open_book,
        hint: 'Finish The Grove Counter and clear the tower without defeating a monster.',
        type: 'weapon',
        slot: 'weapon',
        cost: 260,
        rarity: 5,
        description: 'Nerys\'s own book, left open. A cast stacks harder and higher than her proudest grimoire, and a kneel pays. It deals no wound.',
        stat_modifiers: { 'spell_stack' => 0.14, 'spell_cap' => 0.70, 'satisfy_bonus' => 0.08,
                          'submit_lp_bonus' => 3, 'appearance' => 5 }
      },
      {
        name: "Pip's Framed Hinge",
        vendor: :alraune,
        unlock: :framed_hinge,
        hint: 'Finish Pip\'s Frame and be caught by 100 traps.',
        type: 'accessory',
        slot: 'accessory',
        cost: 230,
        rarity: 5,
        description: 'A hinge Pip framed and kept. The first trap on each floor shows itself, and later traps are easier to slip. The halls notice you more.',
        stat_modifiers: { 'trap_avoid_bonus' => 0.15, 'hinge_spot' => true, 'lust_mult' => 1.08, 'appearance' => 3 }
      },
      {
        name: "Fang's Carried Page",
        vendor: :alraune,
        unlock: :carried_page,
        hint: 'Finish The Blank Wing and buy 15 of Fang\'s sketches.',
        type: 'accessory',
        slot: 'trophy',
        cost: 220,
        rarity: 5,
        description: 'A page Fang refused to leave blank. A sketch shows one more room, and a descent does not void it while this page is worn.',
        stat_modifiers: { 'sketch_keep' => true, 'sketch_rooms' => 1, 'appearance' => 2 }
      },
      {
        name: "The Queen's Unanswered Petal",
        vendor: :alraune,
        unlock: :queen_petal,
        hint: 'Deliver the Queen\'s signed note, satisfy the Succubus Queen, and submit 40 times.',
        type: 'accessory',
        slot: 'head',
        cost: 240,
        rarity: 5,
        description: 'A petal the Queen never answered. Satisfying a foe comes easier and pays, and a successful satisfy steadies your defiance. Running is harder.',
        stat_modifiers: { 'satisfy_bonus' => 0.12, 'submit_lp_bonus' => 4, 'submission' => 2,
                          'satisfy_heal' => 6, 'flee_bonus' => -0.20, 'appearance' => 6 }
      },
      {
        name: "Nectar's Kept Pour",
        vendor: :alraune,
        unlock: :kept_pour,
        hint: 'Finish Lacta\'s Frame and be milked 25 times.',
        type: 'armor',
        slot: 'chest',
        cost: 230,
        rarity: 5,
        description: 'A pour Nectar kept back from the shrine. The shrine returns more defiance, a rest pays LP, and Milked Dry lasts a floor longer. Lust outside that care lands harder.',
        stat_modifiers: { 'kept_pour' => true, 'max_hp' => 8, 'appearance' => 4 }
      },
      {
        name: "The Dryad's Season Fruit",
        vendor: :alraune,
        unlock: :season_fruit,
        hint: 'Choose the grove ending and face the Verdant Dryad.',
        type: 'accessory',
        slot: 'trophy',
        cost: 240,
        rarity: 5,
        description: 'Fruit from the Dryad\'s season. On floors 16–20, plants land softer. Everything else lands harder.',
        stat_modifiers: { 'season_fruit' => true, 'appearance' => 3 }
      },
      {
        name: "The Lich's Corrected Page",
        vendor: :alraune,
        unlock: :corrected_page,
        hint: 'Satisfy the Lich Lord and acquire 15 different curses.',
        type: 'accessory',
        slot: 'accessory',
        cost: 250,
        rarity: 5,
        description: 'A page the Lich corrected and then lost. Curses find you less often. Victories pay less.',
        stat_modifiers: { 'curse_chance_mult' => 0.70, 'victory_lp_bonus' => -2, 'appearance' => 2 }
      },
      {
        name: "Alpha's Borrowed Scent",
        vendor: :alraune,
        unlock: :borrowed_scent,
        hint: 'Satisfy the Alpha Beast and flee 25 fights.',
        type: 'accessory',
        slot: 'trophy',
        cost: 230,
        rarity: 5,
        description: 'Scent borrowed from the Alpha\'s den. Beasts land softer, and a flee comes easier. Satisfying anything comes harder.',
        stat_modifiers: { 'flee_bonus' => 0.25, 'beast_lust_mult' => 0.80, 'satisfy_bonus' => -0.08, 'appearance' => 2 }
      },
      {
        name: "The First Altar's Warm Chip",
        vendor: :alraune,
        unlock: :warm_chip,
        hint: 'Hear who made the First Altar, draw Eros\'s attention, and face the First Altar Stone.',
        type: 'accessory',
        slot: 'trophy',
        cost: 240,
        rarity: 5,
        description: 'A chip still warm from the first altar. Attention rises faster. Shops charge more for the privilege.',
        stat_modifiers: { 'attention_bonus' => 2, 'shop_price_mult' => 1.10, 'appearance' => 3 }
      },
      {
        name: "Eros's Returned Thread",
        vendor: :alraune,
        unlock: :returned_thread,
        hint: 'Face Eros and finish 3 cycles.',
        type: 'accessory',
        slot: 'trophy',
        cost: 280,
        rarity: 5,
        description: 'A thread Eros let you carry back. Clearing a floor steadies you and pays. Lust lands a little harder for the honour.',
        stat_modifiers: { 'floor_clear_heal' => 6, 'floor_clear_lp' => 8, 'lust_mult' => 1.06, 'appearance' => 4 }
      }
    ].freeze

    module_function

    def templates
      ITEMS
    end

    def template_for(name)
      ITEMS.find { |item| item[:name] == name.to_s }
    end

    def for_vendor(vendor)
      ITEMS.select { |item| item[:vendor] == vendor.to_sym }
    end

    def wearing?(player, name)
      player&.equipped_legendary&.name.to_s == name.to_s
    end

    def boss_named?(player, key, name)
      Array(player.tracker_hash[key]).map { |entry| Engine::BossFights.canonical_name(entry) }.include?(name)
    end

    def unlocked?(player, spec)
      spec = template_for(spec) unless spec.is_a?(Hash)
      return false unless spec && player

      case spec[:unlock]
      when :saint
        player.tracker('saint_quest_done').positive?
      when :wedding
        defined?(Engine::Quests) && Engine::Quests.story_done?(player)
      when :vex_keep
        defined?(Engine::Residents) && Engine::Residents.vex_kept_dress?(player)
      when :sins
        defined?(Engine::SinQuest) && Engine::SinQuest.done?(player)
      when :open_book
        player.tracker('alraune_story_done').positive? && player.tracker('kneeling_clears').positive?
      when :framed_hinge
        player.tracker('pip_frame_done').positive? && player.tracker('traps_triggered') >= 100
      when :carried_page
        player.tracker('cartographer_frame_done').positive? && player.tracker('sketches_bought') >= 15
      when :queen_petal
        player.tracker('pip_note_delivered').positive? &&
          boss_named?(player, 'bosses_satisfied_names', 'Succubus Queen') &&
          player.tracker('submissions') >= 40
      when :kept_pour
        player.tracker('nectar_frame_done').positive? && player.tracker('nectar_milkings') >= 25
      when :season_fruit
        player.tracker_hash['alraune_ending'].to_s == 'grove' &&
          boss_named?(player, 'bosses_seen', 'Verdant Dryad')
      when :corrected_page
        boss_named?(player, 'bosses_satisfied_names', 'Lich Lord') &&
          player.progress_value(:curses_acquired) >= 15
      when :borrowed_scent
        boss_named?(player, 'bosses_satisfied_names', 'Alpha Beast') &&
          player.tracker('flees_succeeded') >= 25
      when :warm_chip
        player.tracker('lore_altar_told').positive? &&
          (player.tracker('eros_visits').positive? || player.tracker('eros_attention') >= 40) &&
          (boss_named?(player, 'relic_bosses_seen', 'First Altar Stone') ||
           boss_named?(player, 'bosses_seen', 'First Altar Stone'))
      when :returned_thread
        boss_named?(player, 'bosses_seen', 'Eros') &&
          player.tracker('cycles_completed') >= 3
      else
        false
      end
    end

    def visible?(player, spec)
      spec = template_for(spec) unless spec.is_a?(Hash)
      return false unless spec && player
      return true if unlocked?(player, spec)

      item = ::Equipment.first(name: spec[:name])
      item && player.owns_equipment?(item.id)
    end

    def price(player, spec)
      spec = template_for(spec) unless spec.is_a?(Hash)
      raw = [(spec[:cost].to_i * Engine::ThreatCalculator.price_multiplier(player)).round, 1].max
      if spec[:vendor].to_s == 'alraune' && defined?(Engine::Residents)
        raw = [(raw * Engine::Residents.counter_price_mult(player)).round, 1].max
      end
      raw = [(raw * shop_price_mult(player)).round, 1].max
      player.lp_price(raw)
    end

    def buy!(player, name)
      spec = template_for(name)
      return { ok: false, message: 'That piece is not for sale.' } unless spec
      if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
        return Engine::SaintQuest.shop_closed_result(player, spec[:vendor].to_s)
      end

      sync_to_db!
      item = ::Equipment.first(name: spec[:name])
      return { ok: false, message: 'That piece is not on the counter.' } unless item
      unless unlocked?(player, spec)
        return { ok: false, message: locked_line(spec) }
      end
      if player.owns_equipment?(item.id)
        return { ok: false, message: "You already own **#{item.name}**." }
      end

      cost = price(player, spec)
      unless player.spend_lp!(cost, already_priced: true)
        seller = seller_name(spec)
        return { ok: false, message: "#{seller} wants **#{cost} LP** for **#{item.name}**. You have #{player.lp}." }
      end

      grant = player.grant_equipment!(item)
      unless grant[:ok]
        player.refund_lp!(cost) if cost.positive?
        return grant
      end

      { ok: true,
        message: "#{sale_line(spec)} _(**#{cost} LP**.)_\n#{grant[:message]}" }
    end

    def locked_line(spec)
      spec = template_for(spec) unless spec.is_a?(Hash)
      return 'That piece is not for sale yet.' unless spec

      "Nerys only sells that after this: #{spec[:hint]}"
    end

    def seller_name(_spec)
      'Nerys'
    end

    def sale_line(spec)
      case spec[:name]
      when 'The Returned Needle'
        'Nerys sets **The Returned Needle** in your palm. It is warm, and it does not drip. "Syn came back with this," she says. "Wear what the water returned."'
      when 'Vow of the Second Wedding'
        'Nerys slides **Vow of the Second Wedding** across the roots. "Berry cried. Syn pretended not to. The shelf keeps the matching piece."'
      when 'Crown of the Seven Sins'
        'Nerys sets **Crown of the Seven Sins** on the roots and smiles. "She said you earned the pretty one. Wear it where the tower can see."'
      when "Listener's Mantle"
        'Nerys settles **Listener\'s Mantle** over your shoulders. The cloth listens, then holds. "Vex kept the Original," she says. "This lesser sister is yours to buy."'
      else
        "Nerys sets **#{spec[:name]}** in your hands. \"Earned,\" she says. \"Wear only one of these at a time.\""
      end
    end

    def lust_taken_mult(player, monster_type)
      mult = 1.0
      mult *= 1.10 if kept_pour?(player)
      if wearing?(player, "The Dryad's Season Fruit")
        floor = player.current_floor.to_i
        plant = monster_type.to_s == 'plant'
        mult *= if plant && floor.between?(16, 20)
                  0.70
                elsif plant
                  1.0
                else
                  1.08
                end
      end
      mult
    end

    def kept_pour?(player)
      wearing?(player, "Nectar's Kept Pour")
    end

    def scale_lust(player, amount)
      scaled = amount.to_i
      scaled = (scaled * 1.10).round if kept_pour?(player)
      [scaled, 0].max
    end

    def shrine_heal_bonus(player)
      kept_pour?(player) ? 10 : 0
    end

    def shrine_floors_bonus(player)
      kept_pour?(player) ? 1 : 0
    end

    def rest_bonus(player)
      bonus = 0
      bonus += 10 if kept_pour?(player)
      if wearing?(player, "The Dryad's Season Fruit") && player.current_floor.to_i.between?(16, 20)
        bonus += 6
      end
      bonus
    end

    def attention_bonus(player)
      player.equipment_effect_sum('attention_bonus').round
    end

    def shop_price_mult(player)
      mult = player.equipment_effect_product('shop_price_mult')
      mult.positive? ? mult : 1.0
    end

    def curse_chance_mult(player)
      mult = player.equipment_effect_product('curse_chance_mult')
      mult.positive? ? mult : 1.0
    end

    def note_floor_clear!(player, log = nil)
      heal = player.equipment_effect_sum('floor_clear_heal').round
      lp = player.equipment_effect_sum('floor_clear_lp').round
      return if heal <= 0 && lp <= 0

      gained = player.heal_defiance!(heal) if heal.positive?
      player.gain_lp!(lp) if lp.positive?
      return unless log

      bits = []
      bits << "+#{gained} defiance" if gained.to_i.positive?
      bits << "+#{lp} LP" if lp.positive?
      log << "_The returned thread answers the stair: #{bits.join(', ')}._" if bits.any?
    end

    def note_satisfy!(player, log = nil)
      heal = player.equipment_effect_sum('satisfy_heal').round
      return unless heal.positive?

      gained = player.heal_defiance!(heal)
      log << "_The unanswered petal steadies you: +#{gained} defiance._" if log && gained.positive?
    end

    def mantle_listen?(player)
      wearing?(player, "Listener's Mantle")
    end

    def sketch_room_bonus(player)
      wearing?(player, "Fang's Carried Page") ? 1 : 0
    end

    def keeps_sketch?(player)
      wearing?(player, "Fang's Carried Page")
    end

    def spots_first_trap?(player)
      wearing?(player, "Pip's Framed Hinge") && player.tracker_hash['hinge_spotted_floor'].to_s != floor_stamp(player)
    end

    def mark_hinge_spot!(player)
      player.set_tracker!('hinge_spotted_floor', floor_stamp(player))
    end

    def floor_stamp(player)
      "#{player.current_cycle}:#{player.current_floor}"
    end

    def sync_to_db!
      ITEMS.each do |tpl|
        item = ::Equipment.find_or_create(name: tpl[:name]) do |record|
          apply_template!(record, tpl)
        end
        apply_template!(item, tpl)
        item.save_changes
      end
    end

    def apply_template!(record, tpl)
      record.type = tpl[:type]
      record.slot = tpl[:slot]
      record.description = tpl[:description]
      record.stat_modifiers = tpl[:stat_modifiers] || {}
      record.cost = tpl[:cost] || 0
      record.rarity = tpl[:rarity] || 5
      record.cursed = false
      record.violation_type = nil
      record.removal_cost = 0
    end
  end
end
