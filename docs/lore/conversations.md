# Conversations — Reveal & Ask-abouts

Status: living design document. Split from the former monolithic `docs/lore.md` on 2026-10-23. See `README.md` for the full index.

## The Temple Reveal

Players should not initially be told that the dungeon is a temple.

### Syn and Berry's language rule

Syn and Berry must never call the place a **dungeon**.

Before the temple reveal, they should keep its nature vague and use indirect language such as:

- "the tower"
- "this place"
- "these halls"
- "the floors"
- "up here" or "down there," where appropriate

They should not accidentally confirm that it is a temple before the reveal.

After the truth is revealed, Syn and Berry can openly call it **the temple**.

This restriction applies specifically to Syn and Berry. General narration, system text, other characters, and player-facing labels may continue to use words such as dungeon, ruins, or tower unless a later lore pass decides otherwise.

### Reveal timing

The reveal happens **after the first return**. A delver who reaches floor 35 is sent around by Eros herself — and on the second climb, the pretence ends: she has met the goddess, been handed back, and now knows there is no exit, only the loop. From the second cycle onward, the clergy stop pretending with this delver.

**Syn delivers it**, confirming what the delver has already half-guessed — she is proud of the work, and tired of euphemisms with someone who has seen the throne. The reveal is therefore personal rather than proclaimed: one delver at a time, at the moment they have earned the truth by surviving it. Before that moment, the language rule above holds absolutely. After it, Syn and Berry may call the place the temple to that delver.

## Talk UI (shipped)

**Talk** opens a **category chooser** (General / Clergy / Residents / Temple), then a **topic dropdown** for that subject. Temple = altars, cycles, marks, systems — not “talking to Eros.” Per-person menus only show categories that have at least one topic for that speaker.

**Entry points:** quest board, parlour, cursed shop (Covar), residents visit, codex/curses where wired. **Clergy Talk is victory-screen only** (defeat *or* satisfy a domain lord / Eros) — no persistent clergy hub after you leave that screen.

**Residents** use the same Talk shell (topics live in Conversations; service/story buttons stay on the visit panel).

## Ask About the Bosses

**Talk to Berry** and **Talk to Syn** open the category Talk shell for each fairy. Defeating or satisfying a boss unlocks that boss under **Clergy** with both of them. Topics also unlock from experience (monsters, traps, curses, marks, forms, altars, cycles) and from meeting residents / finishing their beats.

The same boss should produce different conversations depending on who is asked:

- **Berry** gives the domestic, emotional, and relationship-focused view. She is open about jealousy, affection, discomfort, and devotion.
- **Syn** gives more of the temple's history and explains how the boss contributed to building it, while also revealing her own flirtatious history and professional relationships.

The Alpha Beast is the exception to their disagreement: both Syn and Berry adore him and regard him as a very good boy.

The unlock is based on the bosses the player has defeated or satisfied (the `bosses_seen` record). Either path opens the topic — but **satisfying a boss unlocks extra**: Syn and Berry both have additional things to say about a delver who pleased a lord rather than merely beating them, and satisfying is always the version they ask about first. Conversations can be repeated freely, and the fairies remember previous conversations (see Repeats, Memory & Cycles, below). General topics also unlock from experience — first monster defeated, first trap, first curse, first mark, first hybrid form, first altar offering, first completed cycle.

### After the Reveal

Once a delver has been returned from floor 35 and Syn has confirmed the truth (second cycle onward), boss conversations gain **full revealed variants** — second versions of the topics, not extra lines:

- **Syn speaks as a builder.** The euphemisms end. She can call it the temple, name what each boss contributed, tell founding history, and discuss the clergy as clergy. Her revealed variants are where the temple's real history lives.
- **Berry stays Berry.** She may say "temple" now, and she stops pretending not to know — but she does not become a lore source. Her revealed variants stay domestic: the same wife-and-shopkeeper gossip, finally allowed its proper nouns. Marriage still wins the room over ministry.

### Repeats, Memory & Cycles

The fairies **remember being asked**. A topic's first answer is the full one; asking again gets a shorter, familiar version — a summary with the warmth (or the barb) left in, and occasionally an acknowledgment that this delver has asked before. Nobody delivers the same speech twice at someone they recognise.

Depth also grows with cycles as a **soft continuum** — warmth and sharpness accumulate — with **named rungs** writers can aim at (not hard content walls except where noted).

#### Cycle-depth ladder

**Hard locks (stack):**
- **Reveal** after first return from 35; clergy drop pretence from **cycle 2** for that delver — unchanged.
- **Soft favourite** is **quest-gated** (second wedding), not cycle-gated. High cycles may warm adjacent lines; they do not grant guest-family status.

**What deepens:** dialogue; clergy recognition (names, preferences); rumour density; **minor mechanical colour** notes only (greeting variants, cheaper ribbing, recognition flags) — not balance specs.

