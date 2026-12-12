# Combat AI research findings

[Project documentation](../doc/README.md) · [Current AI](../doc/combat_ai.md) · [School balance](../doc/testing.md#school-balance)

The search probe describes revision `79df295`. Later school tuning changed combat values. The newer match simulations measure wins across decks, while the probe compares individual decisions on fixed boards. See the [current offline seed protocol](../doc/combat_ai.md#experiment-seeds) for separate training, validation and test deals.

12 December 2026 · [Detailed comparison](COMPARISON.md) · [Annotated reading list](README.md) · [Raw results](search_probe.csv)

**Keep Minimax responsible for live combat and the genetic algorithm responsible for offline optimization. The first improvement to test is whether the tournament picks a good champion for the actual campaign clock.**

## What the game test found

The training, campaign and validation configurations of Minimax received the same 24 positions, covering all 12 schools at realms 1 and 7. Every returned action replayed legally. A [second run](search_probe_repeat.csv) reproduced all 72 sequences.

| Configuration | Completed search in this run | Median time per decision |
|---|---|---:|
| Training | 2 turns, 1 sampled hand | 105 ms |
| Campaign | 2 turns, 1 sampled hand | 150 ms |
| Validation | 3 turns, 4 sampled hands | 1,067 ms |

Campaign and validation chose different first actions in **9 of 24 positions**. Training and campaign differed in 3. A profile can therefore be evaluated using a decision process that behaves differently from the one players face. The test measured choices on baseline rivals. It cannot establish which policy wins more often or whether champion rankings change. [Method, limits and reproduction](COMPARISON.md#experiment-with-the-three-search-budgets)

## CSC 171 interim results

The [paper draft](README.md) uses the [first 48 complete development deals](CSC-171/blade-interim.csv) from 12 December 2026. Each row was checked against the saved battle history. This is a fixed extract of the ongoing Phase 3 run, with Blade as the subject in realms 1–4. The full [protocol](phase2/README.md) covers additional schools and realms. Groups C and D have no full training results yet.

To reproduce Table I, sum `won` by realm, budget and group. A is random play and B is Standard Minimax. Each cell covers 12 opponents, two seats and two opening assignments. In campaign games B won 101 of 192 and A won 56 of 192, a difference of 23.44 percentage points. In Arena B won 96 and A won 50, a difference of 23.96 points. Neither group used genetic training.

Match A and B by realm, opponent, seed, seat and opener within campaign games. Both won in 35 assignments, both lost in 70, B alone won in 66 and A alone won in 21. Summing `avoidable` gives 18 flagged defeats for B and 12 for A. Surviving the recorded reply does not guarantee a win.

The [proposed experiment](../doc/research_roadmap.md#playing-strength-experiment) measures gains over B from evolving six evaluation weights. The original [v1 protocol](phase2/README.md) measures distance from a difficulty target. For that separate measure, mean absolute gaps from 50% were 20.83 points for A and 2.60 for B in campaign games, and 4.17 for B in Arena.

Pair B across budgets by seed, opponent, realm, seat and opener. Blade won both games in 61 pairs, lost both in 56, won only in campaign in 40 and won only in Arena in 35. Both agents changed budgets. These descriptive results cannot establish a training benefit or predict human difficulty. The [performance replay](../doc/testing.md#minimax-performance-replay) and the earlier search probe used separate workloads.

## What the research suggests

- **Keep the compact evaluator.** [Miernik and Kowalski](https://arxiv.org/abs/2105.01115) found linear weights reliable under limited computation in a collectible card game. The game's six weights provide a practical baseline. Test the separate contributions of deck changes, combo priority and beam width before adding more parameters.
- **Check which moves survive the beam.** [Lim and Lee](https://mlanthology.org/aaai/2006/lim2006aaai-properties/) examine errors caused by dropping moves before searching them. The game can lose a defensive line or a delayed combo before Minimax compares replies. Count missed wins and defenses on small hands where all legal sequences can be checked.
- **Separate hidden hands from random draws.** The game can sample several opponent hands while using just one order for its own future draws. A lucky simulated draw may inflate an opening card's value. [Information-set research](https://eprints.whiterose.ac.uk/id/eprint/75048/1/CowlingPowleyWhitehouse2012.pdf) and [stochastic Minimax](https://arxiv.org/abs/1304.6057) suggest distinct tests for hidden knowledge and chance.
- **Keep difficulty and tactical quality separate.** The target is 50% wins for rivals and 65% for bosses against simulated opponents. A closer win rate can still conceal a missed win or an avoidable defeat. Keep the tactical checks and test candidates against several fresh deals and targeted opponents. [Hearthstone coevolution](https://arxiv.org/abs/2410.19681) provides a useful comparison for expanding the training panel.

## Recommended order of work

The [research roadmap](../doc/research_roadmap.md) turns these recommendations into an ordered study of Standard Minimax and one versus three offline training cycles.

**Phase 1 result.** The [Standard Minimax replay](phase1/README.md) reproduced 583 decisions across 54 complete matches at a fixed search budget. This establishes a repeatable starting point. The [Phase 2 protocol](phase2/README.md) sets the criteria for comparing one and three training cycles. Whether training improves performance under the campaign clock remains open.

**Phase 3 verification.** The [comparison runner](../doc/testing.md#phase-3-comparison-runner) reproduced 32 short check games twice. The first training sequence retained its initial settings throughout. The second changed settings in cycles 1 and 3, preserving the cycle 1 version separately. These checks establish that the training sequence and replay work. They provide no estimate of the benefit of full training.

1. **Test promotion under campaign conditions.** Repeat the same paired deals for the incumbent and finalists under both validation and campaign budgets, including authored bosses. Compare rankings, difficulty, worst matchups, tactical errors and decision time. [Checkers research on training depth](https://www.graham-kendall.com/papers/ak2012a.pdf) motivates the test. The outcome in this game remains open.
2. **Measure search mistakes.** Use small positions with a forced win, a single surviving defense or a draw-dependent combo. Separate errors in candidate generation, hidden-information handling and scoring.
3. **Spend extra training time where it matters.** Retest close results on new seeds, keep a stable set of reference opponents across generations and record play styles alongside genome diversity. Reserve fresh matchups for the final decision.

The [library](README.md) includes 77 relevant works, with 50 local PDFs and 27 additional references. It covers card-game studies, transferable board-game methods, technical reports, theses and preprints. The search is broad but cannot guarantee complete coverage. No combat rules, training behavior or deployed profiles changed.
