# The Ninth Oath: Mechanics Spec

[Documentation](README.md) · [Chapter gates](chapters.md) · [Combat AI](combat_ai.md) · [World](world_building.md) · [Testing](testing.md)

These rules take precedence over the [original combat design](archive/original_design_notes.md). The [balance record](testing.md#school-balance) compares preset decks with both starting hands and opening orders.

## 1. Core Loop

1. Spend time (3 action slots per day): meditate, fight, travel, take part in school tasks.
2. Fight beasts in the Hollow Maw through Rift Gates, and cultivators in tasks and duels.
3. Fill stage XP, hit a Bottleneck, pay for a stage breakthrough.
4. Within each realm, finish its chapter briefing, story expedition and testimony. At the Late-stage bottleneck, prepare the existing materials, confront that chapter's named realm boss, and finish the resolution before rising a realm.
5. At each new realm, finish NPC quests to unlock stronger cards.
6. Reach the Half Step (Realm 9 Late) and finish Chapter 9 preparations before the thirty-year Great Breach deadline.

### Current battle rules and controls

This section records the current playtest rules where they supersede the original design notes.

- The second fighter begins with Shield equal to 12.5% of max HP, rounded to the nearest point. This is added to any encounter-specific opening Shield before either fighter acts. Normal Shield decay applies on the fighter’s first turn, and their opening Qi recovery grants +1 Qi up to the usual cap.
- Heaven’s Wrath begins in round 12. At the start of each fighter’s turn it deals true damage equal to 4% of that fighter’s max HP, increasing by four percentage points each round. The round-20 decision happens before the next tick. [Battle engine](../rules/battleEngine.gd) · [Constants](../data/config.gd)
- In an Arena two-game set, the fighters keep their decks and seed and each opens one game. A 1–1 set is a draw. In an individual duel that reaches the round-20 backstop, the higher remaining HP percentage wins. An exact tie goes to the fighter who opened second.
- The exhibition deck editor lists all player cards unlocked at the selected realm. Decks can mix schools and use 8 cards at Realm 1, 10 at Realms 2–3, or 12 at Realm 4 and above. The editor checks the usual copy, defense, Qi-cost, and synergy requirements before enabling **Use Deck**.
- AI Arena uses one match realm for both fighters and keeps separate edits per fighter, main school, and realm during the Arena session. **Compare AIs** uses the first fighter’s deck for both agents. The combat tutorial uses its scripted decks.
- Enemy Intent shows Minimax's tactical priority. Bosses shift to Press at 65% HP and Last stand at 30%. After boss turns 1, 4, 7 and so on, a heavy-art warning can appear. Deal the indicated HP damage before the next boss turn to change its priority to defense. A winning move can still override that preference. [Phase rules and search limits](combat_ai.md#boss-phases-and-interruption)
- In Boss Duels, select a boss and use **Edit Deck** before starting. Trial’s **Match Boss** option uses the boss’s realm and stage. Selecting a specific realm starts the player at that realm’s Early stage. Campaign Rematches use the saved character’s realm and main school and start with a valid saved deck or the realm preset. Edits apply to exhibition battles during the Boss Duels session.
- End Turn replaces the battle Meditate action. Both fighters recover 2 Qi up to their maximum and draw one card if the hand has fewer than seven cards and a draw is available. Clear Spirit grants an extra Qi in round one. Overworld cultivation meditation still spends an action slot and grants XP.
- Click a playable card to use it. The remaining hand lowers and straightens during skill animations, then fans out when control returns to the player. During the enemy turn, click a card to raise the hand for inspection and click that same card again to lower it.
- Each school art declares its release motion. Tier I cards charge for 0.50 seconds, release over 0.70 seconds, and resolve in a 0.30-second impact. Tiers II and III take 1.65 and 1.90 seconds, with longer charges and larger finishes. Sideways art crosses the arena, with waves and rolling boulders following ground level. Diagonal slashes rise toward the opponent and angled drops descend from the caster’s side. Pillars grow from the designated fighter’s feet, straight drops fall from overhead, and seals form in place. Guard and movement effects can gather around the caster, with a separate flash at the defender on a successful hit. The HUD reveals resolved HP and Shield at impact. Multi-hit cards show successive bursts while the main art plays one continuous impact sequence. Basic Strike uses a short swing, and Beast and Bandit attack cards without dedicated art use the shared slash at the defender.
- Stationary attack effects appear on the defender even when the card also buffs its caster. Self-only effects such as Qi Shield appear on the caster. Intent Release gathers at the defender’s feet and bursts upward.
- Directional movement effects such as Lightning Step and Ripple Slip travel across the arena and fade at the opposing fighter. The caster receives the card’s Evade. A damaging projectile that is fully evaded dissipates short of the defender.
- HP damage shows a red slash at the affected fighter and a floating red number for the HP actually lost after Shield. A multi-hit card shows the total HP lost across its hits. Fully absorbed hits use the guard reaction.
- Hover a status icon for its description and, where applicable, its stack count and remaining turns.
- Dawn Edge applies Bleed and builds Intent, Twin Gleam applies two Bleed, and Poised Stance counters while building Shield and Intent. The same timed stacks appear in the HUD and feed Quick Reaping, Phantom Blade Rain, Orbiting Swords and Intent Release. A Sword card that lands at least two hits generates one Intent once per turn. Bleed deals 3.5% of the attacker’s ATK per stack at the afflicted turn start and loses one stack. Intent adds 6% damage per stack to Sword arts and Basic Strike.
- Detonators keep their base attack and add damage for each stack spent on the first landed hit. A fully evaded attack leaves both fighters' stacks and conversion Shield intact. Hits absorbed by Shield still apply their marks. Shield Burst has base damage and spends only enough Shield to reach its conversion cap. Heavy arts and Divine cards normally gain damage from up to four existing enemy stacks. Orbiting Swords can spend five Bleed and Meteor Shower can spend six Burn. Razor Storm also spends Tailwind for 15% ATK per stack. Divine cards become available on turn three or four, then Exhaust after use. Total damage per card is capped at 40% of the target’s max HP.
- Thunder hits gain 7.5% damage per Shock and preserve it for Thunder detonators. Other hits, including Basic Strike, discharge Shock for 12% per stack. Frost reduces damage by 4% per stack and remains available when the target Freezes. Finger's Seal spends three stacks to drain one Qi at turn start, while Void Burst Strike and Void Sundering Finger provide stronger Qi disruption after setup.
- Tailwind adds 4% Wind damage per stack. At two or more Buffet, the first card costs one extra Qi. Paying that extra Qi spends one Buffet. Checking legality, free assists and subsequent cards leave the count alone.
- Each Gash adds 2.5% Blade damage. Each Internal Injury adds 7% Palm damage. Spear attacks ignore seven percentage points of damage reduction. Rend removes three more points per stack for all attacks, down to zero reduction. Fist converts 10% of its damage to Shield before the target absorbs damage.
- Burn increases Fire damage by 4.5% per stack and ticks for 4.5% of the attacker’s ATK per stack. Poison deals 1% of the target’s max HP per stack before Shield. Bloom heals 0.75% of the holder’s max HP per stack. Earth retains 68% of Shield at turn start, and Stone Skin adds six percentage points of damage reduction per stack within the usual cap.
- Iron Knuckle deals 57% ATK and grants 24% ATK as Shield in addition to the Fist passive. Twin Gleam hits twice for 55% ATK each. Gleam Dash deals 45% ATK, builds one Intent and draws one card. Piercing Point deals 78% ATK and Pebble Shot deals 83% ATK. Open the Gate, Charge Up and Kindle Flame deal 70% ATK. Harden Skin deals 72% ATK. See the [preset deck comparison](testing.md#school-balance).

## 2. World Map Data

Total map: 1,620 area units. The Twelve Dominions cover 1,200 units (12 regions of 100). The Hollow Maw covers 420 units, which is 35 percent of the dominions combined and inside the 30 to 40 percent target.

Dominion grid, west to east, north to south:
* North row: Wind, Thunder, Spear, Blade
* Middle row: Wood, Palm, Sword, Fist
* South row: Water, Earth, Finger, Fire

Each dominion has:
* 1 main city (hub with all services)
* 3 villages (limited services)
* 1 Rift Gate in every settlement (48 gates in total)

Settlement IDs remain in `data/tianxuWorld.gd`; the current cast and campaign are in [story.md](story.md). Use the format dominion_city, dominion_village1 and so on.

## 3. Settlement Services

Main city:
* School Hall: card collection, deck builder and card unlock quests. The home capital's quests go through the School Registrar.
* Pillar Hall: audience with the Pillar, story progression and Reputation quests. The chosen school's instructor acts as the home steward after the opening.
* Alchemist: special pills and elixirs for realm advancement
* Market Hall: general supplies and basic pills
* Meditation Hall: meditate and seclusion
* Training Ground and Sparring Ring: talk to the coach to enter the city tournament
* Rift Gate
* Breakthrough Altar: opens when a realm chain is ready

Village:
* Rift Gate
* A Task Hall with a Task Giver who offers a dispatch and the village challenge
* A small shop (basic pills)
* A school branch and outdoor training ground

Both layouts include a walk-in inn, a restaurant with local dialogue, and homes with residents. A village inn offers meditation and stage breakthroughs. In the campaign panel, the illustrated settlement directory shows where these services are. Enter the building and talk to its attendant to use a service. [Settlement layouts](world_building.md#9-settlement-generation)

Entering a Border Pass or arriving at a different settlement uses one action slot each. Walking on the mainland, leaving a pass or settlement, and returning to the same settlement before visiting another are free. From Realm 4, interacting with the capital's Lantern Tower opens the network and allows travel to a visited capital for one slot. The atlas opened with M shows your position, settlement locations and pass mouths. [Travel and gate layout](world_building.md#10-routes-border-passes-and-the-seal-wall)

Rift Gate use is free and does not cost a trip.

## 4. Time and the Great Breach

A day has three action slots. Meditation, a battle and an ordinary paid trip each use one slot. Dialogue and quest acceptance do not spend slots.

- Seclusion spends 30, 90, 180 or 365 days. XP equals the number of days times twice that stage's meditation XP, without Qi Fatigue. No battles occur during seclusion.
- A stage breakthrough takes three days. Realm preparation takes seven days for Foundation and thirty days thereafter.
- Losing a realm-boss duel retains gate items and imposes a one-day retry cooldown.

The opening fracture of the Twelvefold Seal starts a deadline of 10,950 days, or thirty years of 365 days. The HUD shows time remaining, with warnings at ten, five and one year. The trigger is a publicly visible breach; it does not depend on anyone revealing the protagonist's origin. The internal `harvest_start` and `HARVEST_DAYS` names remain compatible with existing saves.

At expiry, a player who has not reached Ascension Late and completed Chapter 9 preparations receives **The Broken Sky** ending. An eligible player enters the same final-quest flow used by manual entry: revelation, informed choice, then Ravak. No deadline or reload path bypasses that revelation. A final defeat at the deadline ends the run. The clock is never reset by loading.

The protagonist starts at eighteen. Age thereafter follows elapsed time; an unsuccessful thirty-year run must not still call the protagonist eighteen. The earlier six-to-ten-year median completion target remains a playtest target, not a measured result for the rewritten campaign.

## 5. Player Setup and School Choice

At creation the player picks:
* A name and appearance
* One of the 12 schools (this is the home school and decides the mentor)
* A stat share preset (default Balanced, 0.25 each)

Starting state follows the notes: Realm 1 Early, one school, two copies each of that school's A1, A2, A3 and Motion cards, and two Qi Shield.

The mentor is the Pillar of the home school. The opening uses changing speakers and portraits, begins with an ordinary teacher–student conversation, and ends with the mentor holding the broken seal while the hero helps evacuate the gate. It costs no action slots. The living instructor later attends the home Pillar Hall; the dead mentor does not respawn. The default name is Shen Yu, while custom names and male/female appearances remain supported. [Cast and opening](story.md)

At Golden Core the player becomes the home school's relief steward, responsible for displaced people and supplies. Senior elders retain military command. The existing audience and Lantern Network unlocks remain. At Ascension the hero is prepared to carry the vacant seal seat; its final use depends on the ending.

Free travel: the player may visit any dominion at any time.

School Reputation: each dominion tracks Reputation from 0 to 5. The home school starts at 3. Others start at 0. Each village task gives +1 (3 per dominion), a city tournament win gives +1, and the Pillar Hall audience gives +1. Reputation gates cards from other schools (section 10).

## 6. The Hollow Maw: Zones and Depths

The Maw has 9 zones, one per realm. Each zone has 10 depths.

Zone sizes in area units: Zone 1 is 20, Zone 2 is 25, Zone 3 is 30, Zone 4 is 35, Zone 5 is 40, Zone 6 is 45, Zone 7 is 55, Zone 8 is 70 and Zone 9 is 100. The total is 420.

Zone names: 1 Ashgrass Fringe, 2 Hollowroot Marsh, 3 Glasshide Badlands, 4 Cinder Furnace, 5 Drowned Sky Lake, 6 Fangspine Ridge, 7 Whisper Archive, 8 Voidtooth Rift, 9 Ravak's Throne Maw.

Voidtooth’s Earth and Fist beasts carry the Armored prefix. They and the Voidtooth Depth Lord open with five Stone Skin stacks for one turn. This creates a window above 40% damage reduction for Siege Breaker. Heaven Piercer counts only armored opponents in this zone.

The Rift Gate shows regional map cards in three or four columns. Each region name sits below a preview of its first depth. Locked cards are darkened and show a padlock and the unlock requirement. Select an available region, choose a depth, and use Enter Map or Quick Hunt.
* Zone n unlocks when the player reaches Realm n.
* Depth 1 of an unlocked zone is open. Depth d unlocks after clearing depth d minus 1 three times.
* Zone 9 is reserved for Chapter 9 story encounters and the final quest. Ordinary exploration does not open a shortcut to Ravak.

Beast level (stage index k, from the notes):
* Zone n depths 1 to 3: k = 3n minus 2 (Early)
* Depths 4 to 7: k = 3n minus 1 (Mid)
* Depths 8 to 10: k = 3n (Late)

Beasts follow the same Cultivator generation as NPCs. Each beast has a clan (one of 12, matching the 12 schools) and uses that school as the main school gene. Beasts fight with the same card rules. Each depth mixes 3 clans.

Quick Hunt costs one action slot. At Depth 10 in Zones 1–8 it challenges the Depth Lord. On foot, seek out the named Lord. Ordinary beasts and encounters in the grass on that floor still grant normal hunt rewards. Only a Lord grants a Depth Lord Core, guaranteed card selection when an eligible card exists, credit for Lord objectives and a Depth 10 clear for Boss Duels. Fangspine’s Lord also grants a Spirit Trial Token. Existing saved clears are retained.

Rewards per battle:
* Battle XP: base times the realm gap multiplier from the notes
* Spirit Stones
* Comprehension (card loot): one card per battle at most (notes)
* Gate materials from deeper depths: Qi Essences, treasures, Qi orbs, Dao fragments, spirit trial tokens

Beast Tides (optional event): every 30 days, a random village is attacked. The player may defend over 5 waves for Reputation and a bonus drop. If ignored, the village loses a shop item for 10 days.

Starting XP numbers (Decision, to tune):
* Battle XP at equal stage = 20 times 1.22 to the power (k minus 1)
* Meditation XP = 8 times 1.22 to the power (k minus 1)
* XP to fill stage k = 1,200 times 1.22 to the power (k minus 1)

## 7. Stage Breakthrough

The notes apply unchanged: Bottleneck stalls XP, costs (Spirit Stones plus stage pill) are paid every attempt, success starts at 70 percent and rises 10 percent per failure, the fourth attempt is certain, each failure loses 10 percent of that stage's XP, and the base pill is always buyable.

## 8. Realm chapters and breakthrough requirements

There are nine chapters and exactly nine playable realms. The chapter number names the **current** realm: Chapter 1 ends while the player is in Qi Gathering, then permits Foundation. Sovereign is a post-ending power state, not a tenth chapter.

Every chapter contains five saved main quests. Chapters 1–8 use briefing → story expedition → testimony → realm-boss challenge → resolution. The expedition is a dedicated authored combat encounter. Its scene explains the rescue, evidence or tactical objective, and the testimony records the result. Ordinary hunts, exhibition duels and school quests cannot substitute for it.

The final two quests additionally require the existing cultivation and material rules. Early-to-Mid and Mid-to-Late breakthroughs remain available before chapter completion; only advancement into another realm is chapter-gated. Otherwise a player could never reach the Late-stage boss.

| Chapter / current realm | Antagonist and realm boss | Additional preparation before the challenge | Next realm |
|---|---|---|---|
| 1 · Qi Gathering | Duan Jinheng, the Broken Spear | Foundation Pill; Mortal/Earthly/Heavenly path; seven days of seclusion | Foundation |
| 2 · Foundation | Xie Canglan, the Glass Magistrate | Four treasures, Condensation Elixir, school affinity; thirty days of seclusion | Crystal Condensation |
| 3 · Crystal Condensation | Pei Shouyuan, the Furnace Warden | Core grade materials; home audience; thirty days of seclusion | Golden Core |
| 4 · Golden Core | Wen Qingshu, the Drowned Sage | Soul Elixir, soul path and aura; home audience; thirty days of seclusion | Nascent Soul |
| 5 · Nascent Soul | Lu Hongzhao, the Beast Slayer | Three spirit trials; passive choice; thirty days of seclusion | Spirit Severing |
| 6 · Spirit Severing | Zhao Mingxu, Keeper of Erased Names | Three Dao fragments; archive record; thirty days of seclusion | Dao Comprehension |
| 7 · Dao Comprehension | Yan Shouque, the Hollow Regent | Relief council's Void anchor relic and refinement choice; thirty days of seclusion | Void Refinement |
| 8 · Void Refinement | Gu Wuxiang, the Unwritten Judge | Final tribulation preparation; thirty days of seclusion | Ascension |
| 9 · Ascension | Ravak, the Myriad Beast God | Chapter preparations; Ascension Late; final-quest revelation; informed path choice | Ending |

Chapter 7’s council issues the **Void Anchor**. Chapter 8 recovers the mentor’s impounded **Void Relic** and personal letter without revealing the protagonist’s origin. The inventory retains `void_relic` as the old save key for the council’s anchor. Likewise, `core_orb` appears as **Qi Orb** in the bag, preparation checklist and delivery request. Gu Wuxiang copies the player’s school from recorded techniques.

The existing path costs remain: Mortal Foundation needs its pill; Earthly adds three Qi Essence types; Heavenly adds three treasures and all six Essence types. Core grades require 2 treasures for fifth grade, 3 treasures/2 orbs for fourth, 4/3 for third, 5/4 for second, and 6/6 for first; their max-Qi bonuses run from zero to four. Soul and other choices retain their configured requirements and bonuses.

Some material expeditions reach a zone above ordinary exploration access through the settlement Quests panel. The preparation panel names the material source or city alchemist and shows missing items for each disabled path. It also directs the player to the home Pillar Hall, Authentication Desk, Void Anchor Station, or home Breakthrough Altar when required. The dedicated story expedition and the repeatable material expeditions track separate objectives.

In Chapter 5, the Quests panel sends the player to three Depth 10 Fangspine trials at Spirit Severing Mid, the same stage used by other material expeditions in their respective realms. Ironhide starts with 10% extra Shield, Rushing Spirit starts with two extra Qi, and Fangspine Duel has neither bonus. Each win grants a trial token. Quick Hunt and exploration still face the ordinary Late-stage Lord.

See [the chapter implementation contract](chapters.md) for validation, scene completion and save recovery, and [the full story](story.md) for every main quest and dialogue scene.

## 9. Breakthrough Prompt and Ascension Map

When the chapter testimony, Late-stage bottleneck, material requirements and preparation are complete, show this prompt:

"Your cultivation has reached the threshold of the [Realm Name]. Begin your breakthrough now?"

* Accept: confirm that gate items are in the bag, then show a loading transition and teleport the player to the Ascension Map.
* Not yet: close the prompt. The player can reopen it from the Breakthrough Altar or the quest log at any time.

Ascension Map rules:
* A closed arena with no beasts, no shops and no other NPCs.
* The map is the same for all players. Each chapter has its own named antagonist, introduced through the chapter's scenes; the original altar layouts and stable encounter IDs are retained.
* The chapter's confrontation dialogue must finish before the tribulation duel starts. The boss is the top offline genome for that realm at 1.0 times budget with maximum search depth (notes). No stat cheating.
* Win: validate the exact active chapter encounter, record its victory, and show the resolution scene. Only after that scene finishes does one transaction consume gate items, finish the chapter, increment the realm, apply its existing unlocks and restore HP. Replayed callbacks cannot spend items or advance again. The player returns to the settlement they left.
* Lose: no death, items are kept, the player returns to the settlement they left, a 1 day cooldown starts and then the prompt can be reopened.
* Retry limit: none.

### Village Dispatches

Talk to the Task Giver inside a village Task Hall to accept that village’s dispatch. Interact with the Notice Board in the same dominion’s capital to deliver it. Each dispatch awards 15 spirit stones once. Talking, accepting and turning in a dispatch cost no action slots. Normal arrival costs apply during travel. Active and completed dispatches are saved.

The Main Quest log shows the numbered chapter, five-quest checklist, current objective and the action that progresses it. While walking, a gold waypoint follows the main quest from the current area's exit to the correct building, NPC or object. The Town tab can track a specific entrance until the player reaches it or chooses **Follow Main Quest**. The Journal shows completed scene text. School-card quests remain side quests offered at the School Hall. Their realm, Reputation, acceptance and claim requirements still apply.

## 10. Card Unlock Quests

A school technique normally requires the listed realm and a claimed unlock quest. When the equipped deck grows to twelve cards, the home school can supply reserve techniques to fill missing slots. Those cards are immediately usable and already marked unlocked at the School Hall.

Realm requirements from the notes: A1, A2, A3 and Motion at Realm 1. S3 at Realm 3. S1, S2 and S4 at Realm 4. D1 at Realm 5. S5 and S6 at Realm 7. D2 at Realm 8.

Each school has eight quests (S3, S1, S2, S4, D1, S5, S6, D2). Accept a request at the school’s city or village School Hall, meet its objective and return to that school to claim the card. Cards stay locked until claimed, even if found as loot. A registrar handles requests in villages and the home School Hall. The home instructor serves at the Pillar Hall.

Other schools: the player may take quests from any dominion if their Reputation there is at least the minimum (home school is open to all). Minimum Reputation: S3 needs 1, S1 S2 S4 need 2, D1 needs 3, S5 S6 need 4, D2 needs 5. A1, A2, A3 and Motion of another school need one Visitor Trial (1 quest, Reputation 1, from Realm 2).

### School trials and deliveries

The [natural request runs](testing.md#campaigns-and-natural-quests) exercise these rules through earned campaign progress. Their coverage counts only rewards claimed at a School Hall and confirmed after reload. A reserve card can be playable without a request claim.

The campaign awards combat progress on victories outside realm-boss and final fights. Each counter stops at its claim target. A school-only victory requires at least one card from that school and excludes universal cards, other schools and Basic Strike. Ending stances and marks use the victory state. Requirements to reach a value can use an earlier peak. A release or detonation requires stacks spent on a landed hit. Two qualifying releases can count in one victory. For Heat Haze, each enemy turn the player survives below 30% HP counts once. The three-round protection requests require reaching round three.

The battle log distinguishes lifesteal, explicit Heal effects and other recovery. It counts actual HP restored, Shield absorbed or converted, damage while Shield was present, bonus draws, paid surcharges, Qi lost and debuffs removed. Burn against Shield counts its ticks. Briar Storm requires Poison to cause more than half the player’s HP damage to the foe. Fracture and Frost use stacks applied. Avalanche needs three separate Sluggish applications. Seal consumption includes the automatic three-stack drain, movement and detonations. Each counts only the Qi actually removed toward drain requests.

The School Hall opens the named duel, guardian or echo. A challenge uses the school’s technique and instructor artwork. Moonglass hosts Tang Mingxia’s Sword Spirit. The later Sword Echo checks all twelve equipped cards, including cards that never entered the hand.

The Titan Trial records one wave per victory. Losing a wave restarts the trial. In Lotusrise, choose the Lotus Pond’s 30-day meditation once to unlock the guardian. This consumes campaign time. In Stormcrown, the Judge Peak climb requires five successive trial victories. A loss or healing during a trial resets that streak. Normal recovery between battles is allowed. Each wave or climb is a separate battle with the usual time cost. Unrelated battles give no trial credit.

Field collections such as Mountain Stones and Ember Cores use saved request counters. Each qualifying victory contributes one unit. Claiming the card delivers the collection at the required hall. Palm scrolls count each Zone 6 depth once. Meridian Rest’s Qi Orb delivery spends three actual bag items through Side Quests. Existing completed requests retain their progress.

### Requests by school

Blade (Ren Tiesong, Redmoon Citadel)
* S3 Notch and Slice: win 3 Zone 3 battles playing 4 or more Blade cards each.
* S1 Butcher's Reckoning: win a battle with lifesteal healing 30 percent of max HP.
* S2 Bloodrage Cleave: win a battle after falling below 25 percent HP.
* S4 Thousand Cuts: land 6 hits in a single turn, three separate times.
* D1 Sky Splitting Slash: defeat a Zone 5 Depth Lord without playing a Shield card.
* S5 Crimson Guard requires 5 Gash Cores from Zone 5 victories using Blade cards.
* S6 Blood Oath: win 10 battles ending with Ferocity at 4 or more.
* D2 Hundred Demon Blade: defeat 100 beasts in Zones 7 or 8 with Blade cards.

Spear (Cao Wenjin, Dragonrest)
* S3 Quick Pierce: win 3 battles with 3 or more Rend stacks on the target.
* S1 Armor Shatter Impale: win a battle after Rend cuts target DR by 9 percent.
* S2 Charging Dragon: win a battle with Momentum at 4.
* S4 Barrage of Thorns: win 5 battles without playing Basic Strike.
* D1 Dragon Impale: defeat a Zone 5 Depth Lord using only Spear cards.
* S5 Planted Bulwark: hold Lancewatch against a 5 wave tide.
* S6 Siege Breaker: defeat a Depth Lord whose DR is above 40 percent.
* D2 Heaven Piercer: defeat 12 armored beasts in Zone 8.

Sword (Tang Mingxia, Starcut)
* S3 Quick Reaping: win 3 battles with Intent at 3 or more.
* S1 Phantom Blade Rain: detonate 5 Bleed stacks in one card.
* S2 Intent Release: consume 6 Intent at once, twice.
* S4 Orbiting Swords: defeat 20 beasts in Zone 4 using only Sword cards.
* D1 Falling Star Sword requires victory over Tang Mingxia’s Sword Spirit at the Moonglass School Hall.
* S5 Sword Heart Guard requires 3 sword shards from victories at Zone 7 Depth 5.
* S6 Sword Tide: win 3 battles taking no damage in the first 3 rounds.
* D2 Heaven Sundering Array: win a duel using a 12 card Sword only deck.

Fist (Xu Dingshi, Titangate)
* S3 Quick Break: end 3 battles with Shield above 20 percent of max HP.
* S1 Bone Cracking Blow: win a battle after applying 6 Fracture.
* S2 Shield Burst: absorb damage equal to 100 percent of max HP with Shield in one battle.
* S4 Meteor Fists: defeat a Zone 4 Depth Lord in under 8 rounds.
* D1 Sky Rattling Fist requires 10 successive Titan Trial victories.
* S5 Immovable Guard: carry 3 Mountain Stones from Zone 6 to Titangate.
* S6 Titan's Tempering: win 10 battles using Shield to damage finishers.
* D2 Mountain Fall Fist: win a duel against Xu Dingshi's Titan Echo.

Palm (Ji Suyue, Lotusrise)
* S3 Echo Palm: win 3 battles ending with Inner Force at 3 or more.
* S1 Organ Rattling Strike: deal 500 damage to enemies while their Shield is up.
* S2 Surge Release: release Inner Force at 5 or more, twice.
* S4 Cascading Palms: play 5 Palm cards in one turn, twice.
* D1 Ocean Churning Palm requires 30 days of meditation at the Lotus Pond in Lotusrise and victory over the Lotus Guardian.
* S5 Calming Breath: heal 30 percent of max HP in a battle using Heal cards.
* S6 Hidden Seven Wounds: collect 7 scroll pages from 7 Zone 6 depths.
* D2 Heaven Collapsing Palm: apply and consume 6 Internal Injury in one battle.

Finger (Ke Zhilan, Needlegate)
* S3 Quick Seal: drain 6 Qi from enemies in one battle.
* S1 Void Burst Strike: make an enemy lose 3 Qi in one turn.
* S2 Meridian Cascade: apply 6 Seal and consume them.
* S4 Flurry of Points: win 3 battles in under 7 rounds.
* D1 Heavenly Seal Strike: win a duel against Ke Zhilan's illusion.
* S5 Qi Circulation: deliver 3 Qi Orbs to Meridian Rest.
* S6 Soul Locking Technique: defeat a Zone 6 Depth Lord while draining 10 Qi in total.
* D2 Void Sundering Finger: win 5 battles where the enemy never has more than 3 Qi in a turn.

Fire (Meng Chixia, Cinderhold)
* S3 Flicker Burst: win 3 battles with Burn at 4 or more.
* S1 Ember Detonation: detonate 6 Burn stacks in one card.
* S2 Furnace Roar: win a battle with Kindle at 5.
* S4 Meteor Shower: defeat 15 beasts in Zone 4 with Fire cards.
* D1 Crimson Lotus Fire requires 5 Ember Cores from Zone 4 at Depth 4 or deeper. Deliver them through the Cinderhold School Hall.
* S5 Heat Haze: survive 5 rounds while under 30 percent HP.
* S6 Wildfire Sweep: deal 800 Burn damage to Shielded enemies.
* D2 Sun Scorching Pillar: defeat a Zone 8 Depth Lord in 10 rounds or fewer.

Water (Yu Lianshuang, Springmere)
* S3 Shatter Chip: win 3 battles after applying Frost 3 or more.
* S1 Glacier Crash: trigger a Freeze in 3 different battles.
* S2 Tidal Surge: reach Tide 5.
* S4 Hail Barrage: win 5 battles without losing HP in the first 3 rounds.
* D1 Nine Springs Torrent: carry a spring vial from Springmere to Deepwell without using the Lantern Network.
* S5 Mist Veil: cleanse 5 debuff stacks in one battle.
* S6 Frozen Domain: Freeze the same target twice in one battle.
* D2 Absolute Zero: win a duel against Yu Lianshuang's Mist Echo.

Thunder (Wei Zhaowu, Stormcrown)
* S3 Quick Crackle: win 3 battles after consuming 3 Shock.
* S1 Storm Discharge: win a battle with Static at 5.
* S2 Overload: deal 40 percent of the target's max HP in one turn.
* S4 Chain Lightning: play 4 Thunder cards in one turn.
* D1 Wrath Bolt requires 5 successive Judge Peak victories without healing in battle. Start at the Stormcrown School Hall.
* S5 Grounding Aura: bring 3 Lightning Stones from Zone 6.
* S6 Tempest Call: win a battle that reaches round 12.
* D2 Nine Heavens Bolt: win a duel against Wei Zhaowu's Judgment Echo.

Wind (Nie Qingfeng, Galehaven)
* S3 Quick Gust: win 3 battles drawing 2 extra cards each.
* S1 Cyclone Rupture: make the enemy's first card cost more for 3 turns in one battle.
* S2 Hurricane Release: consume 3 Tailwind at once, twice.
* S4 Razor Storm: deliver a message across 5 dominions using trips.
* D1 Storm Dragon Descent: defeat a Zone 5 Depth Lord in 6 rounds or fewer.
* S5 Eye of the Storm requires 3 Wind Spirits from victories in Zone 6 at Depth 4 or deeper.
* S6 Tempest Cage: win 5 battles in 4 rounds or fewer.
* D2 Skyfall Typhoon: defeat a Zone 8 Depth Lord while being hit 3 times or fewer.

Earth (Qiao Yunshan, Stonehearth)
* S3 Tremor Chip: win 3 battles with Stone Skin at 3 or more.
* S1 Quake Rupture: win a battle after losing under 20 percent of max HP.
* S2 Avalanche: apply Sluggish 3 times in one battle.
* S4 Landslide: defend Cairnwatch against a 5 wave tide.
* D1 Mountain Crusher requires 15 Mountain Stones from Zone 6 at Depth 4 or deeper. Deliver them to the Stonehearth School Hall.
* S5 Mountain Bastion: win 5 battles ending with Shield above 30 percent of max HP.
* S6 Sinking Ground: defeat 12 beasts in Zone 7 Depth 3.
* D2 World Shaker requires victory over Qiao Yunshan’s Mountain Echo.

Wood (Zeng Chunhe, Bloomwell)
* S3 Quick Wilt: win 3 battles with Poison at 4 or more.
* S1 Withering Bloom: reach Bloom 5.
* S2 Verdant Burst: heal 25 percent of max HP in one battle.
* S4 Briar Storm: win a battle where Poison deals most of the damage.
* D1 Ancient Tree Judgment: gather 3 Spirit Seeds from 3 different zones.
* S5 Rebirth Blossom: win a battle after dropping under 10 percent HP.
* S6 Thorn Prison: apply Poison 8 to a target.
* D2 Ten Thousand Flowers: win a duel against Zeng Chunhe's Grove Echo.

## 11. The Riftmark

The permanent player trait is publicly called the **Riftmark**. Its existing bonuses remain: +5% cultivation XP after Qi Fatigue, and +3% final HP, ATK and defense after shares and path bonuses. It does not upgrade. A reaction from a beast or ward is an observable clue, not an explanation of the protagonist's identity.

Only Chapter 9's final quest establishes the origin. Earlier journals, locked boss previews, failure messages and archive scenes must not identify the hero as part of Ravak. Internal legacy sprite keys are not player-facing lore.

## 12. Endings and final battles

Chapter 9 preparations lead to the final quest **The Ninth Oath** at Ascension Late. Its revelation plays before the Defy/Bind/Obey choice. Every route confronts Ravak as the chapter's realm boss; the former Eleven Lantern Avatar does not replace him.

- **Defy — A Heaven Unowned** (`defy`): defeat Ravak's two phases and become an independent Sovereign. The second phase retains its configured 60% starting HP. Free roam opens without a deadline.
- **Bind — The Last Watch** (`bind`): overcome Ravak's attack and use the vacant seal seat to hold him. The hero remains at the Half Step.
- **Obey — The Sovereign's Vessel** (`obey`): after the confrontation protects the retreat, voluntarily release that protection and accept reclamation. It is a tragic surrender, not a successful liberation.
- **The Broken Sky** (`breach`): the Great Breach arrives before the final preparations, or the final defence fails at expiry. This outcome does not disclose the hidden origin.

Pillar Assist retains the existing combat rule. The four confirmed witness wards open the ordinary Throne approach. The Great Breach can start its mandatory final sequence under the existing deadline rules. After Ravak, the chosen oath determines the final location and scene. Sovereign has effective stage index 28, uses the saved Ascension realm, and opens free roam after the Defy homecoming.

## 13. Save data and migration

The outer save version stays **2** and the existing user-data directory is preserved when the visible title changes. Existing player names, appearances, schools, cards, resources, map positions, time and side quests remain usable.

Existing campaign saves keep their walk tile when it remains safe in the corrected geography. A blocked tile or portal resolves to the map’s arrival tile. On the mainland, recovery uses the road outside the saved settlement. The stable service and interior IDs preserve access to rooms from earlier saves. [Corrected geography](world_building.md#6-world-generation-pipeline)

If a campaign deck has fewer cards than its current realm requires, the game first fills vacancies from owned and unlocked cards. Golden Core adds room for the school’s reserve techniques if the collection cannot fill a legal deck. A validated training deck supplies a recovery option for an older incomplete collection. The same check runs on load, ascent and battle entry. Full decks and exhibition decks retain their existing validation rules.

`campaign.chapter_state` adds its own schema version. It stores per-chapter quest completions, expedition and boss victories, resolution/ascent state, the pending scene, final revelation and ending choice. A scene is complete only after the dialogue finishes; pending scenes resume after loading. Saving during a pending resolution cannot award the next realm twice.

Story checkpoints write and flush a temporary file before replacing the previous complete save. A failed or interrupted write therefore leaves the previous checkpoint available.

Older advanced saves acknowledge chapters strictly below their current realm, so players need not restart. Migration does not manufacture current-chapter completion, rewards or a final revelation. Old ending and boss-unlock labels map to stable IDs. The prior `second_truth` flag never counts as having viewed the new final quest.

Separate side-quest counters, visited settlements, depth clears and inventory remain in their existing fields. Internal IDs and art paths are stable even when display names change.

## 14. Values to Playtest

* XP curve, meditation and seclusion values, pacing target for the Clock
* Depth unlock count of 3 clears, Beast Tide frequency of 30 days
* Gate material drop rates, Core grade requirements, Riftmark percentages
* Pillar Assist and Ravak phase 2 HP of 60 percent
* Check the three Spirit choices, school Dao effects, Spirit Stone income and pill prices across the [campaign matrix](testing.md#coverage). Track NPC schedules, art and audio separately under [remaining work](README.md#remaining-work-and-verification).