**Syn launch/battery hints:** post-reveal **crumbs** allowed; clearer hints at **cycle 5+** *or* soft favourite; **never** spell soft apocalypse.

**Recognition is per-character:** Berry warms fastest; Broodmother reads “brood” early; Lich stays cold-data longest; others sit between.

| Rung | Unlocks / colour | Never unlocks |
|------|------------------|---------------|
| **Cycle 1** | Customer energy; pre-reveal euphemisms; first impressions | Temple word from fairies; launch talk; soft favourite |
| **Cycle 2** | Reveal delivered; temple diction; clergy drop pretence; returnee nods start (if Eros met) | Soft favourite; apocalypse; Pip origin |
| **Cycle 5** | Regular warmth; denser gossip; Syn battery/launch **hints** OK; clergy know preferences | Soft favourite (unless quest done); outside detail |
| **Cycle 10** | Deep regular; rumour density high; almost family-adjacent tone from some clergy (still ≠ soft favourite) | Resident ending; sealed lore; soft apocalypse lecture |

**Syn sample line per rung:**
1. *“Cute first climb. Don’t tell me you’ve figured anything out yet.”*
2. *“Welcome back. It’s a temple. I built it. She’s real. Keep climbing.”*
3. *“Fifth loop and you’re still pretty. The place runs better with repeat sinners — ask me about the battery sometime.”*
4. *“Ten. You’re furniture with a pulse. Favourite regular energy — not wife energy. Berry already clarified.”*

### After meeting Eros — expansion plan

Once a delver has met Eros (and Syn has confirmed the temple), conversations grow in three directions over time:

1. **Eros** and **the cycles** as plain topics — Syn may **hint** at the launch/battery; she never spells out soft apocalypse. Berry stays domestic about the goddess.
2. **Residents** as Ask-about topics — **implementation priority #1** when expanding the menu (checklist below).
3. Boss talk gains **“she sent you back”** colour: fairy addenda *and* victory-screen nods from lords — see **Victory / satisfy voice bible** in `clergy.md` (satisfy + returnee; returnee = met Eros **or** 3rd+ visit to that lord).

Menu organisation is **categories** (General / Clergy / Residents / Temple).

### Residents Ask-abouts — checklist

- **Shipped:** individual short topics for Vex, Pip, Nectar, Fang, Covar, Nerys (meet / tear-free unlocks) + deeper follow-ups after story / milestones / sketch regulars; **strange rooms** omnibus under Temple.
- **Shipped later:** Lacta topics; relic gossip after a relic is seen; named pack and named living minds; story extras after the later resident arcs; reveal "who made this" and cycle-5 crumbs; Berry's festival-stall flashback.
- **Cameos:** after a wandering delver's floor story, that person can randomly turn up when you visit a shop or resident. Lillia and Elara stay object echoes at the parlour.
- **Still later:** full deep-script for every rumour line.
- **Nerys:** Alraune is the species, witch is the trade. Dryad's daughter. Syn and Berry call her niece; Syn is closer than that. Not clergy, not floor 20.
- **Reveal variants:** yes — post-temple-reveal diction on fairy topics.
- **Extras:** story-path hooks (restored Vex, Queen’s note for Pip, etc.), not boss-satisfy logic.

**Syn’s angles:** Vex = Original pride/guilt · Pip = trap-fangirl cute · Nectar = pope-energy awkward · Fang = tease floor secrets (hint the Covar orbit — never say crush) · Covar = little brother · Lacta = Nectar’s spare · Nerys = niece in public, closer in private.

**Berry’s angles:** Vex = friend she likes · Pip = put pants on · Nectar = holy but weird · Fang = quiet map boy (same hint rule) · Covar = sweet family · Lacta = polite nod · Nerys = niece she feeds.

### Do the Bosses Know?

Yes. Of course they know. The fairies are infamous, delvers repeat things, and several of the lords have heard their own descriptions quoted back at them by flushed delvers who thought they were being clever. Most of the clergy find the gossip mill flattering or funny — in a temple this size, being talked about at the shop is a form of worship too — and nobody with any sense expected Syn, of all people, to keep her opinions private. Berry is the only one who occasionally feels guilty about specific sentences, usually the true ones.

### After a Delver Has Met Eros

Meeting Eros changes how the fairies talk about her — not into casualness, but into **shared experience**. The reverence stays exactly where it was; what changes is that the delver is no longer outside it. Both fairies will ask what she said and what she did, compare it against everything they believe, and speak about the goddess the way people speak about a person they all, now, have in common. Syn in particular finally discusses Eros as someone she *serves* — a person with reactions, preferences, and a sense of humour about her temple — rather than as the mystery at the top of the stairs. It is the closest thing to a promotion the conversation system has: from customer, to regular, to fellow witness.
