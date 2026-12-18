# Phase 6 · Does extra genetic training improve Minimax?

## Five-repetition manuscript

Across **17,280 held-out games**, win rates were 18.87% for random play, 53.77% for standard Minimax, 57.01% after one cycle and 60.56% after three. Continuing training yielded 153 net wins in 4,320 matched assignments, or 3.54 percentage points (paired 95% interval 1.85–5.49). The first cycle used 33.84 worker-hours. The next two used at least 62.48 more. The five repetitions covered 45 histories, 135 cycles, 97,200 training games, 6,480 validation games and 3,440 checkpoint games.

[Five-repetition results](five-repeats.json) contain the extension alone under `replication` and the complete sample under `pooled`. The [paper verifier](../phase7/check_paper.py) recomputes both from the two archives. Findings apply to simulated play in nine cases.

Table XV in the [manuscript](../CSC-171/) divides each stage’s mean worker-minutes across 45 runs by the pooled gain in percentage points. Cycle one required 13.92 minutes per point per run and the next two required at least 23.52. These are descriptive ratios. The comparable rates are 4.31 and at most 2.55 points per mean worker-hour. Two interrupted jobs make the later stage’s recorded duration a lower bound.

### Paired follow-up on the five repetitions

Run `python Papers/phase6/efficiency.py` from the project root to print the estimates, paired 95% percentile intervals, results by seed and leave-one-out estimates. The [paper check](../phase7/check_paper.py) first audits the source archives. No further combat runs are required.

The first stage averaged 45.12 recorded worker-minutes per run (sample SD across five seed means 4.79). Continuing averaged 83.31 (SD 14.10). Two interrupted attempts in seed 203007 contribute time only through their last saves. Missing work is outside the intervals. These timings include concurrent execution, so differences across seeds cannot be attributed solely to training randomness.

| Later stage minus first | Estimate | 95% interval |
|---|---:|---:|
| Total gain, percentage points | +0.30 | −2.94 to +3.98 |
| Average gain per cycle, points | −1.47 | −3.97 to +1.33 |
| Gain per mean worker-hour, points | −1.76 | −5.27 to +2.44 |

Resampling uses the original 10,000 draws with seed 171. Each sampled repetition brings its nine training runs once per occurrence. Each paired deal supplies both gains. The direct gain difference is D − 2C + B. The per-cycle contrast divides D − C by two before subtracting C − B. Without a separate two-cycle test it cannot isolate cycle two or three.

All five omissions favor the first stage in points per hour (later minus first ranges from −3.27 to −0.43), although two individual seeds favor continuation on recorded time. The paired interval spans zero. The roughly 69% increase in minutes per point describes these pooled data. Two draws had nonpositive initial gains, so inference uses points per hour, which accommodates zero and negative gains.

## Original three-repetition analysis

**Yes, on average across the nine cases tested.** Minimax won 60.73% of its games after three training cycles, 57.14% after one and 53.78% with the original weights. The extra two cycles yielded **93 more wins in 2,592 matched games** at a cost of at least **33.86 additional worker-hours** across 27 training runs.

For the goal of maximizing win rate under the fixed Arena budget, **prefer three cycles**. For a smaller training budget, one cycle captured 87 of the 180 additional wins over the original settings. Neither result establishes the right difficulty or response time for players. Minimax still chooses live moves. The GA only trains weights offline. No profiles were installed.

