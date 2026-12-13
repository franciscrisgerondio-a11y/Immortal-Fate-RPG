# Combat AI research findings

[Project documentation](../doc/README.md) · [Current AI](../doc/combat_ai.md) · [School balance](../doc/testing.md#school-balance)

The search probe describes revision `79df295`. Later school tuning changed combat values. The newer match simulations measure wins across decks, while the probe compares individual decisions on fixed boards. See the [current offline seed protocol](../doc/combat_ai.md#experiment-seeds) for separate training, validation and test deals.

12 December 2026 · [Detailed comparison](COMPARISON.md) · [Annotated reading list](README.md) · [Raw results](search_probe.csv)

**Minimax chooses moves in live combat. The genetic algorithm trains offline.** The CSC 171 experiment holds the action budget constant and measures decision time separately. Earlier campaign measurements remain available for gameplay review.

Table XV of the [revised paper](CSC-171/) reports cost per training run. Each percentage point required 13.92 worker-minutes initially and at least 23.52 during continuation. This roughly 69% increase uses the recorded lower bound. The [paired follow-up](phase6/README.md#paired-follow-up-on-the-five-repetitions) found a difference of −1.76 points per mean worker-hour (95% interval −5.27 to +2.44). The efficiency ranking remains uncertain. It describes the tested hardware and schedule. The [method guide](phase7/README.md#evidence-and-source-checks) maps the four questions to the results.

## How prior work informs the comparison

Section II links [outcome-based learning](README.md#g01) to the six-weight Minimax evaluator. [Deck optimization](README.md#a08) changes the cards under study, while this experiment fixes them. [Noisy evaluations](README.md#f03) motivate separate validation. The [budget and reliability studies](README.md#g02) explain why the lower gain per worker-hour cannot identify an optimal stopping point and why many deals still leave uncertainty about training across seeds.

The [expanded analysis](phase7/README.md#reproducing-the-method) compares opening roles and omits one training repetition at a time. Continued training yielded 99 net wins when opening and 54 when responding. Across the five reduced panels, the gain ranged from 2.84 to 3.96 percentage points. These descriptive checks reuse the archived games. They provide no additional independent repetitions.

## What the game test found

The [five-repetition paper](phase6/README.md#five-repetition-manuscript) reports 17,280 held-out games. Win rates were 53.77% for standard Minimax, 57.01% after one cycle and 60.56% after three. Continuing added 3.54 percentage points (paired 95% interval 1.85–5.49) at a cost of at least 62.48 additional worker-hours.

The training, campaign and validation configurations of Minimax received the same 24 positions, covering all 12 schools at realms 1 and 7. Every returned action replayed legally. A [second run](search_probe_repeat.csv) reproduced all 72 sequences.

| Configuration | Completed search in this run | Median time per decision |
|---|---|---:|
| Training | 2 turns, 1 sampled hand | 105 ms |
| Campaign | 2 turns, 1 sampled hand | 150 ms |
| Validation | 3 turns, 4 sampled hands | 1,067 ms |

Campaign and validation chose different first actions in **9 of 24 positions**. Training and campaign differed in 3. A profile can therefore be evaluated using a decision process that behaves differently from the one players face. The test measured choices on baseline rivals. It cannot establish which policy wins more often or whether champion rankings change. [Method, limits and reproduction](COMPARISON.md#experiment-with-the-three-search-budgets)

## CSC 171 training results

Three cycles delivered the most wins. The first cycle delivered more improvement per worker-hour. It cost about 5.6 worker-hours per percentage point gained, compared with at least 9.4 per point for the next two cycles combined. This comparison cannot separate the returns from cycles two and three. The [four objectives](../doc/research_roadmap.md#playing-strength-experiment) concern simulated performance and training cost. The later rival balance review is a separate application.

The original [Phase 6 analysis](phase6/README.md) covers 10,368 held-out games. Standard Minimax won 53.78%, one cycle won 57.14% and three cycles won 60.73%. Three cycles gained 6.94 percentage points over standard (95% paired interval 5.29 to 8.64) and 3.59 over one cycle (1.50 to 6.17). The two extra cycles cost at least 33.86 worker-hours. Three cycles improved on standard in seven of nine cases. Realm 5 contributed 134 of the 180 additional wins.

Earth gained 2.78 percentage points in the first cycle and only 0.58 more across the next two. Sword gained 8.80 points over standard after three cycles, yet each Minimax policy won only 3 of 24 games against Earth at realm 9. These descriptive results show why the average gain cannot predict every matchup. The study did not isolate how card choices and opponents interact with the six weights.

These results support three cycles for fixed-budget playing strength in the tested cases. Only three training repeats were available. The [Phase 7 review](phase7/README.md) sampled opening decisions under the campaign timer. These measurements cannot establish human difficulty or performance throughout a fight. [Reproduce the analysis](../doc/testing.md#phase-6-statistical-analysis) from the archived evidence.

## CSC 171 interim results

The earlier draft used 384 games from the first 48 development deals, with Blade as the focal school in realms 1–4. In the [original extract](CSC-171/blade-interim.csv), filter to `budget = arena`. The other 384 rows preserve the earlier timed experiment. The [current paper](README.md) excludes both sets and uses the [full comparison](phase6/README.md).

To reproduce the interim Blade table, sum `won` for **Wins** and `avoidable` for **Potentially Avoidable Defeats** by realm and group. Each cell covers 12 opponents, two seats and two opening assignments. Standard Minimax (B) won 96 of 192 games and random legal play (A) won 50. The difference is 23.96 percentage points. The tactical audit flagged 21 potentially avoidable defeats for B and 14 for A. Neither policy used genetically trained weights.

Pair A and B by realm, opponent, seed, seat and opener. Both won in 33 assignments, both lost in 79, B alone won in 63 and A alone won in 17. An alternative move that survives a recorded reply does not guarantee a win.

The [fixed-budget experiment](../doc/research_roadmap.md#playing-strength-experiment) measures changes in win rate from evolving six weights. Keep time and tactical diagnostics outside fitness.

### Theoretical framework and parameter justification

The [CSC 171 paper](README.md) draws on six works available in the local collection. The numbers below follow the paper’s citation order.

| Reference | Evidence from the study | Use in Immortal Fate |
|---|---|---|
| [1 · Kowalski and Miernik, 2023](README.md#b16) | Competition agents used selective Minimax searches with alpha–beta pruning. | Look for the opponent’s strongest reply to a proposed turn. Hidden cards and limited search can conceal a better reply. |
| [2 · Miernik and Kowalski, 2022](README.md#a01) | The authors evolved weights on predefined card game features and tested different opponents. | Change the importance of six features while keeping the cards and combat rules fixed. |
| [3 · García-Sánchez et al., 2020](README.md#a02) | Competitive coevolution trained agents through simulated Hearthstone matches. | Use match outcomes to evaluate candidates. Our study uses common school opponents and evolves only Minimax weights. |
| [4 · Dockhorn et al., 2018](README.md#b04) | Random play provided a baseline without planning. | Compare B with A to measure performance against random play. Use B as the reference when testing genetic training. |
| [5 · Dash et al., 2017](README.md#b01) | This student project paired Minimax with a linear evaluator trained using temporal-difference learning. | Separate the search algorithm from the method used to learn weights. |
| [6 · Haluška and Schmid, 2024](README.md#b06) | This preprint found that a targeted opponent could exploit an otherwise strong card agent. | Examine individual matchups alongside average results. |

The [school presets](../ai/profiles.gd) and [Phase 1 snapshot](phase1/settings.jsonl) establish the starting values. Each row below applies across all nine realms. The [position score](../ai/minimaxAgent.gd) compares health and shield relative to maximum health, usable Qi after allowing for regeneration, and status effects. It halves the Qi difference before weighting. Below 25% health the score rewards the opponent’s shortfall and penalizes the agent’s own shortfall. Separate weights allow an attacking school and a defensive school to value these situations differently. Other tactical rules remain fixed.

| Schools | Health | Shield | Usable Qi | Status | Opponent below 25% | Self below 25% |
|---|---:|---:|---:|---:|---:|---:|
| Blade, Spear, Fire | 1.20 | 0.35 | 0.30 | 0.50 | 1.70 | 0.70 |
| Earth, Fist, Wood | 1.00 | 0.90 | 0.30 | 0.65 | 1.00 | 1.50 |
| Finger, Water, Wind | 1.00 | 0.60 | 0.55 | 0.90 | 1.10 | 1.10 |
| Sword, Palm, Thunder | 1.00 | 0.50 | 0.30 | 0.50 | 1.20 | 1.00 |

These are hand-selected starting points. The [medium protocol](phase2/medium.json) limits cost by training Fire, Earth and Sword at realms 1, 5 and 9. Three repeats give 27 independent training runs. Each starts from the school preset and keeps the selections at generations 10 and 30. The study keeps the 900-action training budget and the 16,000-action cap for validation and comparison. The cited papers support the methods. The features, starting values and budgets are experimental choices.

In the original study, each of 81 cycles tests six candidates over ten generations against three rotating schools, two shuffles and both openers. That yields **58,320 training battles**. Each cycle adds 48 validation battles against Fire, Earth, Sword and the incumbent, plus 16 or 32 separate checkpoint tests. After all 27 profile sets are locked, each group faces all 12 schools on two unseen deals, with both seats and both opening assignments. These **10,368 evaluation games** are separate from the equally sized Phase 3 baseline. Report effects only for these nine cases. Bosses and human players are outside the experiment.

[Interrupted training](../doc/testing.md#training-recovery) reuses completed evaluations and repeats unfinished work on the same deals. Count each scheduled game once. Two resumed jobs lacked first-attempt durations in the final checkpoints. The [training cost calculation](phase6/README.md#training-cost) adds their confirmed elapsed time and reports a lower bound.

### Historical comparison with the campaign clock

Pair B across budgets by seed, opponent, realm, seat and opener. Blade won both games in 61 pairs, lost both in 56, won only in campaign in 40 and won only in Arena in 35. Both agents changed budgets. These descriptive results cannot establish a training benefit or predict human difficulty. The [performance replay](../doc/testing.md#minimax-performance-replay) and the earlier search probe used separate workloads.

## What the research suggests

- **Keep the compact evaluator.** [Miernik and Kowalski](https://arxiv.org/abs/2105.01115) found linear weights reliable under limited computation in a collectible card game. The game's six weights provide a practical baseline. Test the separate contributions of deck changes, combo priority and beam width before adding more parameters.
- **Check which moves survive the beam.** [Lim and Lee](https://mlanthology.org/aaai/2006/lim2006aaai-properties/) examine errors caused by dropping moves before searching them. The game can lose a defensive line or a delayed combo before Minimax compares replies. Count missed wins and defenses on small hands where all legal sequences can be checked.
- **Separate hidden hands from random draws.** The game can sample several opponent hands while using just one order for its own future draws. A lucky simulated draw may inflate an opening card's value. [Information-set research](https://eprints.whiterose.ac.uk/id/eprint/75048/1/CowlingPowleyWhitehouse2012.pdf) and [stochastic Minimax](https://arxiv.org/abs/1304.6057) suggest distinct tests for hidden knowledge and chance.
- **Keep difficulty and tactical quality separate.** The target is 50% wins for rivals and 65% for bosses against simulated opponents. A closer win rate can still conceal a missed win or an avoidable defeat. Keep the tactical checks and test candidates against several fresh deals and targeted opponents. [Hearthstone coevolution](https://arxiv.org/abs/2410.19681) provides a useful comparison for expanding the training panel.

## Recommended order of work

The [research roadmap](../doc/research_roadmap.md) turns these recommendations into an ordered study of Standard Minimax and one versus three offline training cycles.

**Phase 1 result.** The [Standard Minimax replay](phase1/README.md) reproduced 583 decisions across 54 complete matches. The [original protocol](phase2/README.md) recorded the difficulty study. The [revised protocol](phase2/medium.json) compares playing strength using one fixed budget.

**Phase 3 verification.** Short engineering runs exercise retention and replacement, checkpoint isolation and replay. They provide no estimate of the benefit of full training.

### Additional checks for game balance

1. **Test promotion under campaign conditions.** Repeat the same paired deals for the incumbent and finalists under both validation and campaign budgets, including authored bosses. Compare rankings, difficulty, worst matchups, tactical errors and decision time. [Checkers research on training depth](https://www.graham-kendall.com/papers/ak2012a.pdf) motivates the test. The outcome in this game remains open.
2. **Measure search mistakes.** Use small positions with a forced win, a single surviving defense or a draw-dependent combo. Separate errors in candidate generation, hidden-information handling and scoring.
3. **Spend extra training time where it matters.** Retest close results on new seeds, keep a stable set of reference opponents across generations and record play styles alongside genome diversity. Reserve fresh matchups for the final decision.

The [library](README.md) includes 100 relevant works, with 73 local PDFs and 27 additional references. The [reference index](CSC-171/DOI.md) links 46 of the 53 cited works to local copies. It covers card-game studies, transferable board-game methods, technical reports, theses and preprints. The search is broad but cannot guarantee complete coverage. No combat rules, training behavior or deployed profiles changed.
