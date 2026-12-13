# Testing and verification

[Documentation](README.md) · [Quick start](#start-small) · [Coverage](#coverage) · [Reports](#results-and-reruns) · [School balance](#school-balance) · [Regression suites](#regression-suites) · [Manual checks](#manual-checks) · [Past results](#earlier-results)

| Question | Check | Evidence |
|---|---|---|
| Can we reproduce Standard Minimax? | [Phase 1 replay](#phase-1-standard-minimax) | [54 match records](../Papers/phase1/matches.jsonl) |
| Are the comparison rules ready? | [Phase 2 checks](#phase-2-comparison-protocol) | [Study protocol](../Papers/phase2/README.md) |
| Can we compare A–D without changing the game? | [Phase 3 runner](#phase-3-comparison-runner) | Isolated checkpoints, histories, CSV and comparison report |
| Did extra training improve win rate? | [Phase 6 analysis](#phase-6-statistical-analysis) | Reproduce paired intervals and diagnostics from saved games |
| Are the paper and campaign settings consistent with the evidence? | [Phase 7 review](#phase-7-release-review) | Published tables, profile loading, timed decisions and campaign checks |
| Do the presets compete evenly? | [Swap hands and openers](#combat-and-training) | [School results](#school-balance) |
| Can the pilot reach the chosen ending? | [Earn a campaign](#campaigns-and-natural-quests) | [Earned routes](#earned-campaign-and-school-requests) |
| Does the quest logic count the right events? | [Prepared request cases](../tests/testSchoolRequests.gd) | 1,078 checks across 96 requests |
| Do story gates survive retries and loads? | [Controlled story routes](#regression-suites) | [Story consistency](#story-consistency) |
| Can the player reach a building or pass? | [Walkthrough](environment_sprites.md#walkthrough-checks) | [Exterior checks](#connected-campaign-exteriors) |

The 275-job schedule is a test plan. The recorded runs cover a subset. No recorded single-save run earned every optional school request.

Run [the playtest driver](../tools/playtest.py) from the project root with Python 3.10 or later and the imported Godot 4 project. No Python packages are needed. The driver starts a separate headless Godot process and isolated game profile per attempt. It sets APPDATA, LOCALAPPDATA, HOME and the XDG directories for the child process. It never asks the game to replace a player save. Keep the default single worker when measuring campaign difficulty because CPU contention can change the timed enemy search.

## Additional repetitions

Use `python Papers/phase6/replication.py --wait` to wait for the runner’s audit, or `python Papers/phase6/replication.py` to analyze an already completed run. The script writes `build/playtests/additional-repeats/analysis.json` after validating every included pair. The `replication` object covers only new runs. The `pooled` object combines the original and new games. Never sum these overlapping estimates. Verify the bootstrap and rejection cases with `python Papers/phase6/test_analysis.py`.

Use the original imported project and Godot version with `GODOT` set to the executable. Run `python Papers/phase6/test_extend.py` to check the schedules and timing rule using simulated completion times. To start or resume an interrupted run, use `python -u Papers/phase6/extend.py` from the repository root. Run only one driver at a time. Keep the computer awake and the engine, project, tests, tools and driver unchanged until completion.

The driver uses up to 14 workers. Under `build/playtests/additional-repeats/`, each pair has its own manifest, timing file, training checkpoints, profiles and battle CSV. Check for 54 completed cycle checkpoints, then 6,912 verified comparisons in each pair's report. The first pair's timer includes interruptions and the CSV audit. The driver writes `decision.json` and starts repeats 6 and 7 only when repeats 4 and 5 take at most 15,360 seconds, 30 minutes below the 4 h 46 min forecast. A failed audit stops the driver. Resume in place to retain the original start time.

## Start small

```powershell
$env:GODOT = (Get-Command godot).Source
& $env:GODOT --headless --editor --path . --import
python tests/test_playtest.py
python tools/playtest.py smoke --run smoke
python tools/playtest.py all --plan --run release
```

With Godot on PATH, the first line locates the executable. Otherwise set `$env:GODOT` to its full path. The smoke run checks Chapter 1 with a Thunder Vanguard, the prepared school request cases, one realm of paired battles and a small offline GA job. The plan command reads the game catalog and writes the schedule without starting jobs. See [measured coverage](#school-balance) before interpreting a pass.

## Coverage

| Suite | Default plan | What counts as success |
|---|---|---|
| campaigns | 144 fresh games across 12 schools, 4 stat presets and Defy, Bind and Obey | The actual build, earned stage gates, chapter sequence, battle log, 45 saved objectives, 9 mission and boss victories, revelation and chosen ending all match |
| quests | 12 visiting-student routes, one continuous all-school route and one contract suite | Each requested reward is claimed at a School Hall and survives reload. The single-save verdict requires all 96 claims in the same campaign |
| balance | Nine realms, 108 mirrors and 594 distinct cross-school pairings | Every paired game resolves with equal starting stats and both opening assignments. Add `--strict` to make any mirror outside 47–53% fail the run |
| training | 108 offline pilot jobs across school and realm combinations | Complete training, validation and a rehearsal on separate deals. Full jobs use reserved final test deals |

The combined plan contains 275 jobs. The controller reads schools, presets, realm count and requests from Godot. The full matrix is a long-running workload. A single campaign can take several minutes. The default per-process timeout is 7,200 seconds. Increase it for full evolution or a long quest run. Set `--workers` to run independent jobs concurrently. Each campaign process loads maps and art, so check available memory before increasing it.

```powershell
python tools/playtest.py all --run release
python tools/playtest.py campaigns --schools wind,sword --presets Mystic,Balanced --oaths bind,obey --run builds
python tools/playtest.py campaigns --schools sword --presets Balanced --oaths bind --chapters 1 --run duan
python tools/playtest.py quests --schools thunder --scope spear --run spear-visitor
python tools/playtest.py quests --schools thunder --scope all --timeout 14400 --run one-save
python tools/playtest.py quests --schools thunder --scope water --focus water_d1 --run spring-vial
python tools/playtest.py balance --workers 3 --run screen
python tools/playtest.py balance --cross-pairs 2 --mirror-pairs 1 --run crossover
python tools/playtest.py balance --shared-deal --run original-deal
python tools/playtest.py balance --realms 1,4,7 --mirror-pairs 100 --cross-pairs 10 --nodes 16000 --run deeper
python tools/playtest.py training --schools earth --realms 4 --boss --run earth-pilot
python tools/playtest.py training --schools sword --realms 4 --full-training --timeout 86400 --run sword-training
python tools/playtest.py report --run screen
```

## Campaigns and natural quests

[The campaign pilot](../tests/earnedCampaign.gd) uses New Story, selects the requested build, earns resources, walks paths and registered gates, uses the Lantern Network when permitted, battles opponents and follows the story through the selected oath. It validates each Late-stage bottleneck before continuing. It records days, stones, turns, opponents, losses and retry failures. Chapter-limited jobs verify the requested prefix and never count as full completions. Failed routes remain visible. A retry cap is a limit of this pilot and is not a game rule.

Both campaign pilots use a lightweight battle screen by default. It keeps visibility and input signals while skipping hand widgets, portraits, backgrounds, sprites, history display and animation playback. The controller still records events and combat snapshots for requests. The pilot yields to Godot at each fight and every 16 iterations of a long action loop so deferred calls and queued deletions can finish outside Minimax searches. Use `--animated` for presentation coverage.

[The quest pilot](../tests/questCampaign.gd) adds these activities to an earned run.

- A visiting student earns reputation through an audience, the city tournament and three village challenges, then faces the Visitor Trial. Rotating the destination covers the twelve schools without relying on automatically granted home reserves. With no scope override, each selected starter visits the next catalog school and the first starter also runs the single-save test. Quest jobs use the first requested preset and oath, defaulting to Vanguard and Defy.
- Use `--scope home` for the starting school, a school ID for a visit or `--scope all` for one continuous save. Use `--focus` with a scope for one ID. A focused run cannot certify the other requests. The home route accepts available requests after training in each chapter. The dedicated school tour runs before the last scheduled chapter’s story, normally Chapter 9.
- The pilot uses the actual Deck buttons and can only equip owned, unlocked cards. It tries relevant finishers and school-only decks, uses the required halls and trials, advances Maw depths through victories, checks for naturally occurring tides, and walks delivery routes. The player-side Minimax evaluation can favor Shield, specific marks, Qi control or multi-card turns while pursuing a request. Campaign opponents keep their normal Minimax settings.
- The default budget is 140 attempts per request or reputation challenge. Unlocking earlier depths uses that budget. The pilot leaves 60 days for story progress and stops waiting for a tide at 90 days. It does not change time, school slots, drops, reputation, inventory, health, victories or quest counters to meet a requirement. Automatic unlocks, unmet gates, absent tides, full school slots and exhausted budgets are reported separately from claims.
- The single-save route tries a Visitor Trial before the deck grows to twelve cards. Extra owned techniques can keep automatic home reserves from closing two requests. The pilot also chooses Iron Spirit when pursuing Judge Peak because passive healing can break its streak. The three-school campaign equipment limit still applies. Check `all_in_one` independently of the combined claim count. A failed attempt does not prove that no valid route exists. [Prepared tests](../tests/testSchoolRequests.gd) independently cover qualifying and rejected evidence for every request. They never contribute natural claims.

## Combat and training

[Paired simulation](../tests/playtestBalance.gd) uses the production battle engine and fixed-budget Minimax on both sides. Each pair plays the same shuffle with both opening assignments. The default screen has four pairs per school and realm mirror and one pair per distinct cross-school matchup per realm, for 864 mirrors and 1,188 cross-school fights. The 47–53% first-player target applies to each mirror separately. Eight games per mirror is a quick screen.

For school tuning, use an even number of cross-school pairs. The simulator derives a deal from the seed, realm, schools and pair group. The second pair swaps the schools between the player and enemy seats and repeats both opening orders. With `--cross-pairs 2`, each school plays 396 games across nine realms. Increase to 10 for five deals per matchup. Check the overall totals and the individual realms. The totals exclude mirrors and weight each game equally. The driver checks the recorded deals and seat swaps. Use a fresh seed for validation.

`--shared-deal` reproduces the original schedule for comparisons with the [historical screen](#automated-playtest-screen). It keeps schools in catalog order and uses the same initial seed sequence across matchups. Changing the opener leaves the draw piles in place, so an unusually strong shuffle can favor schools on one side of that ordering.

The screening budget uses 260 simulated actions, a narrower beam and one sampled hand. The report records decisions and completed reply searches. Some decisions can terminate at immediate lethal or the last completed shallower search. Use `--nodes 16000` for the fixed Arena budget. `--seed` defaults to 42000 for paired simulations and offline evolution. Campaign RNG and timed decisions remain live. Card rates are conditional on a side playing that card at least once per fight. They can reflect deck selection and which side survived long enough to play it.

[Offline evolution](../tools/trainCombat.gd) uses the existing Genetic Algorithm with paired Minimax evaluations. The pilot uses three candidates, two generations and one rotating school opponent per generation, plus eligible archived opponents. Each receives two paired deals. The pilot validates both elites and rehearses the final test on its own deals. It cannot approve a replacement. Full training uses the regular population and reserves a separate test group for the profile selected by validation. Regular candidates can change legal decks, stat shares and tactics. Boss training preserves the authored deck and stats. All reports and any approved resources stay in the job profile. The runner never installs a champion or invokes evolution during live play. See [combat AI](combat_ai.md).

### Verify seed separation

Run the following commands from the imported project root. The Python tests cover report validation. The Godot suite checks that the six pilot and full ranges never intersect and that validation retains the incumbent if every challenger fails.

```powershell
python tests/test_playtest.py
godot --headless --path . --script res://tests/testCombatAI.gd
python tools/playtest.py training --schools sword --realms 1 --seed 42000 --run sword-rehearsal
```

Check **Frozen profile tests** in `REPORT.md`. Each training job’s `result.json` contains the actual deal lists, opponent order and pair wins. The driver rejects repeated or misplaced seeds, incomplete pairs, a missing test stage or a pilot approval. The [seed protocol](combat_ai.md#experiment-seeds) defines the counts and the role of each stage. A second run name with the same options repeats the deals. To measure sensitivity to the root, run another pilot with a different `--seed` and a new name. Use `--full-training` for a final evaluation after tuning and allow extra time for the larger panel.

**Pilot verification.** On Godot 4.7.2 with root `42000` and no archive, two Realm 1 Sword runs matched on every recorded field except decision times. Each played 24 training, 24 validation and eight rehearsal games. Both retained the incumbent. A Realm 1 Earth pilot selected the second elite for rehearsal and played eight games each for that profile and the incumbent. All three pilots completed without aborted duels or promotion. The full 108-job training plan was generated only. These checks exercised both selection paths without using final test deals.

## Results and reruns

Open `build/playtests/<run>/REPORT.md` for campaign progress, costly encounters, saved claims, mirror results, school standings, card observations, matchups and offline finalists. `manifest.json` records the catalog, source fingerprint, engine version and exact arguments. `summary.json` supports comparisons. Each job has a result and a separate attempt directory containing its game log, console output and isolated user data. These outputs are ignored by Git.

Repeat the same command with the same run name to run pending jobs. Add `--retry` to repeat failed or incomplete jobs in a fresh profile. Completed jobs are reused only for the same plan, engine and source fingerprint. Use a new name after changes. The report command can read an interrupted plan and shows unfinished jobs as pending. A missing result, failed validation, timeout or incomplete quest route produces a nonzero exit status. A balance finding only changes the exit status with `--strict`. Read the [verification record](#automated-playtest-screen) for measured examples.

## Minimax performance replay

Run the [fixed-budget replay](../tests/minimaxReplay.gd) with Godot 4.7.2 on an idle machine. It covers all twelve schools in both seats, including low-health bosses, at 260 and 16,000 actions. It measures time inside `chooseTurn` and checks the chosen actions, search metrics and plan counts against a SHA-256 digest recorded at `3789ff7`. It also checks that the live combatants, card costs and random stream stay unchanged.

```powershell
& $env:GODOT --headless --path . --script res://tests/minimaxReplay.gd
& $env:GODOT --headless --path . --script res://tests/testCombatAI.gd
```

On 12 December 2026 the runs alternated in original, optimized, optimized, original order on the Ryzen 7 7730U. All four returned identical traces for 48 decisions and 249,950 simulated actions per run.

| Version | First run | Second run | Mean decision time for all 48 |
|---|---:|---:|---:|
| Original | 30.876 s | 30.190 s | 30.533 s |
| Optimized | 23.564 s | 23.049 s | 23.307 s |

This sample took 23.7% less time. The [Phase 1 replay](#phase-1-standard-minimax) also reproduced all 54 games and 583 decisions at the 900-action training budget. Full training and campaign throughput need separate measurements. The campaign still targets 150 ms or 20,000 actions. A faster search can finish another pass within that time. Compare timed groups on the same revision.

## Phase 1 Standard Minimax

Read the [Phase 1 report](../Papers/phase1/README.md) for the study question, match design and limits of the evidence.

On 12 December 2026, the [research baseline](research_roadmap.md#1-record-the-starting-point) used game revision `9cc38c4`, Godot `4.7.2.stable.official.ed1daf0bf`, Python 3.15.2 and one worker on Windows 11 with an AMD Ryzen 7 7730U and 16 GiB RAM. The [balance plan](../Papers/phase1/balance_plan.json) preserves the full revision, source fingerprint, hardware, school order and job arguments. It schedules 360 fights per realm. The 3,240-game schedule was generated only.

**Group B** uses the [built-in rival settings](../ai/profiles.gd) that start a training run without a deployed profile. The [snapshot](../Papers/phase1/settings.jsonl) contains a settings row, 108 early-stage presets with ordered decks, stat shares, computed stats and tactics, then 151 card definitions. The pinned game revision supplies the [battle rules](../rules/battleEngine.gd) and [school effects](../rules/schoolCombat.gd). No champions or archived profiles were present.

The [replay](../Papers/phase1/replay.gd) uses the same 900-action limit and one possible hidden hand as the offline training matches. Both seats use Standard Minimax with their own school settings. The separate balance screen uses generic weights and a 260-action limit. Neither uses the campaign clock.

| Realm | Games | Decisions | Rounds | Opening player wins |
|---|---:|---:|---:|---:|
| 1 | 18 | 250 | 117 | 8 |
| 5 | 18 | 169 | 82 | 8 |
| 9 | 18 | 164 | 81 | 10 |
| **Total** | **54** | **583** | **280** | **26** |

Each realm covers Fire, Earth and Sword. One deal per matchup gives 18 distinct deals across the three realms. Each deal uses both openers. Different schools also swap seats. These are development deals for checking repeatability. Keep them out of the final study.

### Reproduce the records

Use the checkout containing the Phase 1 files and unchanged game code. Follow [Start small](#start-small) to configure Godot and import the project. Run the following command twice in separate processes from the project root.

```powershell
& $env:GODOT --headless --path . --script res://Papers/phase1/replay.gd
```

Each run writes to `build/phase1/` and compares the settings and [match records](../Papers/phase1/matches.jsonl) against the saved files by SHA-256. Exit code zero means both matched. Each match lists the schools in seat order, deal seed, opening seat, winning seat, round count and final HP. Each decision records the seat, round, plays, completed search depth and work performed. Seats start at zero. Time measurements are excluded. A draw can prompt a new decision within a turn.

**Other checks.** Seven Python tests, 32 combat AI checks and all four smoke jobs passed. The smoke run covered 1,078 prepared checks for 96 school requests, 29 Chapter 1 battles, 156 Realm 1 balance games and a two-generation Thunder rehearsal that kept the current profile. It installed nothing. The opening player won both mirror games for Earth and Wood and neither for Fist. Two games per school are too few to justify tuning.

## Phase 2 comparison protocol

The [study plan](../Papers/phase2/README.md) defines matched assignments, allowed changes, selection criteria and handling of failed comparisons. From the imported project root with Godot configured as in [Start small](#start-small), run the following checks.

```powershell
python tools/study_protocol.py
python tools/study_protocol.py --preview rehearsal
python tests/test_study_protocol.py
& $env:GODOT --headless --path . --script res://Papers/phase2/check.gd
```

The planner prints the protocol fingerprint, cycle roots and game counts. A preview writes one assignment per line under `build/phase2/`. Choose `development`, `rehearsal` or `selection`. The nine-case rehearsal produces 3,456 assignments. The final block has counts only. None of these commands runs training, plays a battle or installs a profile.

The seven Python checks cover the v1 fingerprint, matched deals, reserved study block, invalid schedules, profile changes, target gaps and validation thresholds. The Godot check verified the configured search budgets, 18 boss cases, 72 mixed decks and 1,513,728 distinct trainer seed values across every school, realm and role, including rehearsal roots.

## Phase 3 comparison runner

The [study driver](../tools/study_runner.py) uses the [fixed-budget strength protocol](../Papers/phase2/medium.json). Run from the imported project root with `$env:GODOT` configured. The study suite runs separately from `all`. The first two commands test it. The previews generate plans without training or playing any matches.

```powershell
python tests/test_study_runner.py
python tests/test_study_runner.py --godot $env:GODOT
python tools/study_protocol.py --strength
python tools/playtest.py study --study-stage development --run strength-development-plan --plan
python tools/playtest.py study --study-stage rehearsal --run medium-rehearsal-plan --plan
python tools/playtest.py study --study-stage selection --full-training --run medium-selection-plan --plan
```

| Stage | Purpose | Comparison games |
|---|---|---:|
| `check` | Test two independent Fire versus Earth sequences and both opening and seat assignments | 32 |
| `development` | Random A and Standard Minimax B against the same twelve schools at nine realms | 10,368 |
| `rehearsal` | A–D on the nine pilot cases, using short training by default | 1,728 |
| `selection` | Train nine cases three times each, lock their profiles and compare A–D against all twelve schools. Exclude bosses. | 10,368 |

The engineering check uses block 11 for matches and one generation of three candidates per cycle at an 80-action limit. It is deliberately small enough to replay. The Godot integration test runs it once serially and once with a 14-worker limit, checks the first-cycle copy against the third, exercises retaining an incumbent and compares every recorded play and winner across runs. Timing may differ. Exclude these games from research results. A separate check at root 204003 exercises all 720 training games in one medium cycle at the 80-action engineering limit.

### Run or resume the development baseline

```powershell
python -u tools/playtest.py study --study-stage development --run strength-development --workers 6
```

Each development deal contains eight games, covering both groups, both seats and both openers. Each group faces the same Standard Minimax opponent. There is no training during development. Repeat the command with the same run name, engine and unchanged source to resume. For a smaller separate run add `--schools sword --realms 1` and choose another name.

**Local baseline complete.** All 10,368 games in `build/playtests/phase3-fixed/` matched their saved histories. The run used the preserved combat snapshot from `3789ff7` for all 1,296 deals. The first 319 deals (2,552 games) came from matching Arena records in `phase3-development`. The import verified assignments, loadouts and histories. `import-audit.json` stores source checksums. Timed records remain in the original directory and are excluded. The command above starts a separate fresh baseline.

The scheduler queues up to four deals per worker and defaults to six workers. Only the fixed-budget Arena games run. Minimax uses up to 16,000 simulated actions per comparison or validation decision, a root beam of 12, four possible hands at deeper passes and at most four turns in critical positions. Earlier cutoffs are possible. The 900-action training budget is separate. The process timeout is a watchdog for a hung job. It never scores an unfinished match.

Read `REPORT.md` for the batch and `progress.log` for the latest scheduled totals on the study machine. The table updates in schedule order after a batch finishes. The frozen local report may trail the log by one deal. `manifest.json` records source, protocol, machine and scope. `battles.csv` links each row to `deals/<seed>/result.json`. Check wins against the final health and rounds against the last turn. At round 20, health fraction decides the game and ties favor the second player. Parallel decision times include CPU contention. They are diagnostics only.

The runner saves each complete deal atomically and reuses it on resume. An incomplete attempt gets one retry with the same assignments. A second failure blocks completion. After a run stops, use `python tools/playtest.py report --run strength-development` with its own run name to rebuild the CSV and report. Missing deals produce a partial report and a nonzero exit status.

**Historical mixed-budget benchmark.** On 12 December 2026 the first six development deals took about 362 seconds in the original serial run. A separate replay took 112 seconds for 48 parallel Arena games and 71 seconds for 48 serial campaign games, including loading the Arena checkpoints. All Arena histories matched after excluding decision times. Campaign choices can vary with timing. These 96 replay games are excluded from the baseline. This small sample measures throughput on one machine.

### Checkpoints and training

For C and D, `lineages/<root>-<subject>-<realm>/cycle-1` through `cycle-3` store inputs, settings, changes, elapsed seconds and reports in `checkpoint.json`. Only the six evaluation weights may change. Rank by win percentage. On separate matched validation deals, the incumbent wins a tie. Retain cycle one as C and cycle three as D. Research outputs never install a profile.

Rehearsal uses two generations of three candidates per cycle by default. For Phase 5 use `--study-stage selection --full-training` and a timeout long enough for each ten-generation cycle. Each cycle tests six candidates per generation against three rotating opponents, two deals and both openers. This yields 720 training games per cycle. Validation uses three school presets (Fire, Earth and Sword) plus the incumbent, with two deals each and both openers. The incumbent and two finalists each play 16 validation games. A separate checkpoint test covers the selected profile and, if replaced, the incumbent. Only the matched validation games determine which profile advances.

### Training recovery

During the rehearsal, timing run and Phase 5, the scheduler gives an interrupted Godot trainer one automatic retry in its existing worker slot. A crash, process timeout, missing output or truncated JSON triggers a fresh process with the same input, seed, opponent schedule and budgets. Each attempt has its own console and Godot logs. The scheduler checks the source and `recovery.json` against the requested job before and after training.

The [study tournament](../tools/studyTournament.gd) writes each completed evaluation to a temporary file and renames it into `cycle-N/evaluations/`. On retry, the GA reconstructs the candidate sequence from its original seed. A SHA-256 digest ties each saved result to its position, candidate, ordered opponents, deals and action budget. The worker repeats only evaluations without a completed file. During Phase 5, an interrupted candidate evaluation covers 12 training games, or 16 games for one validation or checkpoint test. Previous cycles retain their `checkpoint.json` files.

Check the handoff log for `Training interrupted` and `restored`. Each cycle records handled failures in `failure-*.json` with the error, attempt directory and elapsed seconds. The cycle checkpoint records those filenames, the number of restored evaluations under `report.restored` and combined worker time. Retries do not add duplicate wins or games to the reported results.

Changed inputs, damaged saved evaluations and failed audits stop advancement. If the retry also fails, inspect the attempt logs and resolve the cause before resuming the handoff. A reboot or an exit of the Python scheduler requires relaunching the handoff. The runner reuses matching checkpoints on restart.

Run `python -m unittest discover -s tests -p 'test_*.py'` to exercise the retry limit, timeouts, launch failures and input changes. The Godot integration test above also terminates one disposable child after two saved evaluations, compares the recovered report with an uninterrupted control, verifies completed-cycle reuse and rejects a truncated copy.

### Automatic phase handoff

The handoff and standalone rehearsal and selection commands use **up to 14 simultaneous Godot processes**. Standalone commands accept a different limit with `--workers`. Each independent combination of training root, subject and realm can start on a free worker. Its cycles run in sequence. During rehearsal, completed cases release comparison jobs to the same pool. During selection, all training finishes first. The coordinator writes the CSV in schedule order. Its count can trail completed checkpoints. Phase 3 keeps six workers.

With the fixed Phase 3 baseline running or complete, use the [local runner](../tools/study_handoff.py) once from the repository root. Set `$env:GODOT` to the same Godot executable used for the baseline. Add `--plan` to check the manifests without running battles.

```powershell
python -u tools/study_handoff.py --godot $env:GODOT
```

1. The runner checks `build/playtests/phase3-fixed/REPORT.md` every 30 seconds for audited completion. It independently checks all 10,368 CSV rows against saved battles. If the baseline stops early, resume it with the baseline command above. The handoff does not launch a second baseline.
2. Phase 4 uses `phase4-rehearsal` under `build/playtests/`. It starts with nine independent training jobs, audits 1,728 comparison games and verifies all 27 pilot checkpoints. The pilot measures the mean absolute difference in win percentage between two shuffles against the same opponent with both openers. This diagnostic covers deal variation only. A separate Earth realm 5 cycle measures the cost of six candidates over ten generations on a single worker without feeding its weights into selection.
3. The runner records the protocol, worker limit, shuffle diagnostic and rough hours in `study-handoff/phase5-plan.json`. It divides estimated training work and pilot decision time by 14 to estimate elapsed time under ideal scaling. Contention, uneven jobs, scheduling and sleep can increase elapsed time. The automatic schedule keeps the three roots and two deals per opponent fixed.
4. Phase 5 uses `phase5-selection`. The scheduler runs 27 independent training sequences, totaling 58,320 training battles. Verify `locked-profiles.json` before interpreting the 10,368 evaluation games in `battles.csv`. The runner compares the lock with the checkpoints on resume and rejects mismatches. Evaluation uses block 9. The earlier block 10 schedule stays unused. The 24-hour timeout is per Godot process. The runner stops after the CSV audit and installs no profiles.

The handoff runs locally while the laptop is awake. A second handoff on the same machine cannot acquire the runner lock. Avoid separate manual runs using the same output names. Check `study-handoff/runner.json` for the process ID and each stage’s `REPORT.md` for audited progress. To pause before the next training cycle or comparison batch, create an empty `build/playtests/study-handoff/PAUSE` file. Remove it to continue. This marker does not pause Phase 3. After a restart or a failed audit, check the logs and resume with the same command once the cause is resolved. Keep the source and settings unchanged so that matching checkpoints can be reused.

## Phase 6 statistical analysis

Run from the repository root with Python 3.10 or newer. The [analysis](../Papers/phase6/analyze.py) uses the standard library and the [archived evidence](../Papers/phase6/evidence.zip). It needs no Godot process, game saves or local build outputs.

```powershell
python Papers/phase6/test_analysis.py
python Papers/phase6/analyze.py --check
```

The first command checks known effects, matched sampling, repeat clustering and percentile interpolation. The second checks the archive digest and frozen protocol, verifies the original histories against all 10,368 CSV rows, rebuilds 27 profile sets from 81 saved checkpoints and compares each deal request with the lock. It repeats the 10,000 paired draws using analysis seed 171 and compares both output files with the saved results. Omit `--check` to regenerate [results.csv](../Papers/phase6/results.csv) and [statistics.json](../Papers/phase6/statistics.json).

Each row of the CSV summarizes one panel. Read `DC_pp` as D minus C in percentage points. Panels overlap, so use only the `all` row for totals. The [report](../Papers/phase6/README.md) explains how to interpret uncertainty, interrupted job timing, and limits on campaign conclusions. Preserve this archive when testing new settings.

## Phase 7 release review

The [review report](../Papers/phase7/README.md) separates fixed-budget research results from gameplay checks. From the imported project root, use Python 3.10 or newer and the Godot executable configured in [Start small](#start-small).

```powershell
python Papers/phase7/check_paper.py
python Papers/phase7/check_campaigns.py
python Papers/phase7/check_campaigns.py --headless
python Papers/phase7/review.py --godot $env:GODOT
python tools/playtest.py campaigns --schools thunder --presets Vanguard --oaths defy,bind,obey --workers 3 --timeout 10800 --run phase7-current-endings
python tools/playtest.py quests --schools thunder --presets Vanguard --scope all --workers 2 --timeout 14400 --run phase7-current-requests
python Papers/phase7/check_campaigns.py --local --prefix phase7-current
```

The first command verifies the original and [additional archives](../Papers/phase6/repeats-4-5.zip), checks both samples against [five-repeats.json](../Papers/phase6/five-repeats.json), recomputes Tables II and VI–XVII and checks the stored descriptions in I and III–V and compares the headers and data cells with the editable Word document. Tables XIII and XIV split games by whether the evaluated fighter opened and omit each root in turn. Expect 2,160 games per policy and opening role and 3,456 per policy in each reduced panel. Table XV uses unrounded cycle costs and the pooled gains over 45 runs. Tables XVI and XVII reuse the same training seeds and paired deal draws. Run `python Papers/phase6/efficiency.py` to inspect the seed costs, omission estimates, nonpositive draw counts and direct contrasts. Inspect all nine figures in both editions and check that all 53 references have in-text citations. The second command verifies the three ending saves and prepared request results from the [campaign archive](../Papers/phase7/campaigns.zip). The third audits the [pre-deployment reruns](../Papers/phase7/README.md#verified-reruns-before-installing-trained-rivals), including 47 saved claims in 7,776 fights and the 49 outstanding requests. These three commands work without Godot.

The manuscript check also looks for the two stage definitions, their paired difference in percentage points and the efficiency contrast. Check the notation visually in the PDF, especially the subscripts in Tables XVI–XVII. Table I compares nine earlier studies with the prototype. Its rows are editorial summaries.

The profile review needs roughly 2 GB of temporary storage. It creates an isolated project without any installed champions, exercises missing and invalid profiles, then checks B, C and D for each of the 27 runs. Inspect `build/playtests/phase7-review/review.json` and `game.log`. Wall-clock measurements vary. This command cannot install a champion in the game.

Use a fresh shared prefix for each pair of runs after source changes. Keep the `-endings` and `-requests` suffixes. The quest command includes the prepared tests and a separate single-save run. The final command checks both source fingerprints, event records and final saves. Report unclaimed requests as incomplete even if all prepared cases pass. Run the [chapter and presentation checks](#chapter-gates-and-presentation) for the deadline and controlled endings. Keep these distinct from nine-chapter campaigns with real fights.

### Verify trained rivals

With `$env:GODOT` set, run `python Papers/phase7/check_rivals.py` to verify the [release record](../Papers/phase7/rival_release.json) against the [frozen GA profiles](../Papers/phase6/evidence.zip). It checks resource hashes, recalculates the game’s promotion decisions, checks all 108 school and realm combinations for unexpected rival or boss replacements, and plays a timed Minimax opening action for each trained rival in an isolated test profile. This checks the installed resources independently of the earlier campaign reruns.

To reproduce the separate offline balance experiment, use `python -u Papers/phase7/balance_rivals.py`. This is a long run with up to 14 workers. It uses seed 205001 and the original twelve school presets plus the incumbent, with an empty champion archive. Each worker plays one deal against each panel entry with both openers. Four such batches give 104 games per profile per stage. The runner combines opening sequences by set union, verifies the seeds and saves validation choices before scheduling final tests. Interrupted runs can resume from complete batches under `build/combat_training/rivals-205001/`. Use an empty output directory to rerun from scratch. The runner writes proposals only. It never modifies the bundled resources or the paper.

## School balance

The original [automated screen](#automated-playtest-screen) reversed who opened each game. It kept the first school in catalog order in the player seat and reused seed 42000 across every matchup. The player seat won 450 of 1,188 cross-school games (37.9%). Both seats opened equally often, but they drew different cards. In Realms 5 and 6 the player seat won just 50 of 264 games.

The [updated check](#combat-and-training) varies the shuffle by realm and matchup. With two pairs, it gives each school both initial deck orders and both opening assignments. Each run covers 594 matchups and 2,376 cross-school games across nine realms. Before tuning, the first listed school won 49.5% in this comparison. Wind and Thunder still led, while Wood struggled. Water scored 52.5%, so the [current rules](mechanics.md#current-battle-rules-and-controls) retain its Frost and Freeze effects.

All comparisons use equal-stat preset decks and fixed-budget Minimax with 260 simulated actions per search on Godot 4.7.2. Mirrors are excluded from school totals. Each school faces all eleven opponents in every realm. The [training process](combat_ai.md) was separate. No candidate profiles were installed.

**With both shuffle assignments, the gap between the strongest and weakest school fell from 31.6 to 6.1 percentage points.** The mean absolute distance from 50% fell from 8.9 to 1.6 points. The two “Both seats” columns compare the same 396 games per school before and after tuning. Replay uses the original fixed seats and seed. The fresh check uses seed 83902 and one pair per matchup with a varied deal. Replay and the fresh check each cover 198 games per school.

| School | Original | Replay after | Both seats before | Both seats after | Fresh check after |
|---|---:|---:|---:|---:|---:|
| Wind | 68.2% | 53.5% | 66.9% | 200/396 (50.5%) | 44.9% |
| Water | 67.7% | 59.1% | 52.5% | 198/396 (50.0%) | 46.5% |
| Thunder | 63.6% | 53.0% | 63.6% | 187/396 (47.2%) | 50.0% |
| Earth | 56.6% | 58.6% | 42.4% | 196/396 (49.5%) | 51.5% |
| Sword | 53.5% | 39.4% | 62.9% | 209/396 (52.8%) | 50.0% |
| Fire | 50.5% | 56.6% | 40.4% | 205/396 (51.8%) | 50.0% |
| Finger | 49.0% | 61.1% | 43.2% | 185/396 (46.7%) | 57.1% |
| Spear | 42.4% | 38.4% | 57.1% | 191/396 (48.2%) | 50.5% |
| Palm | 41.9% | 45.5% | 42.7% | 194/396 (49.0%) | 49.5% |
| Blade | 37.9% | 33.8% | 50.5% | 209/396 (52.8%) | 51.0% |
| Fist | 34.8% | 40.9% | 42.4% | 202/396 (51.0%) | 41.4% |
| Wood | 33.8% | 60.1% | 35.4% | 200/396 (50.5%) | 57.6% |

The fixed-seat replay still favored the second listed school. The first listed school won only 35.1%, and the school spread remained 27.3 points. The independent seed ranged from Fist at 41.4% to Wood at 57.6%. The two-seat sample was used for tuning and contains only one distinct shuffle per matchup. Within that sample Finger won 8/44 in Realm 2 and Wood won 35/44 in Realm 7. Check those groups with additional deals before changing the schools globally. Higher search budgets, custom decks and campaign stat differences can change the rankings.

Run these commands from the project root with Godot on PATH or `GODOT` set to the executable. Each report includes the overall standings, realm breakdown, matchups and card observations.

```powershell
python tools/playtest.py balance --cross-pairs 2 --mirror-pairs 1 --run balance-crossover
python tools/playtest.py balance --shared-deal --mirror-pairs 1 --run balance-replay
python tools/playtest.py balance --seed 83902 --mirror-pairs 1 --run balance-holdout
```

The combat, card budget, deck, Wrath and AI suites passed. The School Hall suite passed 1,078 checks across 96 requests, including the distinction between previewing a Buffet surcharge and actually paying it. These tests do not certify the campaign difficulty of every build.

## Regression suites

Run commands from the project root after [importing assets](#start-small). The examples use `godot` on PATH. In PowerShell, use `& $env:GODOT` in its place for an explicit executable. Run save-writing scenes with disposable user data. The [driver](../tools/playtest.py) isolates its jobs automatically.

**Save safety.** The direct story integration scenes overwrite save fixtures. For a manual PowerShell session on Windows, open a fresh shell, set the directories below, run one scene and close the shell. Create a new directory for each independent run. On Linux, set `XDG_DATA_HOME` to a fresh temporary directory for each scene.

```powershell
$profileDir = Join-Path $PWD ('.godot/test-profiles/' + [guid]::NewGuid())
$env:APPDATA = (New-Item -ItemType Directory -Force -Path $profileDir).FullName
$env:LOCALAPPDATA = $env:APPDATA
```

### Combat, decks and AI

```sh
godot --headless --path . --script res://tests/run_tests.gd
godot --headless --path . --script res://tests/testCombatAI.gd
godot --headless --path . --script res://tests/testPreview.gd
godot --headless --path . --script res://tests/testDeck.gd
godot --headless --path . --script res://tests/testWrath.gd
godot --headless --path . --script res://tests/testPacing.gd
```

The [combat AI checks](combat_ai.md#verification) cover public observations, school combinations, boss interruption, tactical safety, population diversity and held-out regression tests. **Compare AIs** also reports Minimax simulation count, p95 decision time and risky alternatives avoided.

The preview runner verifies all 144 card budgets and plays a starter-to-finisher combo in every school. It checks that detonation keeps its base damage, landed attacks spend the listed stacks, Evade preserves the setup, and fully charged skills still obey the damage cap. Campaign readiness checks all schools’ starter decks through Ascension and validates the 48 settlement renders. [Candidate and seat-balance results](#campaign-candidate-verification)

### Chapter gates and presentation

The [chapter suite](chapters.md#verification) checks progression and migration. The story-world runner uses controlled battle outcomes to exercise branches. Use an [earned campaign](#campaigns-and-natural-quests) to measure actual fights.

```sh
godot --headless --path . res://tests/testChapters.tscn
godot --headless --fixed-fps 60 --path . res://tests/storyPresentationRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/storySmokeRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --sword
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --regional
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --finale
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --finale --wind
godot --headless --fixed-fps 60 --path . res://tests/smokeRunner.tscn
```

### Maps and settlement access

```sh
godot --headless --path . --script res://tests/testMaps.gd
godot --headless --fixed-fps 60 --path . res://tests/exteriorRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/campaignReadinessRunner.tscn
```

The map runner checks a walkable path from each settlement center to its four gates, building doorsteps and interactive fixtures. Story smoke verifies the biome kits, animated liquids, interior themes, prop crop profiles, sign interaction, gate round trip and atlas selection. The [overworld walkthrough checks](environment_sprites.md#walkthrough-checks) cover placement and readability in the renderer.

<details>
<summary>Optional opening-order and random-policy checks</summary>

Use the same policy on both sides to check opening balance. The following command runs 60 seed pairs per school in Realms 1, 4, and 7. Omit `--realms` to cover all nine realms, use `--school=sword` to focus on one school, and choose `--policy=search` for one-turn search or `--policy=minimax` for fixed-budget Minimax with up to four turns of lookahead. The report also counts distinct opening sequences and full action sequences that repeat for the same fighter later in a duel.

```powershell
godot --headless --path . --script res://tests/seatBalance.gd -- --policy=random --pairs=60 --realms=1,4,7
```

The separate random-policy cross-school mode compares the twelve preset decks across opponents. It runs each matchup with either school on the player side and either fighter opening.

```powershell
godot --headless --path . --script res://tests/seatBalance.gd -- --policy=random --pairs=6 --realms=1,4,7,8 --matchups=true
```

Across Realms 1, 4, 7 and 8, the Random policy won 48.6% of 5,760 mirror duels as the opener. In 6,336 cross-school duels, the schools averaged 41.8–56.9% wins across the four realms. Individual school and realm groups varied more widely. A separate 96-duel Sword run with the one-turn search policy gave the opener 69.8% of wins.

</details>

## Manual checks

Open a window to inspect layout, motion and readability. [Environment walkthrough](environment_sprites.md#walkthrough-checks) · [Galehaven checks](environment_sprites.md#galehaven-verification)

<details>
<summary>Title, character creation and dialogue</summary>

Run the game in a window for visual verification. Confirm that the title shows the vertical action list. Open **New Game**, change the appearance and school, and press Esc to return to its menu item. Open **Playtest** and check that it shows the starting stage. Check the title and setup at the default and a smaller window size. Change the Arena schools, then use both Boss Duels tabs and leave a fight through **Back to Boss Duels**. In a campaign, open the travel atlas and use Tab and the arrow keys, check card art and actions in Deck, and open a conversation and a Rift Gate. Check the Playtest character screen and market, and inspect the battle hand and HUD.

Start a new story with two different schools and check that the matching mentors speak beside the hero. Advance to the final narration or dismiss the conversation and confirm that the guest actor leaves. The story smoke runner checks the opening participant placement and motion metadata. It exercises Avalanche, Tidal Surge and Stone Stance and verifies the visible effect’s horizontal registration on both fighter sides.

In New Game, choose each appearance and confirm it with Begin Story. Check both horizontal directions and the dialogue portrait. Enter a school building, cross a pass, and explore a Maw depth to check that art lines up with doors, terrain and beast positions. In the Arena tutorial, play Qi Shield and Twin Gleam to see a self-effect and two damage reactions. Open Boss Duels to check that the Echo and Maw bosses use their own fighter art.

Open the interaction menu and choose Talk. Verify that the dialogue box reaches both side edges and the bottom, and that portraits sit directly on its top border and face inward. Advance the opening conversation through the mentor’s first line and the hero’s reply. Confirm that both portraits keep their positions and the listener dims on each turn. Approach an NPC from different sides to check that both map sprites face each other and hold a steady size. Check the male hero portrait for stray pixels above his hair.

</details>

<details>
<summary>Settlement navigation, doors and travel</summary>

In a settlement, open **Town**, choose the Meditation Hall from the map or list, and follow the marker to its attendant. Check **Game** for save and title actions and use × to return to the same tile. At the start of a campaign, follow the gold marker to the Pillar Hall, then through the Inn to the Relief Shelter. Cross the shelter doorway in both directions, follow Deng to combat and check that the captain appears at the barricade and in the battle. The story smoke runner also verifies that Meteor Fists and Nine Springs Torrent stay on the defender’s vertical axis, Heaven Sundering Array forms in place, and Ember Dart travels across the arena.

Start two stories with different encounter seeds and compare Starcut and its surrounding routes. Cross a chunk boundary and back to check that the terrain aligns. Walk through a grove and verify that the trunks block movement while the floor and canopy overhangs are passable. Compare Starcut, Springmere, Cinderhold and two villages for distinct street bends, service addresses, house lots and guard stations. Click a school façade and leave the room to check that both directions use the same doorstep. The map regression checks the road network, distinct building and NPC placements, occupied services, and paved access to every door and gate across all 48 settlements.

Win a duel against a Traveling Disciple to verify that the result displays XP and Spirit Stones over the same route tile. Dismiss it and take another step. Lose a Border Pass duel to verify that the result appears at the last settlement's arrival tile.

</details>

<details>
<summary>Arena, boss duels and skill effects</summary>

In AI Arena, set **Match Realm** and edit both fighters’ decks. Equip a card from another school and start a match. In Boss Duels, select a boss, choose **Edit Deck**, and apply a mixed deck before using **Start Duel**. Test both **Match Boss** and a fixed trial realm. In Campaign Rematches, verify that the editor starts with a copy of the saved loadout and that a battle uses the custom deck. The deck runner checks every school preset across all nine realms.

In the Arena, play Game 1 of a two-game set and select **Next Game**. The other fighter acts first in Game 2. Verify that the final set score includes both results. The unit runner verifies the opening Shield and Qi on either side and checks that changing hidden draws leaves the AI’s current plan intact.

Check a rope bridge, an open courtyard, and a narrow ice arena. The feet and contact shadows should stay on the painted platform while the hand lowers and rises. Story smoke checks the foreground anchors for these types of scenes and for the fallback backdrop.

Hover or inspect a card to check that the illustration fills the upper window and the live effect text and stat values are legible below it. The smoke suite checks all 144 school illustrations, including Crescent Cut, their separate deck icons and realm frames, and Qi Shield’s dedicated illustration and icon. [Card asset layout](environment_sprites.md)

Play Furnace Roar, Tidal Surge, Intent Release, and Nine Heavens Bolt to check sideways flight, flight at foot level, ground eruption, and a straight drop. Try Rending Edge and Hundred Demon Blade from both sides to check their mirrored diagonal approaches. Triple Arc’s bolt should face its opponent during flight, and Armor Shatter Impale should show its shield at contact. Twin Gleam should show two bursts when both hits land. Check that HP and Shield change on contact and the card hand returns once the effect finishes. Story smoke checks all school effects from both positions and uses live battle events to verify that stationary enemy attacks such as Charge Up land on the player and the enemy’s Qi Shield forms around the enemy.

Play Lightning Step, Shadow Step, and Ripple Slip from the enemy side. Each sheet should cross the arena once and fade by the player while Evade appears on the caster. Check that Flame Leap and Skirmisher’s Hop stay around their own casters. Story smoke checks that each traveling effect progresses toward its destination without reversing.

Check that the raised fan reaches the bottom of the battle viewport, uses the same card scale across the hand, and leaves both action buttons visible. In Mulligan mode, check that the Swap and Selected labels fit under their cards. At impact, check for a red slash on the target and a red number equal to the HP lost after Shield.

With the hand raised, check each fighter's feet against the top of the cards and their center against the action button below. Inspect the hand during the enemy turn and check that the fighters stay in place as the cards rise and lower.

</details>

## Earlier results

These records describe the builds tested at each milestone. Some names, counts and controls changed later. Use [current results](#school-balance) for the latest school tuning.

[First automated screen](#automated-playtest-screen) · [Earned campaign](#earned-campaign-and-school-requests) · [Story](#story-consistency) · [Maps](#corrected-map-regression) · [Candidate checks](#campaign-candidate-verification) · [Limits](#practical-limits)

### Automated playtest screen

The following results predate the [school balance changes](#school-balance).

The [playtest driver](../tools/playtest.py) reads the live catalog. Its complete plan contains 144 independent campaigns, 13 natural quest routes, the request contract suite, nine balance jobs and 108 offline training jobs. This section records a sample of those jobs. The historical Thunder Vanguard results below were collected before generalizing the pilot.

On Godot 4.7.2 for Windows, two runs with seed 42000 and a 260-action Minimax budget gave the same results for 2,052 fights each. There were 22,666 decisions per run, including 20,688 searches completing at least one reply layer. The opener won 440 of 864 mirror fights (50.9%). Of the 108 school and realm groups, 86 fell outside the 47–53% target. Each group had just four seed pairs. Only a four-to-four split could land inside the band. Use larger samples to investigate individual groups.

The 1,188 cross-school fights covered 594 distinct school and realm matchups with both opening assignments. Each school played 198 times.

| School | Wins | Win rate |
|---|---:|---:|
| Wind | 135 | 68.2% |
| Water | 134 | 67.7% |
| Thunder | 126 | 63.6% |
| Earth | 112 | 56.6% |
| Sword | 106 | 53.5% |
| Fire | 100 | 50.5% |
| Finger | 97 | 49.0% |
| Spear | 84 | 42.4% |
| Palm | 83 | 41.9% |
| Blade | 75 | 37.9% |
| Fist | 69 | 34.8% |
| Wood | 67 | 33.8% |

Among cards with at least 100 appearances, the side playing Storm Dragon Descent won 71.0% of 155 fights. The side playing Charging Dragon won 30.0% of 160. These are associations. A card may appear more often in a winning position or alongside stronger cards. Keep the deck, seed, opening assignment and search budget matched when testing individual changes.

The Sword Balanced pilot finished Chapter 1 in 31 battles with 12 defeats. Wind Mystic reached Duan and lost 25 attempts, hitting the pilot’s retry limit. This is a candidate for further testing. The Earth boss pilot completed offline evolution in Realm 4. Its top held-out score was 91.71 against 89.96 for the incumbent. Pilot runs cannot approve deployments.

A fresh Thunder Vanguard quest run finished all nine chapters and saved Obey on day 3,097 after 234 battles and 11 defeats. With six attempts per objective it saved four claims (Quick Crackle, Chain Lightning, Grounding Aura and Nine Heavens Bolt). Storm Discharge and Overload unlocked without a claim. Judge Peak and the round-12 requirement remained unmet. The driver returned an incomplete quest result even though the campaign passed. This run preceded the quest pilot’s Iron Spirit preference and the early Visitor Trial for the single-save route. Neither change has yet been measured across the full matrix.

The four-job smoke plan passed a Chapter 1 campaign, 1,075 prepared request checks, a 156-fight Realm 1 paired screen and a regular offline GA pilot. The driver tests also verify that combining twelve eight-claim profiles cannot produce a single-save pass.

Separate tests starting at an earned Chapter 9 checkpoint reached reputation five in the Spear dominion and claimed Quick Pierce, Armor Shatter Impale and Barrage of Thorns. Wind completed its five-dominion delivery. Focused visits also passed the Spring Vial, three Qi Orb delivery and Moonglass trial. These checkpoint probes are excluded from the driver’s fresh-campaign totals. They do not demonstrate all 96 claims in one save.

### Earned campaign and school requests

Godot 4.7.2 on Windows ran these tests in disposable user-data directories. The campaign starts a Thunder Vanguard with New Story. The pilot walks roads, interacts with contacts, buys pills, meditates, earns loot, upgrades owned cards, takes breakthrough rolls and retries lost fights. It chooses player actions with its own search and sends them through the battle controller. The campaign’s Minimax agents choose enemy actions. The engine decides every fight. Fast playback skips animation delays and retains the battle events used by quests.

The runner checks each chapter before advancing. After the ending it reloads the save and checks all 45 objectives, all nine boss records, the revelation and the selected ending. A failed attempt can cost time or require a visit to the Meditation Hall. Encounter rolls, card draws and timed opponent searches can change the totals.

| Route | Elapsed days | Battles | Defeats | Save check |
|---|---:|---:|---:|---|
| Bind, uninterrupted from New Story | 3,489 | 271 | 33 | Passed |
| Obey, uninterrupted from New Story | 3,292 | 236 | 15 | Passed |
| Defy, resumed during development from earned chapter saves | 3,198 | 236 | 24 | Passed both Ravak phases and saved Defy |
| Bind, replay from the same earned Chapter 9 save | 3,198 | 235 | 24 | Passed |
| Obey, replay from the same earned Chapter 9 save | 3,198 | 235 | 24 | Passed |

Totals include the fights that produced each checkpoint. Replays of Defy, Bind and Obey shared the Defy run’s first eight chapters. Defy also passed with the normal battle animation code enabled, including both Ravak phases. An independent check of the saves found all 45 objectives, nine mission victories, nine boss victories and no legacy grants. The uninterrupted logs recorded zero enemy HP for all 238 Bind victories and 221 Obey victories.

The Defy pilot needed six attempts to win all three mandatory Fangspine trials after the [expedition adjustment](mechanics.md#6-the-hollow-maw-zones-and-depths). Two earlier upgraded builds each lost 40 consecutive Ironhide attempts at the ordinary Lord’s strength. The [chapter suite](chapters.md#verification) passed 694 checks, including separate assertions for trial and normal Lord scaling.

This earlier [school suite](../tests/testSchoolRequests.gd) passed 1,075 checks. The [current run](#school-balance) adds three checks for Buffet, bringing the total to **1,078 across all 96 requests**. Each request has a deck that passes the deck rules without its reward card, a qualifying case and a rejection case. The 93 combat requests reject qualifying evidence on a loss. The other three exercise travel and delivery rules. The suite accepts requests, runs the production counters through the exact totals, exercises delivery and trial gates, claims the rewards and checks that unlocks survive serialization and cannot be claimed again.

Focused engine tests verify stack costs, blocked hits, actual healing, debuff removal, Qi drains, surcharges, bonus draws and damage sources. These tests use prepared battle states and event histories. They verify the reward conditions separately from the campaign and do not measure how long a player takes to acquire every card naturally.

The [fast campaign stress test](../tests/testHeadlessCampaign.gd) runs 1,500 one-turn fights against a Spear opponent with one HP. It checks that consecutive fights advance to different engine frames, the battle screen stays empty apart from its stage, and card evidence survives. This synthetic test contributes no earned rewards or research games.

<details>
<summary>Reproduce the original earned routes with isolated PowerShell profiles</summary>

Start in the imported project root. Each invocation below creates a fresh profile. The function restores the shell’s normal data directories even if a run fails. A full campaign can take several minutes.

```powershell
function Invoke-TianxuCheck([string]$Scene, [string]$Oath) {
    $previous = $env:APPDATA
    $previousLocal = $env:LOCALAPPDATA
    try {
        $dir = Join-Path $PWD ('.godot/test-profiles/' + [guid]::NewGuid())
        $env:APPDATA = (New-Item -ItemType Directory -Force -Path $dir).FullName
        $env:LOCALAPPDATA = $env:APPDATA
        $options = @('--headless', '--fixed-fps', '60', '--path', '.', "res://tests/$Scene.tscn")
        if ($Oath) { $options += @('--', "--$Oath") }
        Write-Output "Test profile $dir"
        & godot @options
        if ($LASTEXITCODE -ne 0) { throw "Failed $Scene $Oath" }
    } finally {
        $env:APPDATA = $previous
        $env:LOCALAPPDATA = $previousLocal
    }
}
Invoke-TianxuCheck testSchoolRequests
Invoke-TianxuCheck testHeadlessCampaign
Invoke-TianxuCheck earnedCampaign defy
Invoke-TianxuCheck earnedCampaign bind
Invoke-TianxuCheck earnedCampaign obey
```

Use `--animated` after the argument separator to keep normal battle presentation. The campaign writes `user://earned_chapter.json` at the Late-stage bottleneck before starting each chapter’s story route. To retry from there, use the same disposable profile with `--resume` and the desired oath. The runner refuses to overwrite an existing save unless given `--replace-test-save`. Use that option only in the disposable directory. The twelve-school story-world runner uses controlled outcomes for branch coverage. Human playtesting remains useful for pacing, difficulty across different builds and readability at different resolutions.

</details>

### Story consistency

Tested on Windows with Godot 4.7.2 in isolated user-data directories. The integration runners create and overwrite save fixtures. Use a separate test profile when reproducing these runs. Earlier results below refer to their original revisions.

| Check | Result | What it establishes |
|---|---|---|
| Chapter progression | 692 passed | Evidence before testimony, reveal timing, ascents, migration, deadline outcomes, named trials, saved progress, distinct scroll depths and Lord rewards |
| Nine-chapter world route | 182 passed per starting school, 12 schools | Home instructor and doors, interrupted encounters, records, changed sites after reload, four ward confirmations, all three oath markers and the Homecoming notice |
| Story presentation and smoke | 24 and 112 passed | Dialogue and portraits, scene recovery, campaign menus, displayed capital artwork, travel, battles and endings |
| Maps and exteriors | Both suites passed, including 90 exterior checks | Galehaven’s walking grid, 54 doors, 23 original service addresses, four approaches and mainland placement, plus the other settlements and passes |
| Dialogue export | 52 scenes, 503 turns | The [manuscript](dialogue_script.md) matches the playable source. Scenes contain 7–14 turns and the longest line has 148 characters before substitution. |

The campaign readiness, general smoke, combat, AI, card preview, deck, Wrath and pacing suites also passed. The world runner supplies cultivation requirements and controls battle results. It measures progression through the game’s controllers. See the [separate campaign and request checks](#earned-campaign-and-school-requests) for earned progression and combat conditions. Existing saves retain previous Depth 10 clears because they do not identify which creature the player defeated.

For reproduction, follow [chapter verification](#chapter-gates-and-presentation) and [Galehaven verification](environment_sprites.md#galehaven-verification). Run the finale with each of `--blade`, `--spear`, `--sword`, `--fist`, `--palm`, `--finger`, `--fire`, `--water`, `--thunder`, `--wind`, `--earth` and `--wood`. On the normal route, confirm that an uninspected tower keeps the east passage closed. The Great Breach has its own emergency entry rule described in [the final quest](chapters.md#final-quest-and-revelation).

### Connected campaign exteriors

Run the dedicated check from the repository root.

`godot --headless --fixed-fps 60 --path . res://tests/exteriorRunner.tscn`

The runner checks all 1,158 lanes across the 48 settlement and 17 pass maps. It compares the geography in overlapping streamed windows and walks real campaign crossings through a city and two differently oriented passes. The camera must move one tile while the same rendered view and shared TileSet remain active. Review Starcut, Boulder Ford and the Spear–Sword bridge in a window to check the sightlines in both directions.

### Settlement collision and road openings

The map suite checks that the yards behind Starcut’s Residence 10 and Residence 11 can be reached on foot and that both houses retain solid bodies and usable thresholds.

The map suite checks all 192 town-to-mainland road pairs and their 1,056 corresponding lanes, verifies that the atlas pin is free of any travel trigger, and checks both ends of all 17 Border Passes. The road graph includes travel through a town’s internal streets. Campaign smoke checks click-to-walk crossings, a round trip on the outer lane, free same-town returns, and the ordinary costs for arriving at a new settlement.

Campaign smoke checks the nine Rift Gate cards, the lock on unavailable regions, the depth requirements, and the transition through Enter Map. Desktop review checks that the preview images have names below them and that the disabled images retain recognizable terrain under their lock.

The landscape regression verifies the authored terrain at all 96 mainland sites, including the longer routes between towns. It compares every overlapping cliff height in paired streamed windows across the 12 dominions. The corrected river joins, bridge arrivals and all 3,809 original Fire lava cells remain covered. Each pass checks both edges for false transitions away from the marked crossing. The Springmere Frost Bridge cue must meet deep water from a shallow bank.

The full mainland terrain audit found that 25,813 of 42,666 road and bridge cells (60.5%) are within seven grid steps of a tree trunk, cliff, water or lava tile. The original region records measured 22.8%. The audit uses terrain codes, so decorative props are excluded.

Campaign smoke compares the rendered water atlas on both sides of the Spear–Sword river, verifies the continuous bridge planks, and checks the transition from the Wood country road to stone paving at the city.

The map suite verifies all 34 pass landforms and checks the two exits of every pass in the same run. The desktop review rendered 48 settlements, 17 passes and roadside samples from all 12 dominions.

The final Windows readiness run measured a 0.315 ms 95th percentile across 1,200 region-warm chunks, with a 0.533 ms maximum. The longest measured warm three-by-three window took 20.18 ms.

### Early campaign navigation and presentation

Verified with Godot 4.7.2 on Windows using isolated save directories.

| Suite | Result | Coverage |
|---|---|---|
| Chapter 1 world route | 37 checks passed | One named instructor in each of the 12 home capitals, labeled doors, exact Inn and shelter returns, marker updates, visible field and combat captain, and reloads across Foundation. |
| Full story world, Fire and Sword | 164 checks passed per start | Walking through the regional service doors, return positions, all nine chapters and all three endings. |
| Campaign story smoke | 102 checks passed | Local town map, manually selected building waypoint, save and title menu, and campaign service and battle flows. |
| Story presentation | 24 checks passed | Story scenes, speaker art, checkpoint recovery and presentation at the Great Breach. |
| Chapter progression | 502 checks passed | Saved chapter transitions, deadline behavior, and ending outcomes. |

Asset import, the map and campaign readiness runners, core combat, preview and application smoke also passed. The story-world runner uses controlled combat outcomes for route verification and checks the presence and visible bounds of the captain's idle frame in the real battle stage.

Desktop renders at 1440 × 810 and 960 × 540 were inspected for the opening waypoint, labeled buildings, Quests tab and complete Town Directory map.

### Dialogue, narration, and quest guidance

Verified with Godot 4.7.2 on Linux from testing-branch commit `36ad33756806b56d6a9ace2474e90cc78403dfb8` plus this revision. Each suite used an isolated save directory.

| Suite | Result |
|---|---|
| Chapter progression | 502 checks passed |
| Story presentation | 24 checks passed |
| Campaign story smoke | 101 checks passed |
| Full story world, Fire and Sword | 154 checks passed per start, including all three endings |

The world checks confirm named guidance for the opening contact, the remaining physical documents, witness access after reload, Foundation seclusion and boss location, and the four ward confirmations. The generated manuscript contains 52 scenes and 503 turns. The clarity revision covers the mentor’s role, the gate emergency, the causes and effects shown by the quest evidence, and what happens in each ending. The route runners seed cultivation and control combat outcomes. They verify navigation, progression, and presentation through the game’s controllers. Reading comprehension with younger players, a manually played campaign, and reader ratings remain unmeasured.

### Original foundation verification

Verified on **8 December 2026** using **Godot 4.7.2**, with an isolated user-data directory for each integration suite. The implementation starts from testing-branch commit `87e488c9bed834448eb27272b4c3102910862191`.

### Automated results

| Suite | Result | What it establishes |
|---|---|---|
| `tests/testChapters.tscn` | 502 checks passed; exit 0 | All eight realm transitions; ordered quests; exact encounter and battle-state matching; resources spent after resolution; duplicate/stale callback rejection; save/scene recovery; version-2 migration; all three final routes; Defy's two phases; revelation and choice order; deadline boundaries; complete temporary-file save replacement |
| `tests/storyPresentationRunner.tscn` | 21 checks passed; exit 0 | Actual GameController/DialogueBox flow, speaker and portrait changes, incomplete-opening reload, living home-hall steward, twelve-school name/art resolution, literal custom names, pending chapter reload, eligible expired-save revelation, informed Bind choice and ending scene |
| `tests/storySmokeRunner.tscn` | 86 checks passed; exit 0 | Campaign opening, world movement, services, portraits, battle backgrounds/effects, main/side trackers, hunts, chapter gate integration, stable ending IDs and Sovereign power state |
| `tests/smokeRunner.tscn` | 13 reported checks passed; exit 0 | Title/setup, card art, Arena, legacy Hamlet, movement, encounters, cultivation, saving/loading, inn, market and trainer combat |
| `tests/run_tests.gd` | Passed; exit 0 | Core damage, turn handling, hidden draw order and deterministic seeded combat |
| `tests/testPreview.gd` | Passed; exit 0 | Realm previews, guardian decks, path mechanics and generated rival shares |
| `tests/testMaps.gd` | Passed; exit 0 | Map traversal and connected settlement services |
| `tests/testPacing.gd` | Passed; exit 0 | Existing cultivation pacing calculation; this is not a measured new-story playthrough |
| `tests/testDeck.gd` | Passed; exit 0 | Deck validation |
| `tests/testWrath.gd` | Passed; exit 0 | Heaven's Wrath combat behavior |

The captured runs reported no script errors or failed assertions. The chapter suite's final run also had no engine resource-leak warnings. Godot asset import and `git diff --check` passed.

### Narrative and content review

- Nine chapter records and 45 unique main-quest records are present.
- The content contains 52 authored scene arrays and 532 individual speaker turns. Each scene has 8–14 turns; the longest text turn is 133 characters. The [complete manuscript](dialogue_script.md) is exported directly from the runtime content.
- Quest and ending scene references resolve. The explicit non-token portrait IDs resolve to existing artwork; the twelve mentor/instructor pairs retain their stable sprites.
- The first identity confirmation is `c09_revelation`. Early archive, relic, Riftmark, boss-preview and failure text do not disclose the origin. The personal letter is separate from the ordinary Void anchor relic required by the previous chapter's gate.
- The supporting cast and evidence chain persist across chapters. Nhalira is an ally; the repeatable Fangspine opponent is a separate trial guardian.
- Final quest objectives match the runtime order. The ward structures stay anchored while the final bearers withdraw, so the Bind ending retains the wards it requires.
- Legacy completed endings preserve their outcome without being mislabeled as having viewed the rewritten final scenes.

The content count includes the unused `c09_resolution` fallback and additional `ending_breach` manuscript array. The current failure outcome displays its shorter summary. The count is not a claim that all 52 arrays play in one run.

### Corrected map regression

The campaign uses 77 converted records for the mainland and settlement base, with 12 registered painting-backed capital records taking precedence over the original city records. The world mosaic is represented by its 12 region grids, alongside 48 settlements and 17 passes. The runtime uses the checked-in data. Regeneration requires the original separate map pack. Substitute its extracted directory below only when rebuilding the map data.

```sh
python tools/import_fixed_maps.py path/to/Immortal_Fate_Fixed_Maps
```

The importer checks the source schemas, dimensions, terrain codes, visual index bounds, footprints, portal arrivals, and region-to-world terrain agreement. The map runner checks the five repaired river seams, Fire lava, the pass graph, authored settlement lots, and access to the existing service rooms. The story smoke runner checks in-game walk collision, doorstep returns, directional arrivals, and action costs.

For the painting-backed capitals, install Pillow and NumPy and pass the extracted design atlas directory to the dedicated importer. Reimport in Godot afterward. The map and exterior checks cover all 12 art registrations, room accessibility from each of the four roads, NPC spacing, and streamed seam stability. The exterior runner also walks the composed road graph from Starcut through valid gate lanes and verifies every unoccupied road tile is reachable. It exercises the Water Village 3 crossing and click-to-walk on an ordinary capital road. For Galehaven it also checks each unoccupied road cell, all four mainland crossings and a complete round trip through every registered doorway. The graphical walkthrough exercises the rear roof lane and all four gate arches. [Galehaven verification](environment_sprites.md#galehaven-layout)

```sh
python tools/import_capital_layouts.py path/to/Tianxu_Capital_Redesign
```

Reimport in Godot after regeneration and run the [map checks](#maps-and-settlement-access) and [story smoke test](#chapter-gates-and-presentation).

The regional journey exercises all five sites from walking and NPC interactions. It reloads inspected evidence, verifies every dedicated mission and boss identity, and checks that the changed site state survives ascent and a save reload. Battles use controlled outcomes so the route checks can run independently of combat balance.

### Campaign candidate verification

The presentation regression also checks alternating mentor and hero turns. The portraits and name labels keep their sides while the dim tint follows the listener. The story smoke runner checks the dimmed hero during ordinary NPC dialogue.

Godot 4.7.2 on Windows was used for the candidate checks. The story-world runner follows all nine chapters from Fire and Sword with both hero appearances across those runs. It verifies travel and interactions, individual encounter IDs, blocked early entry, ward and evidence checkpoints, and all three endings. It seeds cultivation preparation and uses controlled battle outcomes. The chapter and presentation runners cover the exact Great Breach boundary, the eligible emergency finale and the early-failure outcome.

See [regression suites](#regression-suites) for the regional and finale routes and campaign readiness commands.

The readiness runner checks all 12 starts and 48 settlement renders, doorway grounding, NPC art and positions, valid deck growth, and a migrated version-2 save. In an isolated run, the portal index loaded in 5.28 ms. Across 1,200 chunks sliced from loaded regions, the 95th percentile was 0.249 ms and the maximum was 0.482 ms. The longest measured warm three-by-three window took 11.61 ms. The overlapping windows retained matching terrain.

| Paired simulation | Scope | First-seat wins |
|---|---|---|
| Random | 2,880 same-school duels, all 12 schools, realms 1, 4, 7 and 9 | 48.1% overall, 35.0–63.3% across school and realm groups |
| One-turn search | 192 Sword mirror duels, realms 1, 4, 7 and 9 | 66.1% overall, 45.8–75.0% across the four realms |

```sh
godot --headless --path . --script res://tests/seatBalance.gd -- --policy=random --pairs=30 --realms=1,4,7,9
godot --headless --path . --script res://tests/seatBalance.gd -- --policy=search --pairs=24 --realms=1,4,7,9 --school=sword
```

The measurements show a first-seat advantage for the tested late-realm search matchups. Paired Arena sets still give each player one opening. This candidate check covers the headless game, map rendering geometry and scripted camera contact. Manual full-length combat playthroughs and a packaged desktop build remain unverified.

Use a separate operating-system user-data directory for these runners because the integration suites intentionally create and overwrite save fixtures. The verified Linux runs set `XDG_DATA_HOME` to a distinct temporary directory per suite.

When fixtures invoke the final battle callback directly, they set the defeated fighter’s HP to zero, record the winner and mark the battle complete so the campaign’s result guard accepts the callback.

### Practical limits

The automated chapter fixtures establish that story transitions and safeguards work. They resolve some legitimate active battle states directly instead of simulating a full campaign's combat decisions; they do not measure chapter difficulty, resource grind or completion time. The UI tests inspect actual layout/state and sprite resources in headless Godot, rather than substituting for a visual playthrough on every target device.

The new story missions use the existing quest panel, dialogue presentation, card battles and world assets. Separate escort AI, flood puzzles, voice acting and new cinematic maps are outside this implementation. Playtesting should focus on mission pacing, dialogue readability, boss difficulty, and whether each chapter's consequences feel sufficiently visible during exploration.
