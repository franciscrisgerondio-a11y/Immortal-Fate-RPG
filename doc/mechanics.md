# The Twelve Lanterns of Tianxu: Mechanics Spec

This file defines the world, progression and quest layer to implement. All combat rules, the 144 cards, the power budget, Minimax and the Genetic Algorithm come from the Corrected Edition design notes and are not repeated here. Where this file overlaps the notes, the notes win on combat and this file wins on world, quests and time. Numbers are starting values for playtest. Items marked Decision were chosen by me and can be changed.

## 1. Core Loop

1. Spend time (3 action slots per day): meditate, fight, travel, take part in school tasks.
2. Fight beasts in the Hollow Maw through Rift Gates, and cultivators in tasks and duels.
3. Fill stage XP, hit a Bottleneck, pay for a stage breakthrough.
4. At the end of each realm, finish a breakthrough quest chain, accept the prompt, fight the Tribulation Echo on an Ascension Map and rise a realm.
5. At each new realm, finish NPC quests to unlock stronger cards.
6. Reach the Half Step (Realm 9 Late) before the 30 year Harvest Clock runs out.

### Current battle rules and controls

This section records the current playtest rules where they supersede the original design notes.

- The second fighter begins with Shield equal to 12.5% of max HP, rounded to the nearest point. This is added to any encounter-specific opening Shield before either fighter acts. Normal Shield decay applies on the fighter’s first turn, and their opening Qi recovery grants +1 Qi up to the usual cap.
- In an Arena two-game set, the fighters keep their decks and seed and each opens one game. A 1–1 set is a draw. In an individual duel that reaches the round-20 backstop, the higher remaining HP percentage wins. An exact tie goes to the fighter who opened second.
- End Turn replaces the battle Meditate action. Both fighters recover 2 Qi up to their maximum and draw one card if the hand has fewer than seven cards and a draw is available. Clear Spirit grants an extra Qi in round one. Overworld cultivation meditation still spends an action slot and grants XP.
- Click a playable card to use it. The remaining hand lowers and straightens during skill animations, then fans out when control returns to the player. During the enemy turn, click a card to raise the hand for inspection and click that same card again to lower it.
- Each school art declares its release motion. Tier I cards charge for 0.50 seconds, release over 0.70 seconds, and resolve in a 0.30-second impact. Tiers II and III take 1.65 and 1.90 seconds, with longer charges and larger finishes. Projectile art crosses the arena. Ground effects rise from the designated fighter’s feet, falling strikes drop directly above that fighter, and fixed effects form in place. Guard and movement effects can gather around the caster even when a card also deals damage. The HUD reveals the resolved HP and Shield at impact, and multi-hit cards show successive bursts inside the impact window. Basic Strike uses a short swing.
- HP damage shows a red slash at the affected fighter and a floating red number for the HP actually lost after Shield. A multi-hit card shows the total HP lost across its hits. Fully absorbed hits use the guard reaction.
- Hover a status icon for its description and, where applicable, its stack count and remaining turns.
- Dawn Edge applies Bleed and builds Intent, Twin Gleam applies two Bleed, and Poised Stance counters while building Shield and Intent. The same timed stacks appear in the HUD and feed Quick Reaping, Phantom Blade Rain, Orbiting Swords and Intent Release. A Sword card that lands at least two hits generates one Intent once per turn. Bleed deals 3.5% of the attacker’s ATK per stack at the afflicted turn start and loses one stack. Intent adds 6% damage per stack to Sword arts and Basic Strike.
- Detonators keep their base attack and add damage for each stack spent on the first landed hit. A fully evaded attack leaves both fighters' stacks and conversion Shield intact. Hits absorbed by Shield still apply their marks. Shield Burst has base damage and spends only enough Shield to reach its conversion cap. Heavy arts and Divine cards gain damage from up to four existing enemy stacks. Divine cards become available on turn three or four, then Exhaust after use. Total damage per card is capped at 40% of the target’s max HP.
- Thunder hits gain 10% damage per Shock and preserve it for Thunder detonators. Other hits, including Basic Strike, discharge Shock for 12% per stack. Frost reduces damage by 4% per stack and remains available when the target Freezes. Finger's Seal spends three stacks to drain one Qi at turn start, while Void Burst Strike and Void Sundering Finger provide stronger Qi disruption after setup.
- Gash increases Blade damage by 2% per stack, and Internal Injury increases Palm damage by 6% per stack. Burn increases Fire damage by 3.5% per stack and ticks for 4.5% of the attacker’s ATK per stack. Poison deals 0.75% max HP per stack, and Bloom heals 0.5% max HP per stack. Fist converts 8% of its damage to Shield. Earth retains 68% of Shield at turn start, and Stone Skin adds six percentage points of damage reduction per stack within the usual cap.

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

