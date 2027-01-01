# Conditions

A **condition** is a temporary change the tower leaves on you. It is not a curse and not a mark. `/status` lists every condition you currently have, with its effects and how many floors remain.

Most conditions last a few floors. Each time you take the stairs, every condition loses one floor. A cycle clear also ticks them down. Defeat wipes them.

Conditions can raise or lower stats, change lust taken, change LP from submitting or exploring, deny orgasms, or stop you fleeing. Some also change your body for a while: a temporary gender swap, a temporary cock, or a temporary size. Those body changes show on the conditions list.

Some conditions cannot sit together. A new one replaces its opposite:

| If you gain | It replaces |
| --- | --- |
| **Towering** | **Pocket-Sized** / **Shrunken** |
| **Pocket-Sized** / **Shrunken** | **Towering** |
| **Orgasm High** | **Afterglow Exhaustion** |
| **Afterglow Exhaustion** | **Orgasm High** |
| **Slime-Touched**, **Demon-Kissed**, or **Blooming** | The other two |

A Becoming draught from Berry's potions washes away a condition that changed your gender.

Content options in `/options` decide which themed rooms can appear. If the option is off, that event cannot roll, and the condition it grants cannot be earned that way. Core options start on. Body, kink, and fetish options start off. Seasonal rooms also need their holiday window. See [Content options](Content-Options.md) and [Calendar](../Calendar/Index.md).

## Always available

These do not need a content option.

| Condition | Floors | What it does | What causes it | Options needed |
| --- | --- | --- | --- | --- |
| **Afterglow Exhaustion** | 2 | STR -1, AGI -1 | Orgasm in combat, unless you are an Orgasm Addict | None |
| **Orgasm High** | 2 | STR +1, satisfy +5%, +2 LP on submit | Orgasm after you become an Orgasm Addict (10 orgasms in one run) | None |
| **Honey-Slowed** | 1 | AGI -2, beast encounters ×1.5 | Honey Floor trap | None |
| **Ink Unbound** | 3 | Wakes smothered curses, and Syn cannot suppress a curse | Unbinding Seal trap | None |
| **Clinging Breastplate** | 3 | RES +1, lust taken ×1.1 | Thomas — Give him LP | None |
| **Bee-Warm** | 2 | lust taken ×1.1 | Tobin — Tease a forager | None |
| **Hive-Sweet** | 4 | lust taken vs beasts ×0.85, +2 LP submitting vs beasts | Tobin — Eat the black honey | None |
| **Marcus's Devotion** | 5 | trap avoidance +25% | Marcus — Charm him, while you are a Succubus or Incubus | None |

## Traps, strangers, and gear

| Condition | Floors | What it does | What causes it | Options needed |
| --- | --- | --- | --- | --- |
| **Shrunken** | 3 | STR -2, AGI +1 | Shrinking Doorway trap | **Shrinking** (`shrinking`) |
| **Inked Compliment** | 5 | satisfy +5% | Compliment Ward trap; Mirror Duet — send the reflection back | **Body Writing** (`body_writing`); Mirror Duet also needs **Gender Bending** (`gender_bending`) |
| **Ticklish** | 3 | AGI +1 | Endure the Feather Array to the end. Press **Continue** each turn; each Continue can slip you free, and escaping early does not grant Ticklish | **Tickling** (`tickling`) |
| **Wax-Slowed** | 1 | AGI -2 | Waxworks trap | **Temperature Play** (`temperature`) |
| **Sculpted** | 3 | satisfy +8% | Waxworks trap, after the wax sets | **Temperature Play** (`temperature`) |
| **Loose Limbs** | 3 | AGI +2 | Endure the Masseuse Table to the end | **Overstimulation** (`overstimulation`) |
| **Mira's Blessing** | 3 | RES +2, lust taken ×0.85 | Mira — Milk and drink | **Lactation & Milking** (`lactation`) |
| **Giggly Glow** | 2 | satisfy +10%, RES -1 | Lillia — Help her | **Bimbofication** (`bimbofication`) |
| **Latex-Slick** | 2 | AGI -1, satisfy +5% | Sister Elara — Pull it off | **Latex & Rubber** (`latex`) |
| **Red Milk Heat** | 3 | lust taken ×1.2, +3 LP on submit | Milking Station — Red milk | **Lactation & Milking** (`lactation`) |
| **Blue Milk Clarity** | 3 | lust taken ×0.85, RES +1 | Milking Station — Blue milk | **Lactation & Milking** (`lactation`) |
| **Green Milk Sensitivity** | 3 | lust taken ×1.15, satisfy +10% | Milking Station — Green milk | **Lactation & Milking** (`lactation`) |
| **Milked Dry** | 2 | Submission +1, +2 LP on submit | Milking Station — Be milked. Sister Nectar's shrine uses the same condition; after her story, worship lasts 3 floors and adds lust resist, while plenty raises submission and submit LP. After Lacta's Frame, the station keeps a smaller version of that ending | **Lactation & Milking** (`lactation`) |
| **Overwhelming Arousal** | 2 | lust taken ×1.15 | Dagger of Aching Desire backlash | **Aphrodisiacs** (`aphrodisiacs`) to find the dagger |
| **Submissive Urge** | 2 | Submission +2, STR -1, flee -15% | Whip of Will-Breaking backlash | **Spanking & Discipline** (`spanking`) to find the whip |
| **Opened Seam** | 2 | lust taken ×1.1 | Covar's Seam Ripper backlash | None for the weapon itself; Covar sells it after the dress is restored |
| **Corruption** | Half remains after defeat | Scales with the corruption score: submit LP, satisfy, lust taken, healing, and later Submission, RES, and max defiance | Submit to monsters, or take a corrupting event | **Corruption** (`corruption`) |

Corruption is stored as a score from 0 to 100. It rises by 5 each time you submit to a monster, by 15 in a corrupting room, and by 10 in a themed corruption room. The condition stays on `/status` while the score is above 0. Defeat keeps half the score, rounded down. A tower clear carries the score. Potion of Purity washes it to 0. While the Corruption option is off, the score is ignored.

## Event conditions

Each row is one way to earn that condition. The same condition can come from more than one room. The choice named is the one that applies it.

