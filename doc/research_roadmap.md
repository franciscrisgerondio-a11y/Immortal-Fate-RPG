# Combat AI research roadmap

**Phase 1 complete.** The [Standard Minimax baseline](testing.md#phase-1-standard-minimax) is saved. Next, [set the comparison rules](#2-set-the-rules-for-a-fair-comparison) before training any replacements.

Minimax chooses every campaign enemy move. The Genetic Algorithm (GA) runs offline. A developer reviews any proposed settings before players can encounter them.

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

## 2. Set the rules for a fair comparison

- [ ] Choose several starting seeds in advance. A seed is a number that lets us repeat a training run or deal. Reserve separate deals for training, validation, pilot rehearsals and the final study.
- [ ] Give all groups the same opponents and corresponding shuffle seeds. Alternate who starts and swap seating assignments where the rules allow. Keep decks and stats identical for A and B. Record every change allowed for C and D.
- [ ] Define the primary measure as the gap between the observed win rate and the intended difficulty against simulated opponents. Targets are 50% for rivals and 65% for bosses. Report the two roles separately.
- [ ] Decide how much improvement would justify extra training, which tactical mistakes would block a release and how much decision time is acceptable. Record these criteria before comparing results.

**Done when** the study plan specifies the match schedule, measurements, treatment of failed matches and rules for choosing a profile. Keep the final study deals untouched until step 5.

## 3. Build the missing experiment tools and finish the baseline

- [ ] Extend the [playtest driver](../tools/playtest.py) to run A–D against a common set of opponents, export one CSV row per battle and generate a comparison report. Check for incomplete matches, missing pairs and accidental seed reuse.
- [ ] Run A and B on development deals across the baseline schedule. Verify the report against individual battle histories.
- [ ] Add a way to pass the selected profile from one cycle into the next without installing it in the game. Save a separate copy after each cycle. If no replacement qualifies, keep the previous version and record that decision.
- [ ] Use new training and validation deals for each cycle. Save C after cycle 1, then continue that same run to obtain D. Repeat the entire sequence independently from B with different starting seeds.
- [ ] Keep the shared study test separate from the [trainer’s per-run tests](combat_ai.md#experiment-seeds). Verify that test results cannot change which version enters the next cycle.

**Done when** a small automated check reproduces all four groups, preserves C while training D and handles a cycle with no improvement. No study run changes the player’s save or installs a profile.

## 4. Try the design on nine cases

- [ ] Use Fire, Earth and Sword at realms 1, 5 and 9. First rehearse the workflow with short jobs. Then time a full training cycle before committing to the larger schedule.
- [ ] Compare A–D on practice deals. Repeat the Minimax comparisons under both the fixed Arena budget and the campaign’s 150 ms decision target. Use one worker for timing measurements.
- [ ] Estimate total runtime and how much results vary across seeds. Use those estimates to set the number of independent repeats and deals for the full study. Record the final plan before starting it.

**Done when** all nine cases produce complete, comparable reports and the cost of the full study is known. The existing short [training pilot](testing.md#combat-and-training) checks the software and cannot approve a profile.

## 5. Run the full study

- [ ] Cover all 108 school–realm combinations for rivals. Evaluate bosses separately using their actual encounter decks and stats. Keep boss optimization limited to tactics.
- [ ] Save all selected versions before revealing the shared final results. Evaluate A–D against the same reserved opponents and deals, including unfamiliar matchups. Record each version’s performance under campaign timing.
- [ ] Run a separate comparison with rival decks and stats held fixed. This shows how much of any improvement comes from Minimax’s decisions rather than a stronger loadout.

**Done when** every scheduled match has a result or a documented reason for exclusion. Archive the settings, seeds, raw CSV files, run logs and generated reports together.

## 6. Decide whether extra training is worthwhile

- [ ] Compare B with C and C with D. Report differences in percentage points and 95% confidence intervals. Keep games from the same deal together and account for independent training runs.
- [ ] Check missed wins, avoidable defeats, Qi use, combinations, battle length, worst matchups and decision times. Report typical and slow decisions alongside training hours per cycle.
- [ ] Check whether offline rankings hold under campaign timing. Explain any changes by school or realm. Three cycles use more computation, so this comparison measures the value of extra training. It cannot isolate the effect of restarting training.

**Done when** the evidence supports keeping the original settings, using one cycle, using additional cycles or reporting an inconclusive result. Keep the final results intact if a new idea needs another experiment.

## 7. Verify the player experience and finish the paper

- [ ] Review qualifying profiles in an isolated build using the [deployment checks](combat_ai.md#reports-and-deployment). Confirm the game loads the intended settings, falls back safely and keeps Minimax in control.
- [ ] Run the [campaign and quest checks](testing.md#coverage). Verify Defy, Bind, Obey and the deadline failure. Report automated runs, human playtests and coverage of the 96 optional school requests separately.
- [ ] Bundle only reviewed profiles that pass the release criteria. Preserve the previous versions for rollback. Update the player guide and changelog to reflect what actually ships.
- [ ] Complete the paper. Use the [literature review](../Papers/SUMMARY.md) for Chapters 1–2, the saved protocol for Chapter 3, measured results for Chapter 4 and the training recommendation and limitations for Chapter 5.

**Done when** the published tables can be reproduced and the paper distinguishes simulated difficulty from what human players experienced.