Settlement IDs and names are in story.md section 4. Use the format dominion_city, dominion_village1 and so on.

## 3. Settlement Services

Main city:
* School Hall: card collection, deck builder, quest NPC (the school Instructor)
* Pillar Hall: audience with the Pillar (story beats, Reputation quests)
* Alchemist: special pills and elixirs for realm advancement
* Market Hall: general supplies and basic pills
* Meditation Hall: meditate and seclusion
* Training Ground and Sparring Ring: talk to the instructor to enter the city tournament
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

## 4. Time and the Harvest Clock

Time rules from the notes stay. A day has 3 action slots. Meditation, a battle and a trip each use 1 slot.

Added rules:
* Seclusion: spend 30, 90, 180 or 365 days in closed door cultivation. XP gained is N days times 2 times the stage's meditation XP, with no Qi Fatigue. No battles during seclusion, and the Clock advances N days. This is how a player can burn the Clock.
* Stage breakthrough takes 3 days. Realm breakthrough preparation includes a 30 day seclusion step.
* Cooldown after losing an Ascension duel: 1 day.

The Harvest Clock:
* Starts when the mentor tells the truth in the Prologue.
* Length: 30 years, with 365 days per year, which is 10,950 days.
* The HUD shows years, months and days left.
* Warning events fire at 10 years, 5 years and 1 year left.
* On Harvest Day, if Realm 9 Late is not reached, trigger the Harvested ending (game over, load the last save).
* If Realm 9 Late is reached, the Harvest Gate quest is open. If the final battle has not started by Harvest Day, it starts automatically along your chosen path.
* If no path is chosen at the Half Step on Harvest Day, the path choice opens immediately. A final defeat that reaches the deadline ends the run.

Pacing target (playtest): the median player reaches the Half Step in about 6 to 10 years of clock. The 95th percentile player in about 20 years.

## 5. Player Setup and School Choice

At creation the player picks:
* A name and appearance
* One of the 12 schools (this is the home school and decides the mentor)
* A stat share preset (default Balanced, 0.25 each)

Starting state follows the notes: Realm 1 Early, one school, two copies each of that school's A1, A2, A3 and Motion cards, and two Qi Shield.

The mentor is the Pillar of the home school. The Prologue starts with that mentor beside the hero at the Rift Gate. The scene advances through dialogue and a final narration and spends no action slots. [Pillars and prologue](story.md)

Acting head: at Realm 4 the home school makes the player acting head. This grants a free Pillar Hall audience and unlocks the Lantern Network. At Realm 9 Early the player becomes a full Pillar (the twelfth Lantern).

Free travel: the player may visit any dominion at any time.

School Reputation: each dominion tracks Reputation from 0 to 5. The home school starts at 3. Others start at 0. Each village task gives +1 (3 per dominion), a city tournament win gives +1, and the Pillar Hall audience gives +1. Reputation gates cards from other schools (section 10).

## 6. The Hollow Maw: Zones and Depths

The Maw has 9 zones, one per realm. Each zone has 10 depths.

Zone sizes in area units: Zone 1 is 20, Zone 2 is 25, Zone 3 is 30, Zone 4 is 35, Zone 5 is 40, Zone 6 is 45, Zone 7 is 55, Zone 8 is 70 and Zone 9 is 100. The total is 420.

Zone names: 1 Ashgrass Fringe, 2 Hollowroot Marsh, 3 Glasshide Badlands, 4 Cinder Furnace, 5 Drowned Sky Lake, 6 Fangspine Ridge, 7 Whisper Archive, 8 Voidtooth Rift, 9 Ravak's Throne Maw.

Rift Gate screen: shows a list of zones and depths. Locked entries are greyed with a reason.
* Zone n unlocks when the player reaches Realm n.
* Depth 1 of an unlocked zone is open. Depth d unlocks after clearing depth d minus 1 three times.
* Zone 9 unlocks at Realm 9 Early, and its Depth Lord is a story boss.

Beast level (stage index k, from the notes):
* Zone n depths 1 to 3: k = 3n minus 2 (Early)
* Depths 4 to 7: k = 3n minus 1 (Mid)
* Depths 8 to 10: k = 3n (Late)