[All results by matchup](results.csv) · [Intervals, timing and diagnostics](statistics.json) · [Archived evidence](evidence.zip) · [Reproduction instructions](../../doc/testing.md#phase-6-statistical-analysis)

## Independent repetitions

The [additional archive](repeats-4-5.zip) contains roots 203009 and 203011, including the timing decision and battle histories. The audit took 25,000 seconds from launch, beyond the 15,360-second cutoff for two more repetitions. The gain from continuing was 3.47 points on these fresh deals, compared with 3.59 on the original deals. The pooled estimate includes both samples. The original results below remain available for comparison.

Run `python Papers/phase6/replication.py --wait` during collection or omit `--wait` after the audit. The [replication analysis](replication.py) checks the elapsed-time decision, verifies the stored assignments and profiles, and recomputes both the additional panel and the pooled panel using 10,000 bootstrap draws. See [verification](../../doc/testing.md#additional-repetitions). The original archive remains unchanged.

The tables below use the original three repetitions. The [extension](../../doc/testing.md#additional-repetitions) uses roots 203009 and 203011, followed by 203013 and 203017 only if the first pair meets the elapsed-time cutoff. Each pair adds 18 independent school and realm runs, 38,880 training games and 6,912 held-out games on 432 new deals. Validation and checkpoint games are counted separately. The decision uses elapsed time alone. Preserve this archive when comparing the extension with the original findings.

## Playing strength

The comparison used 10,368 held-out games. Each group faced the same 12 Standard Minimax opponents on the same deals. Every Minimax decision had a limit of 16,000 simulated actions without a decision timer. Only six evaluation weights could evolve. The audit checked the original decks, stat allocations, combination priorities and search settings against [Phase 1](../phase1/README.md), the [protocol](../phase2/medium.json) and the locked profiles.

| Group | Policy | Wins | Games | Win rate |
|---|---|---:|---:|---:|
| A | Random legal moves | 497 | 2,592 | 19.17% |
| B | Standard Minimax | 1,394 | 2,592 | 53.78% |
| C | Minimax after 10 generations | 1,481 | 2,592 | 57.14% |
| D | Minimax after 30 generations | 1,574 | 2,592 | 60.73% |

| Comparison | Net wins | Gain in percentage points | Paired 95% bootstrap interval |
|---|---:|---:|---:|
| One cycle over standard (C − B) | 87 | +3.36 | +0.35 to +6.21 |
| Two additional cycles (D − C) | 93 | +3.59 | +1.50 to +6.17 |
| Three cycles over standard (D − B) | 180 | +6.94 | +5.29 to +8.64 |

All three intervals lie above zero. The estimate for one cycle is less precise, with a lower bound close to zero. These are individual 95% intervals with no adjustment for multiple comparisons. Only three training repeats were available, so the intervals may understate variation across future runs. Differences use unrounded rates.

## Where the gains occurred

Each school and realm combination contributes 288 games per group. The last three columns show changes in percentage points.

| School | Realm | B win % | C win % | D win % | C − B | D − C | D − B |
|---|---:|---:|---:|---:|---:|---:|---:|
| Fire | 1 | 70.14 | 72.22 | 74.65 | +2.08 | +2.43 | +4.51 |
| Fire | 5 | 44.44 | 47.22 | 65.97 | +2.78 | +18.75 | +21.53 |
| Fire | 9 | 45.49 | 45.49 | 45.49 | 0.00 | 0.00 | 0.00 |
| Earth | 1 | 60.07 | 58.68 | 60.76 | −1.39 | +2.08 | +0.69 |
| Earth | 5 | 50.35 | 62.15 | 60.07 | +11.81 | −2.08 | +9.72 |
| Earth | 9 | 68.40 | 66.32 | 68.06 | −2.08 | +1.74 | −0.35 |
| Sword | 1 | 40.28 | 44.79 | 47.22 | +4.51 | +2.43 | +6.94 |
| Sword | 5 | 63.54 | 77.43 | 78.82 | +13.89 | +1.39 | +15.28 |
| Sword | 9 | 41.32 | 39.93 | 45.49 | −1.39 | +5.56 | +4.17 |

Three cycles beat standard in **seven of nine cases**. Fire at realm 9 tied. Earth at realm 9 lost one more game. Compared with one cycle, Earth at realm 5 declined by six wins, while Fire at realm 5 gained 54. Realm 5 accounted for 134 of the 180 extra wins over standard.

| Panel | Games per group | C − B | D − C | D − B |
|---|---:|---:|---:|---:|
| Fire | 864 | +1.62 | +7.06 | +8.68 |
| Earth | 864 | +2.78 | +0.58 | +3.36 |
| Sword | 864 | +5.67 | +3.12 | +8.80 |
| Realm 1 | 864 | +1.74 | +2.31 | +4.05 |
| Realm 5 | 864 | +9.49 | +6.02 | +15.51 |
| Realm 9 | 864 | −1.16 | +2.43 | +1.27 |
| Repeat 203001 | 864 | +3.59 | +2.43 | +6.02 |
| Repeat 203003 | 864 | +6.25 | +1.97 | +8.22 |
| Repeat 203007 | 864 | +0.23 | +6.37 | +6.60 |

The school, realm and repeat panels regroup the same games. Each repeat favored D over C. The individual case differences are descriptive. Choosing a different winner for each case from these results would require fresh evaluation deals.

### Hardest opponents

Across all nine cases, B and C struggled most against Water, winning 87 and 92 of 216 games respectively. D struggled most against Earth, winning 100 of 216 (46.30%). D beat B in aggregate against each opponent school, but only 70 of the 108 individual matchups improved. Fourteen tied and 24 declined.

Each exact matchup has only 24 games per group from six deals. B lost all 24 as Fire 5 against Water, Fire 9 against Water and Earth 1 against Wood. C and D each lost all 24 as Fire 9 against Water and Earth 1 and 9 against Wood. A had 38 winless matchups. The [matchup rows](results.csv) include every tie.

## How combat changed

| Group | Missed wins | Potentially avoidable defeats | Rounds/game | Qi spent/game | Qi overflow total | Combos/game | Wrath games |
|---|---:|---:|---:|---:|---:|---:|---:|
| A | 43 | 487 | 5.33 | 22.09 | 0 | 1.27 | 24 |
| B | 0 | 424 | 5.09 | 21.12 | 6 | 1.92 | 21 |
| C | 0 | 359 | 5.10 | 21.19 | 5 | 1.91 | 19 |
| D | 0 | 304 | 5.09 | 21.11 | 5 | 1.87 | 22 |

No game ended in one round. D had 120 fewer potentially avoidable defeats than B, with similar fight length and Qi spending. The [tactical checks](../../tools/studyMatch.gd) look for a short winning sequence or a defense that could survive the observed reply. Survival does not guarantee a later win. These counts cannot establish why the win rate changed.

| Group | Decisions | Median ms | 95th percentile ms | Maximum ms |
|---|---:|---:|---:|---:|
| A | 14,144 | 0.78 | 1.02 | 32.55 |
| B | 13,615 | 1,203.55 | 1,863.92 | 4,263.66 |
| C | 13,676 | 1,239.83 | 2,113.63 | 4,291.45 |
| D | 13,650 | 1,278.11 | 2,314.37 | 4,693.60 |

The slow end of the distribution matters for play. D's 95th percentile was about 450 ms higher than B's. Times pool individual decisions by the evaluated side, including replanning after draws. Up to 14 workers shared the machine. A separate timed campaign test is needed to measure player-facing delays.

## Training cost

Each cycle ran 27 jobs. Each job evaluated six candidates for ten generations with 12 battles per candidate. The 58,320 training battles exclude 3,888 validation games and 2,112 checkpoint tests. Validation could retain the current settings. The study did not evaluate cycle two separately on held-out deals.

| Cycle | Generations | Jobs retaining prior settings | Recorded worker-hours | Minimum including interrupted work |
|---|---|---:|---:|---:|
| 1 | 1–10 | 6 | 18.77 | 18.77 |
| 2 | 11–20 | 11 | 17.56 | 17.56 |
| 3 | 21–30 | 13 | 15.49 | 16.31 |
| All | 1–30 | 30 | 51.82 | 52.63 |

Worker-hours add concurrent job durations including startup, validation and tests. Totals use unrounded durations. Two cycle-three jobs resumed after an interruption. Earth 1 restored 61 evaluations and Sword 1 restored 62 under repeat 203007. The saved job durations omitted their first attempts. The archive records the start of each attempt and the last completed save before recovery. Adding those two spans restores 2,931.69 seconds. The estimate excludes downtime and any unfinished work since the last saves. No completed battles were counted twice.

## Evidence and scope

The [analysis](analyze.py) checks the evidence hash and verifies the full schedule, CSV rows, turn histories, 81 training checkpoints, 27 profile sets and every evaluation request. It excludes Phase 3 development games and Phase 4 practice games. The [archive](evidence.zip) contains the Phase 5 manifest, original protocol bytes, locked profiles, checkpoints, requests, histories, CSV, report, handoff plan, progress log and recovery timing metadata. Machine-specific paths in checkpoints and the log were made relative. The original run used revision `6bdf64d` and Godot 4.7.2. The equivalent revision after manuscript cleanup is `297d0e3`. Its only difference from `6bdf64d` is the removal of manuscript files.

Each of the three training repeats covers the same nine cases and 12 opponents. Each matchup uses two fresh deals with both seats and both opening assignments. A deal therefore contains 16 games across A–D. The balanced schedule gives each case equal weight.

For each of 10,000 bootstrap samples, draw three repeat IDs with replacement. Within each occurrence of a repeat, draw two deals with replacement for each case and opponent. Keep all groups, seats and opening assignments together. Compute each paired difference across 2,592 games per group. Use the interpolated 2.5th and 97.5th percentiles. The analysis uses seed 171 for reproducibility, chosen for the course number after the games were complete. This seed never affects training or combat.

The findings apply to Fire, Earth and Sword at realms 1, 5 and 9 under the fixed budget. The other nine schools appeared only as opponents. Bosses, other realms, human players and campaign timing remain outside this comparison. The [Phase 7 review](../phase7/README.md) reports campaign checks separately and verifies the tables in the [paper](../README.md).
