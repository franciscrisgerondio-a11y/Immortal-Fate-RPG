# Phase 1 · Can we reproduce Standard Minimax?

**12 December 2026 · Immortal Fate RPG**

[Research roadmap](../../doc/research_roadmap.md) · [Reproduction steps](../../doc/testing.md#reproduce-the-records) · [Match records](matches.jsonl)

**Yes.** Two fresh Godot processes reproduced all 583 recorded decisions and all 54 outcomes from the reference run. We now have a fixed starting point for testing whether offline Genetic Algorithm (GA) training changes combat performance.

## What we tested

Group B is the version of Minimax that uses the game's built-in school settings before any training. We asked whether giving it the same fighters, cards, shuffle and thinking allowance would lead to the same choices. We tested the original settings on both sides. No trained rival or boss profiles were installed.

We used game revision `9cc38c4` and saved the reference files in `679c61a`. The [environment record](balance_plan.json) identifies Godot 4.7.2, Windows 11, an AMD Ryzen 7 7730U, 16 GiB RAM and one worker. The [settings snapshot](settings.jsonl) preserves 151 card definitions and 108 starting decks with their stats and tactics across twelve schools and nine realms.

## How the experiment worked

1. We selected Fire, Earth and Sword at realms 1, 5 and 9 to exercise early, middle and late progression. Each fighter started at the first stage of its realm with equal stat allocations.
2. In each realm we tested three same-school matchups and three different-school matchups. Each matchup used one shuffle seed. We reversed the opening player and, for different schools, switched which school received each seat's shuffle. That produced six same-school games and twelve cross-school games per realm.
3. Both sides used Minimax with a limit of 900 simulated actions per decision and one possible opposing hand. A draw could trigger another decision during the same turn. A fixed amount of search work kept processor speed from deciding when to stop.
4. The [replay script](replay.gd) recorded the chosen moves, seat, round, search depth and work performed. It also saved each winner, final health and round count. We compared both output files byte for byte using SHA-256. Elapsed time was excluded.

## Results

| Realm | Distinct deals | Games | Decisions | Rounds | Opening player wins |
|---|---:|---:|---:|---:|---:|
| 1 | 6 | 18 | 250 | 117 | 8 |
| 5 | 6 | 18 | 169 | 82 | 8 |
| 9 | 6 | 18 | 164 | 81 | 10 |
| **Total** | **18** | **54** | **583** | **280** | **26** |

Minimax completed a search of three fighter turns in 465 decisions, two in 67 and one in 51. A single-turn decision can include a finishing move that already guarantees victory. The opening player won 7 of 18 same-school games and 19 of 36 cross-school games. Each replay checked the same cases, so the sample remains 18 deals.

The [supporting checks](../../doc/testing.md#phase-1-standard-minimax) passed. They included seven Python tests, 32 combat AI checks and four smoke jobs. The short Thunder training rehearsal retained the original settings. Its results are separate from the 54 games above.

## What these results establish

We can detect a change to the starting settings or to a recorded decision even when the winner stays the same. For example, in the first game of [the match log](matches.jsonl), seat 0 opens with two copies of `fire_a1`, then `fire_a2`, a basic strike and an end turn. Seat 1 wins in round four with 100 HP. A change to that opening sequence would fail the replay even if seat 1 still won.

This small sample cannot establish school balance, an advantage for going first, the benefit of GA training or how difficult human players find the game. The campaign also uses a time limit. The separate [3,240-game balance schedule](balance_plan.json) uses generic settings and a 260-action limit. We generated that schedule without running it in Phase 1.

The [Phase 2 protocol](../phase2/README.md) defines which opponents, deals and success criteria will be used to compare the four groups. These 18 development deals stay outside the final study.