| Condition | Floors | What it does | Event and choice | Options needed |
| --- | --- | --- | --- | --- |
| **Honey-Filled** | 2 | lust taken vs slimes ×1.15, max defiance +8 | Amber Slime — Let it in | **Anal** (`anal`) |
| **Loosened Up** | 2 | AGI +1, satisfy +10% | Satyr Bathhouse — Lie down | **Anal** (`anal`) |
| **Steam-Soaked** | 2 | healing ×1.3 | Satyr Bathhouse — Just the bath | **Anal** (`anal`) |
| **Stone-Steady** | 2 | RES +2, AGI -1 | Gargoyle Ledge — Bend over the ledge | **Anal** (`anal`) |
| **Fruit-Flushed** | 2 | lust taken ×1.2, max defiance +5 | Honeyed Orchard — Take a bite | **Aphrodisiacs** (`aphrodisiacs`) |
| **Simmering Warmth** | 3 | STR +1, lust taken ×1.05 | Honeyed Orchard — Pocket some | **Aphrodisiacs** (`aphrodisiacs`) |
| **Smoke-Dazed** | 2 | lust taken vs demons ×1.15, AGI -1, satisfy +5% | Incense Salon — Breathe deep | **Aphrodisiacs** (`aphrodisiacs`) |
| **Bimbo Brain** | 3 | Submission +1, satisfy +10%, +2 LP on submit, RES -1 | Bimbo Transformation — Touch it | **Bimbofication** (`bimbofication`) |
| **Fizzy-Headed** | 3 | AGI +1, +2 LP on submit, RES -1 | Bubblegum Spring — Slip in | **Bimbofication** (`bimbofication`) |
| **Salon-Fresh** | 3 | Submission +1, satisfy +10%, RES -1 | Glitter Salon — Sit down | **Bimbofication** (`bimbofication`) |
| **Pillow Lips** | 3 | +2 LP on submit, satisfy +5% | Glitter Salon — Just the lips | **Bimbofication** (`bimbofication`); **Oral** (`oral`) |
| **Marked** | 3 | +2 LP on submit, +1 LP per hit taken | Body-writing events — Accept the writing | **Body Writing** (`body_writing`) |
| **Rope Marks** | 2 | RES +2, AGI -2, flee -10% | Binding Room — Be tied | **Bondage** (`bondage`) |
| **Silk-Wrapped** | 2 | RES +2, AGI -2 | Silkweaver's Web — Let her wrap you | **Bondage** (`bondage`) |
| **Web-Weaver** | 2 | dodge vs beasts +10%, STR +1 | Silkweaver's Web — Wrap her | **Bondage** (`bondage`) |
| **Glistening Chest** | 2 | RES +1, lust taken vs demons ×1.1 | Oiling Parlour — Lie back | **Breast Play** (`breast_play`) |
| **Pearl Necklace** | 2 | +2 LP submitting vs beasts, max defiance +8 | Minotaur's Toll — Kneel | **Breast Play** (`breast_play`) |
| **Thoroughly Oiled** | 2 | flee +15%, satisfy +5% | Oiling Parlour — Full treatment | **Breast Play** (`breast_play`) |
| **Wisp-Lit** | 2 | dodge +5%, lust taken ×1.1 | Wisp Hollow — Bare your chest | **Breast Play** (`breast_play`) |
| **Breathless Glow** | 2 | satisfy +10%, lust taken ×1.05 | Velvet Collar — Put it on | **Breath Play** (`choking`) |
| **Coiled Calm** | 2 | RES +1, healing ×1.2 | Lamia's Embrace — Let her coil | **Breath Play** (`choking`) |
| **Gentle Grip** | 2 | STR +1, +2 LP per fight ended | Succubus Throne — Hold her | **Breath Play** (`choking`) |
| **Held Close** | 2 | lust taken vs demons ×1.1, +2 LP on submit | Succubus Throne — Go to her | **Breath Play** (`choking`) |
| **Bred** | 3 | healing ×1.25, AGI -1, +2 LP submitting vs beasts | Breeding Chamber — Lie on the altar | **Breeding** (`breeding`) |
| **Grove-Blessed** | 3 | healing ×1.2, +2 LP submitting vs plants, AGI -1 | Fertility Grove — Lie in the moss | **Breeding** (`breeding`) |
| **Heat Rune** | 3 | lust taken vs demons ×0.9, +2 LP on submit, healing ×1.15 | Incubus Bower — Join him | **Breeding** (`breeding`) |
| **Sire's Mark** | 3 | STR +1, +2 LP per fight ended | Incubus Bower — Breed his consort | **Breeding** (`breeding`) |
| **Beautifully Failed** | 2 | lust taken ×1.1, +2 LP on submit | Broken Resolution — Fail on purpose | **Broken Resolutions** (`resolutions`); Season: **Midnight Oath** |
| **Champagne-Drunk** | 2 | Submission +1, satisfy +5%, RES -1 | Champagne Fountain — Drink | **Broken Resolutions** (`resolutions`); Season: **Midnight Oath** |
| **Choir-Frosted** | 2 | +2 LP on submit, lust taken ×1.05 | Incubus Choir — Take the cushion | **Bukkake** (`bukkake`) |
| **Glazed** | 2 | +1 LP per hit taken, lust taken ×1.1 | Glory Room — Kneel in the centre | **Bukkake** (`bukkake`) |
| **Minotaur Glaze** | 2 | lust taken vs beasts ×0.9, +1 LP per hit taken | Minotaur Circle — Kneel in the pit | **Bukkake** (`bukkake`) |
| **Choir Soloist** | 2 | max defiance +10, +1 LP on submit | Incubus Choir — Sing along | **Bukkake** (`bukkake`); **Oral** (`oral`) |
| **Classic Bunny** | 3 | satisfy +10%, AGI +1 | Bunny Lounge — Classic bunny | **Bunny Service** (`bunny_service`) |
| **Classic Bunny** | 3 | satisfy +10%, AGI +1 | Velvet Warren — Wear the classic | **Bunny Service** (`bunny_service`) |
| **Reverse Bunny** | 3 | satisfy +15%, Submission +1 | Bunny Lounge — Reverse bunny | **Bunny Service** (`bunny_service`); **Exhibitionism** (`exhibitionism`) |
| **Reverse Bunny** | 3 | satisfy +15%, Submission +1 | Velvet Warren — Wear the reverse | **Bunny Service** (`bunny_service`); **Exhibitionism** (`exhibitionism`) |
| **Locked Tight** | 3 | orgasms denied, Submission +1 | Chastity events, if you already own the Chastity Belt — Accept the lock | **Chastity** (`chastity`) |
| **Pied & Proud** | 2 | Submission +1, +2 LP on submit | The Pie Booth — Take the sample | **Clowns** (`clowns`) |
| **Squeaky & Sore** | 2 | AGI -1, satisfy +5%, +3 LP submitting vs clowns | Balloon Animal Lesson — Be the model | **Clowns** (`clowns`) |
| **Tainted Bloom** | 3 | lust taken vs plants ×1.1, +2 LP on submit | Black Orchid — Breathe it in | **Corruption** (`corruption`) |
| **Catalogue-Fooled** | 3 | trap avoidance -8%, +2 LP on submit, Appearance +3 | Pip's Masterpiece — Trigger it | **Cruel Pranks** (`cruel_pranks`); Season: **Fool's Trap** |
| **Turned Around** | 2 | lust taken ×1.1, flee -5%, +2 LP on submit | Reverse Room — Go deeper | **Cruel Pranks** (`cruel_pranks`); Season: **Fool's Trap** |
| **Cream-Coated** | 2 | +3 LP submitting vs slimes, lust taken vs slimes ×1.1 | Cream Slime — Climb in | **Cum Play** (`cum_play`) |
| **Cum-Drenched** | 2 | +2 LP on submit, lust taken ×1.1 | Cum Fountain — Bathe | **Cum Play** (`cum_play`) |
| **Orc-Marked** | 2 | STR +1, +2 LP per fight ended, +1 LP on submit | Orc Victory Rite — Be the prize | **Cum Play** (`cum_play`) |
| **Cum-Fed** | 2 | max defiance +10, Submission +1 | Cum Fountain — Drink | **Cum Play** (`cum_play`); **Oral** (`oral`) |
| **Orc-Fed** | 2 | max defiance +12, Submission +1 | Orc Victory Rite — Swallow | **Cum Play** (`cum_play`); **Oral** (`oral`) |
| **Broken Pride** | 3 | Submission +2, RES -1, +3 LP on submit | Jeering Gallery — Agree with them | **Degradation** (`degradation`) |
| **Good Pet** | 3 | RES +1, satisfy +5% | Jeering Gallery — Beg for praise | **Degradation** (`degradation`) |
| **House Slut** | 3 | +3 LP submitting vs undeads, lust taken ×1.1 | Ghostly Tavern — Play the part | **Degradation** (`degradation`) |
| **Shameless Slut** | 3 | Submission +1, +2 LP on submit, RES -1 | Sneering Mirror — Say it | **Degradation** (`degradation`) |
| **Tavern Darling** | 3 | RES +1, +1 LP per floor | Ghostly Tavern — Be the darling | **Degradation** (`degradation`) |
| **Emboldened** | 3 | STR +1, +2 LP per fight ended, monster rooms ×1.15 | Public Chamber — Put on a show | **Exhibitionism** (`exhibitionism`) |
| **On Display** | 3 | +3 LP per fight ended, monster rooms ×1.2 | Observation Deck — Perform | **Exhibitionism** (`exhibitionism`) |
| **Glazed Face** | 2 | +2 LP on submit, AGI -1 | Glory Booth — Take a seat | **Facials** (`facials`) |
| **Masterpiece Glow** | 2 | +2 LP per fight ended, satisfy +5% | Portrait Studio — Sit for him | **Facials** (`facials`) |
| **Tavern Frosting** | 2 | max defiance +5, +2 LP on submit | Tavern Tribute — Kneel by the bar | **Facials** (`facials`) |
| **Tavern Favourite** | 2 | max defiance +10, Submission +1 | Tavern Tribute — Open wide | **Facials** (`facials`); **Oral** (`oral`) |
| **Dusk-Kissed** | 2 | satisfy +5%, Appearance +4 | Shortest Night Revel — Jump | **Fairy Rings** (`fairy_rings`); Season: **Longest Day** |
| **Ring-Bound** | 2 | lust taken ×1.1, +2 LP on submit, AGI -1 | Fairy Ring Binding — Hold still | **Fairy Rings** (`fairy_rings`); Season: **Longest Day** |
| **Gravy-Drunk** | 2 | Submission +1, satisfy +5%, RES -1 | Gravy Boat Trap — Drink | **Feast Excess** (`feast_excess`); Season: **Feast of the Willing** |
| **Stuffed Guest** | 3 | lust taken ×1.1, AGI -1, +2 LP on submit, Appearance +4 | Second Helping — Take seconds | **Feast Excess** (`feast_excess`); Season: **Feast of the Willing** |
| **Pampered Soles** | 3 | AGI +2, flee +10% | Foot Worship Chamber — Sit back | **Feet** (`feet`) |
| **Sole Devotee** | 3 | AGI +1, +2 LP submitting vs plants | Dryad Throne — Kneel and worship | **Feet** (`feet`) |
| **Furred** | 4 | AGI +1, STR +1, lust taken vs beasts ×1.1, dodge vs beasts +5% | Bestial Pool — Step in | **Furry** (`furry`) |
| **Moon Pelt** | 4 | STR +1, flee +10%, lust taken vs beasts ×1.1 | Howling Cliff — Howl with them | **Furry** (`furry`) |
| **Spirit-Mated** | 3 | +2 LP from treasure, satisfy +10% | Kitsune Shrine — Mate with her | **Furry** (`furry`) |
| **Vixen's Grace** | 4 | AGI +2, dodge +5%, lust taken ×1.1 | Kitsune Shrine — Step through the gate | **Furry** (`furry`) |
| **Futa Blessing** | 4 | STR +1 | Events that grant futanari — The futanari outcome | **Futanari** (`futanari`) |
| **Futa-Claimed** | 2 | +3 LP submitting vs demons, lust taken ×1.1 | Succubus Boudoir — Take hers | **Futanari** (`futanari`) |
| **Gagged** | 1 | can't flee, +3 LP on submit | Gagmaker's Workshop — Try them on | **Gags & Hoods** (`gags_hoods`) |
| **Hooded** | 2 | RES +1, lust taken ×1.1 | Muzzle Merchant — Try the hood | **Gags & Hoods** (`gags_hoods`) |
| **Hushed** | 1 | can't flee, RES +1, +2 LP on submit | Silent Chapel — Accept the silence | **Gags & Hoods** (`gags_hoods`) |
| **Slime-Muzzled** | 1 | can't flee, +3 LP submitting vs slimes | Muzzle Merchant — Free sample | **Gags & Hoods** (`gags_hoods`) |
| **Ring-Gagged** | 2 | +4 LP on submit, RES -1 | Gagmaker's Workshop — Ring gag | **Gags & Hoods** (`gags_hoods`); **Oral** (`oral`) |
| **Glove-Stretched** | 2 | +3 LP submitting vs mimics, satisfy +10%, AGI -1 | The Living Gauntlet — Let it in | **Gaping & Fisting** (`gaping`) |
| **Left Gaping** | 3 | lust taken ×1.1, Submission +1, satisfy +10% | The Gauntlet — Take the Gauntlet | **Gaping & Fisting** (`gaping`) |
| **Nicely Loosened** | 2 | satisfy +5%, AGI +1 | Shrine of the Open Hand — Fingers only | **Gaping & Fisting** (`gaping`) |
| **Stretched Open** | 2 | Submission +1, satisfy +10%, +2 LP on submit | Shrine of the Open Hand — Kneel and open | **Gaping & Fisting** (`gaping`) |
| **Fae Favour** | 3 | AGI +1, +2 LP from treasure | Changeling Court — Bed the queen | **Gender Bending** (`gender_bending`) |
| **Mirror-Changed** | 4 | AGI +1 | Gender-swap events, including Mirror Duet — Accept the swap | **Gender Bending** (`gender_bending`) |
| **Towering** | 3 | STR +2, AGI -2, satisfy +5% | Colossal Bloom — Breathe it in | **Giant Growth** (`giant`) |
| **Towering** | 3 | STR +3, AGI -2 | Giant's Chamber — Touch the crystals | **Giant Growth** (`giant`) |
| **Towering** | 3 | STR +2, AGI -2, max defiance +10 | Titan Forge — Work the bellows | **Giant Growth** (`giant`) |
| **Giantess's Pet** | 2 | RES +1, satisfy +5% | Colossal Bloom — Stay small | **Giant Growth** (`giant`); **Size Difference** (`size_difference`) |
| **Afterglow** | 2 | healing ×1.2, lust taken ×1.1, +1 LP per hit taken | Orgy Room — Join in | **Group Sex** (`group_sex`) |
| **Coven High Priest** | 2 | STR +1, +2 LP per fight ended | Succubus Coven — Lead the rite | **Group Sex** (`group_sex`) |
| **Coven-Shared** | 3 | lust taken vs demons ×0.9, +3 LP submitting vs demons, satisfy +5% | Succubus Coven — Step into the circle | **Group Sex** (`group_sex`) |
| **Revel Wine** | 2 | lust taken ×1.1, STR +1, healing ×1.1 | Satyr Revel — Drink and dance | **Group Sex** (`group_sex`) |
| **Mirror Fright** | 2 | satisfy +5%, Appearance +5 | The Mirror That Blinks — Look closer | **Halloween Scares** (`halloween_scares`); Season: **All Hallows' Heat** |
| **Still Shaking** | 2 | lust taken ×1.1, +2 LP on submit | Haunted Alcove — Let it scare you | **Halloween Scares** (`halloween_scares`); Season: **All Hallows' Heat** |
| **Beautifully Broken** | 2 | lust taken ×1.1, +2 LP on submit | Broken Heart Nook — Stay | **Heartbreak** (`heartbreak`); Season: **Heartstring Claim** |
| **Obsessed** | 2 | satisfy +5%, Appearance +5 | Obsession Gallery — Look closer | **Heartbreak** (`heartbreak`); Season: **Heartstring Claim** |
| **Bare and Blushing** | 2 | AGI +1, monster rooms ×1.1, +1 LP on submit | Pantsing Imps — Play along | **Humiliation** (`humiliation`) |
| **Scarlet Cheeks** | 2 | lust taken ×1.1, +2 LP per fight ended | Confession Stage — Step up | **Humiliation** (`humiliation`) |
| **Shamed** | 2 | lust taken ×1.1, +2 LP per fight ended, +2 LP on submit | Public Shame — Step into the stocks | **Humiliation** (`humiliation`) |
| **Spoken Secrets** | 2 | Submission +1, +3 LP on submit | Confession Stage — Confess it yourself | **Humiliation** (`humiliation`) |
| **Entranced** | 2 | Submission +2, can't flee, +3 LP on submit | Hypnotic Mist — Open your mind | **Hypnosis** (`mind_control`) |
| **Implanted Trigger** | 3 | lust taken vs demons ×1.15, +3 LP submitting vs demons, Submission +1 | Trigger Word — Learn the word | **Hypnosis** (`mind_control`) |
| **Swaying Thoughts** | 2 | Submission +2, RES -1, +3 LP submitting vs undeads | Pendulum Sage — Watch | **Hypnosis** (`mind_control`) |
| **Word Echo** | 1 | Submission +1, satisfy +5% | Trigger Word — Hear it once | **Hypnosis** (`mind_control`) |
| **Airy Swell** | 2 | AGI -1, max defiance +10, dodge +5% | Zephyr Chamber — Let her in | **Inflation** (`inflation`) |
| **Stuffed Full** | 2 | AGI -2, max defiance +10 | Inflation Trap — Let it connect | **Inflation** (`inflation`) |
| **Cum-Swollen** | 2 | AGI -2, max defiance +12, +2 LP on submit | Zephyr Chamber — Something thicker | **Inflation** (`inflation`); **Cum Play** (`cum_play`) |
| **Circle-Joined** | 3 | +3 LP submitting vs demons, max defiance +10, flee -10% | Ritual of the Knot — Step inside | **Knotting** (`knotting`) |
| **Hound-Marked** | 3 | lust taken vs beasts ×1.15, +3 LP submitting vs beasts, STR +1 | Hellhound Kennel — Get on all fours | **Knotting** (`knotting`) |
| **Pack Scent** | 3 | dodge vs beasts +10%, AGI +1 | Wolfkin Den — Join her | **Knotting** (`knotting`) |
| **Wolf's Treat** | 2 | max defiance +10, +2 LP submitting vs beasts | Wolfkin Den — Use your mouth | **Knotting** (`knotting`); **Oral** (`oral`) |
| **Drained** | 2 | max defiance -10, +3 LP from treasure | Milking Chamber — Get milked | **Lactation & Milking** (`lactation`) |
| **Nectar-Swollen** | 3 | max defiance +10, lust taken ×1.1 | Nectar Fountain — Drink deep | **Lactation & Milking** (`lactation`) |
| **Gloss Skin** | 3 | RES +1, Submission +1, +2 LP on submit | Gloss Atelier — Get fitted | **Latex & Rubber** (`latex`) |
| **Latex Skin** | 3 | RES +2, lust taken ×1.1 | Rubber Chamber — Be encased | **Latex & Rubber** (`latex`) |
| **Rubber-Gloved** | 3 | dodge +5%, RES +1 | Gloss Atelier — Gloves and stockings | **Latex & Rubber** (`latex`) |
| **Vacuum-Sealed** | 2 | RES +2, AGI -1, lust taken ×1.1 | Vacuum Frame — Step inside | **Latex & Rubber** (`latex`) |
| **Ghost Waltz** | 2 | AGI +1, dodge vs undeads +10% | Phantom Wardrobe — Just dance | **Living Clothing** (`living_clothing`) |
| **Worn by the Room** | 3 | satisfy +10%, +2 LP on submit, AGI -1 | The Dressing Room — Let them choose | **Living Clothing** (`living_clothing`) |
| **Sissified** | 3 | Submission +1, AGI +1, STR -1 | The Dressing Room — Ask for the frills | **Living Clothing** (`living_clothing`); **Sissification** (`sissification`) |
| **Dutiful Maid** | 3 | +2 LP per floor, Submission +1 | Monster Manor — Serve | **Maid Service** (`maid_service`) |
| **Parlour-Trained** | 3 | RES +1, +1 LP per floor, Submission +1 | Duchess's Parlour — Serve tea | **Maid Service** (`maid_service`) |
| **Spotless** | 3 | +2 LP from treasure, lust taken vs slimes ×1.1 | Slime Scullery — Get scrubbing | **Maid Service** (`maid_service`) |
| **Under the Table** | 2 | +3 LP on submit | Duchess's Parlour — Serve under the table | **Maid Service** (`maid_service`); **Oral** (`oral`) |
| **Fire-Kissed** | 2 | satisfy +5%, Appearance +4 | Beltane Bonfire — Jump | **Maypole Binding** (`maypole_bind`); Season: **Maypole Raising** |
| **Pretty-Bound** | 2 | lust taken ×1.1, +2 LP on submit, AGI -1 | Ribbon Binding — Hold still | **Maypole Binding** (`maypole_bind`); Season: **Maypole Raising** |
| **Hollow Thoughts** | 3 | Submission +2, RES -1, +4 LP on submit, satisfy +10% | Whispering Chamber — Stop thinking | **Mindbreak** (`mindbreak`) |
| **Pink Static** | 2 | lust taken ×1.15, Submission +2, healing ×1.1 | Bliss Engine — Lie back | **Mindbreak** (`mindbreak`) |
| **Syrup-Brained** | 3 | satisfy +15%, RES -2, +3 LP on submit | Honey-Drip Throne — Sit | **Mindbreak** (`mindbreak`) |
| **Blooming** | 4 | lust taken vs plants ×0.8, +3 LP submitting vs plants, RES +1 | Monster transformation events — Accept the change | **Monster Transformation** (`monster_transformation`) |
| **Demon-Kissed** | 4 | lust taken vs demons ×0.8, +3 LP submitting vs demons, satisfy +10% | Monster transformation events — Accept the change | **Monster Transformation** (`monster_transformation`) |
| **Essence-Drunk** | 2 | lust taken ×1.15, +2 LP per hit taken | Alchemist's Vat — Just a taste | **Monster Transformation** (`monster_transformation`) |
| **Slime-Touched** | 4 | lust taken vs slimes ×0.8, +3 LP submitting vs slimes, AGI +1 | Monster transformation events — Accept the change | **Monster Transformation** (`monster_transformation`) |
| **Bull-Scented** | 3 | lust taken vs beasts ×1.1, STR +1, +3 LP submitting vs beasts | Minotaur's Locker Room — Join him | **Musk** (`musk`) |
| **Musk-Drunk** | 3 | lust taken vs beasts ×1.15, +4 LP submitting vs beasts, lust taken ×1.05 | Musk Den — Breathe deep | **Musk** (`musk`) |
| **Scent Hound** | 3 | +1 LP per floor, lust taken ×1.1 | Minotaur's Locker Room — Steal the loincloth | **Musk** (`musk`) |
| **Steeped in Musk** | 3 | lust taken ×1.1, healing ×1.2 | Orc Hot Spring — Slide in | **Musk** (`musk`) |
| **On the List** | 2 | lust taken ×1.1, +2 LP on submit | Naughty List Nook — Confess | **Naughty List** (`naughty_list`); Season: **Yule of Surrender** |
| **Soot-Kissed** | 2 | Appearance +3, +1 LP on submit, AGI -1 | Chimney Trap — Climb up | **Naughty List** (`naughty_list`); Season: **Yule of Surrender** |
| **Furniture Mindset** | 2 | RES +3, AGI -2, +2 LP on submit | Living Furniture — Become furniture | **Objectification** (`objectification`) |
| **Marble Poise** | 3 | RES +2, AGI -1, max defiance +5 | Gallery Pedestal — Pose | **Objectification** (`objectification`) |
| **Platter Glaze** | 2 | satisfy +10%, +2 LP on submit | Banquet Platter — Lie down | **Objectification** (`objectification`) |
| **Devoted Lips** | 3 | +3 LP submitting vs demons, satisfy +10% | Kneeling Shrine — Kneel | **Oral** (`oral`) |
| **Idol-Blessed** | 2 | RES +1, healing ×1.2 | Kneeling Shrine — Offer yourself | **Oral** (`oral`) |
| **Rival's Favour** | 2 | healing ×1.25, +1 LP per floor | Rival's Bargain — Pay her | **Oral** (`oral`) |
| **Smug Victor** | 2 | STR +1, +2 LP per fight ended | Rival's Bargain — Make her pay | **Oral** (`oral`) |
| **Well-Kissed** | 2 | lust taken ×1.1, +2 LP submitting vs mimics | Wall of Lips — Step closer | **Oral** (`oral`) |
| **Hourglass Ache** | 1 | orgasms denied, lust taken ×1.1, satisfy +10% | Hourglass Tease — Lie down | **Orgasm Denial** (`denial`) |
| **Petal-Teased** | 1 | orgasms denied, lust taken vs plants ×1.1, +2 LP on submit | Ruined Bloom — Let it bloom | **Orgasm Denial** (`denial`) |
| **Wand-Teased** | 2 | orgasms denied, +3 LP on submit | Hourglass Tease — Hand her the wand | **Orgasm Denial** (`denial`); **Toys** (`toys`) |
| **Encore Shivers** | 2 | lust taken ×1.15, +3 LP submitting vs demons | Succubus Encore — Join her | **Overstimulation** (`overstimulation`) |
| **Hand-Dazed** | 2 | AGI -1, satisfy +10% | Golem of Hands — Sit with it | **Overstimulation** (`overstimulation`) |
| **Oversensitive** | 2 | lust taken ×1.2, +3 LP on submit | Overstimulation Engine — Sit down | **Overstimulation** (`overstimulation`) |
| **Stone-Soothed** | 2 | healing ×1.2 | Golem of Hands — Just a massage | **Overstimulation** (`overstimulation`) |
| **Egg-Laden** | 2 | AGI -1, +2 LP per floor | Oviposition Chamber — Carry her eggs | **Oviposition** (`oviposition`) |
| **Spawn-Laden** | 2 | AGI -1, +3 LP submitting vs slimes, +1 LP per floor | Spawning Pool — Float with her | **Oviposition** (`oviposition`) |
| **Afterparty-Spent** | 2 | satisfy +5%, Appearance +4 | Parade Afterparty — Go in | **Parade Excess** (`pride_excess`); Season: **Pride Parade** |
| **Glitter-Painted** | 2 | lust taken ×1.1, +2 LP on submit, AGI -1 | Glitter Body Paint — Hold still | **Parade Excess** (`pride_excess`); Season: **Pride Parade** |
| **Float-Ridden** | 2 | lust taken ×1.1, +2 LP on submit | Float Alcove — Ride | **Parade Filth** (`parade_filth`); Season: **Carnival of Beads** |
| **Mask-Bound** | 2 | satisfy +5%, Appearance +5 | Unmasking Chamber — Wear it | **Parade Filth** (`parade_filth`); Season: **Carnival of Beads** |
| **Orchard-Endowed** | 3 | STR +1, +2 LP per fight ended | Ripening Orchard — Eat the long gourd | **Part Growth** (`growth`) |
| **Ripened** | 3 | max defiance +8, lust taken ×1.1, AGI -1 | Ripening Orchard — Take a bite | **Part Growth** (`growth`) |
| **Sculpted Curves** | 3 | STR +1, AGI -1, satisfy +5% | Sculptor's Studio — Step up | **Part Growth** (`growth`) |
| **Belled Kitten** | 3 | AGI +1, dodge +5%, Submission +1 | Kitten Parlour — Purr | **Petplay** (`petplay`) |
| **Good Pet** | 3 | lust taken vs beasts ×0.8, +3 LP submitting vs beasts, flee -10% | Beast Taming — Accept the collar | **Petplay** (`petplay`) |
| **Kennel-Trained** | 3 | +3 LP submitting vs beasts, AGI +1, flee -5% | Kennel Mistress — Crawl to her | **Petplay** (`petplay`) |
| **Lap-Warmed** | 2 | healing ×1.15, RES +1 | Kitten Parlour — Nap in her lap | **Petplay** (`petplay`) |
| **Knotted Pup** | 2 | lust taken vs beasts ×0.85, +4 LP submitting vs beasts | Kennel Mistress — Take her knot | **Petplay** (`petplay`); **Knotting** (`knotting`) |
| **Bridled** | 3 | AGI +2, flee +20%, Submission +1 | The Stables — Get harnessed | **Pony Play** (`pony_play`) |
| **Groomed Filly** | 3 | flee +15%, +3 LP submitting vs beasts | Satyr's Paddock — Be groomed | **Pony Play** (`pony_play`) |
| **Race-Broken** | 3 | AGI +2, dodge +5%, Submission +1 | Chariot Race — Get hitched | **Pony Play** (`pony_play`) |
| **Show Pony** | 3 | AGI +1, satisfy +5% | Chariot Race — Show pony | **Pony Play** (`pony_play`) |
| **Demon-Ridden** | 2 | STR +1, Submission +1, +2 LP submitting vs demons | Ring of the Rider — Put it on | **Possession** (`possession`) |
| **Ghost-Warmed** | 2 | lust taken vs undeads ×0.85, dodge vs undeads +10% | Phantom Waltz — Let her in | **Possession** (`possession`) |
| **Shared Reins** | 3 | STR +1, +2 LP per fight ended | Ring of the Rider — Bargain | **Possession** (`possession`) |
| **Adrift** | 2 | dodge +5%, lust taken vs slimes ×1.1, +1 LP per floor | Floating Tank — Float | **Sensory Deprivation** (`sensory_deprivation`) |
| **Cocooned Senses** | 2 | lust taken ×1.1, RES +1, +1 LP per hit taken | Velvet Cocoon — Be wrapped | **Sensory Deprivation** (`sensory_deprivation`) |
| **Heightened Touch** | 2 | lust taken ×1.15, dodge +5%, +2 LP per hit taken | Sensory Void — Put them on | **Sensory Deprivation** (`sensory_deprivation`) |
| **Salt Calm** | 2 | healing ×1.15 | Floating Tank — Earplugs only | **Sensory Deprivation** (`sensory_deprivation`) |
| **Pocket-Sized** | 3 | AGI +2, STR -2, dodge +10% | Collector's Cabinet — Let her shrink you | **Shrinking** (`shrinking`) |
| **Pocket-Sized** | 3 | AGI +2, STR -1, flee +10%, +1 LP from treasure | Pixie Revel — Drink the dewdrop | **Shrinking** (`shrinking`) |
| **Pocket-Sized** | 3 | AGI +3, STR -2, dodge +10% | Shrinking Chamber — Breathe in | **Shrinking** (`shrinking`) |
| **Frilled** | 3 | Submission +1, +3 LP submitting vs mimics, RES -1 | Wardrobe Mimic — Step inside | **Sissification** (`sissification`) |
| **Heel-Trained** | 3 | AGI +1, dodge +5% | Pageant Hall — Heels only | **Sissification** (`sissification`) |
| **Pageant Princess** | 3 | Submission +1, satisfy +10%, STR -1 | Pageant Hall — Compete | **Sissification** (`sissification`) |
| **Sissified** | 3 | Submission +1, AGI +1, STR -1 | Sissy Boutique — Get dolled up | **Sissification** (`sissification`) |
| **Handheld** | 2 | Submission +1, satisfy +10% | Giantess Garden — Climb on | **Size Difference** (`size_difference`) |
| **Stretched** | 2 | satisfy +10%, AGI -1 | Colossus Lair — Find out | **Size Difference** (`size_difference`) |
| **Worshipped Titan** | 3 | STR +2, AGI -1 | Tiny Court — Lie down | **Size Difference** (`size_difference`) |
| **Gilded Cuffs** | 3 | Submission +1, +3 LP submitting vs demons, +2 LP from treasure | Gilded Contract — Sign | **Slavery (fantasy)** (`slavery`) |
| **Harem Favourite** | 3 | healing ×1.2, Submission +1 | Harem Quarters — Take the anklet | **Slavery (fantasy)** (`slavery`) |
| **Harem Handmaid** | 2 | satisfy +10%, +1 LP per floor | Harem Quarters — Serve the harem | **Slavery (fantasy)** (`slavery`) |
| **Owned** | 3 | Submission +1, +3 LP on submit, flee -15% | Auction Block — Step up | **Slavery (fantasy)** (`slavery`) |
| **Paddle Glow** | 2 | STR +1, +2 LP on submit | Brat Tamer — Fetch the paddle | **Spanking & Discipline** (`spanking`) |
| **Rosy Cheeks** | 3 | RES +1, Submission +1, satisfy +5% | Brat Tamer — Over her knee | **Spanking & Discipline** (`spanking`) |
| **Well-Disciplined** | 3 | STR +1, RES +1, Submission +1 | Discipline Room — Accept punishment | **Spanking & Discipline** (`spanking`) |
| **Spring-Seeded** | 3 | lust taken ×1.1, +2 LP submitting vs plants, +1 LP on submit | Fertile Garden — Be planted | **Spring Rut** (`spring_rut`); Season: **Hare's Hunt** |
| **Twice-Risen** | 2 | satisfy +5%, Appearance +4 | Empty Tomb Nook — Enter | **Spring Rut** (`spring_rut`); Season: **Hare's Hunt** |
| **Amazon Tamer** | 3 | STR +2, +2 LP per fight ended | Harness Duel — Wear it | **Strap-ons** (`pegging`) |
| **Amazon-Claimed** | 3 | Submission +1, +3 LP on submit | Harness Duel — Bend over | **Strap-ons** (`pegging`) |
| **Jelly-Strapped** | 3 | STR +1, dodge vs slimes +5%, +1 LP per fight ended | Jelly Harness — Wear the slime | **Strap-ons** (`pegging`) |
| **Strapped** | 3 | STR +2, +2 LP per fight ended | Strap-On Chamber — Wear one | **Strap-ons** (`pegging`) |
| **Moss-Pegged** | 2 | +3 LP submitting vs plants, Submission +1 | Jelly Harness — Let her wear it | **Strap-ons** (`pegging`); **Anal** (`anal`) |
| **Well-Pegged** | 3 | Submission +1, +3 LP on submit | Strap-On Chamber — Receive | **Strap-ons** (`pegging`); **Anal** (`anal`) |
| **Chilled** | 2 | RES +1, AGI -1 | Fire and Ice — Ice | **Temperature Play** (`temperature`) |
| **Frost-Kissed** | 2 | RES +1, flee +10% | Frost Queen — Kneel before her | **Temperature Play** (`temperature`) |
| **Plunge Tingle** | 2 | AGI +1, RES +1 | Salamander Sauna — Cold plunge | **Temperature Play** (`temperature`) |
| **Sauna-Flushed** | 2 | healing ×1.25, satisfy +5% | Salamander Sauna — Lie down | **Temperature Play** (`temperature`) |
| **Wax-Kissed** | 2 | Submission +1, satisfy +5% | Fire and Ice — Wax | **Temperature Play** (`temperature`) |
| **Nectar-Sticky** | 2 | lust taken vs plants ×1.15, +3 LP submitting vs plants | Ceiling Creeper — Stand still | **Tentacles** (`tentacles`) |
| **Pool-Softened** | 2 | healing ×1.3, AGI -1 | Tentacle Bath — Slip in | **Tentacles** (`tentacles`) |
| **Tentacle-Teased** | 1 | lust taken ×1.1 | Tentacle Bath — Dip your toes | **Tentacles** (`tentacles`) |
| **Giddy Soles** | 2 | AGI +1, satisfy +5% | Bristle Slime Spa — Feet only | **Tickling** (`tickling`) |
| **Giggle Fits** | 2 | AGI -1, lust taken vs plants ×1.1, +2 LP on submit | Feather Vines — Walk into them | **Tickling** (`tickling`) |
| **Tickled Pink** | 2 | AGI -1, Submission +1, satisfy +5% | Tickle Trap — Let them | **Tickling** (`tickling`) |
| **Ticklish Glow** | 2 | Submission +1, +3 LP submitting vs slimes | Bristle Slime Spa — Full treatment | **Tickling** (`tickling`) |
| **Buzzing Afterglow** | 2 | lust taken ×1.1, +2 LP from treasure | Humming Cache — Try them out | **Toys** (`toys`) |
| **Calibrated** | 2 | satisfy +10%, +2 LP from treasure | Goblin Workshop — Volunteer | **Toys** (`toys`) |
| **Pocket Buzz** | 3 | +2 LP per floor, lust taken ×1.05 | Humming Cache — Pocket one | **Toys** (`toys`) |
| **Incubus-Kissed** | 3 | lust taken vs demons ×1.15, +3 LP submitting vs demons | Incubus Bedchamber — Join him | **Vaginal** (`vaginal`) |
| **Mare in Heat** | 3 | lust taken vs beasts ×1.15, +3 LP submitting vs beasts, AGI -1 | Centaur Grove — Present yourself | **Vaginal** (`vaginal`) |
| **Moonlit Glow** | 2 | healing ×1.2, satisfy +5% | Moonstone Lover — Climb on | **Vaginal** (`vaginal`) |
| **On Top** | 2 | STR +1, RES +1 | Incubus Bedchamber — Ride him | **Vaginal** (`vaginal`) |
| **Peeper's Flush** | 2 | +2 LP from treasure, dodge +5% | Keyhole Corridor — Peek | **Voyeurism** (`voyeurism`) |
| **Scryer's Insight** | 3 | +2 LP per floor, flee +10% | Scrying Pool — Gaze in | **Voyeurism** (`voyeurism`) |
| **Self-Seen** | 2 | lust taken ×1.1, +2 LP per fight ended | Scrying Pool — Find yourself | **Voyeurism** (`voyeurism`) |
| **Voyeur's Thrill** | 2 | +3 LP from treasure, +1 LP per floor | Viewing Chamber — Watch | **Voyeurism** (`voyeurism`) |
| **Fox-Scented** | 3 | lust taken vs beasts ×0.9, +1 LP from treasure | Fox Spring — Be marked | **Watersports** (`watersports`) |
| **Marked** | 2 | satisfy +10%, lust taken vs demons ×0.9 | Golden Chamber — Be marked | **Watersports** (`watersports`) |
| **Tribe-Marked** | 3 | STR +1, +2 LP submitting vs beasts | Troll Tribute — Kneel | **Watersports** (`watersports`) |
| **Tribe-Honoured** | 3 | max defiance +10, +3 LP submitting vs beasts | Troll Tribute — Drink the tribute | **Watersports** (`watersports`); **Oral** (`oral`) |
| **Cook's Darling** | 2 | max defiance +8, satisfy +10% | Ogre's Kitchen — Earn dessert | **Weight Gain** (`weight_gain`) |
| **Hearth-Fed** | 3 | max defiance +15, AGI -2, RES +1 | Ogre's Kitchen — Sit and eat | **Weight Gain** (`weight_gain`) |
| **Honey-Plump** | 3 | max defiance +12, AGI -1, healing ×1.15 | Royal Hive — Be fed | **Weight Gain** (`weight_gain`) |
| **Well-Fed** | 3 | max defiance +15, AGI -2 | Feasting Chamber — Feast | **Weight Gain** (`weight_gain`) |
| **Pumpkin Glow** | 3 | Appearance +4, +1 LP on submit | Jack-o'-Lantern Shrine — Light it | Season: **All Hallows' Heat** |
| **Tricked Properly** | 2 | +2 LP on submit, Appearance +3 | Trick or Treat — Trick | Season: **All Hallows' Heat** |
| **Bead-Blessed** | 2 | Appearance +4, +1 LP on submit | Bead Toss — Flash | Season: **Carnival of Beads** |
| **Found Properly** | 2 | lust taken ×1.08, +2 LP on submit | King Cake Table — Be the baby | Season: **Carnival of Beads** |
| **Sugar-Crowned** | 3 | Appearance +3, satisfy +3%, +1 LP on submit | King Cake Table — Take a slice | Season: **Carnival of Beads** |
| **Basted Properly** | 2 | lust taken ×1.08, +2 LP on submit | Carving Station — Be the roast | Season: **Feast of the Willing** |
| **Buttered Fingers** | 2 | Appearance +2, +1 LP per floor | Carving Station — Carve a plate | Season: **Feast of the Willing** |
| **Well-Fed Guest** | 3 | satisfy +4%, +1 LP on submit, Appearance +3 | Guest at the Table — Sit | Season: **Feast of the Willing** |
| **Cushion-Kissed** | 2 | Appearance +2, AGI -1, +1 LP on submit | Whoopee Hallway — Cross | Season: **Fool's Trap** |
| **Gotcha-Marked** | 2 | Appearance +3, +1 LP on submit | Fake Chest — Open it | Season: **Fool's Trap** |
| **Punchline** | 2 | lust taken ×1.08, +2 LP on submit | Fake Chest — Be the chest | Season: **Fool's Trap** |
| **Found Egg** | 2 | lust taken ×1.08, +2 LP on submit | Egg Hunt — Be the egg | Season: **Hare's Hunt** |
| **Hunter-Marked** | 2 | +1 LP per floor, Appearance +2 | Egg Hunt — Hunt | Season: **Hare's Hunt** |
| **Warren-Warm** | 3 | +1 LP submitting vs beasts, satisfy +4%, Appearance +3 | Warren Alcove — Nest | Season: **Hare's Hunt** |
| **Arrow-Marked** | 3 | Appearance +4, satisfy +4%, +1 LP on submit | Cupid's Alcove — Stand still | Season: **Heartstring Claim** |
| **Claimed Properly** | 2 | +2 LP on submit, Appearance +3 | Valentine Door — Be taken | Season: **Heartstring Claim** |
| **Hunted Fondly** | 2 | lust taken ×1.1, +2 LP on submit | Cupid's Alcove — Run | Season: **Heartstring Claim** |
| **Midsummer-Crowned** | 3 | Appearance +5, satisfy +4%, +1 LP on submit | Golden Hour Crowning — Kneel | Season: **Longest Day** |
| **Solstice-Claimed** | 2 | lust taken ×1.08, +2 LP on submit | Solstice Circle — Be the sun | Season: **Longest Day** |
| **Sun-Kissed** | 2 | Appearance +3, +1 LP on submit | Solstice Circle — Step in | Season: **Longest Day** |
| **May-Crowned** | 3 | Appearance +5, satisfy +4%, +1 LP on submit | May Queen Crowning — Kneel | Season: **Maypole Raising** |
| **Pole-Claimed** | 2 | lust taken ×1.08, +2 LP on submit | Maypole Dance — Be the pole | Season: **Maypole Raising** |
| **Ribbon-Wound** | 2 | Appearance +3, +1 LP on submit | Maypole Dance — Take a ribbon | Season: **Maypole Raising** |
| **Inked Oath** | 3 | Appearance +3, satisfy +3%, +1 LP on submit | Resolution Desk — Write a vow | Season: **Midnight Oath** |
| **Kissed In** | 2 | +2 LP on submit, Appearance +3 | Midnight Kiss — Kiss at twelve | Season: **Midnight Oath** |
| **Page-Bound** | 2 | lust taken ×1.08, +2 LP on submit | Resolution Desk — Be written | Season: **Midnight Oath** |
| **Family-Toasted** | 3 | Appearance +5, satisfy +4%, +1 LP on submit | Found-Family Toast — Raise a cup | Season: **Pride Parade** |
| **Float-Ridden** | 2 | Appearance +3, +1 LP on submit | Pride Parade Float — Climb aboard | Season: **Pride Parade** |
| **Parade Display** | 2 | lust taken ×1.08, +2 LP on submit | Pride Parade Float — Be the decoration | Season: **Pride Parade** |
| **Gift Glow** | 3 | Appearance +4, satisfy +3% | Gift Under the Tree — Unwrap it | Season: **Yule of Surrender** |
| **Kissed Properly** | 2 | +2 LP on submit, Appearance +3 | Under the Mistletoe — Kiss | Season: **Yule of Surrender** |
| **Ribbon-Bound** | 2 | lust taken ×1.08, +2 LP on submit | Gift Under the Tree — Be the gift | Season: **Yule of Surrender** |

