# Phase 7 · Campaign review and CSC 171 paper

In the short paper, Section III.B explains the fixed tactical adjustment in [Minimax](../../ai/minimaxAgent.gd). Sections IV.B–C explain the search and training budgets. The [mutation routine](../../ai/geneticAlgorithm.gd) perturbs every offspring weight with Gaussian noise of standard deviation 0.14. Section IV.F shows how to check the main result from the tables.

Section III.C cites prior work on training opponents and victory counts. The 12-game fitness panel is specific to this study.

The [current paper](../CSC-171/Short/) reports five repetitions. The historical revision identifier in Section IV.A maps to `297d0e3` in the cleaned history.

**Release decision, 13 December 2026.** The initial study retained all presets. A separate [rival balance review](#rival-balance-review) subsequently qualified four trained profiles for gameplay. Minimax chooses moves during play. The GA runs offline.

The [Phase 6 experiment](../phase6/README.md) measured how often a rival won. Three cycles produced the highest average win rate in the nine tested cases. The [game's promotion rules](../../doc/combat_ai.md#reports-and-deployment) also consider distance from a 50% rival win rate, fight length, tactics and resource use. A proposal needs a full balance run on the standard opponent panel. The [trainer](../../tools/trainCombat.gd) marked all 81 original research checkpoints unapproved. The research results alone cannot qualify any of them for campaign use.

The manuscript links work on evaluator design and opponent selection to the cost of continuing training. Section IV.A identifies Immortal Fate as an unreleased turn-based card battle game used as a research prototype. The conclusion limits the findings to simulation. The [additional repetitions](../phase6/README.md#independent-repetitions) are included in the five-repetition analysis.

Sections II and VI compare the observed training gains with [prior work](../README.md#g01) on evaluator design, simulation costs, noisy selection and uncertainty.

Section IV.C describes training and validation. Only 17,280 of the 124,400 simulated games contributed to final win rates. Sections IV.D and IV.E cover paired evaluation and cost.

In Section IV, p(x) is the win fraction for policy x. G₁ and G₂₃ measure the first and later gains in percentage points. E₁ and E₂₃ divide each gain by the corresponding mean worker-hours per run. The later stage combines cycles two and three. The editorial and Word proofing passes did not include independent human peer review.

## Figures and algorithms

Figures 1 and 2 show the combat interface and training workflow. Figure 3 reports net wins by case. Figure 4 shows worker-minutes per point, including a lower bound for later cycles. Algorithm 1 covers training and validation.

## Reproducing the method

Section III.C connects the choice of fitness to [victory counts in Hearthstone](https://arxiv.org/pdf/2410.19681) and [opponent selection in Legends of Code and Magic](https://arxiv.org/pdf/2105.01115). The 12-game panel is a study design choice. The same denominator preserves the ranking by wins within a generation. Use held-out games to assess performance on new deals.

The [original](../phase6/evidence.zip) and [additional](../phase6/repeats-4-5.zip) archives have separate manifests. Run `python Papers/phase7/check_paper.py` to reproduce the [combined analysis](../phase6/five-repeats.json) and all six tables in the Word file.

| Section | What to check | Evidence |
|---|---|---|
| IV.A–D | Nine cases × five independent seeds × three consecutive cycles = 135 cycles. Each cycle uses six candidates × ten generations × 12 games = 720 training games. | [Protocol](../phase2/medium.json) and [GA](../../ai/geneticAlgorithm.gd) |
| IV.E | Sum worker durations, including validation and checkpoint tests. Divide cycle one hours by the C minus B gain and combined cycle two and three hours by the D minus C gain. Use unrounded percentage points. Interrupted attempts contribute only through their last confirmed save. | [Cost reconstruction](../phase6/analyze.py) |
| IV.D | The 1,080 held-out deals each cover four policies, two seats and two opening assignments. Check the winner against remaining health and the round limit. | [Schedule and outcome checks](../../tools/study_runner.py) |
| IV.D | Resample repeats and then deals within each case and opponent. Keep all 16 games per deal together. Use seed 171 and 10,000 draws. | [Bootstrap implementation](../phase6/analyze.py) and [verification commands](../../doc/testing.md#phase-6-statistical-analysis) |

## Evidence and source checks

Table I lists starting weights. Tables II and III compare policies and the gains from continued training. Tables IV and V cover repetitions and school/realm combinations. Table VI reports the cost of the two training stages.

The [source guide](../CSC-171/DOI.md) maps the current citations to the larger research collection.

## Parameter sources

Compare Table I with the presets in [profiles.gd](../../ai/profiles.gd) and the default tactics in [EnemyGenome](../../definitions/enemyGenome.gd). Section III.B follows the [Minimax evaluation](../../ai/minimaxAgent.gd). The 25% threshold and half coefficient on usable Qi remain fixed across groups. The [offline GA](../../ai/geneticAlgorithm.gd) evaluates each candidate on the same panel and deals within a generation. The paper uses these implementation choices to explain the comparison without claiming that the cited studies established the numerical values.

## Rival balance review

The [release record](rival_release.json) covers 3,536 validation games and 1,352 final games outside the paper. Seed 205001 supplied separate validation and test deals. Each of 25 distinct trained alternatives and nine presets played 104 validation games against twelve school baselines and the incumbent. Two Fire 9 repeats retained the preset and needed no duplicate comparisons. We locked the selections before testing. The final games covered all nine presets and the four selected rivals.

| Rival | Training repeat | Validation wins, preset → trained | Final wins, preset → trained |
|---|---:|---:|---:|
| Sword 1 | 203001 | 48 → 54 | 45 → 57 |
| Earth 1 | 203007 | 65 → 55 | 66 → 63 |
| Sword 9 | 203007 | 45 → 52 | 43 → 48 |
| Earth 9 | 203007 | 73 → 61 | 64 → 57 |

Each trained rival finished closer to the 52-win target on both panels. The final games also exposed some tradeoffs. Earth 1 had one more potentially avoidable defeat and two more Wrath games. Sword 9 had two more potentially avoidable defeats. The final test measures the locked decision. These results warrant follow-up during human playtesting. All Fire cases and both remaining realm 5 cases kept the presets.

The [installation check](check_rivals.py) verified the resources against the original weights, reproduced the selection decisions and confirmed legal timed Minimax moves for all four. The other 104 rival slots and all 108 boss slots retained their defaults. [Verification and reproduction](../../doc/testing.md#verify-trained-rivals) cover both the offline experiment and live loading.

## Profile loading and opening decisions

The [isolated review](review.py) ran against a temporary copy of the imported project with separate save data. It tested the original weights (B), one cycle (C) and three cycles (D) for all 27 training runs. All 81 loads matched the intended profile. Some profiles retained earlier weights. Missing resources, invalid weights and a resource for the wrong school fell back to the expected preset. No rival profile was accepted in the boss slot.

The [review scene](review.gd) started battles through the campaign controller and checked that the enemy used timed Minimax with the loaded weights. That agent then chose moves on four matched opening boards per profile against its own school's standard preset. All 324 first actions were legal. The probe covers only the opening decision of each fight.

| Policy | Decisions | Median ms | 95th percentile ms | Maximum ms |
|---|---:|---:|---:|---:|
| Standard | 108 | 149.907 | 150.343 | 150.548 |
| One cycle | 108 | 149.941 | 150.500 | 150.643 |
| Three cycles | 108 | 149.871 | 150.364 | 150.535 |

The [timings in microseconds](decisions.json) cover the search call only. The campaign uses a 150 ms target. A search can finish slightly after the target. The review used one Godot process while independent campaign tests were running. The timing sample excludes animation, later turns, replanning after draws and human input. The paper reports the separate fixed-budget evaluation.

## Campaign and quest coverage

**Human playtests.** No human playtest was conducted. The campaign runs below used Godot 4.7.2 with the original presets before deployment.

**Earned campaigns.** Three fresh Thunder Vanguard characters completed the story using an automated player against the real combat engine. Each run skipped event animation. The [save check](check_campaigns.py) confirmed the selected ending, all 45 saved objectives, nine mission wins, nine boss wins and zero legacy chapter grants in each save.

| Ending | Chapters | Game day | Fights | Defeats |
|---|---:|---:|---:|---:|
| Defy | 9/9 | 3,476 | 256 | 11 |
| Bind | 9/9 | 3,763 | 277 | 8 |
| Obey | 9/9 | 3,382 | 250 | 12 |

The 783 battles cover one starting build and three oaths. The different fight counts include different encounters and retries throughout the runs. They cannot identify which oath is hardest. The [campaign archive](campaigns.zip) contains these three event histories and saves, the prepared request results, the corresponding job definitions and the passing regression checks.

**Controlled tests.** These checks use prepared states or outcomes where needed.

- The chapter suite passed 694 checks, including the breach ending after a missed deadline and the revelation path for an eligible expired save. The presentation suite passed 24 checks. The controlled finale passed 182 checks covering Defy, Bind and Obey.
- Campaign readiness passed 28 checks covering all twelve starter schools, map rendering and legal starter decks. The combat engine passed seven tests and combat AI passed 47.
- Prepared quest testing passed 1,078 checks for all 96 requests, including qualifying and rejected events, claims and persistence. These checks do not count as earned rewards.

**Extended single-save run.** A separate automated Thunder Vanguard character attempted to earn all 96 optional rewards in one campaign. Godot crashed after 1,243 battles during the Spear visit. The last script trace passed through hand rendering and `views/cardView.gd:141`. The trace alone cannot establish the cause. The run logged seven Thunder, three Blade and two Spear claims, but never reached final save verification. The local report at `build/playtests/phase7-requests/REPORT.md` therefore counts zero verified claims. The archive excludes this failed run. Neither the failure nor the provisional claims enter the paper.

**Follow-up on the crash.** The failed run also logged a backlog of deferred layout and redraw calls. The [fast runner](../../tests/earnedCampaign.gd) now skips battle graphics and lets Godot process queued work between fights and during long turns. A [controlled stress test](../../tests/testHeadlessCampaign.gd) passed 1,500 rapid encounters. Both the fast and animated Chapter 1 checks finished in 29 fights and passed their save checks. Individual encounters and loot varied. The stress test cannot establish the original crash's cause or certify the full quest route.

### Verified reruns before installing trained rivals

The [rerun archive](headless.zip) preserves the original presets, results and end saves separately from the first review. The [audit](../../doc/testing.md#phase-7-release-review) checked all nine chapters and each ending. Defy took 251 fights, Bind 262 and Obey 262. All three passed. The 1,078 prepared checks also passed again.

The separate Thunder Vanguard quest run reached Defy after 7,776 fights and four defeats without repeating the crash. The audit confirmed **47 of 96** claims against the saved unlocks, inventory and quest counters. The route is incomplete. It finished on day 8,675, within the 10,950-day limit.

| Remaining requests | Evidence |
|---|---|
| 43 with school slots full | Thunder, Wind and Blade occupied all three slots. The pilot used its existing deck for the other schools. The log records this constraint without proving it was the only obstacle. |
| Blade S1, S2, S3, S6 | Each reached 140 attempts. Blade S3 requires four Blade cards in each qualifying fight. Every attempt ended in round one. The others require lifesteal, low health or Ferocity. |
| Wind S1, S2 | Each reached 140 attempts. Wind S1 needs three turns of increased cost. Wind S2 requires consuming three Tailwind twice. No attempt lasted beyond round two. |

The pilot won all 840 attempts for those six requests and earned no qualifying progress in them. Earlier attempts with less powerful decks and separate visiting-school routes could test these conditions. Claims across several saves cannot establish single-save completion. The new route remains outside the paper’s win rates.

## Published results

The [expanded paper and editable file](../README.md) report 17,280 held-out games, with 4,320 per group. Table I compares related studies. Table II records the starting weights. Tables III–VI cover hardware, variables, settings and workload. Tables VII–VIII show outcomes and paired changes. Tables IX–X compare cases and repetitions. Tables XI–XII cover tactics, latency and training costs. The preliminary Blade subset, training games, campaign runs and timed opening probes are excluded from the win rates.

Section VI.C discusses how the estimate for Earth changed after replication and Sword's persistent weakness against Earth at realm 9. The [pooled matchup records](../phase6/five-repeats.json) show seven Sword wins in 40 games for each Minimax policy. The paper treats interactions between weights, available actions and opposing play as a possible explanation that needs further testing.

The [table check](check_paper.py) verifies the six Word tables against the archives and checks 22 citations, four illustrations and one algorithm. See the [reproduction commands](../../doc/testing.md#phase-7-release-review).
