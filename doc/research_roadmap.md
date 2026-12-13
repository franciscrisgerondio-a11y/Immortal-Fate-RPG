# Combat AI research roadmap

**Phase 7 review, 13 December 2026.** The [nine-case analysis](../Papers/phase6/README.md) favors three cycles for fixed-budget playing strength. The gain over one cycle was 3.54 percentage points across five repetitions (95% paired interval 1.85 to 5.49). A subsequent [balance review](../Papers/phase7/README.md#rival-balance-review) qualified four rival profiles. All nine [paper tables](../Papers/README.md) reproduce from the archived evidence.

The [automatic handoff](testing.md#automatic-phase-handoff) starts Phase 4 after the complete baseline passes its audit. It starts Phase 5 after verifying all nine pilot cases and timing a ten-generation cycle. Phase 5 locks all 27 trained sets of profiles before playing the 10,368 evaluation games.

Minimax chooses every campaign enemy move. The Genetic Algorithm (GA) runs offline. A developer reviews any proposed settings before players can encounter them.

## Paper revision

The [expanded manuscript](../Papers/README.md) covers eight sections. It separates the literature review from the theoretical framework, gives the method in Section IV, and distinguishes results, interpretation and limitations. The 53 references date from 2017 to 2026. Nine figures explain the search, sampling design and findings. Three algorithms describe the decision rule, evolution and bootstrap.

The 17 verified tables include two additional checks on the existing observations. Opening order and sensitivity to one omitted repetition help explain how the average is formed. The additional audit added 18 training histories.

The [additional repetitions](testing.md#additional-repetitions) passed the audit beyond the time cutoff for a further pair. Paper revision phases 4–6 are complete. The manuscripts report both the original and additional estimates and use all 17,280 games in the pooled analysis.

- [x] Complete [cost sensitivity, timing variation, efficiency intervals and marginal gain comparisons](../Papers/phase6/README.md#paired-follow-up-on-the-five-repetitions) from existing archives. The efficiency contrast remains uncertain.

### Eight-stage manuscript review

- [x] State the research contribution and four questions. Compare related methods and check the bibliography.
- [x] Verify the search, status and tactical equations against the implementation. Document settings, hardware and independent repetitions.
- [x] Recalculate the results and normalized costs. Relate each finding to its question and distinguish limitations by type.
- [x] Review wording, inspect both editions, verify the tables and document remaining uncertainty. The aspirational rating requires independent assessment.

## Playing strength experiment

The [CSC 171 paper](../Papers/README.md) addresses four research objectives using the completed experiment.

1. Compare trained and standard Minimax on matched deals with identical decks, statistics and search limits.
2. Estimate the gain from three cycles over one and check whether its paired 95% bootstrap interval excludes zero.
3. Describe how gains vary across schools and progression levels.
4. Measure the extra worker-hours and the cost per percentage point gained.

The [interim baseline](../Papers/SUMMARY.md#csc-171-interim-results) compares A and B only. The original [v1 protocol](../Papers/phase2/README.md) remains the record of the earlier difficulty experiment.

- [x] Keep the [Phase 3 protocol](../Papers/phase2/strength.json) and its 10,368 games intact. The [medium study](../Papers/phase2/medium.json) keeps distinct rehearsal and evaluation roots. Use a common revision for all four evaluation groups.
- [x] Implement a research mode that evolves only the six position weights. Freeze decks, statistics, combination priority, search width, sampling rules and budgets. Verify the frozen fields after crossover, mutation, reseeding and checkpoint selection.
- [x] Configure the runner to rank candidates by wins on common training deals. After each 10-generation cycle with six candidates per generation, compare two finalists and the incumbent on separate matched validation deals. Keep the incumbent on a tie for first. Save C after cycle one and D after cycle three. Reserve unseen deals for the final comparison.
- [x] Measure the change in fixed-budget win rate in percentage points for C minus B, D minus C and D minus B. Give each school and realm combination equal weight. Limit conclusions to the nine studied cases. Bosses are excluded. Estimate 95% intervals with 10,000 paired bootstrap samples, resampling training repeats and then deals while preserving seats and openers. Report Arena outcomes, tactical errors, latency and training hours alongside the primary result.

The 50% rival and 65% boss targets remain game balance checks. A higher win rate alone cannot authorize deployment.

## What we will compare

| Group | What plays the matches | What the comparison tells us |
|---|---|---|
| A · Random | Picks legal moves by chance | A vs B measures the benefit of planning |
| B · Standard Minimax | Uses the original settings, cards and stats | B is the reference for both training experiments |
| C · One training cycle | Minimax uses the settings selected after 10 generations | B vs C measures the benefit of one cycle |
| D · Three training cycles | Minimax uses the settings selected after three successive 10-generation cycles | C vs D measures the benefit and cost of two extra cycles |

One generation is a round of testing competing versions of an enemy. A cycle contains 10 such rounds. Keep the results after cycle 2 as well, so we can see when improvements slow down.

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

The [protocol checks](testing.md#phase-2-comparison-protocol) verify the schedule and thresholds. The current study uses the [medium protocol](../Papers/phase2/medium.json) and reserves its evaluation deals for step 5.

## 3. Build the missing experiment tools and finish the baseline

- [x] Verify the [Minimax optimization](testing.md#minimax-performance-replay) against the original moves and search counters. Keep the current development baseline on its original combat code to preserve the original Arena settings. Use one common revision for all groups within each subsequent comparison.
- [x] Extend the [playtest driver](../tools/playtest.py) to run A–D against common opponents, export one CSV row per battle and check histories, matched deals and seed reuse.
- [x] Complete all 1,296 development deals. Require 10,368 verified A/B games at the 16,000-action cap with no decision timer, up to four turns of search, four sampled hands and a root beam of 12.
- [x] Pass the validation winner to the next cycle without installing it. Preserve each checkpoint and record when the incumbent stays.
- [x] [Recover interrupted training](testing.md#training-recovery) within the worker limit. Reuse verified evaluations in the original order, count completed games once and include failed attempts in recorded training time.
- [x] Verify independent repeats from B with fresh cycle seeds. Preserve C after cycle 1 and continue to D after cycle 3.
- [x] Keep the shared study test separate from the [trainer’s per-run tests](combat_ai.md#experiment-seeds). Test that per-cycle test scores cannot change the next starting profile.

**Engineering checks.** The original v1 run and the new fixed-budget checks use short training sequences. Exclude both from the study results. The study uses 900 simulated actions for training and 16,000 for validation and comparisons.

## 4. Try the design on nine cases

- [x] Confirm the fixed settings and measure training cost during the rehearsal. The software check alone cannot establish a training benefit.

- [x] Use Fire, Earth and Sword at realms 1, 5 and 9. First rehearse the workflow with short jobs. Then time a full training cycle before committing to the larger schedule.
- [x] Compare A–D on 1,728 fixed-budget practice games. Use up to 14 workers across training and comparisons and report decision time separately from wins. The nine pilot cases train independently. Time the separate Earth cycle on one worker.
- [x] Estimate total runtime and variation between shuffles. For the automated run, retain the protocol’s three independent training repeats and two deals per opponent. Record the estimates and the fixed plan before starting selection. Report the time cost and uncertainty even if the full study extends past the paper deadline.

**Completed.** All 1,728 rehearsal games passed the history audit. The Earth realm 5 timing cycle took 947.36 seconds. The mean absolute difference between rehearsal shuffles was 38.89 percentage points. These practice measurements are excluded from the research comparison.

## 5. Run the full study

The [study runner](../tools/study_runner.py) uses up to 14 workers for independent training runs, then up to 14 for evaluation. Each run starts at B and completes three cycles in order. The full 108-case and boss schedule remains documented in the [previous plan](../Papers/phase2/strength.json).

- [x] Train Fire, Earth and Sword at realms 1, 5 and 9. Use three independent repeats per case. Each of 81 cycles has 10 generations of six candidates. Three rotating opponents, two shuffles and both openers give 12 games per candidate, 720 per cycle and 58,320 in total. Validation and checkpoint tests are separate.
- [x] Save A–D in the profile lock and compare them against all 12 Standard Minimax schools. Play two independent deals per opponent and repeat, with both seats and both opening assignments. Audit all 10,368 held-out games before analysis.
- [x] Confirm that A–D use identical decks and statistics in the primary comparison. Report any later experiment that evolves the loadout separately.

**Completed.** All 10,368 games passed the history audit. The [evidence archive](../Papers/phase6/evidence.zip) preserves settings, seeds, histories, requests, locked profiles, checkpoints, CSV, handoff log and report.

## 6. Decide whether extra training is worthwhile

- [x] Compare fixed-budget win rates for B with C, C with D and B with D. Report differences in percentage points and 95% confidence intervals. Keep games from the same deal together and account for independent training runs.
- [x] Check missed wins, avoidable defeats, Qi use, combinations, battle length, worst matchups and decision times. Report typical and slow decisions alongside training hours per cycle.
- [x] Check whether gains hold across schools and realms. A three-cycle run uses extra computation, so record additional training hours. Campaign responsiveness belongs to Phase 7.

**Completed.** Three cycles improved on standard in seven cases, tied in one and declined in one. The two extra cycles cost at least 33.86 worker-hours. Keep the [original results](../Papers/phase6/results.csv) intact for any follow-up experiment.

## 7. Verify the player experience and finish the paper

- [x] Test all 81 B, C and D profile loads in a temporary build. Verify safe fallback, live Minimax selection and 324 timed opening decisions.
- [x] Verify Defy, Bind and Obey in separate nine-chapter campaigns, check the deadline failure and test all 96 request conditions. Distinguish prepared tests, naturally earned rewards and human playtests in the [coverage report](../Papers/phase7/README.md#campaign-and-quest-coverage).
- [x] Review [deployment eligibility](combat_ai.md#reports-and-deployment). No research checkpoint qualified for release. Preserve all current presets and update the [player guide](ai_workflow.html) and [changelog](CHANGELOG.md#unreleased).
- [x] Complete the CSC 171 paper with the methods, parameter justification, 17,280 held-out games, training recommendation and limitations. [Verify the tables](testing.md#phase-7-release-review) against the archived analysis.

**Scope.** The paper reports simulated playing strength. Human difficulty remains unmeasured. The other nine schools appeared as opponents only.

## Follow-up after Phase 7

- [x] Remove battle graphics from fast campaign and quest tests, allow deferred operations to finish, and exercise 1,500 rapid fights. Keep the animated path for presentation checks.
- [x] [Audit the pre-deployment reruns](testing.md#phase-7-release-review) for all three endings and the extended single-save route. All endings passed. The saved quest run verified 47 rewards. [The remaining 49](../Papers/phase7/README.md#verified-reruns-before-installing-trained-rivals) include 43 attempts with full school slots and six that reached the retry limit.
- [x] Check the CSC 171 paper against the supplied format, including section order, filename and 17 tables. The single-author block lists the affiliation, address and both emails without superscripts or a corresponding-author note. Submission remains with the author.
- [x] Compare the research design with nine related studies, clarify how continued training is evaluated, distinguish policy labels from win fractions and proofread both editions. Independent human review remains open.

- [x] Complete the separate [rival balance review](../Papers/phase7/README.md#rival-balance-review) and verify the four installed Sword and Earth profiles at realms 1 and 9.

Human playtests would help assess difficulty. Training the other nine schools would extend the study beyond the current paper.
