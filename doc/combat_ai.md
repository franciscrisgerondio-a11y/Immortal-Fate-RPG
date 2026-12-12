# Combat AI and offline training

[Battle rules](mechanics.md#current-battle-rules-and-controls) · [Game design](game_design.md) · [Verification](#verification)

## What the player sees

Minimax chooses campaign and Boss Duel actions. **Random** remains an explicit Arena baseline. No campaign controller starts evolution or trains on the player. Each duel starts with empty observations.

An enemy's **Intent** line shows its tactical priority. It does not reveal a hidden card or guarantee an action. For example, a wounded rival leans toward defense but will still take an immediate win. In **Battle History**, enable **Show AI decisions and search details** for the opponent model, completed depth, hand samples, cutoffs, reused positions, sampled losses, and candidate sequences. Projected resources describe simulations. After a mid-turn draw the agent replans with the actual card.

### Boss phases and interruption

| Phase | Entry condition | Preference |
|---|---|---|
| Prepare | Above 65% HP at the start | Shield and school setup |
| Press | At or below 65% HP | More pressure on the opponent's HP |
| Last stand | At or below 30% HP | Strongest finishing pressure |

A hit can skip a phase. Healing never reverses a transition. After boss turns 1, 4, 7 and so on, a surviving boss with more than 10% HP to spare prepares a heavy art. The HUD shows the HP damage still needed to interrupt it. Reduce the boss's HP by 10% of maximum, rounded up, before its next turn. Shield absorption does not count. A successful interruption switches that turn's priority to guarding. Otherwise Minimax favors an attack costing at least two base Qi or a Divine art. The preference expires at the end of that boss turn. Ordinary costs, cooldowns, legal moves and damage limits still apply. No free attack, stun or forced card is granted.

## How a move is chosen

1. [Public combat observations](../ai/combatTactics.gd) record attack, guard and setup actions plus unspent Qi at End Turn. Two or more actions in a leading category signal a tendency. Saving at least two Qi on a majority of turns after two turns takes precedence. Attack predicts a need for protection, guarding favors setup and Qi, and saving or setup rewards pressure and disruption. Cloned forecasts never update the live counters.
2. [Minimax](../ai/minimaxAgent.gd) shuffles the acting fighter's undrawn cards and samples the opponent's hand from the combined hidden hand and pile with an independent seed. It knows the remaining card multiset. Neither the live hidden order nor live battle RNG drives its choice.
3. The beam keeps the leading line and reserves space for different tactical approaches. All twelve schools have preferred pairs in `SIGNATURES`. Mark builders, stack consumers and cross-school Shield conversion also receive setup credit. For example, Twin Gleam can prepare Intent Release, and Qi Shield can prepare Shield Burst. The rules engine decides actual damage, costs, cooldowns, evasion and stack consumption.
4. A verified winning sequence before an unknown draw takes priority. The agent compares completed turns, checks for losing replies, then searches a follow-up. Low HP or an impending heavy art can trigger a fourth turn of search when the budget permits. Alpha-beta cutoffs, duplicate elimination and a per-decision position cache limit repeated work. Losing fewer sampled positions takes priority over the average positional score. A partial pass never replaces the last completed ranking. A single-turn fallback remains possible. These checks cannot prove survival against every hidden hand or every sequence outside the beam.
5. Campaign search targets 150 ms or 20,000 simulated actions per decision. Fixed-budget Arena Minimax uses up to 16,000 actions. Standard and boss searches target four and six hand samples respectively at deeper levels. Lower budgets narrow the beam. Wall-clock limits and diagnostics can affect elapsed time. Use fixed budgets for repeatability.

## Offline optimization

The [playtest driver](automated_playtesting.md#combat-and-training) schedules paired Minimax mirrors, cross-school matchups and separate offline training processes. Use `--cross-pairs 2` to check both opening orders and both shuffle assignments per matchup. Minimax estimates Poison and Bloom using the same per-stack rates as the battle engine. The [school results](narrative_verification.md#school-balance) describe equal-stat preset decks at the screening budget.

The driver passes `--isolated=true` to the trainer to store validation data, finalist deck lists, tactics and any approved resource in the test profile. The normal standalone trainer still uses `build/combat_training/`. Neither path deploys a candidate. The quest pilot adjusts only its own test evaluation to favor objectives such as keeping a stance or accumulating Shield.

[Training](../ai/geneticAlgorithm.gd) separates populations by school, realm and role (rival or boss). Every pairing uses the same deal seed twice with opposite openers. [Tournament scoring](../ai/tournament.gd) runs Minimax on both sides. The 900-action training budget uses one sampled hand. Full validation uses the Arena budget and normal or boss sample settings.

- The default run uses 12 individuals, 30 generations, two elites, three-way parent tournaments and eight rotating school opponents per generation. Same-realm archived champions join the panel. Elites carry forward. Crossover and mutation adjust six tactical weights, combination priority and search width. Rivals also exchange deck cards, try legal replacements and redistribute stat shares. Boss optimization preserves its training deck and stats. Live authored bosses import only the tactical settings.
- Duplicate detection ignores deck order and groups nearby numeric traits in tenths. Fresh legal variants fill duplicate slots. After three generations without a new best score, one elite survives and the rest are reseeded. Changing panels make generation scores approximate. The final comparison uses a common held-out panel.
- Fitness rewards closeness to a 50% rival or 65% boss win rate, a six-to-twelve-round pace, varied openings, successful combinations and efficient Qi use. Very short fights, Wrath, missed wins and survivable defeats cost points. Targets are training goals, not measured campaign win rates.
- A full run compares both finalists and the incumbent against all twelve school baselines, eligible archived champions and the incumbent, with fresh paired seeds. Promotion requires a strictly better score, no worse distance from the target win rate, no extra one-round games, Wrath fights, missed wins or survivable defeats, and zero aborted matches. A pilot can never promote a profile.

### Reports and deployment

Each run creates a separate directory under `build/combat_training/`. The JSON report includes options, generation leaders, validation seeds, opponent order, pair results, wins by opening seat, rounds, resource totals, search work and p50/p95/max decision times in microseconds. The time figures cover the candidate's Minimax decisions. The gate ignores timings. **Compare AIs** presents a shorter summary in the Arena.

| Metric | How to interpret it |
|---|---|
| `avoided`, `risk`, `shallow` | Root alternatives with more sampled losses, sampled losses on selected plans, and decisions that stopped before reply scoring without a verified win |
| `lethal`, `missed` | Verified winning decisions and an independent check for wins missed within two actions from the starting hand, stopping at unknown draws |
| `avoidable` | After defeat, a counterfactual replay tests whether passing or playing one card and passing could survive the same legal response. The opponent might have chosen a different response. |
| `combos`, `finishers` | Landed primed finishers and all attempts, including evaded or unprimed attempts |
| `spent`, `overflow` | Qi spent and End Turn recovery lost at the cap |
| `openings`, `matchups` | Distinct first-turn sequences and candidate wins per paired opponent |

Only a passing full run writes a proposed `.tres` beside the report. Review its results before bundling it under `data/champions/<school>_<one-based realm>_<rival or boss>.tres`. Preserve a previous champion under `data/champions/archive/` with a distinct filename for future comparison. Avoid reusing a resource UID in the archive. [Runtime loading](../ai/profiles.gd) checks identity, role, legal cards, school representation, stat shares and search bounds. Missing or invalid profiles use built-in school decks and tactical presets or the configured boss. Rival presets can vary with the encounter seed. Pilot results never change the game.

## Verification

The [research comparison](../Papers/COMPARISON.md) relates the solver and offline trainer to published methods. Its [standalone probe](../Papers/COMPARISON.md#reproduce-the-probe) compares individual decisions on identical boards. See the [findings](../Papers/SUMMARY.md) for the limits of this test and proposed full-match checks.

From the project root, after Godot has imported the project, run the following commands. Use an isolated Godot user directory for save tests.

```sh
godot --headless --path . --script res://tests/testCombatAI.gd
godot --headless --path . --script res://tests/run_tests.gd
godot --headless --path . --script res://tests/testPreview.gd
godot --headless --path . --script res://tests/seatBalance.gd -- --policy=minimax --pairs=1 --school=sword --realms=1
godot --headless --path . --script res://tools/trainCombat.gd -- --pilot=true --school=earth --realm=4 --boss=true --seed=42000 --population=3 --generations=2 --pairs=1
```

The pilot runs twelve training duels and twelve validation duels with an empty archive. Expect no aborted games, nonzero simulated nodes and `approved: false`. Repeated seeds should give the same results apart from timings. One opening pair is a smoke check. Use the [larger balance runs](game_design.md#remaining-work-and-verification) for balance research.

For a full offline job, omit `--pilot=true` and the small population, generation and pair overrides. The defaults require thousands of duels. Validate a school and role separately before deploying any champion.

In Boss Duels, finish the first boss turn, inspect the heavy-art threshold, and compare a round that breaks the threshold with one that leaves it intact. Confirm the intent changes and the next boss turn clears the preparation. In the Arena, compare agents and inspect the diagnostic history. Random opponents should have no Minimax intent.
