# Automated playtesting

Run [the playtest driver](../tools/playtest.py) from the project root with Python 3.10 or later and the imported Godot 4 project. No Python packages are needed. The driver starts a separate headless Godot process and isolated game profile per attempt. It sets APPDATA, LOCALAPPDATA, HOME and the XDG directories for the child process. It never asks the game to replace a player save. Keep the default single worker when measuring campaign difficulty because CPU contention can change the timed enemy search.

## Start small

```powershell
$env:GODOT = (Resolve-Path '..\Godot\Godot_v4.7.2-stable_win64_console.exe').Path
& $env:GODOT --headless --editor --path . --import
python tests/test_playtest.py
python tools/playtest.py smoke --run smoke
python tools/playtest.py all --plan --run release
```

If Godot is already on PATH, omit the environment variable and use `godot` for import. The smoke run checks Chapter 1 with a Thunder Vanguard, the prepared school request cases, one realm of paired battles and a small offline GA job. It does not certify a completed campaign. The plan command reads the game catalog and writes the schedule without starting any jobs.

## Coverage

| Suite | Default plan | What counts as success |
|---|---|---|
| campaigns | 144 fresh games across 12 schools, 4 stat presets and Defy, Bind and Obey | The actual build, earned stage gates, chapter sequence, battle log, 45 saved objectives, 9 mission and boss victories, revelation and chosen ending all match |
| quests | 12 visiting-student routes, one continuous all-school route and one contract suite | Each requested reward is claimed at a School Hall and survives reload. The single-save verdict requires all 96 claims in the same campaign |
| balance | Nine realms, 108 mirrors and 594 distinct cross-school pairings | Every paired game resolves with equal starting stats and both opening assignments. Add `--strict` to make any mirror outside 47–53% fail the run |
| training | 108 offline pilot jobs across school and realm combinations | Complete training and held-out validation. Rejection of a weak candidate is a valid training outcome |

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

[The quest pilot](../tests/questCampaign.gd) adds these activities to an earned run.

- A visiting student earns reputation through an audience, the city tournament and three village challenges, then faces the Visitor Trial. Rotating the destination covers the twelve schools without relying on automatically granted home reserves. With no scope override, each selected starter visits the next catalog school and the first starter also runs the single-save test. Quest jobs use the first requested preset and oath, defaulting to Vanguard and Defy.
- Use `--scope home` for the starting school, a school ID for a visit or `--scope all` for one continuous save. Use `--focus` with a scope for one ID. A focused run cannot certify the other requests. The home route accepts available requests after training in each chapter. The dedicated school tour runs before the last scheduled chapter’s story, normally Chapter 9.
- The pilot uses the actual Deck buttons and can only equip owned, unlocked cards. It tries relevant finishers and school-only decks, uses the required halls and trials, advances Maw depths through victories, checks for naturally occurring tides, and walks delivery routes. The player-side Minimax evaluation can favor Shield, specific marks, Qi control or multi-card turns while pursuing a request. Campaign opponents keep their normal Minimax settings.
- The default budget is 140 attempts per request or reputation challenge. Unlocking earlier depths uses that budget. The pilot leaves 60 days for story progress and stops waiting for a tide at 90 days. It does not change time, school slots, drops, reputation, inventory, health, victories or quest counters to meet a requirement. Automatic unlocks, unmet gates, absent tides, full school slots and exhausted budgets are reported separately from claims.
- The single-save route tries a Visitor Trial before the deck grows to twelve cards. Extra owned techniques can keep automatic home reserves from closing two requests. The pilot also chooses Iron Spirit when pursuing Judge Peak because passive healing can break its streak. The three-school campaign equipment limit still applies. Check `all_in_one` independently of the combined claim count. A failed attempt does not prove that no valid route exists. [Prepared tests](../tests/testSchoolRequests.gd) independently cover qualifying and rejected evidence for every request. They never contribute natural claims.

## Combat and training

[Paired simulation](../tests/playtestBalance.gd) uses the production battle engine and fixed-budget Minimax on both sides. Each pair plays the same shuffle with both opening assignments. The default screen has four pairs per school and realm mirror and one pair per distinct cross-school matchup per realm, for 864 mirrors and 1,188 cross-school fights. The 47–53% first-player target applies to each mirror separately. Eight games per mirror is a quick screen.

For school tuning, use an even number of cross-school pairs. The simulator derives a deal from the seed, realm, schools and pair group. The second pair swaps the schools between the player and enemy seats and repeats both opening orders. With `--cross-pairs 2`, each school plays 396 games across nine realms. Increase to 10 for five deals per matchup. Check the overall totals and the individual realms. The totals exclude mirrors and weight each game equally. The driver checks the recorded deals and seat swaps. Use a fresh seed for validation.

`--shared-deal` reproduces the original schedule for comparisons with the [historical screen](narrative_verification.md#automated-playtest-screen). It keeps schools in catalog order and uses the same initial seed sequence across matchups. Changing the opener leaves the draw piles in place, so an unusually strong shuffle can favor schools on one side of that ordering.

The screening budget uses 260 simulated actions, a narrower beam and one sampled hand. The report records decisions and completed reply searches. Some decisions can terminate at immediate lethal or the last completed shallower search. Use `--nodes 16000` for the fixed Arena budget. `--seed` defaults to 42000 for paired simulations and offline evolution. Campaign RNG and timed decisions remain live. Card rates are conditional on a side playing that card at least once per fight. They can reflect deck selection and which side survived long enough to play it.

[Offline evolution](../tools/trainCombat.gd) uses the existing Genetic Algorithm with paired Minimax evaluations. The pilot uses three candidates, two generations and one pair per training opponent. It cannot approve a replacement. Full training uses the normal population, generations, opponent panel and held-out acceptance tests. Regular candidates can change legal decks, stat shares and tactics. Boss training preserves the authored deck and stats. All reports and any approved resources stay in the job profile. The runner never installs a champion or invokes evolution during live play. See [combat AI](combat_ai.md).

## Results and reruns

Open `build/playtests/<run>/REPORT.md` for campaign progress, costly encounters, saved claims, mirror results, school standings, card observations, matchups and offline finalists. `manifest.json` records the catalog, source fingerprint, engine version and exact arguments. `summary.json` supports comparisons. Each job has a result and a separate attempt directory containing its game log, console output and isolated user data. These outputs are ignored by Git.

Repeat the same command with the same run name to run pending jobs. Add `--retry` to repeat failed or incomplete jobs in a fresh profile. Completed jobs are reused only for the same plan, engine and source fingerprint. Use a new name after changes. The report command can read an interrupted plan and shows unfinished jobs as pending. A missing result, failed validation, timeout or incomplete quest route produces a nonzero exit status. A balance finding only changes the exit status with `--strict`. Read the [verification record](narrative_verification.md#automated-playtest-screen) for measured examples.
