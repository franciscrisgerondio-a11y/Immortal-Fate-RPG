# Phase 2 · Rules for comparing combat AI

**Protocol v1 · 12 December 2026**

**Historical protocol.** The [current study](../../doc/research_roadmap.md#playing-strength-experiment) uses the [medium schedule](medium.json). The [earlier full plan](strength.json) preserves the Phase 3 development settings. The following v1 design records the original difficulty study. Its thresholds and timed matches are outside the CSC 171 comparison.

[Phase 1 evidence](../phase1/README.md) · [Roadmap](../../doc/research_roadmap.md) · [Machine-readable rules](protocol.json) · [Schedule and checks](../../tools/study_protocol.py)

**Question.** How much closer does offline training bring a Minimax opponent to its intended difficulty during timed play? We will compare one training cycle with the original settings, then measure the extra benefit and cost of two more cycles.

These rules were set before the four groups played any study matches. The thresholds and repeat counts are study design choices. They are open to a documented revision after the pilot and before the final study. Preserve v1 and give any revision a new version, new roots and a reason.

## 1. Compare like with like

| Group | Decision maker | Starting point |
|---|---|---|
| A | Random legal moves | Same cards and stats as B |
| B | Standard Minimax | Frozen [Phase 1 presets](../phase1/settings.jsonl) for rivals and the game's authored encounters for bosses |
| C | Minimax | Copy of the version selected after cycle 1 |
| D | Minimax | Continue C through cycles 2 and 3, saving both checkpoints |

Within each independent repeat, start from B. Each full cycle has 12 candidates and 30 generations. Use the [existing validation rules](../../ai/tournament.gd) to choose between the current version and the two finalists. If neither qualifies, keep the current version. Keep C unchanged for comparison even after D is ready. Record training time for each cycle, including rejected candidates. No archived opponents enter training in v1.

The GA runs offline only. In C and D, it may change six tactical weights, combination priority and the number of plans considered. Rivals may also exchange legal cards and redistribute HP, attack, defense and Qi recovery shares. Boss cards, stats, armor and starting conditions stay fixed. Record every changed input with its old and new value. Calculate stats from the new shares after checking the input changes. The later tactics-only comparison freezes rival decks and shares too.

## 2. Reserve the deals

A seed is a number that reproduces a shuffle or a training run. The same deal appears in several games so each group gets the same opportunity. The [trainer](../../doc/combat_ai.md#experiment-seeds) owns seed blocks 1–6. The four study stages have separate blocks of 2⁴⁰ numbers, above the [Phase 1](../phase1/matches.jsonl) deals.

| Stage | Block | Starting seeds | Deals per opponent | Planned comparison games |
|---|---:|---|---:|---:|
| Development · A and B | 7 | 101001 | 1 | 20,736 |
| Rehearsal · A–D | 8 | 102001 | 1 | 3,456 |
| Selection · A–D | 9 | 103001, 103003, 103007 | 4 | 539,136 |
| Final study · A–D | 10 | Same repeats, new block | 4 | 900,864 |

These are **planned games** across both search budgets. Counts exclude GA training, the tactics-only follow-up and campaign playthroughs. Phase 4 will use the nine-case rehearsal to measure feasibility and estimate how many independent repeats are needed. Three repeats are a starting allocation. Any change must be recorded before looking at final results.

For each training cycle, multiply the repeat seed by ten and add the cycle number. For example, the first study repeat uses 1030011, 1030012 and 1030013. The game's existing seed function then separates school, realm, role and stage. The trainer's own per-cycle tests have no say in later selection. Rehearsal uses its own cycle roots and never supplies a study checkpoint.

Within a comparison block, each repeat, case, opponent and deal number gets a distinct seed. Group, search budget, seat and opening turn deliberately share that seed. A changed deck can draw different cards from the same shuffle. The final block is reserved. The planner reports counts only and refuses final assignments. Phase 5 must verify locked settings and the study version before any final deal is issued.

## 3. Play matched assignments

- **Rivals.** Use all 108 school–realm presets at the first stage of each realm. Each deal has four games per group and budget. Play both opening turns, swap the two seats, then play both openings again. Rehearse first with Fire, Earth and Sword at realms 1, 5 and 9.
- **Bosses.** Use the eight story Echoes, the first eight Depth Lords at roll zero and the two Ravak phases as separate encounters. Use the Sword version of Echo 8. Test Ravak's first phase once across the common paths and preserve his second phase's reduced starting HP. These are isolated duels. The boss stays in enemy seat 1 and both opening turns are tested.
- **Opponents.** Use the same 12 Standard Minimax school presets at the subject's realm. For the final study at realms 4–9, add 12 previously unseen mixed decks per realm. Pair each primary school with the next school in the protocol list, wrapping at the end. Report these separately from the original panel.
- **Budgets.** Repeat each assignment with the fixed Arena limit of 16,000 simulated actions and the campaign target of 150 ms or 20,000 actions. Use one worker for timed trials on the recorded hardware. Keep the opponent and engine settings the same across groups. Random does no search.

For example, one rival facing 12 schools on four deals with two seats and two openers plays **192 games per group, repeat and budget** during selection. A boss plays 96. Do not pool boss and rival results.

## 4. Decide what counts as improvement

**Primary measure.** For each subject and repeat, take the absolute difference between its win percentage and the target against the standard opponents. The target is 50% for rivals and 65% for bosses. For example, a rival moving from 60% wins to 54% reduces the gap from ten points to four, a six-point improvement. Human difficulty still needs separate playtesting.

The campaign budget is primary. Use the Arena results to check whether rankings change under a time limit. Compare A and B for context. The main comparisons are B against C and C against D. Average the paired reductions in the gap with equal weight per subject and repeat within each role. Report gains, losses and unchanged settings.

**Extra training is worthwhile under v1** if the mean improvement reaches three percentage points, the lower end of the 95% interval is above zero and the safety and timing checks pass. Report the additional training hours and percentage points gained per hour. A small or uncertain gain leaves the simpler option preferred. We chose three points as the minimum practical benefit before collecting results.

Use 10,000 paired bootstrap samples for the 95% interval. Resample independent training repeats first, then deals within each subject and opponent. Keep all groups, opening turns, seats and budgets for a deal together. Recalculate the gap in each sample and report the 2.5th and 97.5th percentiles. Show each repeat separately because a small number of training runs limits precision.

**Release shortlist.** On the separate campaign selection panel, compare C with B and D with C. Require at least three points of improvement per proposed replacement. If C failed, D must also clear B. The following checks apply to each matched comparison.

- No increase in missed wins, avoidable defeats, one-round games or fights reaching Wrath. The [tactical checks](../../ai/tournament.gd) look for short winning lines and simple defenses against the observed reply. They can miss longer alternatives.
- The candidate's 95th percentile decision time must be at most 200 ms. This allows 50 ms beyond the 150 ms search target for occasional overruns. Record the median and maximum as well.
- Log average rounds, Qi spent and wasted, combinations, worst matchup, decisions and total training time. Preserve the original settings if no candidate meets the criteria.

Freeze the shortlist and **all** groups, including rejected candidates, before final testing. Final outcomes inform the research conclusions. They never choose a checkpoint or change the next generation. Any deployment still needs the separate review in Phase 7.

## 5. Handle failures and preserve evidence

Record the protocol hash, revision, engine, hardware, profile changes, seed, group, opponent, budget, seat, opening player, result, timing and failure reason. Reject duplicates, missing games, illegal actions, crashes, timeouts and unfinished battles. Retry the entire matched deal once with identical settings, preserving both attempts. If any assignment still fails, flag the comparison incomplete and block selection. Never count failure as a loss or substitute a more favorable deal.

The [verification guide](../../doc/testing.md#phase-2-comparison-protocol) describes the v1 checks. The [current runner](../../doc/testing.md#phase-3-comparison-runner) uses the revised fixed-budget protocol.
