# Commands

Slash commands and the `e,` prefix (`E,` also works) share the same handlers.

Buttons belong to whoever opened the panel. Pressing a button **edits** that message; typing a command sends a **new** one.

## Getting started

| Slash | Prefix | What it does |
| --- | --- | --- |
| `/help` | `e,help` · `e,h` | Command list, tutorial, support link |
| `/create` · `/start` | `e,create` · `e,start` | Create your delver |
| `/status` | `e,status` · `e,s` | Sheet, Threat, burdens, bonuses, conditions, seasonal treats |
| `/name` | `e,name [name]` | Set or change your name |
| `/restart` | `e,restart` | New delver body; keep titles, achievements, progress |

## Explore & combat

| Slash | Prefix | What it does |
| --- | --- | --- |
| `/explore` | `e,explore` · `e,e` | Next room |
| `/fight` · `/flee` · `/submit` | `e,fight` · `e,f` · `e,flee` · `e,submit` · `e,sub` | Combat |
| `/rest` | `e,rest` · `e,r` | Clear lust, full Defiance, then 5 explored rooms before the next rest |
| `/levelup` | `e,levelup` · `e,lu [stat\|level]` | Spend LP on STR, AGI, RES, or a level |

## Curses

| Slash | Prefix | What it does |
| --- | --- | --- |
| `/curses` | `e,curses` · `e,cur` | Syn’s ledger |
| `/removecurse` | `e,removecurse` · `e,rc [N]` | Remove a curse (**75 LP**) |
| `/suppresscurse` | `e,suppresscurse` · `e,suppress` · `e,sc [N]` | Silence until defeat (**120 LP**) |
| `/curses` → **Suppress ALL** | — | Smother every awake curse at once (**120 LP** each) |
| `/curses` → **Unsuppress** | — | Wake one smothered curse now (**40 LP**) |

## Gear & shops

| Slash | Prefix | What it does |
| --- | --- | --- |
| `/shop` | `e,shop` · `e,sh [category]` | Shop hub. Counters stay shut while Syn is gone in the hidden Drowned Sin story |
| `/buy` · `/sell` | `e,buy` · `e,sell` | Buy or sell by name |
| `/equipment` | `e,equipment` · `e,bag` · `e,inv` | Gear, trophy, paged inventory with Equip and Unequip, saved outfits, and Mail with Claim and Claim all |
| `/equip` · `/unequip` | `e,equip` · `e,eq` · `e,unequip` | Wear or remove gear. One trophy at a time, and one legendary at a time |
| `/remove` | `e,remove [item]` | Tear off living gear |
| `/cursedshop` | `e,cursedshop` · `e,cs` | Covar — reclaim living gear. His **Quests** tab holds his errands |
| `/parlour` | `e,parlour` · `e,par` | Syn’s marks. **Marks** lists designs and effects, five to a page, with Return to the bench. Her **Quests** tab holds her errands. While she is gone, marks cannot be added or removed, and the bench does not speak as her |
| `/quests` | `e,quests` · `e,q` | Berry’s quest board |
| `/residents` | `e,residents` · `e,res` | Vex, Pip, Sister Nectar, Pale Cartographer, Nerys. Each has a **Quests** tab |

## Progress

| Slash | Prefix | What it does |
| --- | --- | --- |
| `/profile` | `e,profile` · `e,me [name]` | Your profile (menu: titles, badges, collections, and the rest), or look someone up. The card shows the 7 rarest badges; Badges lists them all |
| `/titles` · `/title` | `e,titles` · `e,title` | View and wear titles |
| `/achievements` | `e,achievements` · `e,ach` | Achievements by category |
| `/transformation` | `e,transformation` · `e,hybrid` · `e,form` | Hybrids. One form at a time. Changing form drops the old bond |
| `/leaderboard` | `e,leaderboard` · `e,lb [week\|all] [stat]` | All-time or weekly boards. Unnamed delvers stay hidden. All-time also hides the developer and the owner. The weekly board shows the owner |
| `/codex` | `e,codex` · `e,journal` | Lore fragments, the event index, and the legendary catalogue |

## Content options

| Slash | Prefix | What it does |
| --- | --- | --- |
| `/options` | `e,options` · `e,opt` | Theme toggles and Hard Mode |
| — | `e,hardmode [on\|off]` | Toggle Hard Mode on floor 1 after a cleared cycle |
| `/fetish_options` | `e,fetish_options [option] [on/off]` | Toggle one theme |
| — | `e,sluttify [on/off]` | Every theme at once (prefix only) |