Beasts follow the same Cultivator generation as NPCs. Each beast has a clan (one of 12, matching the 12 schools) and uses that school as the main school gene. Beasts fight with the same card rules. Each depth mixes 3 clans.

Hunt flow: pick a depth, press Hunt, fight one battle (costs 1 action slot), receive rewards, then repeat or leave. Depth 10 is a Depth Lord, built at 1.0 times budget with a target win rate of 0.60 to 0.70. A Depth Lord drops a guaranteed Comprehension roll plus a gate material.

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

## 8. Realm Breakthrough Quest Chains

Every realm gate from 2 to 9 has a quest chain. A chain has 4 to 5 quests given by the Pillar Hall or the Alchemist. The last quest of every chain is called the Final Quest.

When the Final Quest is done, the game shows the Breakthrough Prompt (section 9). Gate items are consumed only on a win.

Realm 2, Foundation (items: Foundation Pill)
* Q1 A Steady Base: reach Qi Gathering Late.
* Q2 The Pill Seller: buy a Foundation Pill from the Alchemist.
* Q3 Choose Your Path: pick Mortal (+3 percent all stats), Earthly (+6 percent, needs 3 Qi Essence types) or Heavenly (+10 percent, needs 3 treasures and all 6 Qi Essence types).
* Final Quest Still Water: seven days of seclusion.
* Ascension Map: Foundation Terrace. Boss: Echo of the Hollow Disciple.

Realm 3, Crystal Condensation (items: 4 treasures, Condensation Elixir)
* Q1 Gather Four Treasures from Zones 2 and 3.
* Q2 Brew the Elixir: bring materials to the Alchemist.
* Q3 School Affinity: choose one school for +10 percent damage.
* Final Quest Crystal Pool: 30 days of seclusion.
* Map: Crystal Pool. Boss: Echo of the Glass Elder.

Realm 4, Golden Core (items: treasures plus Qi orbs, sets the Core grade)
* Q1 Forge the Core: choose a grade. Max Qi bonus is +0 for 5th Grade, +1 for 4th, +2 for 3rd, +3 for 2nd and +4 for 1st.
* Grade needs (Decision): 5th Grade 2 treasures. 4th Grade 3 treasures and 2 orbs. 3rd Grade 4 treasures and 3 orbs. 2nd Grade 5 treasures and 4 orbs. 1st Grade 6 treasures and 6 orbs.
* Q2 Acting Head: attend the vote at the Pillar Hall.
* Final Quest Core Furnace: 30 days of seclusion.
* Map: Core Furnace. Boss: Echo of the Furnace Warden.

Realm 5, Nascent Soul (items: Soul Elixir plus an aura)
* Q1 Gather Heaven or Earth aura from Zone 5.
* Q2 Choose the soul: Mortal, Earth or Heaven (same ladder as Realm 2).
* Q3 The Lantern Council: Pillar story scene.
* Final Quest Soul Lake: 30 days of seclusion.
* Map: Soul Lake. Boss: Echo of the Drowned Sage.

Realm 6, Spirit Severing (items: beast spirit trials)
* Q1 to Q3 Three Spirit Trials in Zone 6 (each is a Depth Lord fight with a special rule).
* Q4 Choose one of 3 passives (content still to design).
* Final Quest Severing Peak: 30 days of seclusion.
* Map: Severing Peak. Boss: Echo of the Beast Slayer. Reward: 3rd school slot.

Realm 7, Dao Comprehension (items: 3 matching Dao fragments)
* Q1 Whisper Archive: collect 3 matching Dao fragments in Zone 7.
* Q2 Silent Scribe: finish the scribe's story scene.
* Final Quest Dao Library: 30 days of seclusion.
* Map: Dao Library. Boss: Echo of the Silent Scribe. Reward: school unique Dao passive.

Realm 8, Void Refinement (items: Void Relic)
* Q1 The Mentor's Relic: the mentor's relic is the Void Relic. Open it to see the Second Truth cutscene.
* Q2 Void Refinement: choose +8 percent to two stats.
* Final Quest Void Rift: 30 days of seclusion.
* Map: Void Rift. Boss: Echo of the Empty Sovereign. Reward: 2nd Divine slot, D2.

