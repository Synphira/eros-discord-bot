# frozen_string_literal: true

module Engine
  # Quest-tied legendary pieces. Nerys, the Alraune witch, sells them from
  # her legendary tab, and only after the story that earns each piece.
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
        description: 'A lesser sister of the Original, cut for the delver who let Vex keep her dress. It listens, and it holds.',
        stat_modifiers: { 'resistance' => 4, 'lust_mult' => 0.88, 'max_hp' => 12, 'appearance' => 5 }
      },
      {
        name: "Throne's Mercy",
        vendor: :eros,
        unlock: :aurelle_eros,
        hint: 'Eros gives this blade to the delver who protected her from Aurelle.',
        type: 'weapon',
        slot: 'weapon',
        cost: 0,
        rarity: 5,
        description: 'A blade Eros puts in the hand of the delver who stood with her. It is warm, and it remembers the angel it turned aside.',
        stat_modifiers: { 'strength' => 5, 'agility' => 3, 'damage' => 2, 'crit_chance' => 0.06 }
      },
      {
        name: 'Angel Feather',
        vendor: :alraune,
        unlock: :aurelle_angel,
        hint: 'Buy it from Nerys after Aurelle is taken by Eros.',
        type: 'accessory',
        slot: 'trophy',
        cost: 260,
        rarity: 5,
        description: 'One feather Eros did not swallow. It hits harder the cleaner you are.',
        stat_modifiers: { 'strength' => 1, 'agility' => 1, 'resistance' => 1, 'max_hp' => 6 }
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
      when :aurelle_eros
        defined?(Engine::Aurelle) && Engine::Aurelle.path(player) == 'eros'
      when :aurelle_angel
        defined?(Engine::Aurelle) && Engine::Aurelle.feather_unlocked?(player)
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
      case spec[:unlock]
      when :saint
        'Nerys only sells that needle after the hidden Saint story is finished.'
      when :wedding
        'Nerys only sells that vow after Syn\'s second wedding.'
      when :vex_keep
        'Nerys only sells that mantle after Madame Vex keeps the Original.'
      when :sins
        'Nerys only sells that crown after you beat Lust on the seven-sin climb.'
      when :aurelle_angel
        'Nerys only sells that feather after Aurelle is taken by Eros.'
      else
        'That piece is not for sale yet.'
      end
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
      when 'Angel Feather'
        'Nerys lays **Angel Feather** on the roots. It is lighter than it looks. "Eros took the angel," Nerys says. "She did not swallow this one. Wear it while you are still clean. It likes that."'
      when "Listener's Mantle"
        'Nerys settles **Listener\'s Mantle** over your shoulders. The cloth listens, then holds. "Vex kept the Original," she says. "This lesser sister is yours to buy."'
      else
        "You buy **#{spec[:name]}**."
      end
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
