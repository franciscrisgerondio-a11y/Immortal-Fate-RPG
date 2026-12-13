# Combat AI and offline training

[Battle rules](mechanics.md#current-battle-rules-and-controls) · [Game design](README.md) · [School results](testing.md#school-balance) · [Verification](#verification)

The [additional research repetitions](testing.md#additional-repetitions) reuse the original offline search budgets and six adjustable weights with new seeds. They do not install profiles or change live Minimax decisions.

## What the player sees

For a plain-language overview, open the [AI walkthrough](ai_workflow.html) in a browser. It follows the campaign through all endings, explains one enemy turn and shows where offline training fits.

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

Minimax copies and freezes the card cost table once for each decision. Branches share that table and keep separate combatants, hands and status effects. Each action restores its own random stream before simulation. Simulated End Turn still resolves the draw, reshuffle, recovery and status changes while skipping event messages. Live actions still generate the full event sequence. The [performance replay](testing.md#minimax-performance-replay) checks fixed-budget choices and search work. Faster searches can finish more of a timed campaign turn and may change the chosen move.

## Offline optimization

Follow the [research roadmap](research_roadmap.md) to compare the original settings with one and three training cycles. The [Phase 1 replay](testing.md#phase-1-standard-minimax) preserves the original school-specific settings for Group B. The [study runner](testing.md#phase-3-comparison-runner) links three isolated trainer calls. It starts each independent repeat from B, keeps the first selection as C and passes each validation choice into the next cycle. D uses the third selection. Per-cycle test scores cannot choose the next parent.

Research runs ignore installed profiles and the archive. The [study scheduler](testing.md#run-or-resume-the-development-baseline) runs fixed-budget Arena games only. Both sides use up to 16,000 actions, four sampled hands, a root beam of 12 and up to four turns of search in critical positions. The 900-action training budget can end a pass earlier. No research decision has a wall-clock limit. The 150 ms target still applies to live gameplay.

The study evolves only six evaluation weights. Fitness is 100 × wins / games for a complete tournament. The incumbent survives a tie on fresh validation deals. Tactical mistakes and elapsed time are recorded separately. Research checkpoints cannot be installed by the trainer. The ordinary game balance trainer still scores target difficulty and tactical quality.

The medium study trains six candidates for ten generations per cycle against three rotating schools. Two deals and both opening assignments give 12 games per candidate. Validation compares the incumbent and two finalists against the Fire, Earth and Sword presets plus the incumbent. A separate checkpoint test uses new shuffles. Both panels use two deals per opponent. The default game trainer below keeps its own configuration.

The [offline study tournament](../tools/studyTournament.gd) saves each completed candidate evaluation, including validation and checkpoint tests. On [worker recovery](testing.md#training-recovery), the GA repeats its seeded selection and mutation steps and restores saved battle results only when the inputs match. Recovered games count once. The runner adds failed attempts when a failure record exists. After a host interruption, the [Phase 6 analysis](../Papers/phase6/README.md#training-cost) accounts for confirmed work missing from two checkpoint durations. This recovery mechanism runs only in the isolated study.

The [playtest driver](testing.md#combat-and-training) schedules paired Minimax mirrors, cross-school matchups and separate offline training processes. Use `--cross-pairs 2` to check both opening orders and both shuffle assignments per matchup. Minimax estimates Poison and Bloom using the same per-stack rates as the battle engine. The [school results](testing.md#school-balance) describe equal-stat preset decks at the screening budget.

The driver passes `--isolated=true` to the trainer to store validation data, finalist deck lists, tactics and any approved resource in the test profile. The normal standalone trainer still uses `build/combat_training/`. Neither path deploys a candidate. The quest pilot adjusts only its own test evaluation to favor objectives such as keeping a stance or accumulating Shield.

[Training](../ai/geneticAlgorithm.gd) separates populations by school, realm and role (rival or boss). Every pairing uses the same deal seed twice with opposite openers. [Tournament scoring](../ai/tournament.gd) runs Minimax on both sides. The 900-action training budget uses one sampled hand. Full validation and final testing use the Arena budget and normal or boss sample settings.

- The default run uses 12 individuals, 30 generations, two elites, three-way parent tournaments and eight rotating school opponents per generation. Same-realm archived champions join the panel. Elites carry forward. Crossover and mutation adjust six tactical weights, combination priority and search width. Rivals also exchange deck cards, try legal replacements and redistribute stat shares. Boss optimization preserves its training deck and stats. Live authored bosses import only the tactical settings.
- Duplicate detection ignores deck order and groups nearby numeric traits in tenths. Fresh legal variants fill duplicate slots. After three generations without a new best score, one elite survives and the rest are reseeded. Changing panels make generation scores approximate. The finalists face a common validation panel.
- Fitness rewards closeness to a 50% rival or 65% boss win rate, a six-to-twelve-round pace, varied openings, successful combinations and efficient Qi use. Very short fights, Wrath, missed wins and survivable defeats cost points. Targets are training goals, not measured campaign win rates.
- A full run compares both finalists and the incumbent against all twelve school baselines, eligible archived champions and the incumbent, with fresh paired seeds. Promotion requires a strictly better score, no worse distance from the target win rate, no extra one-round games, Wrath fights, missed wins or survivable defeats, and zero aborted matches. A pilot can never promote a profile.

### Experiment seeds

Choose a signed 64-bit `--seed` before the run. The default is `42000`. This number initializes the GA and determines three separate schedules of Minimax matches. For a given experiment, changing mutation counts or the number of generations leaves the validation and test deals unchanged.

| Group | Deals per opponent | Who plays | What the results control |
|---|---:|---|---|
| Training | 2 each generation | Every genome on the same rotating panel and deals | Fitness, parents and the two elites |
| Validation | 4 | Both elites and the incumbent | One selection using the score and safety checks |
| Final test | 4 fresh deals | The selected profile, plus the incumbent if an elite qualified | Reported performance only |

Each deal plays twice with opposite openers. A full panel without archived opponents has 13 entries, so each profile plays 104 validation games. The selected profile plays 104 more on the test deals. When no elite qualifies, the incumbent is tested once. An incomplete tournament fails the run. Test scores never break ties, rerank elites or reverse the validation decision.

Pilots use their own three ranges. They play two deals per opponent in each stage. The third stage is a rehearsal, leaving the full test deals unused. A pilot never proposes a replacement. The preset school balance screen is a separate experiment with its own [shuffle protocol](testing.md#combat-and-training).

**Reproduction.** The [schedule](../ai/tournament.gd) uses SHA-256 on `combat-v1/root/school/realm/boss/block`, with a one-based realm, a numeric boss flag and blocks 1–3 for full runs or 4–6 for pilots in the table’s order. The first ten hexadecimal digits give an offset inside a block of 2⁴⁰ seeds. Deal slots advance from that offset, wrapping inside the block. Generations occupy consecutive slots. Each pass visits the panel in recorded order. No GA random draws determine these offsets.

Use the same engine, code, inputs, archive and root to reproduce a result. Reusing a root after reviewing its final results is a replay. For a new evaluation after tuning, choose a fresh root in advance and retain the earlier report. Distinct seeds can still produce the same cards by chance.

The [medium schedule](../Papers/phase2/medium.json) preserves development root 101001 in block 7 and uses rehearsal root 202001 in block 8. Phase 5 uses three independent roots (203001, 203003 and 203007). The runner locks all profiles before the common evaluation on block 9. Block 10 stays unused. The serial and parallel replay checks use roots 204001 and 204002 in block 11. A separate short-budget training check uses root 204003. See the [previous full schedule](../Papers/phase2/strength.json) and [historical v1 experiment](../Papers/phase2/README.md).

### Reports and deployment

The initial [Phase 7 review](../Papers/phase7/README.md) retained the presets. The [trainer](../tools/trainCombat.gd) saves a release proposal only from a complete, non-pilot balance run with a qualifying finalist. The win-rate experiment used a smaller validation panel and its own objective. All 81 original checkpoints retain `approved: false`. Testing their loading and timed opening moves in an isolated project did not alter the live profile directory.

The subsequent [rival balance review](../Papers/phase7/README.md#rival-balance-review) evaluates the distinct three-cycle weight sets independently of the paper’s wins. The [offline runner](../Papers/phase7/balance_rivals.py) takes only the six weights from a trained alternative. It checks the rest of each loadout against its preset and tests the serialized resource at the full Arena budget. Up to three frozen alternatives compete with the original preset in each of nine school and realm combinations. The game’s existing fitness and promotion rules decide whether a change qualifies. A separate test measures the locked choice. No study result is used to break a tie.

During play, [the rival loader](../ai/profiles.gd) looks up the encounter’s school and realm when creating a world duelist, random rival or regular Maw enemy. A match replaces the seeded tactical variant. Each fight gets a fresh copy so names, stages and art can change without modifying the resource. Minimax still selects each action with its campaign budget. Bosses have separate slots. To roll back a rival, remove its file from the bundled champion directory and rebuild. The original seeded variants remain available without migrating a save.

Each run creates a separate directory under `build/combat_training/`. The JSON report includes the root, `seed_version`, `training[].seeds`, `validation_seeds` and `test.seeds`. The zero-based `selected` index identifies an elite, with `-1` for the incumbent. See `test.selected` for the locked result. A separate `test.incumbent` appears when an elite qualified. Each evaluation records opponent order, pair results, rounds, resource use, search work and p50/p95/max decision times in microseconds. The time figures cover the candidate's Minimax decisions. The gate ignores timings. **Compare AIs** presents a shorter summary in the Arena.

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

Run the [combat regressions](testing.md#regression-suites) first. For a single Sword mirror and a small Earth boss training job, run these commands from the imported project root.

```sh
godot --headless --path . --script res://tests/seatBalance.gd -- --policy=minimax --pairs=1 --school=sword --realms=1
godot --headless --path . --script res://tools/trainCombat.gd -- --pilot=true --school=earth --realm=4 --boss=true --seed=42000 --population=3 --generations=2 --pairs=1
```

With an empty archive the example pilot plays 24 training and 24 validation duels, then eight rehearsal duels per tested profile. Expect no aborted games, nonzero simulated nodes and `approved: false`. Repeated seeds should give the same results apart from timings. One opening pair is a smoke check. Use [two pairs per matchup](testing.md#combat-and-training) to compare schools across both opening orders and both shuffle assignments. Mirror tests measure opening advantage separately.

For a full offline job, omit `--pilot=true` and the small population, generation and pair overrides. The defaults require thousands of duels. Validate a school and role separately before deploying any champion.

In Boss Duels, finish the first boss turn, inspect the heavy-art threshold, and compare a round that breaks the threshold with one that leaves it intact. Confirm the intent changes and the next boss turn clears the preparation. In the Arena, compare agents and inspect the diagnostic history. Random opponents should have no Minimax intent.
