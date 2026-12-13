# How the combat AI compares with published methods

[Project documentation](../doc/README.md) · [Current AI](../doc/combat_ai.md) · [School balance](../doc/testing.md#school-balance)

The search probe describes revision `79df295`. Later school tuning changed combat values. The newer match simulations measure wins across decks, while the probe compares individual decisions on fixed boards. See the [current offline seed protocol](../doc/combat_ai.md#experiment-seeds) for separate training, validation and test deals.

[Findings](SUMMARY.md) · [77 annotated references](README.md) · [Game rules and training guide](../doc/combat_ai.md) · [Raw decisions](search_probe.csv)

Reviewed on 12 December 2026 against game revision `79df295`. This is a code review and a small experiment with the project's own solver. No published bot was run against the game. Differences in rules, opponent decks and clocks make cross-game win rates unsuitable as a leaderboard.

**The first question to test is whether the offline tournament selects the same champion that would work best in a timed campaign.** The live solver and the training and validation solvers use the same code with different limits. On the same 24 positions, campaign and validation started with different actions nine times. That establishes a difference in behavior. Only paired full matches can show whether it changes which profile should be promoted.

## What the game actually optimizes

| Stage | Current implementation | Closest research question |
|---|---|---|
| Propose turn sequences | [Beam search and tactical variety](../ai/minimaxAgent.gd#L251) retain a few promising full turns | Which valuable lines disappear before Minimax can compare them? [Forward pruning](README.md#c03) |
| Evaluate replies | [Minimax](../ai/minimaxAgent.gd#L158) alternates minimizing and maximizing turns, with alpha-beta bounds inside each sample | How much work does the pruning actually save? [Alpha-beta analysis](README.md#c01) |
| Handle uncertainty | [Sample hidden hands](../ai/minimaxAgent.gd#L417), prioritize fewer sampled losses, then prefer higher score | Could the fighter execute its simulated strategy with only visible information? [Information sets](README.md#d03) |
| Define a good position | [Six weights plus tactical rules](../ai/minimaxAgent.gd#L371) score HP, Shield, usable Qi, status, pressure and survival | How much does a more complex evaluator buy under a tight budget? [Card-game evaluation](README.md#a01) |
| Optimize profiles | [Offline GA](../ai/geneticAlgorithm.gd#L24) mutates and recombines parameters, using Minimax on both sides | Do the best profiles generalize beyond the training opponents? [Hearthstone agent evolution](README.md#a02) |
| Select for release | [Paired matches and promotion checks](../ai/tournament.gd#L184) compare difficulty, duration, variety, efficiency and tactical errors | Is the measured improvement stable across seeds and policies? [Noisy evaluation](README.md#f03) |

## How much Minimax actually searches

A ply here represents a **complete fighter turn**, potentially many card plays. The [decision routine](../ai/minimaxAgent.gd#L49) first builds a set of sequences with the rules engine. It can return a verified win before an unknown draw. Otherwise it evaluates the opponent's turn at depth two, the acting fighter's follow-up at depth three and sometimes another reply at depth four. The fourth turn requires a budget of at least 4,000 actions and either fighter at or below one-third HP or the acting fighter releasing a heavy art.

[Knuth and Moore](https://doi.org/10.1016/0004-3702(75)90019-3) analyze when alpha-beta can skip work without changing a Minimax result on a given tree. Here, two separate processes reduce the tree.

- **The beam decides which lines exist.** After each action, the [portfolio routine](../ai/minimaxAgent.gd#L313) keeps the leader and reserves places for up to three different additional tactical categories before filling by score. The game also deduplicates equivalent positions. Even a perfect recursive search cannot recover a discarded setup. [Lim and Lee](https://mlanthology.org/aaai/2006/lim2006aaai-properties/) study how such errors reach the root and identify particular risk from pruning opponent choices.
- **Alpha-beta works inside the surviving tree.** [Root ranking](../ai/minimaxAgent.gd#L118) gives each plan and hand a fresh full window. This lets the game compare scores across samples. Replies are generated before the recursive loop, and the last maximizing turn keeps only one plan. At depths two and three there is little opportunity to save work through bounds. A cutoff on the last child skips no siblings. A terminal-score shortcut can also stop the loop early.

The displayed cutoff count combines closed windows and decisive scores. The reuse count combines duplicate successor states with position-cache hits. Neither counter alone measures the speedup from alpha-beta. The [cache](../ai/minimaxAgent.gd#L158) lasts for one decision and stores completed in-window values. The [Plaat reports](https://arxiv.org/abs/1404.1515) explore repeated narrow-window searches with memory. Trying that here would require distinguishing exact values from lower and upper bounds, and obtaining comparable final scores for the sample ranking.

**First experiment.** Count generated actions, recursive visits, bounds that actually skip siblings, terminal shortcuts, duplicate states and cache hits separately. Compare the beam with exhaustive legal turns on small hands. Include a Basic Strike that removes Evade before a finisher, Shield before conversion, an apparently weak setup and a defense against a boss attack. Check both immediate wins and all defenses that survive the next reply. This distinguishes a generation mistake from a scoring mistake.

[Churchill and Buro's Prismata system](https://cdn.aaai.org/ojs/12787/12787-52-16304-1-2-20201228.pdf) combines recommendations from specialized policies for different turn phases. The game uses categories attached to sequences generated by one evaluator. A small adaptation would reserve candidates from explicit survival and combo generators and let the existing Minimax score them. [Moriarty and Miikkulainen](https://cdn.aaai.org/AAAI/1994/AAAI94-211.pdf) evolved filters for Othello Minimax. Start by evolving ordering bonuses offline and measuring missed tactics before allowing a learned filter to exclude legal replies.

## Hidden hands, random draws and player tendencies

Three sources of uncertainty need different tests.

| Question | What happens now | Research comparison and useful test |
|---|---|---|
| Which cards might the opponent hold? | The solver knows the exact remaining multiset. It pools the hidden hand and draw pile, sorts, shuffles and redeals the observed hand size. Each completed pass compares the plans on matching sample seeds. | [Magic ensemble determinization](https://eprints.whiterose.ac.uk/75050/1/EnsDetMagic.pdf) combines searches across possible deals. Vary hand count independently of depth. If deck composition should be secret, also test with only revealed cards and a school-based prior. |
| What could I draw next? | The acting fighter's remaining pile is shuffled once before root generation. Extra opponent samples do not diversify that pile. A plan might look strong because of a lucky simulated draw. [Execution](../ai/agent.gd) stops after a draw and plans again with the actual card. | [Monte Carlo star-Minimax](https://arxiv.org/abs/1304.6057) samples random outcomes in perfect-information games. For a tiny deck, enumerate own draws by multiplicity and compare the expected score of the same pre-draw action with the current single draw. This solves a different problem from inferring a hidden hand. |
| How is the opponent likely to play? | [Visible counters](../ai/combatTactics.gd#L87) classify attack, guard, setup or saving. These affect move ordering and evaluation. The opponent still minimizes the root score over retained replies. | [Dockhorn and colleagues](https://adockhorn.github.io/files/papers/2018__IPMU__Predicting_Opponent_Moves_for_Improving_Hearthstone_AI.pdf) use card co-occurrence to estimate possible hands. Compare public-history predictions with a uniform baseline on held-out games, measuring prediction error and missed lethal replies. |

The root first minimizes the number of sampled scores below `-9000`, then maximizes the sum of scores at equal sample counts. One predicted loss can outweigh a large improvement on all other hands. This is a design preference for avoiding defeat. The count from one or four hands is a rough signal, far from a calibrated loss probability.

[Long and colleagues](https://cdn.aaai.org/ojs/7562/7562-13-11092-1-2-20201228.pdf) investigate when planning in separate sampled worlds works. [Cowling, Powley and Whitehouse](https://eprints.whiterose.ac.uk/id/eprint/75048/1/CowlingPowleyWhitehouse2012.pdf) organize decisions around what each player can observe. A risk here is **strategy fusion**. A simulated follow-up could choose Shield against one hidden hand and attack against another even though the same visible history precedes both. Returning one shared root action and replanning after a draw mitigate part of this risk. They do not guarantee consistent later decisions.

**Test it on two tiny deals.** Give the opponent two possible hidden hands, force the same visible reply in both and make different follow-ups optimal in each. Compare the current estimate with the best single follow-up legal under both observations. Reweight hands only after evidence that the public model predicts better. Keep dangerous replies in the minimizing set. These tests borrow ideas from information-set search while preserving live Minimax.

## What to evolve offline

### Evaluation, deck construction and search parameters

[Miernik and Kowalski](https://arxiv.org/abs/2105.01115) compared linear feature weights and tree representations in a collectible card game. They found the simpler vectors reliable under limited computation and also investigated the choice of training opponent. A [Stanford Hearthstone project](https://cs229.stanford.edu/proj2017/final-reports/5207482.pdf) supplies a direct Minimax comparison using simulation and temporal-difference learning for a linear evaluator. The latter is a student report.

The game's six weights form a compact evaluator. Hand-authored terms additionally encode school combinations, predicted tendencies, phase priorities and heavy arts. Changing the weights cannot freely change those rules. The GA also tunes combination priority and beam width. Rivals can change legal cards and stat shares. The [boss controller](../controllers/battleController.gd#L76) imports tactics while retaining authored encounter content. No champion resource was bundled in the reviewed checkout. A profile in a training report only affects play once reviewed, packaged and accepted by the [runtime loader](../ai/profiles.gd#L49).

[Hearthstone deck evolution](https://doi.org/10.1109/CIG.2016.7860426) and [automated playtesting](https://doi.org/10.1016/j.knosys.2018.04.030) illustrate how deck quality depends on the agent playing the cards. [David and colleagues](https://arxiv.org/abs/1711.08337) apply genetic optimization to both evaluation and search in chess. For this project, run four paired treatments using the same starting populations and match budgets.

1. Freeze decks, stats and search width. Evolve only the six weights.
2. Add combination priority and beam width.
3. For rivals, freeze tactics and evolve decks and stat shares alone.
4. Compare with the current joint optimization. For bosses, also test the selected tactics on the actual authored loadout.

Report fitness, missed wins, dangerous replies missed, action counts and elapsed time. A wider beam can spend enough time generating lines to prevent a deeper pass. A wider gene value alone says little about the number of replies actually examined.

### Opponents, diversity and statistical noise

[García-Sánchez and colleagues](https://arxiv.org/abs/2410.19681) optimized 21 Hearthstone parameters with competition among population members. The [current GA](../ai/geneticAlgorithm.gd#L24) uses 12 candidates, 30 generations, two elites and three-way parent tournaments by default. The fitness opponents are eight rotating school baselines plus eligible archived champions. Competition for parent selection differs from playing against current-generation peers.

The [CSC 171 experiment](phase2/medium.json) uses six candidates for ten generations per cycle, three rotating opponents and no archived profiles. All nine cases have three independent training runs. Each run uses a separate validation panel and contributes locked profiles to a common evaluation against all 12 schools. The [Phase 6 results](phase6/README.md) show an average gain of 3.59 percentage points from two additional cycles, with weaker results in some individual matchups.

- **Generalization.** Keep fixed schools and historical champions. Test adding a small set of frozen recent leaders. Hold back unseen seeds and deliberately hostile decks until the final check. [Haluška and Schmid](https://arxiv.org/abs/2404.16689) show why testing a card agent against a targeted opponent is informative. Report worst matchups alongside average difficulty.
- **Stagnation.** All candidates within a generation share opponents and seeds. Across generations both change. Comparing each best score with a historical maximum can mistake a harder panel for stalled progress. Before reseeding all but one elite after three stagnant generations, recheck the leaders against a small stable panel.
- **Diversity.** [Fingerprints](../ai/geneticAlgorithm.gd#L114) ignore deck order and round continuous genes to tenths. Distinct profiles may still play the same way. [Hearthstone MAP-Elites](https://arxiv.org/abs/1904.10656) stores good decks across behavioral regions. Start with a table of median duration against combo frequency and inspect the best profile in each populated cell.
- **Tradeoffs.** [NSGA-II](https://doi.org/10.1109/4235.996017) offers an offline way to retain alternatives when improving one goal worsens another. Plot the current finalists by target error, duration and tactical mistakes before replacing the scalar score. Keep explicit safety checks for release.

## How much evidence supports a promotion?

[Tournament fitness](../ai/tournament.gd#L184) rewards closeness to a 50% rival or 65% boss win target, six to twelve rounds on average, efficient Qi use, successful finishers and opening variety. It penalizes very short fights, Wrath, missed wins and avoidable defeats. These targets refer to simulated opponents. No player win rate was measured.

At the reviewed revision, the [promotion check](../tools/trainCombat.gd#L66) compared two finalists and the incumbent on a shared validation panel. With no archived champions, each candidate faces 12 school presets plus the incumbent, each with one deal seed played under both opening orders. That gives **26 games in 13 paired deals per candidate**. The candidate remains on side 1. A single changed win shifts the reported rate by about 3.85 percentage points. The two games sharing a deal should be analyzed together.

A higher score alone cannot qualify. A finalist must stay at least as close to its target with no increases in short games, Wrath, missed wins or avoidable defeats, and the run must finish without aborted matches. The [tactical audit](../ai/tournament.gd#L136) looks for wins within two actions, stopping at a draw. Its survival check tries passing or one card and passing against the recorded legal response. It may miss longer tactics or a different reply to the new defense.

**Current implementation.** The full trainer now runs four paired validation deals per panel entry and four new pairs for the locked selection. Without an archive, that gives 104 games per tested profile in each stage. Pilots use separate rehearsal seeds. The older measurements below retain their original counts.

**Local example.** The existing Earth realm 4 boss pilot in `build/combat_training/earth_4_boss_23829693/report.json` used three candidates, two generations, one training pair and a 900-action validation budget. The incumbent won 4/4 and scored 42.00. One finalist won 3/4 and scored 90.46, closer to the boss target, but recorded one avoidable defeat against the incumbent's zero. That would fail the current safety check. The report records no approval and pilot runs cannot promote. This local artifact lacks a source revision and is illustrative only. It is separate from the experiment below.

[Work on noisy MAP-Elites](https://doi.org/10.1145/3319619.3321904) motivates spending repeat evaluations where rankings are uncertain. Here, reserve an untouched final set after selecting a finalist. Run multiple fresh seeds per matchup and both opening orders. Resample whole paired deals within school to estimate uncertainty in the difference from the incumbent. Repeat complete GA runs with different initial seeds to measure sensitivity to evolution itself.

## Experiment with the three search budgets

The [checkers depth study](https://www.graham-kendall.com/papers/ak2012a.pdf) varied look-ahead during evolution and play. To test whether the issue is relevant here, the [probe](search_probe.gd) requested decisions from the same Minimax agent under the game's three configurations. The [budget constants](../data/config.gd#L131) and [tournament setup](../ai/tournament.gd#L93) differ in several ways at once.

| Mode | Limits for a regular rival | Root plans and reply beam | Completed depth and hands in all 24 cases | Median simulated actions | Median time |
|---|---|---|---|---:|---:|
| Training | 900 actions, one hand | Up to 4 plans, reply width 2 | 2 turns, 1 hand | 900 | 104.8 ms |
| Campaign | 150 ms or 20,000 actions, up to four hands | Up to 6 plans, reply width 2 | 2 turns, 1 hand | 1,273.5 | 149.8 ms |
| Full validation | 16,000 actions, up to four hands | Up to 6 plans, reply width 4 | 3 turns, 4 hands | 8,632 | 1,067.4 ms |

Time covers one call to `chooseTurn` with decision logging and breakdowns off. Counts are simulated actions from the solver, including End Turn. The median over 24 cases can be fractional. Depth two uses one hand by design. At greater depth each completed hand across all plans can update the ranking. An unfinished comparison across plans cannot replace it. Regular rivals target four samples and bosses target six in deeper live and validation passes.

| Compared modes | First action differs, realm 1 | First action differs, realm 7 | First action differs, total | Returned sequence differs |
|---|---:|---:|---:|---:|
| Training and campaign | 3/12 | 0/12 | 3/24 | 8/24 |
| Training and validation | 4/12 | 4/12 | 8/24 | 20/24 |
| Campaign and validation | 5/12 | 4/12 | **9/24** | **21/24** |

In the Wood realm 7 case, seed `42611`, training and campaign began with `wood_a3` and continued with `wood_a1`. Validation reversed those two moves and ended the turn before playing two later cards. An order change can yield the same board. The [72 observations](search_probe.csv) compare card IDs and action names, without inferring damage, wins or human difficulty from disagreement.

### Reproduce the probe

After Godot imports the project, run from the project root with the Godot console executable on your path.

```powershell
godot --headless --path . --script res://Papers/search_probe.gd
```

The recorded run used Godot 4.7.2 stable on Windows. The script prints CSV beginning with `school,foe,realm`. Ignore the engine banner. Each row contains the completed depth and hand count, simulated actions, combined cutoff and reuse counters, ranked plan count, elapsed microseconds and the returned moves through a draw or turn end. Every returned action is replayed on a clone to check legality. The script leaves the recorded data intact.

For each of the 12 schools in game order and realms 1 and 7, the foe is five positions ahead modulo 12. The seed is 42000 plus 100 times the zero-based realm plus the school index. Side 0 starts. Sides 0, 1 and 0 each play Basic Strike and end their turn. The tested rival acts on its second turn. Group by school, foe, realm and seed. Compare the first slash-separated token for the first-action counts and the entire field for sequence counts.

**Repeat check.** A [second pass](search_probe_repeat.csv) produced the same 72 action sequences, completed depths and hand counts. The median campaign action count changed from 1,273.5 to 1,345.5 under the clock. The tables use the first pass. Repeating identical positions checks consistency and adds no new matchups.

**Limits.** Both passes used a fixed mode order, baseline rivals, one matchup per school per realm and no bosses, critical-health cases or full match outcomes. Timed campaign results depend on machine load. Diagnostic displays and repeated calls after draws can change real turn latency. The configurations vary the beam, number of plans, sampling, elapsed time and action cap together. The data cannot attribute a difference to depth alone.

### Next experiment

Freeze a cohort of profiles before choosing finalists. Run paired matches under training, validation and a timed campaign policy on the same fresh deals. Include all schools, critical-health decisions and authored bosses. Measure agreement in candidate rankings with Spearman correlation, then compare each proposed champion's target error, worst matchup, tactical failures and 95th-percentile decision time against the incumbent under the timed policy. If rankings reverse, add a campaign-budget check for finalists before spending more compute on the GA. Minimax continues to choose every live action.
