# Combat AI research roadmap

**Phase 3 in progress.** Complete and audit the [fixed-budget A/B baseline](testing.md#run-or-resume-the-development-baseline) before moving on to the nine-case rehearsal. See the [starting profiles](../Papers/phase1/README.md) and [research settings](../Papers/phase2/strength.json).

The [automatic handoff](testing.md#automatic-phase-handoff) starts Phase 4 after the complete baseline passes its audit. It starts Phase 5 training and selection after verifying the pilot, timing one full cycle and recording the estimate and schedule. Final evaluation requires a separate lock on all selected profiles.

Minimax chooses every campaign enemy move. The Genetic Algorithm (GA) runs offline. A developer reviews any proposed settings before players can encounter them.

## Playing strength experiment

The [CSC 171 paper](../Papers/README.md) asks whether offline training improves Minimax’s win rate on unseen deals with equal search budgets. The [interim baseline](../Papers/SUMMARY.md#csc-171-interim-results) compares A and B only. The original [v1 protocol](../Papers/phase2/README.md) remains the record of the earlier difficulty experiment.

- [x] Set separate rehearsal and comparison roots in `combat-strength-v2`. Preserve the original Arena development assignments and exclude campaign histories. Repeat the final comparisons on one common revision.
- [x] Implement a research mode that evolves only the six position weights. Freeze decks, statistics, combination priority, search width, sampling rules and budgets. Verify the frozen fields after crossover, mutation, reseeding and checkpoint selection.
- [x] Configure the runner to rank candidates by wins on common training deals. After each 30-generation cycle with 12 candidates per generation, compare two finalists and the incumbent on separate matched validation deals. Keep the incumbent on a tie for first. Save C after cycle one and D after cycle three. Reserve unseen deals for the final comparison.
- [ ] Measure the change in fixed-budget win rate in percentage points for C minus B, D minus C and D minus B. Give each school and realm combination equal weight. Keep bosses separate. Estimate 95% intervals with 10,000 paired bootstrap samples, resampling training repeats and then deals while preserving seats and openers. Report Arena outcomes, tactical errors, latency and training hours alongside the primary result.

The 50% rival and 65% boss targets remain game balance checks. A higher win rate alone cannot authorize deployment.

## What we will compare

| Group | What plays the matches | What the comparison tells us |
|---|---|---|
| A · Random | Picks legal moves by chance | A vs B measures the benefit of planning |
| B · Standard Minimax | Uses the original settings, cards and stats | B is the reference for both training experiments |
| C · One training cycle | Minimax uses the settings selected after 30 generations | B vs C measures the benefit of one cycle |
| D · Three training cycles | Minimax uses the settings selected after three successive 30-generation cycles | C vs D measures the benefit and cost of two extra cycles |

One generation is a round of testing competing versions of an enemy. A cycle contains 30 such rounds. Keep the results after cycle 2 as well, so we can see when improvements slow down.

## 1. Record the starting point

- [x] Save the [environment and revision](../Papers/phase1/balance_plan.json) and [Group B settings](../Papers/phase1/settings.jsonl), including 151 card definitions and all 108 school and realm presets. No trained profiles were installed.
- [x] Schedule 864 identical-school and 2,376 cross-school battles across all nine realms. The 3,240 battles are planned for screening. The full schedule has not been played in Phase 1.
- [x] Run the [existing checks](testing.md#start-small) and reproduce [54 Group B matches](../Papers/phase1/matches.jsonl). All 583 decisions, winners and final health values matched.

From the project root with Godot configured, preview the nine balance jobs without playing any battles.

```powershell
python tools/playtest.py balance --cross-pairs 2 --plan --run research-baseline-plan
```

Use the [replay instructions](testing.md#phase-1-standard-minimax) to check the saved results. The [earlier school results](testing.md#school-balance) and [24-position experiment](../Papers/COMPARISON.md#experiment-with-the-three-search-budgets) provide background. Neither measured the effect of GA training.

## 2. Record the original v1 difficulty comparison

- [x] Reserve separate seed ranges for training, validation, rehearsals, selection and the final study. Record independent repeats and cycle roots in the [v1 protocol](../Papers/phase2/protocol.json).
- [x] Define common opponents and shuffle seeds, reverse opening turns and swap rival seats. Check that A and B keep the same loadout and record allowed C and D changes.
- [x] Measure the absolute gap from the intended win rate against simulated opponents. Score rivals against 50% and bosses against 65% separately.
- [x] Set the minimum gain at three percentage points, define paired uncertainty estimates, block tactical regressions and cap the campaign's 95th percentile decision time at 200 ms.

The [protocol checks](testing.md#phase-2-comparison-protocol) verify the schedule and thresholds. Keep the final study deals untouched until step 5.

## 3. Build the missing experiment tools and finish the baseline

- [x] Verify the [Minimax optimization](testing.md#minimax-performance-replay) against the original moves and search counters. Keep the current development baseline on its original combat code to preserve the original Arena settings. Use one common revision for all groups within each subsequent comparison.
- [x] Extend the [playtest driver](../tools/playtest.py) to run A–D against common opponents, export one CSV row per battle and check histories, matched deals and seed reuse.
- [ ] Complete all 1,296 development deals. Require 10,368 verified A/B games at the 16,000-action cap with no decision timer, up to four turns of search, four sampled hands and a root beam of 12.
- [x] Pass the validation winner to the next cycle without installing it. Preserve each checkpoint and record when the incumbent stays.
- [x] Verify independent repeats from B with fresh cycle seeds. Preserve C after cycle 1 and continue to D after cycle 3.
- [x] Keep the shared study test separate from the [trainer’s per-run tests](combat_ai.md#experiment-seeds). Test that per-cycle test scores cannot change the next starting profile.

**Engineering checks.** The original v1 run and the new fixed-budget checks use short training sequences. Exclude both from the study results. The study uses 900 simulated actions for training and 16,000 for validation and comparisons.

## 4. Try the design on nine cases

- [ ] Confirm the fixed settings and measure training cost during the rehearsal. The software check alone cannot establish a training benefit.

- [ ] Use Fire, Earth and Sword at realms 1, 5 and 9. First rehearse the workflow with short jobs. Then time a full training cycle before committing to the larger schedule.
- [ ] Compare A–D on 1,728 fixed-budget practice games. Use six workers and report decision time separately from wins.
- [ ] Estimate total runtime and variation between shuffles. For the automated run, retain the protocol’s three independent training repeats and four deals per opponent. Record the estimates and the fixed plan before starting selection. Report the time cost and uncertainty even if the full study extends past the paper deadline.

**Done when** all nine cases produce complete, comparable reports and the cost of the full study is known. The existing short [training pilot](testing.md#combat-and-training) checks the software and cannot approve a profile.

## 5. Run the full study

- [ ] Cover all 108 school–realm combinations for rivals. Evaluate bosses separately using their actual encounter decks and stats. Keep boss optimization limited to tactics.
- [ ] Save all selected versions before revealing the shared final results. Evaluate A–D against the same reserved opponents and deals, including unfamiliar matchups. Record each version’s performance under the same fixed search budget.
- [ ] Confirm that A–D use identical decks and statistics in the primary comparison. Report any later experiment that evolves the loadout separately.

**Done when** every scheduled match has a result or a documented reason for exclusion. Archive the settings, seeds, raw CSV files, run logs and generated reports together.

## 6. Decide whether extra training is worthwhile

- [ ] Compare fixed-budget win rates for B with C, C with D and B with D. Report differences in percentage points and 95% confidence intervals. Keep games from the same deal together and account for independent training runs.
- [ ] Check missed wins, avoidable defeats, Qi use, combinations, battle length, worst matchups and decision times. Report typical and slow decisions alongside training hours per cycle.
- [ ] Check whether gains hold across schools and realms. A three-cycle run uses extra computation, so record additional training hours. Test campaign responsiveness separately during deployment review.

**Done when** the evidence supports keeping the original settings, using one cycle, using additional cycles or reporting an inconclusive result. Keep the final results intact if a new idea needs another experiment.

## 7. Verify the player experience and finish the paper

- [ ] Review qualifying profiles in an isolated build using the [deployment checks](combat_ai.md#reports-and-deployment). Confirm the game loads the intended settings, falls back safely and keeps Minimax in control.
- [ ] Run the [campaign and quest checks](testing.md#coverage). Verify Defy, Bind, Obey and the deadline failure. Report automated runs, human playtests and coverage of the 96 optional school requests separately.
- [ ] Bundle only reviewed profiles that pass the release criteria. Preserve the previous versions for rollback. Update the player guide and changelog to reflect what actually ships.
- [ ] Complete the paper. Use the [literature review](../Papers/SUMMARY.md) for Chapters 1–2, the saved protocol for Chapter 3, measured results for Chapter 4 and the training recommendation and limitations for Chapter 5.

**Done when** the published tables can be reproduced and the paper distinguishes simulated difficulty from what human players experienced.
