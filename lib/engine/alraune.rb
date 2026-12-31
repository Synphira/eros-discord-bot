# frozen_string_literal: true

module Engine
  # Nerys is an Alraune who practices as a witch. She keeps a costly
  # counter of lust magic. Spell books do not cut a monster down. Each
  # cast stacks a willingness to be satisfied. Vestments lean the same
  # road: softer lust, easier kneels, and a better purse when you submit.
  # Legendaries are sold here too, once the story that earned each piece
  # is finished.
  module Alraune
    ID = 'alraune'
    NAME = 'Nerys'
    TITLE = 'Alraune Witch'
    PAGE_SIZE = 6

    STOCK = [
      { name: 'Primer of Soft Hunger', type: 'weapon', slot: 'weapon', cost: 180, rarity: 3,
        description: 'A slim spell book. Each cast leaves the foe a little more willing to be satisfied, and deals no wound.',
        stat_modifiers: { 'spell_stack' => 0.06, 'spell_cap' => 0.30, 'appearance' => 2 } },
      { name: 'Codex of Open Knees', type: 'weapon', slot: 'weapon', cost: 240, rarity: 4,
        description: 'A heavier book of kneeling rites. The stacks climb higher, and the rite itself makes a satisfy easier.',
        stat_modifiers: { 'spell_stack' => 0.08, 'spell_cap' => 0.42, 'satisfy_bonus' => 0.03, 'appearance' => 3 } },
      { name: 'Grimoire of Willing Ruin', type: 'weapon', slot: 'weapon', cost: 320, rarity: 4,
        description: 'Her proudest book. A cast does not break a body. It ruins the will to keep standing, and submitting pays.',
        stat_modifiers: { 'spell_stack' => 0.10, 'spell_cap' => 0.55, 'satisfy_bonus' => 0.05, 'submit_lp_bonus' => 1,
                          'appearance' => 4 } },
      { name: 'Briar Circlet', type: 'armor', slot: 'head', cost: 200, rarity: 3,
        description: 'A circlet of living briar. Touches that reach your thoughts land softer.',
        stat_modifiers: { 'lust_resist' => 3, 'lust_mult' => 0.92, 'appearance' => 4 } },
      { name: 'Open Ritual Robe', type: 'armor', slot: 'chest', cost: 260, rarity: 4,
        description: 'A slutty caster robe, open where a modest witch would close it. Lust lands softer, and a kneel pays.',
        stat_modifiers: { 'satisfy_bonus' => 0.06, 'submit_lp_bonus' => 2, 'lust_mult' => 0.94, 'appearance' => 8 } },
      { name: 'Spell-silk Hose', type: 'armor', slot: 'legs', cost: 190, rarity: 3,
        description: 'Sheer hose inked with small wards. A grab is easier to slip, and the touch that lands hurts less.',
        stat_modifiers: { 'lust_resist' => 2, 'dodge_bonus' => 0.04, 'appearance' => 5 } },
      { name: 'Barefoot Casting Sandals', type: 'armor', slot: 'feet', cost: 170, rarity: 3,
        description: 'Sandals that leave the soles bare to the tower stone. The halls pay, and so does a submit.',
        stat_modifiers: { 'submit_lp_bonus' => 2, 'explore_lp' => 1, 'appearance' => 4 } },
      { name: 'Familiar Bell Collar', type: 'accessory', slot: 'accessory', cost: 210, rarity: 4,
        description: 'A collar for a witch who likes being led. Monsters hear the bell and grow easier to satisfy.',
        stat_modifiers: { 'satisfy_bonus' => 0.05, 'submission' => 1, 'appearance' => 5 } },
      { name: 'Lustward Focus', type: 'accessory', slot: 'accessory', cost: 230, rarity: 4,
        description: 'A warm crystal worn against the skin. It drinks the edge off lust before the lust can drink you.',
        stat_modifiers: { 'lust_mult' => 0.88, 'lust_resist' => 2, 'appearance' => 3 } }
    ].freeze

    module_function

    def stock(tab = 'spells')
      case tab.to_s
      when 'vestments'
        STOCK.reject { |item| item[:slot] == 'weapon' }
      when 'legendaries'
        []
      else
        STOCK.select { |item| item[:slot] == 'weapon' }
      end
    end

    def template_for(name)
      STOCK.find { |item| item[:name] == name.to_s }
    end

    def price(player, spec)
      spec = template_for(spec) unless spec.is_a?(Hash)
      raw = [(spec[:cost].to_i * Engine::ThreatCalculator.price_multiplier(player)).round, 1].max
      raw = [(raw * Engine::Residents.counter_price_mult(player)).round, 1].max if defined?(Engine::Residents)
      raw = [(raw * Engine::Legendaries.shop_price_mult(player)).round, 1].max if defined?(Engine::Legendaries)
      player.lp_price(raw)
    end

    def sync_to_db!
      STOCK.each do |tpl|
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
      record.rarity = tpl[:rarity] || 3
      record.cursed = false
      record.violation_type = nil
      record.removal_cost = 0
    end

    def buy!(player, name)
      if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
        return Engine::SaintQuest.shop_closed_result(player, ID)
      end

      spec = template_for(name)
      return { ok: false, message: 'That piece is not on her counter.' } unless spec

      sync_to_db!
      item = ::Equipment.first(name: spec[:name])
      return { ok: false, message: 'That piece is not on the counter.' } unless item
      return { ok: false, message: "You already own **#{item.name}**." } if player.owns_equipment?(item.id)

      cost = price(player, spec)
      unless player.spend_lp!(cost, already_priced: true)
        return { ok: false, message: "#{NAME} wants **#{cost} LP** for **#{item.name}**. You have #{player.lp}." }
      end

      grant = player.grant_equipment!(item)
      unless grant[:ok]
        player.refund_lp!(cost) if cost.positive?
        return grant
      end

      { ok: true,
        message: "She slides **#{item.name}** across the roots. \"Pay the tower's price, then wear what you bought.\" " \
                 "_(**#{cost} LP**.)_\n#{grant[:message]}" }
    end

    def spellbook_for(player)
      weapon = player.equipment_for_slot('weapon')
      return nil unless weapon

      mods = player.gear_effects_for(weapon)
      return nil unless mods['spell_stack'].to_f.positive?

      mods
    end
  end
end
