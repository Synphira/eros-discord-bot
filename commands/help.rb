# frozen_string_literal: true

module Commands
  module Help
    extend Discordrb::EventContainer
    extend Discordrb::Commands::CommandContainer

    COLOUR = 0x6b5b95
    SUPPORT_URL = Engine::SupportBonuses::INVITE_URL

    # [slash, prefix, description]; slash nil = prefix only.
    PAGES = {
      'start' => {
        label: 'Getting Started', emoji: '🗝️', blurb: 'Create, view and restart your delver',
        commands: [
          ['/create · /start', 'e,create · e,start', 'Create your delver: body type, submission stance and name'],
          ['/status', 'e,status · e,s', 'Character sheet: stats, deepest floor, Threat — and cycle burdens at a cycle\'s start'],
          ['/name', 'e,name [name]', 'Set or change your character name'],
          ['/restart', 'e,restart', 'New delver and body type; titles, achievements and progress are kept'],
          ['/help', 'e,help · e,h', 'This menu']
        ]
      },
      'explore' => {
        label: 'Exploring & Combat', emoji: '⚔️', blurb: 'Explore, fight, rest and level up',
        commands: [
          ['/explore', 'e,explore · e,e', 'Enter the next room: monster, trap, chest, event or stairs'],
          ['/fight · /flee · /submit', 'e,fight · e,f · e,flee · e,submit · e,sub', 'Combat actions (also buttons)'],
          ['/rest', 'e,rest · e,r', 'Clear all lust and fully restore defiance, then 5 explored rooms before the next rest'],
          ['/levelup', 'e,levelup · e,lu [stat|level]', 'Spend LP on STR, AGI, RES or a whole level']
        ]
      },
      'curses' => {
        label: 'Curses', emoji: '🩸', blurb: 'View, remove, suppress and unsuppress curses',
        commands: [
          ['/curses', 'e,curses · e,cur', "Syn's curse ledger, five blessings a page. Suppress ALL when more than one is awake"],
          ['/removecurse', 'e,removecurse · e,rc [N]', 'Remove a curse for 75 LP'],
          ['/suppresscurse', 'e,suppresscurse · e,suppress · e,sc [N]', 'Silence a curse for 120 LP until your next defeat']
        ]
      },
      'gear' => {
        label: 'Gear & Shops', emoji: '🛍️', blurb: 'Shop, equipment, living gear and the parlour',
        commands: [
          ['/shop', 'e,shop · e,sh [category]', 'Open the Shops menu, or jump to an aisle'],
          ['/buy · /sell', 'e,buy [item] · e,sell [item]', 'Buy a shop item or sell normal gear by name'],
          ['/equipment', 'e,equipment · e,bag · e,inv', 'Gear, trophy, inventory, and mail'],
          ['/equip · /unequip', 'e,equip · e,eq [item] · e,unequip [item]', 'Wear or take off gear'],
          ['/remove', 'e,remove [item]', 'Tear off living gear for LP'],
          ['/cursedshop', 'e,cursedshop · e,cs [weapon|armor|accessory]', "Covar's living gear. The counter holds the rest"],
          ['/parlour', 'e,parlour · e,par', "Syn's tattoos and piercings"],
          ['/quests', 'e,quests · e,q', "Berry's quest board"]
        ]
      },
      'progress' => {
        label: 'Progress', emoji: '🏆', blurb: 'Profile, titles, achievements, hybrids, leaderboard',
        commands: [
          ['/profile', 'e,profile · e,me [name]', 'Your profile menu — titles, badges, collections, and the rest — or look up another delver. The card shows the 7 rarest badges'],
          ['/titles · /title', 'e,titles · e,title [name|auto]', 'View and wear earned titles'],
          ['/achievements', 'e,achievements · e,ach [category]', 'Achievements by category'],
          ['/transformation', 'e,transformation · e,hybrid · e,form [name|clear]', 'Hybrid forms. One form at a time. Changing form drops the old bond'],
          ['/leaderboard', 'e,leaderboard · e,lb [week|all] [stat]', 'All-time or weekly boards. Weekly ranks depth, cycles, kills, bosses, submits, LP, and admirers'],
          ['/codex', 'e,codex · e,journal', "Your delver's journal: lore fragments, the event index, and the legendary catalogue"]
        ]
      },
      'options' => {
        label: 'Content Options', emoji: '🎚️', blurb: 'Choose which themes the tower shows you',
        commands: [
          ['/options', 'e,options · e,opt', 'Content toggles (body sizes come from Potions in /shop). Hard Mode after a cleared cycle, floor 1'],
          ['/fetish_options', 'e,fetish_options [option] [on/off]', 'Toggle one theme (no arguments lists them all)'],
          [nil, 'e,hardmode [on/off]', 'Toggle Hard Mode on floor 1 after a cleared cycle'],
          [nil, 'e,sluttify [on/off]', 'Turn every theme on or off at once']
        ]
      }
    }.freeze

    TUTORIAL = <<~TEXT.strip
      **1. Create a delver.** Use `/create`, pick a body type and how willing you are to submit, then name yourself.
      **2. Explore.** `/explore` opens the next room: a monster, a trap, a treasure chest, an event, or the stairs down.
      **3. Fight, flee or submit.** Beating a monster earns **Lust Points (LP)**. Fleeing depends on Agility. Submitting can satisfy it for LP, but your lust rises.
      **4. Watch your Defiance.** Lust builds with every hit. At 0 Defiance you are **broken**: back to floor 1, with a new curse.
      **5. Spend your LP.** `/levelup`, `/shop`, `/parlour`, and Berry's `/quests`.
      **6. Rest.** `/rest` clears lust and restores Defiance. Then explore 5 rooms before the next rest.
      **7. Make it yours.** Turn themes on or off any time in `/options`.

      Curses, cycles, and burdens have their own pages below. Those pages keep the full rules.
    TEXT

    TUTORIAL_PAGES = {
      'tutorial_curses' => <<~TEXT.strip,
        **Curses find you anyway.** Cumming in combat, satisfying a monster, and even winning a fight can all earn you a curse — and every curse feeds your **Threat**, making the tower's monsters stronger and hornier. Deeper cycles brand you more often. Manage them with `/curses`, `/removecurse` and `/suppresscurse`. Humans leave no curse. Beating one pays more LP; losing to one takes LP with the run.
      TEXT
      'tutorial_cycles' => <<~TEXT.strip,
        **Go deeper.** A boss waits every 5 floors, and Eros, Goddess of Lust, waits on floor 35. Clear the tower to start a harder cycle with bigger rewards.

        **Cycles.** Beating the tower sends you back to floor 1 on a new **cycle** — you keep your delver, gear, titles and progress, and collect a clear bonus in LP. Each cycle, monsters and bosses hit harder (their strength compounds by about ×1.3 per cycle) and LP rewards grow faster (about ×1.5 per cycle), and the tower brands you with curses more readily. Cycles are the long game: climb, clear, climb again.
      TEXT
      'tutorial_burdens' => <<~TEXT.strip
        **Burdens.** At the start of a cycle — **floor 1** — take or shed up to **3 burdens** in `/status` (+25% LP each). Once you leave floor 1, those three stay locked until you clear. **Rerolls** (paid shuffle into a different torment — never an oath) and **Oaths** (up to 2 extra torments at +10% LP each) work on any floor; reroll price climbs mid-climb and resets on floor 1. The ten: **Hungry Tower**, **Glass Defiance**, **Slow Feet**, **Tempting Dark**, **Branded Start**, **Thin Skin**, **Open Knees**, **Soft Will**, **Clumsy Grip**, **Shallow Rest**.
      TEXT
    }.freeze

    module_function

    def command_lines(page)
      PAGES.fetch(page)[:commands].map do |slash, prefix, desc|
        head = slash ? "**#{slash}** · `#{prefix}`" : "`#{prefix}` _(prefix only)_"
        "#{head}\n#{desc}"
      end.join("\n\n")
    end

    def now_lines(player)
      return ['Create a delver with `/create`.'] unless player
      return ['You are in combat. Fight, Flee, or Submit.'] if Eros.encounter_for(player)
      return ['A scene still has you. Finish it before exploring.'] if player.active_event?
      return ['Camp is open on floor 1. Talk, shop, or begin the climb.'] if Engine::TowerLife.camp?(player)

      lines = ['Explore the next room.', 'Rest if lust or defiance needs it.', 'Check status, shop, or curses.']
      lines << 'Burdens can still be changed on floor 1.' if player.current_floor.to_i == 1
      lines << 'Shops are shut while Syn is gone.' if defined?(Engine::SaintQuest) && Engine::SaintQuest.shop_closed?(player)
      lines
    end

    def run(event, page: 'start', ephemeral: false)
      return if ErosHelpers.guard_channel!(event)

      owner = event.user.id
      ErosUI.reply_v2(event, colour: COLOUR, ephemeral: ephemeral) do |c|
        if page == 'now'
          player = Player[event.user.id]
          c.text_display(content: "## Right now\n#{now_lines(player).join("\n")}")
        elsif page == 'tutorial'
          c.text_display(content: "## How to Play\n#{TUTORIAL}")
          c.row do |row|
            row.button(label: 'Curses', style: :secondary, custom_id: "eros:help:tutorial:curses:#{owner}")
            row.button(label: 'Cycles', style: :secondary, custom_id: "eros:help:tutorial:cycles:#{owner}")
            row.button(label: 'Burdens', style: :secondary, custom_id: "eros:help:tutorial:burdens:#{owner}")
          end
        elsif TUTORIAL_PAGES.key?(page)
          title = page.delete_prefix('tutorial_').capitalize
          c.text_display(content: "## How to Play — #{title}\n#{TUTORIAL_PAGES.fetch(page)}")
          c.row do |row|
            row.button(label: '◀ How to Play', style: :primary, custom_id: "eros:help:tutorial:#{owner}")
          end
        else
          spec = PAGES.fetch(page)
          c.text_display(content: "## #{spec[:emoji]} #{spec[:label]}")
          c.text_display(content: command_lines(page))
        end
        c.separator(divider: true, spacing: :small)
        c.row do |row|
          row.string_select(custom_id: "eros:help:page:#{owner}", placeholder: 'Browse commands…',
                            min_values: 1, max_values: 1) do |menu|
            PAGES.each do |key, spec|
              menu.option(label: spec[:label], value: key, description: spec[:blurb],
                          emoji: { name: spec[:emoji] }, default: key == page)
            end
          end
        end
        c.row do |row|
          row.button(label: 'Right now', style: :success, custom_id: "eros:help:now:#{owner}",
                     disabled: page == 'now')
          row.button(label: 'Tutorial', style: :primary, emoji: { name: '📖' }, custom_id: "eros:help:tutorial:#{owner}",
                     disabled: page == 'tutorial')
          row.button(label: 'Support', style: :link, emoji: { name: '💬' }, url: SUPPORT_URL)
        end
        c.text_display(content: '-# Every slash command also works with the `e,` prefix, like `e,explore` or `e,e`. Short names such as `e,bag` and `e,lb` are listed beside the full command.')
      end
    end

    # Someone else's panel: give them their own private copy instead of changing it.
    def show_from_component(event, page)
      own = ErosHelpers.button_owner_id(event.custom_id) == event.user.id
      run(event, page: page, ephemeral: !own)
    end

    string_select(custom_id: /^eros:help:page:\d+$/) do |event|
      page = Array(event.values).first.to_s
      Commands::Help.show_from_component(event, PAGES.key?(page) ? page : 'start')
    end

    button(custom_id: /^eros:help:tutorial:\d+$/) do |event|
      Commands::Help.show_from_component(event, 'tutorial')
    end

    button(custom_id: /^eros:help:tutorial:(curses|cycles|burdens):\d+$/) do |event|
      page = event.custom_id[/\Aeros:help:tutorial:(curses|cycles|burdens):\d+\z/, 1]
      Commands::Help.show_from_component(event, "tutorial_#{page}")
    end

    button(custom_id: /^eros:help:now:\d+$/) do |event|
      Commands::Help.show_from_component(event, 'now')
    end

    application_command(:help) { |event| Commands::Help.run(event) }

    command(:help, aliases: [:h], description: 'Commands, tutorial and support') do |event|
      Commands::Help.run(event)
      nil
    end
  end
end