## Themed timed rooms, instant events, and traps

These rooms fill the play styles a theme was missing. Timed rooms only grant their condition if you endure them to the end.

| Condition | Floors | What it does | Event and choice | Options needed |
| --- | --- | --- | --- | --- |
| **Font-Kissed** | 2 | satisfy +8%, +1 LP on submit | Endure **Font of Mouths** to the end | **Oral** (`oral`) |
| **Well-Taken** | 2 | lust taken ×1.1, +2 LP on submit | Endure **Well of Taking** to the end | **Vaginal** (`vaginal`) |
| **Well-Pressed** | 2 | AGI -1, +2 LP on submit | Endure **The Slow Press** to the end | **Anal** (`anal`) |
| **Mill-Tender** | 2 | lust taken ×1.08, satisfy +5% | Endure **The Breast Mill** to the end | **Breast Play** (`breast_play`) |
| **Knot-Sore** | 3 | AGI -1, lust taken vs beasts ×1.1 | Endure **Knotting Pit** to the end | **Knotting** (`knotting`) |
| **Breath-Held** | 2 | RES -1, satisfy +10% | Endure **Choir of Hands** to the end | **Breath Play** (`choking`) |
| **Stage-Flushed** | 2 | Appearance +2, +2 LP on submit | Endure **The Open Stage** to the end | **Exhibitionism** (`exhibitionism`) |
| **Mill-Toyed** | 2 | lust taken ×1.1, +1 LP on submit | Endure **The Toy Mill** to the end | **Toys** (`toys`) |
| **Rite-Marked** | 2 | +2 LP on submit, lust taken ×1.08 | Endure **Rite of Claiming** to the end | **Cum Play** (`cum_play`) |
| **Font-Drained** | 2 | RES -1, +2 LP on submit | Endure **Overflow Font** to the end | **Lactation & Milking** (`lactation`) |
| **Rite-Swollen** | 3 | Appearance +2, lust taken ×1.08 | Endure **Rite of Swelling** to the end | **Part Growth** (`growth`) |
| **Bellows-Full** | 2 | AGI -2, max defiance +8 | Endure **The Bellows Room** to the end | **Inflation** (`inflation`) |
| **Clutch-Laden** | 3 | AGI -1, +2 LP on submit | Endure **Clutch Rite** to the end | **Oviposition** (`oviposition`) |
| **Rut-Bred** | 3 | healing ×1.15, +2 LP on submit | Endure **Altar of the Rut** to the end | **Breeding** (`breeding`) |
| **Parlor Gloss** | 3 | Submission +1, RES -1, satisfy +8% | Endure **The Pink Parlor** to the end | **Bimbofication** (`bimbofication`) |
| **Towering** | 3 | STR +2, AGI -2, satisfy +5% | Endure **Hall of the Tall** to the end | **Giant Growth** (`giant`) |
| **Pocket-Sized** | 3 | AGI +2, STR -2, dodge +10% | Endure **Nook of Small Things** to the end | **Shrinking** (`shrinking`) |
| **Feast-Soft** | 3 | max defiance +8, AGI -1 | Endure **The Endless Course** to the end | **Weight Gain** (`weight_gain`) |
| **Moon Pelt** | 4 | STR +1, flee +10%, lust taken vs beasts ×1.1 | Endure **Moon of Fur** to the end | **Furry** (`furry`) |
| **Vat-Gloss** | 2 | AGI -1, satisfy +8% | Endure **The Gloss Vat** to the end | **Latex & Rubber** (`latex`) |
| **Worn by the Room** | 3 | satisfy +10%, +2 LP on submit, AGI -1 | Endure **The Fitting That Walks** to the end | **Living Clothing** (`living_clothing`) |
| **Pool-Lent** | 3 | lust taken ×1.1, +2 LP on submit | Endure **Pool of Other Skins** to the end | **Monster Transformation** (`monster_transformation`) |
| **Counted** | 2 | Submission +1, satisfy +8% | Endure **The Counting Rail** to the end | **Spanking & Discipline** (`spanking`) |
| **Watched Edge** | 2 | orgasms denied, Submission +1 | Endure **The Long Watch** to the end | **Chastity** (`chastity`) |
| **Sole-Blessed** | 2 | Submission +1, +1 LP on submit | Endure **Procession of Soles** to the end | **Feet** (`feet`) |
| **Yard-Trained** | 3 | lust taken vs beasts ×0.9, Submission +1 | Endure **The Yard** to the end | **Petplay** (`petplay`) |
| **Lamp-Soft** | 2 | Submission +2, RES -1 | Endure **The Slow Lamp** to the end | **Hypnosis** (`mind_control`) |
| **Well-Soft** | 3 | Submission +2, RES -1, satisfy +10% | Endure **Well of Soft Thoughts** to the end | **Mindbreak** (`mindbreak`) |
| **Hood-Hush** | 2 | dodge -5%, lust taken ×1.1 | Endure **The Quiet Hood** to the end | **Sensory Deprivation** (`sensory_deprivation`) |
| **Shelf-Kept** | 2 | Submission +1, +2 LP on submit | Endure **The Display Shelf** to the end | **Objectification** (`objectification`) |
| **Square-Shame** | 2 | Appearance +2, +2 LP on submit | Endure **The Little Square** to the end | **Humiliation** (`humiliation`) |
| **Shift-Owned** | 3 | Submission +1, +2 LP on submit | Endure **The Owned Shift** to the end | **Slavery (fantasy)** (`slavery`) |
| **Gallery-Eyed** | 2 | lust taken ×1.1, satisfy +5% | Endure **The Long Gallery** to the end | **Voyeurism** (`voyeurism`) |
| **Pit-Shared** | 2 | +3 LP on submit, lust taken ×1.08 | Endure **The Shared Pit** to the end | **Group Sex** (`group_sex`) |
| **Ring-Glazed** | 2 | +2 LP on submit, Appearance +1 | Endure **The Finish Ring** to the end | **Bukkake** (`bukkake`) |
| **Line-Painted** | 2 | +2 LP on submit, satisfy +5% | Endure **The Finishing Line** to the end | **Facials** (`facials`) |
| **Bench-Strapped** | 2 | Submission +1, +2 LP on submit | Endure **The Strap Bench** to the end | **Strap-ons** (`pegging`) |
| **Stream-Marked** | 2 | +2 LP on submit, lust taken ×1.05 | Endure **The Marking Stream** to the end | **Watersports** (`watersports`) |
| **Sissified** | 3 | Submission +1, AGI +1, STR -1 | Endure **The Pretty Walk** to the end | **Sissification** (`sissification`) |
| **Soft Fall** | 3 | Submission +1, +2 LP on submit, RES -1 | Endure **Font of the Soft Fall** to the end | **Corruption** (`corruption`) |
| **Rite-Inked** | 3 | +2 LP on submit, +1 LP per hit taken | Endure **The Writing Rite** to the end | **Body Writing** (`body_writing`) |
| **Den-Drunk** | 3 | lust taken vs beasts ×1.15, +2 LP on submit | Endure **The Close Den** to the end | **Musk** (`musk`) |
| **Rite-Tempered** | 2 | lust taken ×1.1, satisfy +5% | Endure **Rite of Heat and Cold** to the end | **Temperature Play** (`temperature`) |
| **Scale-Shaken** | 2 | AGI -1, lust taken ×1.1 | Endure **Rite of Scale** to the end | **Size Difference** (`size_difference`) |
| **Named Low** | 2 | Submission +1, +2 LP on submit | Endure **Choir of Names** to the end | **Degradation** (`degradation`) |
| **Shift-Served** | 2 | +2 LP on submit, +1 LP from treasure | Endure **The Long Service** to the end | **Maid Service** (`maid_service`) |
| **Floor Bunny** | 2 | satisfy +10%, Appearance +2 | Endure **The Floor Show** to the end | **Bunny Service** (`bunny_service`) |
| **Ring-Broken** | 3 | flee +10%, Submission +1 | Endure **The Training Ring** to the end | **Pony Play** (`pony_play`) |
| **Rite-Gagged** | 2 | can't flee, Submission +1 | Endure **Rite of Silence** to the end | **Gags & Hoods** (`gags_hoods`) |
| **Rite-Opened** | 2 | AGI -1, lust taken ×1.1 | Endure **Rite of Opening** to the end | **Gaping & Fisting** (`gaping`) |
| **Act-Painted** | 2 | Appearance +2, +2 LP submitting  | Endure **The Long Act** to the end | **Clowns** (`clowns`) |
| **Haunt-Shaken** | 2 | lust taken ×1.1, flee -5% | Endure **The Long Haunt** to the end | **Halloween Scares** (`halloween_scares`); Season: **All Hallows' Heat** |
| **Hour-Stuffed** | 2 | AGI -1, max defiance +6 | Endure **The Stuffing Hour** to the end | **Feast Excess** (`feast_excess`); Season: **Feast of the Willing** |
| **List-Kept** | 2 | Submission +1, +2 LP on submit | Endure **The Long List** to the end | **Naughty List** (`naughty_list`); Season: **Yule of Surrender** |
| **Hour-Broken** | 2 | satisfy +8%, lust taken ×1.08 | Endure **The Broken Hour** to the end | **Broken Resolutions** (`resolutions`); Season: **Midnight Oath** |
| **Ache-Kept** | 2 | lust taken ×1.12, RES -1 | Endure **The Long Ache** to the end | **Heartbreak** (`heartbreak`); Season: **Heartstring Claim** |
| **Float-Kept** | 2 | Appearance +3, +1 LP on submit | Endure **The Long Float** to the end | **Parade Filth** (`parade_filth`); Season: **Carnival of Beads** |
| **Rut Hour** | 3 | lust taken vs plants ×1.1, +2 LP on submit | Endure **The Rutting Hour** to the end | **Spring Rut** (`spring_rut`); Season: **Hare's Hunt** |
| **Joke-Kept** | 2 | trap avoidance -8%, Appearance +2 | Endure **The Long Joke** to the end | **Cruel Pranks** (`cruel_pranks`); Season: **Fool's Trap** |
| **Dance-Bound** | 2 | AGI -1, +2 LP on submit | Endure **The Long Dance** to the end | **Maypole Binding** (`maypole_bind`); Season: **Maypole Raising** |
| **Ring-Revel** | 2 | AGI +1, lust taken ×1.08 | Endure **The Long Ring** to the end | **Fairy Rings** (`fairy_rings`); Season: **Longest Day** |
| **Party-Kept** | 2 | Appearance +3, satisfy +5% | Endure **The Long Afterparty** to the end | **Parade Excess** (`pride_excess`); Season: **Pride Parade** |
| **Mouth-Rushed** | 2 | satisfy +6% | **Rush of Mouths** | **Oral** (`oral`) |
| **Flash-Taken** | 2 | lust taken ×1.1 | **Flash of Taking** | **Vaginal** (`vaginal`) |
| **Sudden Stretch** | 2 | AGI -1 | **Sudden Stretch** | **Anal** (`anal`) |
| **Chest-Rushed** | 2 | lust taken ×1.08 | **Chest Rush** | **Breast Play** (`breast_play`) |
| **Flash-Knotted** | 2 | lust taken vs beasts ×1.1 | **Sudden Knot** | **Knotting** (`knotting`) |
| **Coil-Flashed** | 2 | lust taken ×1.1 | **Sudden Coil** | **Tentacles** (`tentacles`) |
| **Flash-Bound** | 2 | AGI -1, flee -10% | **Sudden Bind** | **Bondage** (`bondage`) |
| **Breath-Stolen** | 2 | RES -1 | **Stolen Breath** | **Breath Play** (`choking`) |
| **Heat-Flashed** | 2 | lust taken ×1.15 | **Sudden Heat** | **Aphrodisiacs** (`aphrodisiacs`) |
| **Flash-Ridden** | 2 | Submission +1 | **Sudden Rider** | **Possession** (`possession`) |
| **Flash-Glazed** | 2 | +2 LP on submit | **Sudden Glaze** | **Cum Play** (`cum_play`) |
| **Flash-Bred** | 2 | healing ×1.1 | **Sudden Rut** | **Breeding** (`breeding`) |
| **Pink Flash** | 2 | Submission +1, RES -1 | **Pink Flash** | **Bimbofication** (`bimbofication`) |
| **Towering** | 3 | STR +2, AGI -2 | **Sudden Height** | **Giant Growth** (`giant`) |
| **Pocket-Sized** | 3 | AGI +2, STR -2 | **Sudden Small** | **Shrinking** (`shrinking`) |
| **Flash-Soft** | 2 | AGI -1, max defiance +6 | **Sudden Softness** | **Weight Gain** (`weight_gain`) |
| **Flash-Pelt** | 3 | AGI +1, lust taken vs beasts ×1.1 | **Sudden Pelt** | **Furry** (`furry`) |
| **Flash-Sealed** | 2 | AGI -1 | **Sudden Seal** | **Latex & Rubber** (`latex`) |
| **Flash-Worn** | 2 | satisfy +8% | **Sudden Outfit** | **Living Clothing** (`living_clothing`) |
| **Flash-Formed** | 3 | lust taken ×1.1 | **Sudden Other Skin** | **Monster Transformation** (`monster_transformation`) |
| **Flash-Brink** | 2 | orgasms denied | **Sudden Brink** | **Orgasm Denial** (`denial`) |
| **Flash-Locked** | 2 | orgasms denied, Submission +1 | **Sudden Lock** | **Chastity** (`chastity`) |
| **Flash-Pet** | 2 | Submission +1 | **Sudden Collar** | **Petplay** (`petplay`) |
| **Flash-Dropped** | 2 | Submission +2 | **Sudden Drop** | **Hypnosis** (`mind_control`) |
| **Flash-Softmind** | 2 | RES -1, satisfy +10% | **Sudden Soft** | **Mindbreak** (`mindbreak`) |
| **Flash-Dark** | 2 | lust taken ×1.1 | **Sudden Dark** | **Sensory Deprivation** (`sensory_deprivation`) |
| **Flash-Used** | 2 | +2 LP on submit | **Sudden Use** | **Objectification** (`objectification`) |
| **Flash-Shame** | 2 | Appearance +2 | **Sudden Audience** | **Humiliation** (`humiliation`) |
| **Flash-Owned** | 2 | Submission +1 | **Sudden Owner** | **Slavery (fantasy)** (`slavery`) |
| **Flash-Seen** | 2 | lust taken ×1.08 | **Sudden Window** | **Voyeurism** (`voyeurism`) |
| **Flash-Shared** | 2 | +2 LP on submit | **Sudden Crowd** | **Group Sex** (`group_sex`) |
| **Flash-Painted** | 2 | +2 LP on submit | **Sudden Finish** | **Bukkake** (`bukkake`) |
| **Flash-Faced** | 2 | +1 LP on submit | **Sudden Stripe** | **Facials** (`facials`) |
| **Flash-Strapped** | 2 | Submission +1 | **Sudden Strap** | **Strap-ons** (`pegging`) |
| **Flash-Marked** | 2 | +1 LP on submit | **Sudden Mark** | **Watersports** (`watersports`) |
| **Flash-Overstim** | 2 | lust taken ×1.12 | **Sudden Overload** | **Overstimulation** (`overstimulation`) |
| **Flash-Tickled** | 2 | AGI +1 | **Sudden Feathers** | **Tickling** (`tickling`) |
| **Sissified** | 3 | Submission +1, AGI +1 | **Sudden Lace** | **Sissification** (`sissification`) |
| **Flash-Tainted** | 2 | Submission +1, +2 LP on submit | **Sudden Taint** | **Corruption** (`corruption`) |
| **Flash-Inked** | 2 | +2 LP on submit | **Sudden Ink** | **Body Writing** (`body_writing`) |
| **Flash-Musk** | 2 | lust taken vs beasts ×1.1 | **Sudden Musk** | **Musk** (`musk`) |
| **Flash-Tempered** | 2 | lust taken ×1.08 | **Sudden Contrast** | **Temperature Play** (`temperature`) |
| **Flash-Scaled** | 2 | lust taken ×1.1 | **Sudden Scale** | **Size Difference** (`size_difference`) |
| **Flash-Named** | 2 | Submission +1 | **Sudden Names** | **Degradation** (`degradation`) |
| **Flash-Served** | 2 | +2 LP on submit | **Sudden Service** | **Maid Service** (`maid_service`) |
| **Flash-Bunny** | 2 | satisfy +8% | **Sudden Bunny** | **Bunny Service** (`bunny_service`) |
| **Flash-Bitted** | 2 | Submission +1 | **Sudden Bit** | **Pony Play** (`pony_play`) |
| **Flash-Gagged** | 2 | can't flee | **Sudden Gag** | **Gags & Hoods** (`gags_hoods`) |
| **Flash-Gaped** | 2 | AGI -1 | **Sudden Open** | **Gaping & Fisting** (`gaping`) |
| **Flash-Pranked** | 2 | Appearance +1 | **Sudden Act** | **Clowns** (`clowns`) |
| **Flash-Haunted** | 2 | lust taken ×1.1 | **Sudden Haunt** | **Halloween Scares** (`halloween_scares`); Season: **All Hallows' Heat** |
| **Flash-Stuffed** | 2 | AGI -1 | **Sudden Stuffing** | **Feast Excess** (`feast_excess`); Season: **Feast of the Willing** |
| **Flash-Listed** | 2 | Submission +1 | **Sudden Coal** | **Naughty List** (`naughty_list`); Season: **Yule of Surrender** |
| **Flash-Vow** | 2 | lust taken ×1.08 | **Sudden Break** | **Broken Resolutions** (`resolutions`); Season: **Midnight Oath** |
| **Flash-Ache** | 2 | lust taken ×1.1 | **Sudden Ache** | **Heartbreak** (`heartbreak`); Season: **Heartstring Claim** |
| **Flash-Beads** | 2 | Appearance +2 | **Sudden Beads** | **Parade Filth** (`parade_filth`); Season: **Carnival of Beads** |
| **Flash-Rut** | 2 | lust taken vs plants ×1.1 | **Sudden Rut** | **Spring Rut** (`spring_rut`); Season: **Hare's Hunt** |
| **Flash-Joke** | 2 | trap avoidance -5% | **Sudden Punchline** | **Cruel Pranks** (`cruel_pranks`); Season: **Fool's Trap** |
| **Flash-Ribbons** | 2 | AGI -1 | **Sudden Ribbons** | **Maypole Binding** (`maypole_bind`); Season: **Maypole Raising** |
| **Flash-Ring** | 2 | AGI +1 | **Sudden Ring** | **Fairy Rings** (`fairy_rings`); Season: **Longest Day** |
| **Flash-Glitter** | 2 | Appearance +2 | **Sudden Glitter** | **Parade Excess** (`pride_excess`); Season: **Pride Parade** |
| **Plate-Knelt** | 2 | satisfy +6% | **Kneeling Plate** trap | **Oral** (`oral`) |
| **Tile-Taken** | 2 | lust taken ×1.08 | **Taking Tile** trap | **Vaginal** (`vaginal`) |
| **Slick-Taken** | 2 | AGI -1 | **Oil Slick** trap | **Anal** (`anal`) |
| **Rail-Groped** | 2 | lust taken ×1.06 | **Groping Rail** trap | **Breast Play** (`breast_play`) |
| **Snare-Knotted** | 2 | lust taken vs beasts ×1.1 | **Knot Snare** trap | **Knotting** (`knotting`) |
| **Plate-Coiled** | 2 | lust taken ×1.08 | **Coil Plate** trap | **Tentacles** (`tentacles`) |
| **Snare-Bound** | 2 | AGI -1 | **Rope Snare** trap | **Bondage** (`bondage`) |
| **Wire-Held** | 2 | RES -1 | **Collar Wire** trap | **Breath Play** (`choking`) |
| **Vent-Heated** | 2 | lust taken ×1.12 | **Sweet Vent** trap | **Aphrodisiacs** (`aphrodisiacs`) |
| **Step-Ridden** | 2 | Submission +1 | **Rider Step** trap | **Possession** (`possession`) |
| **Plate-Toyed** | 2 | lust taken ×1.08 | **Toy Plate** trap | **Toys** (`toys`) |
| **Trap-Glazed** | 2 | +1 LP on submit | **Glaze Trap** trap | **Cum Play** (`cum_play`) |
| **Step-Milked** | 2 | +1 LP on submit | **Milk Step** trap | **Lactation & Milking** (`lactation`) |
| **Plate-Swollen** | 2 | Appearance +1 | **Swell Plate** trap | **Part Growth** (`growth`) |
| **Plate-Pumped** | 2 | AGI -1 | **Pump Plate** trap | **Inflation** (`inflation`) |
| **Snare-Laden** | 2 | AGI -1 | **Clutch Snare** trap | **Oviposition** (`oviposition`) |
| **Plate-Bred** | 2 | healing ×1.1 | **Rut Plate** trap | **Breeding** (`breeding`) |
| **Plate-Pink** | 2 | RES -1 | **Pink Plate** trap | **Bimbofication** (`bimbofication`) |
| **Towering** | 3 | STR +2, AGI -2 | **Tall Door** trap | **Giant Growth** (`giant`) |
| **Plate-Soft** | 2 | AGI -1 | **Soft Plate** trap | **Weight Gain** (`weight_gain`) |
| **Snare-Pelt** | 2 | AGI +1 | **Pelt Snare** trap | **Furry** (`furry`) |
| **Plate-Glossed** | 2 | AGI -1 | **Gloss Plate** trap | **Latex & Rubber** (`latex`) |
| **Snare-Worn** | 2 | satisfy +6% | **Hanger Snare** trap | **Living Clothing** (`living_clothing`) |
| **Plate-Formed** | 2 | lust taken ×1.08 | **Skin Plate** trap | **Monster Transformation** (`monster_transformation`) |
| **Wire-Counted** | 2 | Submission +1 | **Paddle Wire** trap | **Spanking & Discipline** (`spanking`) |
| **Plate-Brink** | 2 | orgasms denied | **Brink Plate** trap | **Orgasm Denial** (`denial`) |
| **Step-Locked** | 2 | orgasms denied | **Lock Step** trap | **Chastity** (`chastity`) |
| **Plate-Soled** | 2 | Submission +1 | **Sole Plate** trap | **Feet** (`feet`) |
| **Snare-Pet** | 2 | Submission +1 | **Collar Snare** trap | **Petplay** (`petplay`) |
| **Plate-Dropped** | 2 | Submission +1 | **Trigger Plate** trap | **Hypnosis** (`mind_control`) |
| **Well-Softstep** | 2 | RES -1 | **Soft Well** trap | **Mindbreak** (`mindbreak`) |
| **Snare-Hooded** | 2 | lust taken ×1.08 | **Hood Snare** trap | **Sensory Deprivation** (`sensory_deprivation`) |
| **Plate-Shelved** | 2 | +1 LP on submit | **Shelf Plate** trap | **Objectification** (`objectification`) |
| **Wire-Shamed** | 2 | Appearance +1 | **Crowd Wire** trap | **Humiliation** (`humiliation`) |
| **Plate-Tagged** | 2 | Submission +1 | **Tag Plate** trap | **Slavery (fantasy)** (`slavery`) |
| **Wire-Watched** | 2 | lust taken ×1.06 | **Window Wire** trap | **Voyeurism** (`voyeurism`) |
| **Plate-Shared** | 2 | +2 LP on submit | **Crowd Plate** trap | **Group Sex** (`group_sex`) |
| **Ring-Stained** | 2 | +1 LP on submit | **Finish Ring** trap | **Bukkake** (`bukkake`) |
| **Plate-Striped** | 2 | +1 LP on submit | **Stripe Plate** trap | **Facials** (`facials`) |
| **Snare-Strapped** | 2 | Submission +1 | **Harness Snare** trap | **Strap-ons** (`pegging`) |
| **Plate-Drained** | 2 | +1 LP on submit | **Drain Plate** trap | **Watersports** (`watersports`) |
| **Plate-Overloaded** | 2 | lust taken ×1.1 | **Overload Plate** trap | **Overstimulation** (`overstimulation`) |
| **Sissified** | 3 | Submission +1 | **Lace Snare** trap | **Sissification** (`sissification`) |
| **Plate-Tainted** | 2 | Submission +1 | **Taint Plate** trap | **Corruption** (`corruption`) |
| **Plate-Musked** | 2 | lust taken vs beasts ×1.08 | **Musk Plate** trap | **Musk** (`musk`) |
| **Plate-Scaled** | 2 | lust taken ×1.08 | **Scale Plate** trap | **Size Difference** (`size_difference`) |
| **Wire-Named** | 2 | Submission +1 | **Name Wire** trap | **Degradation** (`degradation`) |
| **Snare-Served** | 2 | +1 LP on submit | **Apron Snare** trap | **Maid Service** (`maid_service`) |
| **Plate-Bunny** | 2 | satisfy +6% | **Bunny Plate** trap | **Bunny Service** (`bunny_service`) |
| **Snare-Bitted** | 2 | Submission +1 | **Bit Snare** trap | **Pony Play** (`pony_play`) |
| **Plate-Gagged** | 2 | can't flee | **Gag Plate** trap | **Gags & Hoods** (`gags_hoods`) |
| **Plate-Opened** | 2 | AGI -1 | **Open Plate** trap | **Gaping & Fisting** (`gaping`) |
| **Plate-Honked** | 2 | Appearance +1 | **Horn Plate** trap | **Clowns** (`clowns`) |
| **Wire-Haunted** | 2 | lust taken ×1.08 | **Haunt Wire** trap | **Halloween Scares** (`halloween_scares`); Season: **All Hallows' Heat** |
| **Plate-Gravied** | 2 | AGI -1 | **Gravy Plate** trap | **Feast Excess** (`feast_excess`); Season: **Feast of the Willing** |
| **Wire-Listed** | 2 | Submission +1 | **Coal Wire** trap | **Naughty List** (`naughty_list`); Season: **Yule of Surrender** |
| **Plate-Vowed** | 2 | lust taken ×1.06 | **Vow Plate** trap | **Broken Resolutions** (`resolutions`); Season: **Midnight Oath** |
| **Plate-Ached** | 2 | lust taken ×1.08 | **Ache Plate** trap | **Heartbreak** (`heartbreak`); Season: **Heartstring Claim** |
| **Wire-Beaded** | 2 | Appearance +2 | **Bead Wire** trap | **Parade Filth** (`parade_filth`); Season: **Carnival of Beads** |
| **Plate-Mossed** | 2 | lust taken vs plants ×1.08 | **Moss Plate** trap | **Spring Rut** (`spring_rut`); Season: **Hare's Hunt** |
| **Plate-Joked** | 2 | trap avoidance -5% | **Joke Plate** trap | **Cruel Pranks** (`cruel_pranks`); Season: **Fool's Trap** |
| **Wire-Ribboned** | 2 | AGI -1 | **Ribbon Wire** trap | **Maypole Binding** (`maypole_bind`); Season: **Maypole Raising** |
| **Plate-Ringed** | 2 | AGI +1 | **Ring Plate** trap | **Fairy Rings** (`fairy_rings`); Season: **Longest Day** |
| **Plate-Glittered** | 2 | Appearance +2 | **Glitter Plate** trap | **Parade Excess** (`pride_excess`); Season: **Pride Parade** |

→ [Content options](Content-Options.md) · [Curses](Curses.md) · [Marks](Marks.md) · [Combat](../Gameplay/Combat.md) · [Calendar](../Calendar/Index.md)
