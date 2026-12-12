# Cultivation Card RPG — Complete Design Notes (Corrected Edition)

[Documentation](../README.md) · [Current combat rules](../mechanics.md#current-battle-rules-and-controls) · [Live Minimax and offline training](../combat_ai.md)

> Historical/reference material. The current campaign is **The Ninth Oath**. Its story, renamed cast, final-only revelation, chapter gates and save migration are documented in [story.md](../story.md), [mechanics.md](../mechanics.md) and [chapters.md](../chapters.md). Earlier narrative names and rules below are preserved for context.

Historical design baseline. See the [current plan](../README.md) for implementation status and later decisions.

Converted from the supplied PDF. Original page breaks are retained. Tables extracted as linear text follow the PDF extraction order.

## Source page 1

Cultivation Card RPG: Complete Design\
Notes (Corrected Edition)\
This edition fixes the logic problems found in the earlier notes. Where the source was\
ambiguous I picked a rule and marked it as a Decision so you can change it. Numbers are\
still starting values for simulation to confirm.\
What changed in this edition\
# Area Problem found Fix\
1 Turns "Turn" meant both one fighter's\
turn and a full round.\
A turn is one fighter's turn. A\
round is both turns. Heaven's\
Wrath counts rounds.\
2 Heaven's Wrath 4% times (turn minus 11) per\
turn adds up to 112% of max HP\
by round 18, so both fighters die\
long before the turn 25\
tiebreak. Both dying at once\
was also ambiguous.\
It hits only the fighter starting\
its turn, ignores Shield, and\
the tiebreak backstop moves\
to round 20.\
3 Basic Strike Cost 0, available every time, six\
plays per turn: 240% ATK for\
free every turn.\
Basic Strike can be played\
once per turn.\
4 Cooldowns Counting rule was never\
defined.\
Counter semantics defined\
(section 3).\
5 Qi Starting Qi and rounding were\
undefined. The Golden Core Qi\
bonus (+0 to +4) vanished\
under the cap of 15 by realm 5.\
Start at 0, round half up, and\
cap Max Qi at 18.\
6 Units Power, Shield and Heal\
percentages had no stated\
base.\
Power and Shield are percent\
of ATK. Heal is percent of max\
HP.

## Source page 2

# Area Problem found Fix\
7 Defense Defense alone only gives about\
11 to 24% DR, so the 60% cap\
was unreachable by stats.\
Spear's DR cuts had no stated\
order.\
Status DR adds before the\
cap. Rend and DR ignore apply\
after the cap.\
8 Multiplier It was unclear whether target\
vulnerabilities (Fracture, Shock)\
count in the clamp.\
They do.\
9 True damage Interaction with Shield was\
undefined.\
True damage skips DR, the\
multiplier and the ring, and is\
absorbed by Shield, except\
Heaven's Wrath which\
bypasses it.\
10 Element ring A fighter with up to three\
schools has no single element\
for the defender.\
The defender's element is its\
main school. Weapon schools\
are neutral.\
11 Weapon cycle Several reasons were wrong.\
Spear's DR tools do nothing\
against Shield, and Palm's Shield\
ignore does nothing against\
Sword, which has no Shield.\
Two triangles that match real\
mechanics.\
12 Poison "No decay" contradicted the\
rule that enemy stacks last 3\
turns.\
No per turn loss, but the\
whole status still expires 3\
turns after the last gain.\
13 Cleanse "Heal cards cleanse" conflicted\
with cards that cleanse without\
healing.\
Only cards that say cleanse do\
it, and only on yourself.\
14 Freeze Effect was never defined. Defined in section 3.\
15 Tribulation duel The text said every realm gate\
has one, but the table listed\
duels at only three gates.\
Every realm gate from 2 to 9\
ends in a duel.\
16 School slots "1 at realms 1 to 3, 2 at realms 2\
to 5" overlapped.\
1 at realm 1, 2 at realms 2 to 5, 3\
from realm 6.

## Source page 3

# Area Problem found Fix\
17 Deck size At realm 1, a 10 card deck was\
forced: four cards twice plus Qi\
Shield twice, with no choices.\
Deck of 8 at realm 1, 10 at\
realms 2 to 3, 12 from realm 4.\
18 Finisher The deck rule needed a finisher,\
but none exists before Specials\
at realm 3.\
Defined, with A3 counting\
early.\
19 Fist Fist has no self stack, but\
consumers require two self\
stack generators.\
Shield generators count for\
Fist.\
20 Stat shares Renormalizing after clamping\
can break the bounds again. The\
player's own shares were never\
defined.\
Clamp and rescale until stable.\
Player picks a preset at\
creation.\
21 Stage\
breakthrough\
Unclear whether the pill and\
stones are lost on failure.\
Costs are paid every attempt.\
Pity makes the fourth attempt\
certain.\
22 Time and XP The daily cap, in game day and\
the claim that weak enemies\
give zero XP were undefined or\
overstated.\
A day has 3 action slots. Zero\
XP needs a gap of 4 or more\
realms.\
23 Power budget Detonators priced at max\
stacks: 8 stacks at 55% is 440\
points against a budget of 211.\
Variable effects are priced at a\
reference of 3 stacks.\
24 Power budget No price for Evade, cleanse, Qi\
drain or HP cost. Heal was\
priced 2.5 times too cheap\
versus damage.\
Prices added and heal raised\
to 7.\
25 Divine cards The templates spent about half\
their budget, and 200% for 5 Qi\
was worse per Qi than a basic\
Art.\
D1 is 320% and D2 is 400%.\
26 Over budget\
cards\
Fist A1 and A2, Blade A2, Wind\
S2, Wood S2, Wood D2 and\
Finger S1 broke the budget.\
Base numbers lowered\
(section 7).

## Source page 4


### 1. What this project is

In one sentence, this is a single player, turn based card battle RPG set in a xianxia\
(cultivation) fantasy world. The player climbs through realms of spiritual power. Enemies\
are generated by a Genetic Algorithm (GA) that evolves their builds and controlled by\
Minimax search that chooses their moves.\
# Area Problem found Fix\
27 Upgrades +1, +2 and +3 had no budget rule\
and no way to earn them.\
Budget grows 10% per level\
and each level costs a spare\
copy and Spirit Stones.\
28 Minimax Called expectiminimax, but\
battles have no chance nodes.\
Described as determinized\
minimax averaged over\
sampled hands.\
29 GA bootstrap Fitness used the hall of fame as\
opponents before any hall of\
fame exists.\
Archetype bots only for the\
first pass.\
30 GA fitness Eight matches give a win rate of\
0.0, 0.125 and so on, which is too\
noisy for a 0.10 band. The\
formula used one target but the\
text gave a band.\
16 games with shared seeds\
and a dead zone around a\
single target.\
31 GA thresholds A genome was degenerate at\
30% Wrath fights while the\
global check demanded under\
5%. The 60% frequency check\
also counted Qi Shield.\
15% per genome and 5%\
overall. Qi Shield is exempt.\
32 Loot "50% per card to learn 1 card"\
was ambiguous, and 3 owned\
copies versus 2 in a deck had no\
purpose.\
One card per battle at most,\
and the spare copy pays for\
upgrades.\
33 Verification A boss per tier contradicted a\
duel per realm.\
A boss per realm.\
34 Starting state No starting collection or stats. Defined in section 4.

## Source page 5

The fiction. Xianxia is a Chinese fantasy genre where characters cultivate Qi (spiritual\
energy) to break through realms of power, face heavenly tribulations and learn martial\
manuals. The game borrows tiered manuals and skills that build status stacks and then\
detonate them. All names and numbers are original.\
The gameplay loop. The player meditates and fights to earn cultivation XP, equips a deck\
of skill cards, battles NPC cultivators, breaks through stages and realms (each realm gate\
ends in a Tribulation duel against a boss), and unlocks stronger cards, more school slots\
and bigger decks.\
The GA treats each realm as its own evolutionary pool (a sect lineage). Minimax drives\
turn by turn play. The GA can also evolve Minimax's evaluation weights, which gives NPCs\
distinct personalities such as an aggressive demonic cultivator or a defensive turtle shell\
elder.

### 2. Glossary

Qi: the resource spent to play cards. It regenerates each turn.\
Shield: temporary protection that absorbs damage before HP and decays each turn.\
DR (damage reduction): a percentage cut applied to incoming damage, capped at\
60% before Spear effects.\
DoT: damage over time, such as Bleed, Burn and Poison.\
Stack: a counter on a fighter for a status. Enemy stacks hurt the target. Self stacks\
buff the owner.\
Applier or generator: a card that adds enemy stacks or self stacks.\
Detonator or consumer: a card that cashes in enemy stacks or self stacks for a big\
effect.\
System Algorithm When it runs What it controls\
Cultivator\
generation\
Genetic Algorithm Offline pretraining,\
plus a small\
background run\
between encounters\
Enemy stats, schools,\
deck contents and AI\
personality weights\
Combat AI Determinized minimax\
with alpha beta\
pruning\
Real time on the NPC's\
turn\
Which cards to play, in\
what order, and how to\
manage Qi

## Source page 6

School: a themed family of 12 cards (for example Sword or Fire) with its own stacks\
and passive.\
Realm and stage: 9 realms, each split into Early, Mid and Late, for 27 stages in total.\
Round and turn: a turn is one fighter's turn. A round is one turn for each fighter.\
Play: one card played, including Basic Strike. Plays per turn are limited.\
Reference stack count (R): 3 stacks. Used to price effects that scale with stacks.\
Exhaust: a card usable once per battle.\
Tribulation duel: the boss fight that gates a realm breakthrough.\
Heaven's Wrath: the anti stall true damage that begins on round 12 of any battle.\
Genome: the data describing one NPC (stats, deck, AI weights and schools).\
Hall of fame: pretrained top genomes, used as benchmarks and as a fallback.

### 3. Combat rules

Resources and units\
A fighter has HP, Shield and Qi. Power percent and Shield percent are percentages of the\
caster's ATK. Heal percent is a percentage of the target's max HP. Shield decays 50% at\
the start of your own turn, or 25% for Earth.\
Turn structure\
1. Start of turn: apply Heaven's Wrath if the round is 12 or later, tick DoTs, durations and\
cooldown counters, decay Shield, regain Qi up to Max Qi, then draw to hand size.\
Finger Seal drain applies to the Seal's target after that target regains Qi.\
2. Play phase: play up to the smaller of 6 and your hand size, in any order.\
3. End of turn: unplayed cards stay in hand. Max hand is 7 and extras are discarded.\
Battles start with 0 Qi, so each fighter's first turn start regains Qi like any other. The\
second player gets +1 Qi on turn 1. The first player acts first in each round.\
Always available (not in the deck)\
Basic Strike: cost 0, 40% ATK, playable once per turn.\
Meditate: ends your turn, gives +2 Qi (up to Max Qi) and +1 draw.\
Reshuffle: when the draw pile is empty, the discard pile is shuffled in automatically.\
These prevent a dead hand.

## Source page 7

Cooldowns\
When a card is played its counter is set to its cooldown value. The counter drops by 1 at\
the start of each of your turns, and a card with a counter above 0 cannot be played. So\
cooldown 0 allows several plays in one turn, cooldown 1 only stops a replay in the same\
turn, and cooldown 3 locks the card for the next two turns. Initial cooldown sets the\
counter at battle start.\
Deck rules\
Size is 8 at realm 1, 10 at realms 2 and 3, and 12 from realm 4. Max 2 copies per card.\
One mulligan, which swaps up to 2 cards.\
Divine cards: max 1 in realms 5 to 7, and max 2 from realm 8.\
Qi Shield is the only universal deck card.\
A finisher is any Special or Divine card, or the A3 card before Specials unlock. A\
defensive card is any card that grants Shield, DR, Evade or healing.\
Win and lose\
HP at or below 0 loses. If both hit 0 together, the non active side wins. Dying to your own\
DoT or Heaven's Wrath at your own turn start loses. HP cost cards never reduce you below\
1 HP.\
Heaven's Wrath\
From round 12, at the start of each fighter's own turn that fighter takes true damage of\
4% × (round − 11) of max HP. It bypasses Shield and still obeys the per card cap of 40%. A\
battle at equal HP therefore ends by about round 18, and the first player dies first at\
exactly equal HP, a small edge for the second player that the mirror match test must keep\
within 3%. If both fighters are still alive at the start of round 20, the one with the higher\
HP percent wins, and the second player wins ties. The backstop only matters when heavy\
healing outpaces the damage.\
Damage pipeline (always in this order)\
1. raw = Power% × ATK × M × Ring, where M = clamp(1 + attacker buffs − attacker\
debuffs + target vulnerabilities, 0.5, 2.0).\
2. DR = min(0.60, D / (D + 10B) + status DR). Then reduce it by Spear's Rend (3% per\
stack) and the passive 10% ignore, with a floor of 0.

## Source page 8

3. after_DR = raw × (1 − DR).\
4. Per card cap: total damage after DR cannot exceed 40% of the target's max HP.\
5. Palm: 25% of its damage skips Shield. Shield absorbs the rest, then HP takes what is\
left.\
Lifesteal and Fist's Shield gain use the damage from step 4, before Shield absorbs it. True\
damage (Heaven's Wrath and Thunder's D2) skips steps 1 to 3 but still obeys the cap, and\
Shield absorbs it unless the text says otherwise. DoTs skip DR and M, and Shield absorbs\
them except Fire's Burn. Total DoT damage is at most 10% of max HP per turn.\
Element ring (6 cycle)\
Thunder > Water > Fire > Wood > Earth > Wind > Thunder. The attacking card's element is\
compared with the defender's main school (its first school slot). The winner deals ×1.15\
and the loser ×0.90, once per hit. Weapon schools and weapon cards are neutral to the\
ring, so there is only one multiplier system.\
Weapon cycle (mechanical edges only, no multiplier)\
Spear, Sword and Blade form one triangle. Fist, Palm and Finger form another. Cross\
triangle matchups are neutral.\
Blade > Spear: lifesteal outlasts Spear's slow ramp.\
Spear > Sword: Rend and DR ignore remove Sword's small armor edge while Spear's\
heavier hits finish before Bleed adds up.\
Sword > Blade: multi hit tempo beats lifesteal.\
Palm > Fist: 25% of Palm damage ignores the Shield Fist builds on.\
Fist > Finger: Shield blunts many small hits.\
Finger > Palm: Seal drains Qi that Palm's charged cards need.\
The round robin test in section 11 decides whether these edges are the right size.\
Status rules\
Stacks belong to one fighter and are capped. Excess is lost.\
Enemy stacks last 3 turns, refreshed on each gain. Self stacks follow the same rule.\
When the time runs out the whole status expires at once. Per turn losses such as\
Burn's −1 stack per turn are separate.\
Everything clears at battle end.

## Source page 9

A cleanse removes debuffs from its caster only, and only on cards that say cleanse. A\
heal does not cleanse unless the card says so.\
A detonator consumes all stacks of its status unless the text says up to N.\
Freeze: when Frost reaches 5, all Frost is consumed and the target loses 2 plays on its\
next turn (it never goes below 3 plays). It then has 3 turns of Freeze immunity.\
Sluggish at 2 or more removes 1 play per turn, with the same 3 play floor.\
Evade negates the first hit of the next attack (1 charge, expires after 2 turns, does not\
stop DoTs).

### 4. Realms and progression

Stat budget\
Stage index k = 1 to 27, and B(k) = 80 × 1.22^(k − 1).\
Stats from genes\
Four shares a, b, c and d sum to 1, and each is clamped to [0.15, 0.40]. After mutation,\
clamp every share, then rescale only the shares that were not clamped so the sum is 1.\
Repeat until no share is out of range.\
HP = 40·B·a\
ATK = 4·B·b\
D (defense rating) = 8·B·c\
Qi regen = 2 + floor(10·(d − 0.15) + 0.5), which gives 2 to 5\
Max Qi = min(18, 6 + realm + Golden Core bonus)\
The player chooses a preset share set at creation using the same limits (for example\
Balanced at 0.25 each) and may respec once at each realm breakthrough.\
School slots\
1 school at realm 1, 2 schools at realms 2 to 5, and 3 schools from realm 6.\
Realm table\
Every gate from realm 2 to 9 also ends in a Tribulation duel against that realm's boss.

## Source page 10

The cooldown reduction slot lowers one chosen card's cooldown by 1, to a minimum of 0.\
Tiers are Tier I for realms 1 to 3, Tier II for realms 4 to 6, and Tier III for realms 7 to 9.\
Stage breakthrough\
Each realm has Early, Mid and Late stages. Moving from Early to Mid or from Mid to Late is\
a stage breakthrough. Moving from Late to the next realm's Early stage is a realm\
breakthrough. When a stage's XP fills, a Bottleneck status stalls XP. Pay Spirit Stones plus\
# Realm Entry gate Permanent path\
choice\
Unlocks\
1 Qi Gathering Start None Tier I (Arts,\
Motion), hand 5,\
deck 8\
2 Foundation Foundation Pill + duel Mortal +3% all\
stats, Earthly +6%\
(needs 3 Qi types),\
Heavenly +10% (3\
treasures + all 6 Qi)\
2nd school slot,\
deck 10\
3 Crystal\
Condensation\
4 treasures +\
Condensation Elixir +\
duel\
School affinity:\
+10% damage in\
one school\
Cooldown\
reduction slot,\
Special S3\
4 Golden Core Core grade 1st to 5th\
(treasures + Qi orbs)\
+ duel\
Grade gives Max Qi\
+0 to +4\
Tier II, hand 6,\
deck 12, Specials\
S1, S2, S4\
5 Nascent Soul Soul elixir + aura +\
duel\
Mortal, Earth or\
Heaven soul (same\
ladder as realm 2)\
Divine slot, D1\
6 Spirit Severing Beast spirit trials +\
duel\
One passive of 3 3rd school slot\
7 Dao\
Comprehension\
3 matching Dao\
fragments + duel\
School unique Dao\
passive\
Tier III, hand 7,\
Specials S5, S6\
8 Void Refinement Void relic + duel +8% to two chosen\
stats\
2nd Divine slot,\
D2\
9 Ascension Final tribulation Ending choice Endgame

## Source page 11

a stage pill on every attempt, whether it succeeds or not. Success starts at 70% and each\
failure adds 10%, so the fourth attempt always succeeds. Each failure also costs 10% of\
that stage's XP. Failure never kills and never softlocks, because the base pill is always\
buyable.\
Realm breakthrough\
Gate items plus a Tribulation duel. You may retry after 1 in game day. Items are consumed\
only on a win.\
Starting state\
A new player starts at realm 1, stage Early, with one school, two copies of each of that\
school's A1, A2, A3 and Motion cards, and two Qi Shield.\
Time and XP\
A day has 3 action slots. Meditating, a battle, or a trip each uses 1 slot. XP sources are\
meditation, battles and pills.\
Anti grind. Qi Fatigue: from the third meditation in one day, meditation gives 50% less XP.\
Battle XP is multiplied by clamp(1 − 0.25 × (playerRealm − enemyRealm), 0, 1.25), so\
enemies four or more realms below you give no XP.\
Bounded power. The Heavenly path is costly, bonuses are fixed, DR is capped at 60% and\
the buff multiplier is clamped to [0.5, 2.0].

### 5. Card schema and power budget

Fields: id, name, name_alt, school, slot, type (Attack, Guard, Heal, Buff, Debuff, Detonator,\
Qi, Ultimate), rarity, tier, realm_req, cost, cooldown, initial_cooldown, target, power%, hits,\
scaling stat, duration, status applied (name, stacks, max, stacking rule), consume rule,\
exhaust, tags, effect text, lore, VFX, SFX, animation_ms, AI hints, and upgrades +1, +2 and\
+3.\
Power budget\
The validator checks every card when data loads. A card over budget fails. A card under\
70% of its budget is flagged for review but still legal.

## Source page 12

Cost c grants 60 + 45c points. Each point of cooldown adds 8. Exhaust adds 20%.\
Ultimates multiply the total by 1.3.\
Prices: 1% damage = 1. 1% Shield = 1. +1 Qi = 50. +1 draw = 40. One status stack = 25.\
Heal 1% of max HP = 7. Evade = 75. Cleanse one stack = 15. Draining 1 Qi from the\
enemy = 50. Paying 1% of max HP gives a credit of 6.\
Effects that scale with stacks are priced at the reference stack count R = 3, and never\
above the school's max stacks. Per card damage is still capped at 40% of the target's\
max HP, so a full stack detonation cannot exceed that.\
An upgrade at level n may spend up to (1 + 0.10 n) times the card's base budget. You\
earn a level by paying Spirit Stones plus one spare copy of the card. The level applies\
to every copy.\
Worked example: Phantom Blade Rain (Sword S1). Realm 4, tier II, Detonator, cost 3,\
cooldown 2, so its budget is 60 + 135 + 16 = 211. It consumes all Bleed for 55% per stack,\
one hit per stack at 100 ms intervals. At 0 stacks it deals 30% and refunds 1 Qi. At R = 3 it\
prices at 165 points. Lore: swords born from your own shadow. VFX: ghost swords gather,\
then rain. SFX: whoosh into metallic rain. Animation 900 ms. AI hint: combo_finisher, needs\
Bleed of 3 or more. Upgrades: +1 power 65% per stack (195 of 232), +2 cooldown 1 (203 of\
253), +3 refund 1 Qi per 4 stacks (241 of 274).

### 6. The 12 combat schools

Every school has an enemy stack (applied to the foe), a self stack (buffs the owner) and a\
passive.\
School Enemy stack (max) Self stack (max) Passive\
Blade Gash (6): marker Ferocity (6): +5%\
damage\
10% lifesteal on Blade\
damage\
Spear Rend (5): 3% less target\
DR each\
Momentum (4): +6%\
damage\
Ignores 10% of target\
DR (after the cap)\
Sword Bleed (8): 2% ATK DoT Intent (6): +4% damage A card with 3 or more\
hits gives +1 Intent\
(once per turn)\
Fist Fracture (6): target takes\
+4% Fist damage\
None (Shield is the\
resource)\
10% of Fist damage\
becomes Shield

## Source page 13


### 7. Slot template and all 144 cards

Each school fills the same 12 slots. A twist replaces any template clause it overlaps. The\
power budget validator has the final say on every number.\
School Enemy stack (max) Self stack (max) Passive\
Palm Internal Injury (6):\
marker\
Inner Force (6): +5%\
damage\
25% of Palm damage\
ignores Shield\
Finger Seal (6): drains 1 Qi per 2\
stacks at the target's\
turn start, max 3 per turn\
Open Meridian (5): +6%\
damage\
A Seal drain gives you +1\
Qi (once per turn)\
Fire Burn (6): 3% ATK DoT,\
loses 1 stack per turn\
Kindle (5): +6% Fire\
damage\
Burn bypasses Shield\
Water Frost (5): 6% less ATK\
each, Freeze at 5\
Tide (5): +6% Water\
damage\
Heal 3% max HP when\
you trigger a Freeze\
Thunder Shock (4): next hit +12%\
each, consumed on hit\
Static (5): +6% Thunder\
damage\
First Thunder hit each\
turn +10%\
Wind Buffet (4): at 2 or more,\
the enemy's first card\
each turn costs +1\
Tailwind (4): +5% Wind\
damage\
The 2nd Wind card in a\
turn draws 1 (once per\
turn)\
Earth Sluggish (4): at 2 or\
more, the enemy gets 1\
fewer play per turn (min\
3)\
Stone Skin (5): +8% DR Shield decays 25%\
instead of 50%\
Wood Poison (8): 1% max HP\
each, no per turn loss\
Bloom (5): heal 1% max\
HP per stack at turn\
start\
Heal cards also grant +1\
Bloom\
Slot Realm Cost CD Template effect\
A1 Art 1 1 0 70% damage + 1 enemy stack\
A2 Art 1 1 0 60% damage + 1 self stack\
A3 Art 1 2 1 3 hits of 40% + 1 enemy stack

## Source page 14

Deck validity (players and GA output)\
A detonator needs at least 2 enemy stack appliers of its school in the deck. Copies\
count.\
A consumer needs at least 2 self stack generators. For Fist, Shield generators count.\
At least 3 cards cost 1 or less, at least 1 defensive card and at least 1 finisher.\
HP cost cards pay 5% max HP and never reduce you below 1 HP.\
Cards (slot, name, twist)\
A twist marked in brackets replaces the matching part of the template. Numbers in\
brackets that differ from the template were lowered to fit the budget.\
Blade: A1 Crescent Cut. A2 Rending Edge [heal 3%, damage 55%]. A3 Triple Draw. M\
Shadow Step [+1 Ferocity]. S3 Notch and Slice. S1 Butcher's Reckoning. S2 Bloodrage\
Cleave [pay 5% HP]. S4 Thousand Cuts. D1 Sky Splitting Slash [heal 10% of damage]. S5\
Crimson Guard [60% Shield, +1 Ferocity, pay 5% HP]. S6 Blood Oath [+2 Ferocity]. D2\
Hundred Demon Blade [consumes Ferocity, +15% each].\
Slot Realm Cost CD Template effect\
M Motion 1 1 3 Evade + twist\
S3 Special 3 2 2 Detonate up to 2 enemy stacks at 50% each (base\
40%)\
S1 Special 4 3 2 Detonate all enemy stacks at 55% each. At 0 stacks\
30% and refund 1 Qi\
S2 Special 4 3 2 Consume all self stacks: 120% + 25% per stack\
S4 Special 4 3 2 5 hits of 35%, +1 hit per 2 enemy stacks consumed\
(up to 4)\
D1 Divine 5 5 4 Exhaust, 320% + twist\
S5 Special 7 2 3 Defense or sustain twist\
S6 Special 7 4 3 Apply 3 enemy stacks, then 40% per total stack\
(not consumed)\
D2 Divine 8 6 5 Exhaust, 400% + twist

## Source page 15

Spear: A1 Thrusting Spear. A2 Coiled Stance. A3 Triple Lunge. M Skirmisher's Hop [+1\
Momentum]. S3 Quick Pierce. S1 Armor Shatter Impale [35% per stack plus a 20% hit per\
Rend consumed]. S2 Charging Dragon. S4 Barrage of Thorns. D1 Dragon Impale [Rend ×2].\
S5 Planted Bulwark [50% Shield, +1 Momentum]. S6 Siege Breaker. D2 Heaven Piercer\
[ignores 50% DR].\
Sword: A1 Dawn Edge. A2 Poised Stance. A3 Twin Gleam. M Gleam Dash [next Sword card\
+20%]. S3 Quick Reaping. S1 Phantom Blade Rain. S2 Intent Release. S4 Orbiting Swords.\
D1 Falling Star Sword [Bleed ×2]. S5 Sword Heart Guard [50% Shield, +1 Intent]. S6 Sword\
Tide. D2 Heaven Sundering Array [7 hits, +10% per Intent consumed].\
Fist: A1 Iron Knuckle [+30% Shield, damage 50%]. A2 Stone Stance [60% Shield instead of\
a self stack, damage 45%]. A3 Rapid Barrage. M Stone Footwork [+30% Shield]. S3 Quick\
Break. S1 Bone Cracking Blow. S2 Shield Burst [all Shield to damage 1:1, max 25% of target\
HP]. S4 Meteor Fists. D1 Sky Rattling Fist [+100% Shield]. S5 Immovable Guard [90%\
Shield, no damage]. S6 Titan's Tempering [also converts 50% Shield to damage]. D2\
Mountain Fall Fist [Shield 1:1.5, max 30% of target HP].\
Palm: A1 Gentle Wave Palm. A2 Gather Breath. A3 Triple Wave. M Floating Cloud Step [+1\
Inner Force]. S3 Echo Palm. S1 Organ Rattling Strike. S2 Surge Release. S4 Cascading\
Palms. D1 Ocean Churning Palm [50% ignores Shield]. S5 Calming Breath [heal 6%, +1\
Inner Force]. S6 Hidden Seven Wounds. D2 Heaven Collapsing Palm [consumes Inner\
Force, +15% each].\
Finger: A1 Piercing Point. A2 Open the Gate. A3 Triple Jab. M Phantom Point Step [drain 1\
Qi]. S3 Quick Seal. S1 Void Burst Strike [each Seal consumed drains 1 Qi (max 3), 20% per\
stack]. S2 Meridian Cascade. S4 Flurry of Points. D1 Heavenly Seal Strike [Seal ×2]. S5 Qi\
Circulation [gain 3 Qi, no damage]. S6 Soul Locking Technique. D2 Void Sundering Finger\
[drain 3 Qi, +20% if Seal is 4 or more].\
Fire: A1 Ember Dart. A2 Kindle Flame. A3 Triple Spark. M Flame Leap [+1 Kindle]. S3 Flicker\
Burst. S1 Ember Detonation. S2 Furnace Roar. S4 Meteor Shower. D1 Crimson Lotus Fire\
[Burn ×3]. S5 Heat Haze [50% Shield, +1 Kindle]. S6 Wildfire Sweep. D2 Sun Scorching\
Pillar [doubles Burn stacks, max 6].\
Water: A1 Ice Needle. A2 Gathering Tide. A3 Triple Droplet. M Ripple Slip [+1 Tide]. S3\
Shatter Chip. S1 Glacier Crash. S2 Tidal Surge. S4 Hail Barrage. D1 Nine Springs Torrent\
[Frost ×2]. S5 Mist Veil [60% Shield, cleanse 1 DoT stack]. S6 Frozen Domain. D2 Absolute\
Zero [if Frost is 4 or more, force Freeze, and immunity still applies].

## Source page 16

Thunder: A1 Spark Bolt. A2 Charge Up. A3 Triple Arc. M Lightning Step [+1 Static]. S3\
Quick Crackle. S1 Storm Discharge. S2 Overload. S4 Chain Lightning. D1 Wrath Bolt [Shock\
×2]. S5 Grounding Aura [50% Shield, remove your Shock]. S6 Tempest Call. D2 Nine\
Heavens Bolt [true damage, still capped].\
Wind: A1 Cutting Gust. A2 Rising Breeze. A3 Triple Squall. M Wind Walk [draw 1]. S3 Quick\
Gust. S1 Cyclone Rupture. S2 Hurricane Release [3 or more Tailwind consumed draws 1\
next turn, base 95%]. S4 Razor Storm. D1 Storm Dragon Descent [Buffet ×2]. S5 Eye of the\
Storm [40% Shield, draw 1]. S6 Tempest Cage. D2 Skyfall Typhoon [refund 2 Qi].\
Earth: A1 Pebble Shot. A2 Harden Skin. A3 Triple Boulder. M Burrow Slip [+1 Stone Skin]. S3\
Tremor Chip. S1 Quake Rupture. S2 Avalanche. S4 Landslide. D1 Mountain Crusher [+60%\
Shield]. S5 Mountain Bastion [70% Shield, +1 Stone Skin]. S6 Sinking Ground. D2 World\
Shaker [Sluggish ×2].\
Wood: A1 Thorn Seed. A2 Sprout. A3 Triple Seedling. M Vine Sway [+1 Bloom]. S3 Quick\
Wilt. S1 Withering Bloom. S2 Verdant Burst [heal 2% max HP per Bloom consumed, base\
90%]. S4 Briar Storm. D1 Ancient Tree Judgment [Poison ×3]. S5 Rebirth Blossom [heal\
12%, cleanse 3 of your own debuff stacks]. S6 Thorn Prison. D2 Ten Thousand Flowers\
[heal 15%, +3 Bloom, base 380%].\
Universal cards (all schools): Basic Strike, Meditate, and Qi Shield (cost 1, 60% Shield,\
cooldown 1). Only Qi Shield goes in a deck.

### 8. Combat AI: Minimax

Standard Minimax struggles with large hands and hidden information, and battles here\
have no chance nodes except draws. The design uses determinized minimax: sample\
possible hidden hands, search each, and average.\
Node: one full turn (a play sequence), not one card, which avoids a combinatorial\
explosion.\
Move generation: all legal sequences (affordable, off cooldown). Keep the top K = 12\
by a cheap heuristic, always including Meditate and the highest damage line, with\
setup then detonate lines ordered first.\
Depth and budget: iterative deepening to 2 plies (the NPC's turn, then the player's\
reply). Cap at 20,000 nodes or 150 ms, then return the best fully searched move.\
Transposition table: keyed on HP bucket, Shield bucket, Qi, statuses and cooldowns.

## Source page 17

Hidden information: the NPC sees the board, cooldowns and played cards, but not\
the hand. It samples N = 4 hands from the player's equipped deck minus the cards\
seen in the discard since the last reshuffle, runs alpha beta search on each, and picks\
the move with the best average value.\
Evaluation (terms normalized to −1 to 1): E = w1·ΔHP + w2·ΔShield + w3·ΔQi +\
w4·StatusValue + w5·KillThreat − w6·SelfDeathRisk. A win or loss is ±10,000 minus\
depth, so faster wins score higher. StatusValue = sum of stacks × expected damage,\
plus Seal (Qi drained), Buffet (cost increase), Sluggish (plays removed) and Bloom\
(expected healing). Weights come from the genome, clamped to [0.1, 2.0].\
Difficulty tiers: depth 1 to 2, N 2 to 4, random move rate ε from 0.15 down to 0. The\
Tribulation boss uses depth 2, N = 6 and ε = 0.\
Determinism: seeded RNG per battle. Ties are broken by the seeded RNG, so replays\
and tests are reproducible.

### 9. Enemy generation: Genetic Algorithm

Genome: 4 stat shares, 8 to 12 deck genes (matching the realm's deck size), 6 AI weights\
(w1 to w6), a main school gene, and secondary schools up to the realm's slot count. A\
genome is independent of stage. Its stats are scaled by B(k) when the NPC is spawned.\
Repair after every crossover or mutation: cards legal for the realm, max 2 copies, at least\
3 cards cost 1 or less, at least 1 defensive card and 1 finisher, the main school has at least 6\
cards (5 at deck size 10, 4 at deck size 8), and detonators and consumers get their appliers\
and generators added. A genome that cannot be repaired is replaced by a random valid\
one.\
Fitness: fitness = 100 − 200·max(0, |WR − t| − 0.05) + 15·Diversity + 10·TurnScore −\
20·Degenerate. That makes the target a band: t is 0.50 for normal NPCs (band 0.45 to\
0.55) and 0.65 for bosses (band 0.60 to 0.70). It targets a band, not maximum win rate, so\
the GA does not converge on one broken deck.\
WR: 16 games, which is 8 opponents with both sides played. Every genome in a\
generation uses the same seeds. With 16 games the win rate has a standard deviation\
near 0.125, so the GA relies on selection pressure over many generations. A genome\
that enters the hall of fame is first re-tested over 64 games.\
Panel: the first pass uses 8 archetype bots only, because no hall of fame exists yet.\
Later passes use 5 archetype bots plus 3 hall of fame genomes.\
TurnScore: 1 when fights average 6 to 12 rounds, falling linearly outside.

## Source page 18

Degenerate: 1 if any fight ends in 2 turns or fewer, or if more than 15% of its fights\
reach Heaven's Wrath.\
Diversity: fitness sharing (divide by the count of similar genomes).\
Operators: population 40 per realm offline, 12 at runtime. Tournament k = 3. 2 elites.\
Crossover is one point on the deck, uniform on weights and BLX alpha on shares, then\
repair. Mutation is a deck slot swap with p = 0.08, weight Gaussian σ = 0.1, and shares\
±0.03 followed by the clamp and rescale rule. 30 generations offline and at most 3 at\
runtime in the background.\
Runtime adaptation (bounded):\
Counter breeding uses only the player's public school distribution, weighted at 30%\
of fitness.\
Difficulty is a rolling average of the last 5 battles, moving the target by at most ±0.10.\
After 3 losses in a row, the next rival is the previous one rolled back one generation. A\
player can still throw 3 fights on purpose, but only once per realm gap.\
If generation fails validation or runs out of time, fall back to the pretrained hall of fame.\
Tribulation boss: the top offline genome for that realm, at 1.0× budget and maximum\
search depth. Extra challenge comes from its deck and AI, never from stat cheating.\
Comprehension (loot): after defeating an evolved NPC, roll 50% for each distinct card in\
its deck. If any roll succeeds, learn exactly one of those cards at random, so at most one\
per battle. Only cards at or below your realm tier count. You can own up to 3 copies. The\
third copy is the spare that pays for upgrades.

### 10. Loopholes and fixes

Loophole Fix\
Shield and heal stalling Heaven's Wrath from round 12 and a backstop at\
round 20\
Dead hand Basic Strike, Meditate and Reshuffle are always\
available\
Free damage loop Basic Strike once per turn, 6 plays per turn max,\
cooldowns, Divine cards exhaust

## Source page 19

Loophole Fix\
One best deck Power budget, copy cap, band targeting fitness,\
60% card frequency check\
Illegal GA output Repair, validation, hall of fame fallback\
Overfitting to the player 30% archetype weight cap, fitness sharing\
Throwing fights for easier opponents 5 battle average, ±0.10 limit, rollback only after 3\
losses\
Farming weak enemies Realm gap XP multiplier, Qi Fatigue\
Bad breakthrough luck Pity (4th attempt certain), no death, base pill\
always buyable\
Stat inflation Fixed path bonuses, DR cap, buff clamp\
Slow Minimax on mobile Turn level nodes, K = 12, node and time cap\
NPC sees your hand Determinized hand sampling\
Irreproducible bugs Seeded RNG everywhere, battles and GA\
First player edge +1 Qi for the second player, GA plays both sides\
Detonator with no setup Applier requirement, reduced 0 stack effect\
Lock outs (Freeze, Sluggish, Seal) Freeze immunity, 3 play minimum, Seal cap of 3 Qi\
per turn\
One shot kills 40% per card cap, 10% DoT cap\
HP cost self kill Floor at 1 HP\
Double multiplier snowball One ring, and the weapon cycle is mechanical only\
Unreachable deck sizes at low realm Deck of 8 at realm 1, 10 at realms 2 to 3\
Simultaneous death The non active side wins\
Loot snowballing Realm cap, copy cap, one card per battle\
Wrath kills both fighters at once Wrath hits only the fighter whose turn is starting

## Source page 20


### 11. Verification checklist (simulate before building)

These are simulation checks on the rules, not code to write yet.\
1. All 144 cards pass the power budget, cards under 70% are reviewed, and every\
possible deck passes validation.\
2. Mirror matches are 50% ±3% for first and second player.\
3. Same realm fights last 6 to 12 rounds, and fewer than 5% reach Heaven's Wrath.\
4. No card other than Qi Shield appears in more than 60% of GA decks, and no school is\
the main school in more than 15%.\
5. In the 12 × 12 round robin using the pretrained hall of fame, every school's overall win\
rate is 45% to 55%, and no matchup exceeds 65/35. Each weapon triangle edge\
should fall between 55/45 and 65/35.\
6. No lock out: no fight where one side takes no actions for 2 or more turns in a row\
(Freeze, Sluggish and Seal combined).\
7. Each realm's Tribulation boss is beatable by an average strength player deck in at\
least 40% of runs.\
8. A bot that only plays Basic Strike and Meditate loses at least 70% of fights against a\
school bot.

### 12. Values still to playtest

These are starting estimates. Simulation sets the final numbers: the budget growth rate\
1.22, the HP to ATK ratio, the Heaven's Wrath start round (12) and slope (4%), the\
backstop round (20), ring multipliers 1.15 and 0.90, per stack percentages, the heal price\
(7) and Evade price (75), the Divine templates (320% and 400%), the upgrade budget\
growth (10% per level), the Evade and Seal caps, the 40% damage cap and 10% DoT cap,\
the Minimax settings (K, N, depth), the GA panel size and game count, and the template\
power numbers until the budget validator has run on all 144 cards.

### 13. Content still to design

Nothing in the rules above depends on these, but each needs content before launch.\
The three realm 6 passive options and the twelve school Dao passives at realm 7.\
The Spirit Stone economy: stage pill prices, battle rewards and the upgrade cost.\
Base battle XP, and the XP needed per stage.

## Source page 21

The world map, NPC roster and the three endings at realm 9.\
Interface flow, art direction and audio.