Realm 9, Ascension (items: Final Tribulation)
* Q1 The Last Tribulation: prepare the Seed.
* Final Quest Harvest Terrace: 30 days of seclusion.
* Map: Harvest Terrace. Boss: Echo of the Seed (the player's own main school).
* After the win: choose the ending path (Defy, Bind or Obey).
* Realm 9 Late is the Half Step. The Harvest Gate quest opens (section 12).

## 9. Breakthrough Prompt and Ascension Map

When the Final Quest completes, show this prompt:

"Your cultivation has reached the threshold of the [Realm Name]. Begin your breakthrough now?"

* Accept: confirm that gate items are in the bag, then show a loading transition and teleport the player to the Ascension Map.
* Not yet: close the prompt. The player can reopen it from the Breakthrough Altar or the quest log at any time.

Ascension Map rules:
* A closed arena with no beasts, no shops and no other NPCs.
* The map is the same for all players. Each realm has its own map and its own Echo.
* Pre battle dialogue plays, then the tribulation duel starts. The boss is the top offline genome for that realm at 1.0 times budget with maximum search depth (notes). No stat cheating.
* Win: gate items are consumed, the realm rises to Early, the realm's unlocks apply, the player may respec stat shares once, and the player returns to the settlement they left.
* Lose: no death, items are kept, the player returns to the settlement they left, a 1 day cooldown starts and then the prompt can be reopened.
* Retry limit: none.

### Village Dispatches

Talk to the Task Giver inside a village Task Hall to accept that village’s dispatch. Interact with the Notice Board in the same dominion’s capital to deliver it. Each dispatch awards 15 spirit stones once. Talking, accepting and turning in a dispatch cost no action slots. Normal arrival costs apply during travel. Active and completed dispatches are saved.

The Main Quest log covers breakthroughs and the Harvest. School card quests are side quests offered by the School Hall Instructor. Their realm, Reputation, acceptance and claim requirements still apply.

## 10. Card Unlock Quests

A card becomes usable when two conditions are met: the realm requirement from the notes, and its unlock quest.

Realm requirements from the notes: A1, A2, A3 and Motion at Realm 1. S3 at Realm 3. S1, S2 and S4 at Realm 4. D1 at Realm 5. S5 and S6 at Realm 7. D2 at Realm 8.

Quest flow: once the realm is reached, the school Instructor in the dominion's main city shows a quest marker. Each school has its own Instructor and its own 8 quests (S3, S1, S2, S4, D1, S5, S6, D2). Accepting and finishing the quest unlocks the card. Cards stay locked until then, even if found as loot.

Other schools: the player may take quests from any dominion if their Reputation there is at least the minimum (home school is open to all). Minimum Reputation: S3 needs 1, S1 S2 S4 need 2, D1 needs 3, S5 S6 need 4, D2 needs 5. A1, A2, A3 and Motion of another school need one Visitor Trial (1 quest, Reputation 1, from Realm 2).

Quest list by school (Instructor in brackets):

Blade (Hu Kang, Redmoon Citadel)
* S3 Notch and Slice: win 3 Zone 3 battles playing 4 or more Blade cards each.
* S1 Butcher's Reckoning: win a battle with lifesteal healing 30 percent of max HP.
* S2 Bloodrage Cleave: win a battle after falling below 25 percent HP.
* S4 Thousand Cuts: land 6 hits in a single turn, three separate times.
* D1 Sky Splitting Slash: defeat a Zone 5 Depth Lord without playing a Shield card.
* S5 Crimson Guard: deliver 5 Gash Cores from Zone 5.
* S6 Blood Oath: win 10 battles ending with Ferocity at 4 or more.
* D2 Hundred Demon Blade: defeat 100 beasts in Zones 7 or 8 with Blade cards.

Spear (Wen Rui, Dragonrest)
* S3 Quick Pierce: win 3 battles with 3 or more Rend stacks on the target.
* S1 Armor Shatter Impale: win a battle after Rend cuts target DR by 9 percent.
* S2 Charging Dragon: win a battle with Momentum at 4.
* S4 Barrage of Thorns: win 5 battles without playing Basic Strike.
* D1 Dragon Impale: defeat a Zone 5 Depth Lord using only Spear cards.
* S5 Planted Bulwark: hold Lancewatch against a 5 wave tide.
* S6 Siege Breaker: defeat a Depth Lord whose DR is above 40 percent.
* D2 Heaven Piercer: defeat 12 armored beasts in Zone 8.

Sword (Qiu Lan, Starcut)
* S3 Quick Reaping: win 3 battles with Intent at 3 or more.
* S1 Phantom Blade Rain: detonate 5 Bleed stacks in one card.
* S2 Intent Release: consume 6 Intent at once, twice.
* S4 Orbiting Swords: defeat 20 beasts in Zone 4 using only Sword cards.
* D1 Falling Star Sword: win a duel against Qiu Lan's sword spirit at Moonglass.
* S5 Sword Heart Guard: bring back 3 sword shards from Zone 7 Depth 5.
* S6 Sword Tide: win 3 battles taking no damage in the first 3 rounds.
* D2 Heaven Sundering Array: win a duel using a 12 card Sword only deck.

Fist (Brother Tie, Titangate)
* S3 Quick Break: end 3 battles with Shield above 20 percent of max HP.
* S1 Bone Cracking Blow: win a battle after applying 6 Fracture.
* S2 Shield Burst: absorb damage equal to 100 percent of max HP with Shield in one battle.
* S4 Meteor Fists: defeat a Zone 4 Depth Lord in under 8 rounds.
* D1 Sky Rattling Fist: survive 10 waves in the Titan Trial.
* S5 Immovable Guard: carry 3 Mountain Stones from Zone 6 to Titangate.
* S6 Titan's Tempering: win 10 battles using Shield to damage finishers.
* D2 Mountain Fall Fist: win a duel against Brother Tie's Titan Echo.

Palm (Sister Bai, Lotusrise)
* S3 Echo Palm: win 3 battles ending with Inner Force at 3 or more.
* S1 Organ Rattling Strike: deal 500 damage to enemies while their Shield is up.
* S2 Surge Release: release Inner Force at 5 or more, twice.
* S4 Cascading Palms: play 5 Palm cards in one turn, twice.
* D1 Ocean Churning Palm: meditate 30 days at the Lotus Pond, then defeat the Lotus Guardian.
* S5 Calming Breath: heal 30 percent of max HP in a battle using Heal cards.
* S6 Hidden Seven Wounds: collect 7 scroll pages from 7 Zone 6 depths.
* D2 Heaven Collapsing Palm: apply and consume 6 Internal Injury in one battle.

Finger (Yin Jie, Needlegate)
* S3 Quick Seal: drain 6 Qi from enemies in one battle.
* S1 Void Burst Strike: make an enemy lose 3 Qi in one turn.
* S2 Meridian Cascade: apply 6 Seal and consume them.
* S4 Flurry of Points: win 3 battles in under 7 rounds.
* D1 Heavenly Seal Strike: win a duel against Yin Jie's illusion.
* S5 Qi Circulation: deliver 3 Qi Orbs to Meridian Rest.
* S6 Soul Locking Technique: defeat a Zone 6 Depth Lord while draining 10 Qi in total.
* D2 Void Sundering Finger: win 5 battles where the enemy never has more than 3 Qi in a turn.

Fire (Hong Lian, Cinderhold)
* S3 Flicker Burst: win 3 battles with Burn at 4 or more.
* S1 Ember Detonation: detonate 6 Burn stacks in one card.
* S2 Furnace Roar: win a battle with Kindle at 5.
* S4 Meteor Shower: defeat 15 beasts in Zone 4 with Fire cards.
* D1 Crimson Lotus Fire: bring 5 Ember Cores to the Cinderhold Furnace.
* S5 Heat Haze: survive 5 rounds while under 30 percent HP.
* S6 Wildfire Sweep: deal 800 Burn damage to Shielded enemies.
* D2 Sun Scorching Pillar: defeat a Zone 8 Depth Lord in 10 rounds or fewer.

Water (Lan Xi, Springmere)
* S3 Shatter Chip: win 3 battles after applying Frost 3 or more.
* S1 Glacier Crash: trigger a Freeze in 3 different battles.
* S2 Tidal Surge: reach Tide 5.
* S4 Hail Barrage: win 5 battles without losing HP in the first 3 rounds.
* D1 Nine Springs Torrent: carry a spring vial from Springmere to Deepwell without using the Lantern Network.
* S5 Mist Veil: cleanse 5 debuff stacks in one battle.
* S6 Frozen Domain: Freeze the same target twice in one battle.
* D2 Absolute Zero: win a duel against Lan Xi's Mist Echo.

Thunder (Zhao Dian, Stormcrown)
* S3 Quick Crackle: win 3 battles after consuming 3 Shock.
* S1 Storm Discharge: win a battle with Static at 5.
* S2 Overload: deal 40 percent of the target's max HP in one turn.
* S4 Chain Lightning: play 4 Thunder cards in one turn.
* D1 Wrath Bolt: climb Judge Peak and win 5 battles in a row without healing.
* S5 Grounding Aura: bring 3 Lightning Stones from Zone 6.
* S6 Tempest Call: win a battle that reaches round 12.
* D2 Nine Heavens Bolt: win a duel against Zhao Dian's Judgment Echo.

Wind (Xiao Yu, Galehaven)
* S3 Quick Gust: win 3 battles drawing 2 extra cards each.
* S1 Cyclone Rupture: make the enemy's first card cost more for 3 turns in one battle.
* S2 Hurricane Release: consume 3 Tailwind at once, twice.
* S4 Razor Storm: deliver a message across 5 dominions using trips.
* D1 Storm Dragon Descent: defeat a Zone 5 Depth Lord in 6 rounds or fewer.
* S5 Eye of the Storm: catch 3 Wind Spirits in Zone 6.
* S6 Tempest Cage: win 5 battles in 4 rounds or fewer.
* D2 Skyfall Typhoon: defeat a Zone 8 Depth Lord while being hit 3 times or fewer.

Earth (Old Shan, Stonehearth)
* S3 Tremor Chip: win 3 battles with Stone Skin at 3 or more.
* S1 Quake Rupture: win a battle after losing under 20 percent of max HP.
* S2 Avalanche: apply Sluggish 3 times in one battle.
* S4 Landslide: defend Cairnwatch against a 5 wave tide.
* D1 Mountain Crusher: bring 15 Mountain Stones to Stonehearth.
* S5 Mountain Bastion: win 5 battles ending with Shield above 30 percent of max HP.
* S6 Sinking Ground: defeat 12 beasts in Zone 7 Depth 3.
* D2 World Shaker: win a duel against Tu Hou's Mountain Echo.

Wood (Gardener Lu, Bloomwell)
* S3 Quick Wilt: win 3 battles with Poison at 4 or more.
* S1 Withering Bloom: reach Bloom 5.
* S2 Verdant Burst: heal 25 percent of max HP in one battle.
* S4 Briar Storm: win a battle where Poison deals most of the damage.
* D1 Ancient Tree Judgment: gather 3 Spirit Seeds from 3 different zones.
* S5 Rebirth Blossom: win a battle after dropping under 10 percent HP.
* S6 Thorn Prison: apply Poison 8 to a target.
* D2 Ten Thousand Flowers: win a duel against the Gardener's Echo.

## 11. The Heartmark

The player has a permanent trait called the Heartmark:
* +5 percent to all cultivation XP gained (battle, meditation, seclusion, pills), applied after Qi Fatigue.
* +3 percent to final HP, ATK and D after stat shares and path bonuses.

The bonus never scales or upgrades. It is applied once. Story hook: beasts hesitate in cutscenes, and no mechanical effect is attached to that.

## 12. Endings and Final Battles

The player picks a path after the Realm 9 gate duel.

* Defy (true ending): the Harvest Gate quest leads to Ravak's Throne Maw. Ravak has two phases with two different genomes. Phase 1 uses the top Zone 9 genome at B(27). At 0 HP, Phase 2 starts at 60 percent HP with a new genome. Pillar Assist (Decision): once per battle after round 6, the player may play one free Special from any Pillar's school. Win: the player becomes Sovereign at Realm 10 and Sovereign Mode opens.
* Bind: the final battle is Ravak's Shade, one phase at B(27). Win: the player locks the Seal and ends the game at Realm 9 Late.
* Obey: the final battle is the Eleven Lantern Avatar, built from the top genomes of 3 random schools among the 11 Pillars. Win: the world burns. Treat this as the weapon ending.
* Harvested: game over on Harvest Day.

Realm 10 Sovereign: one stage, B(28), no new cards, and a free roam Sovereign Mode with no clock.

## 13. Save Data

* player: name, home school, stat shares, realm, stage, XP, Spirit Stones
* time: day count, action slots used today, Harvest Clock days left
* schools: Reputation per dominion, task flags
* cards: collection with counts and upgrade levels, deck, unlock quest flags
* gates: highest unlocked zone, clears per depth
* quests: state of every quest and chain
* path: Realm 2 path, Realm 5 soul, Core grade, school affinity, Dao passive, ending path
* story flags: prologue done, acting head, Second Truth seen, Echo defeats

## 14. Values to Playtest

* XP curve, meditation and seclusion values, pacing target for the Clock
* Depth unlock count of 3 clears, Beast Tide frequency of 30 days
* Gate material drop rates, Core grade requirements, Heartmark percentages
* Pillar Assist and Ravak phase 2 HP of 60 percent
* Content still to design from the notes: the three Realm 6 passives, the twelve Dao passives, the Spirit Stone economy and stage pill prices, NPC roster, interface flow, art and audio
