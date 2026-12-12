# The Ninth Oath: verification record

## School balance

The original [automated screen](#automated-playtest-screen) reversed who opened each game. It kept the first school in catalog order in the player seat and reused seed 42000 across every matchup. The player seat won 450 of 1,188 cross-school games (37.9%). Both seats opened equally often, but they drew different cards. In Realms 5 and 6 the player seat won just 50 of 264 games.

The [updated check](automated_playtesting.md#combat-and-training) varies the shuffle by realm and matchup. With two pairs, it gives each school both initial deck orders and both opening assignments. Each run covers 594 matchups and 2,376 cross-school games across nine realms. Before tuning, the first listed school won 49.5% in this comparison. Wind and Thunder still led, while Wood struggled. Water scored 52.5%, so the [current rules](mechanics.md#current-battle-rules-and-controls) retain its Frost and Freeze effects.

All comparisons use equal-stat preset decks and fixed-budget Minimax with 260 simulated actions per search on Godot 4.7.2. Mirrors are excluded from school totals. Each school faces all eleven opponents in every realm. The [training process](combat_ai.md) was separate. No candidate profiles were installed.

**With both shuffle assignments, the gap between the strongest and weakest school fell from 31.6 to 6.1 percentage points.** The mean absolute distance from 50% fell from 8.9 to 1.6 points. The two middle columns below compare the same 396 games per school before and after tuning. Replay uses the original fixed seats and seed. The fresh check uses seed 83902 and one pair per matchup with a varied deal. Replay and the fresh check each cover 198 games per school.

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

## Automated playtest screen

The following results predate the [school balance changes](#school-balance).

The [playtest driver](automated_playtesting.md) reads the live catalog. Its complete plan contains 144 independent campaigns, 13 natural quest routes, the request contract suite, nine balance jobs and 108 offline training jobs. This section records a sample of those jobs. The historical Thunder Vanguard results below were collected before generalizing the pilot.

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

## Earned campaign and school requests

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

The [school suite](../tests/testSchoolRequests.gd) passed **1,075 checks across all 96 requests**. Each request has a deck that passes the deck rules without its reward card, a qualifying case and a rejection case. The 93 combat requests reject qualifying evidence on a loss. The other three exercise travel and delivery rules. The suite accepts requests, runs the production counters through the exact totals, exercises delivery and trial gates, claims the rewards and checks that unlocks survive serialization and cannot be claimed again.

Focused engine tests verify stack costs, blocked hits, actual healing, debuff removal, Qi drains, surcharges, bonus draws and damage sources. These tests use prepared battle states and event histories. They verify the reward conditions separately from the campaign and do not measure how long a player takes to acquire every card naturally.

### Reproduce in PowerShell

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
Invoke-TianxuCheck earnedCampaign defy
Invoke-TianxuCheck earnedCampaign bind
Invoke-TianxuCheck earnedCampaign obey
```

Use `--animated` after the argument separator to keep normal battle presentation. The campaign writes `user://earned_chapter.json` at the Late-stage bottleneck before starting each chapter’s story route. To retry from there, use the same disposable profile with `--resume` and the desired oath. The runner refuses to overwrite an existing save unless given `--replace-test-save`. Use that option only in the disposable directory. The twelve-school route below still uses controlled outcomes for branch coverage. Human playtesting remains useful for pacing, difficulty across different builds and readability at different resolutions.

## Story consistency

Tested on Windows with Godot 4.7.2 in isolated user-data directories. The integration runners create and overwrite save fixtures. Use a separate test profile when reproducing these runs. Earlier results below refer to their original revisions.

| Check | Result | What it establishes |
|---|---|---|
| Chapter progression | 692 passed | Evidence before testimony, reveal timing, ascents, migration, deadline outcomes, named trials, saved progress, distinct scroll depths and Lord rewards |
| Nine-chapter world route | 182 passed per starting school, 12 schools | Home instructor and doors, interrupted encounters, records, changed sites after reload, four ward confirmations, all three oath markers and the Homecoming notice |
| Story presentation and smoke | 24 and 112 passed | Dialogue and portraits, scene recovery, campaign menus, displayed capital artwork, travel, battles and endings |
| Maps and exteriors | Both suites passed, including 90 exterior checks | Galehaven’s walking grid, 54 doors, 23 original service addresses, four approaches and mainland placement, plus the other settlements and passes |
| Dialogue export | 52 scenes, 503 turns | The [manuscript](dialogue_script.md) matches the playable source. Scenes contain 7–14 turns and the longest line has 148 characters before substitution. |

The campaign readiness, general smoke, combat, AI, card preview, deck, Wrath and pacing suites also passed. The world runner supplies cultivation requirements and controls battle results. It measures progression through the game’s controllers. See the [separate campaign and request checks](#earned-campaign-and-school-requests) for earned progression and combat conditions. Existing saves retain previous Depth 10 clears because they do not identify which creature the player defeated.

For reproduction, follow [chapter verification](chapters.md#verification) and [Galehaven verification](galehaven_layout.md#verification). Run the finale with each of `--blade`, `--spear`, `--sword`, `--fist`, `--palm`, `--finger`, `--fire`, `--water`, `--thunder`, `--wind`, `--earth` and `--wood`. On the normal route, confirm that an uninspected tower keeps the east passage closed. The Great Breach has its own emergency entry rule described in [the final quest](chapters.md#final-quest-and-revelation).

## Connected campaign exteriors

Run the dedicated check from the repository root.

`godot --headless --fixed-fps 60 --path . res://tests/exteriorRunner.tscn`

The runner checks all 1,158 lanes across the 48 settlement and 17 pass maps. It compares the geography in overlapping streamed windows and walks real campaign crossings through a city and two differently oriented passes. The camera must move one tile while the same rendered view and shared TileSet remain active. Review Starcut, Boulder Ford and the Spear–Sword bridge in a window to check the sightlines in both directions.

## Settlement collision and road openings

The map suite checks that the yards behind Starcut’s Residence 10 and Residence 11 can be reached on foot and that both houses retain solid bodies and usable thresholds.

The map suite checks all 192 town-to-mainland road pairs and their 1,056 corresponding lanes, verifies that the atlas pin is free of any travel trigger, and checks both ends of all 17 Border Passes. The road graph includes travel through a town’s internal streets. Campaign smoke checks click-to-walk crossings, a round trip on the outer lane, free same-town returns, and the ordinary costs for arriving at a new settlement.

Campaign smoke checks the nine Rift Gate cards, the lock on unavailable regions, the depth requirements, and the transition through Enter Map. Desktop review checks that the preview images have names below them and that the disabled images retain recognizable terrain under their lock.

The landscape regression verifies the authored terrain at all 96 mainland sites, including the longer routes between towns. It compares every overlapping cliff height in paired streamed windows across the 12 dominions. The corrected river joins, bridge arrivals and all 3,809 original Fire lava cells remain covered. Each pass checks both edges for false transitions away from the marked crossing. The Springmere Frost Bridge cue must meet deep water from a shallow bank.

The full mainland terrain audit found that 25,813 of 42,666 road and bridge cells (60.5%) are within seven grid steps of a tree trunk, cliff, water or lava tile. The original region records measured 22.8%. The audit uses terrain codes, so decorative props are excluded.

Campaign smoke compares the rendered water atlas on both sides of the Spear–Sword river, verifies the continuous bridge planks, and checks the transition from the Wood country road to stone paving at the city.

The map suite verifies all 34 pass landforms and checks the two exits of every pass in the same run. The desktop review rendered 48 settlements, 17 passes and roadside samples from all 12 dominions.

The final Windows readiness run measured a 0.315 ms 95th percentile across 1,200 region-warm chunks, with a 0.533 ms maximum. The longest measured warm three-by-three window took 20.18 ms.

## Early campaign navigation and presentation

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

## Dialogue, narration, and quest guidance

Verified with Godot 4.7.2 on Linux from testing-branch commit `36ad33756806b56d6a9ace2474e90cc78403dfb8` plus this revision. Each suite used an isolated save directory.

| Suite | Result |
|---|---|
| Chapter progression | 502 checks passed |
| Story presentation | 24 checks passed |
| Campaign story smoke | 101 checks passed |
| Full story world, Fire and Sword | 154 checks passed per start, including all three endings |

The world checks confirm named guidance for the opening contact, the remaining physical documents, witness access after reload, Foundation seclusion and boss location, and the four ward confirmations. The generated manuscript contains 52 scenes and 503 turns. The clarity revision covers the mentor’s role, the gate emergency, the causes and effects shown by the quest evidence, and what happens in each ending. The route runners seed cultivation and control combat outcomes. They verify navigation, progression, and presentation through the game’s controllers. Reading comprehension with younger players, a manually played campaign, and reader ratings remain unmeasured.

## Original foundation verification

Verified on **8 December 2026** using **Godot 4.7.2**, with an isolated user-data directory for each integration suite. The implementation starts from testing-branch commit `87e488c9bed834448eb27272b4c3102910862191`.

## Automated results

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

## Narrative and content review

- Nine chapter records and 45 unique main-quest records are present.
- The content contains 52 authored scene arrays and 532 individual speaker turns. Each scene has 8–14 turns; the longest text turn is 133 characters. The [complete manuscript](dialogue_script.md) is exported directly from the runtime content.
- Quest and ending scene references resolve. The explicit non-token portrait IDs resolve to existing artwork; the twelve mentor/instructor pairs retain their stable sprites.
- The first identity confirmation is `c09_revelation`. Early archive, relic, Riftmark, boss-preview and failure text do not disclose the origin. The personal letter is separate from the ordinary Void anchor relic required by the previous chapter's gate.
- The supporting cast and evidence chain persist across chapters. Nhalira is an ally; the repeatable Fangspine opponent is a separate trial guardian.
- Final quest objectives match the runtime order. The ward structures stay anchored while the final bearers withdraw, so the Bind ending retains the wards it requires.
- Legacy completed endings preserve their outcome without being mislabeled as having viewed the rewritten final scenes.

The content count includes the unused `c09_resolution` fallback and additional `ending_breach` manuscript array. The current failure outcome displays its shorter summary. The count is not a claim that all 52 arrays play in one run.

## Reproduction

From the project root:

```sh
godot --headless --editor --path . --import
godot --headless --path . res://tests/testChapters.tscn
godot --headless --fixed-fps 60 --path . res://tests/storyPresentationRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/storySmokeRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --regional
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --finale
godot --headless --fixed-fps 60 --path . res://tests/smokeRunner.tscn
godot --headless --path . --script res://tests/run_tests.gd
godot --headless --path . --script res://tests/testPreview.gd
godot --headless --path . --script res://tests/testMaps.gd
godot --headless --path . --script res://tests/testPacing.gd
godot --headless --path . --script res://tests/testDeck.gd
godot --headless --path . --script res://tests/testWrath.gd
godot --headless --path . --script res://tools/exportDialogue.gd
```

## Corrected map regression

The campaign uses 77 converted records for the mainland and settlement base, with 12 registered painting-backed capital records taking precedence over the original city records. The world mosaic is represented by its 12 region grids, alongside 48 settlements and 17 passes. To regenerate from the supplied standalone pack, run the following from the repository root.

```text
python tools/import_fixed_maps.py assets/Immortal_Fate_Fixed_Maps
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/testMaps.gd
godot --headless --fixed-fps 60 --path . res://tests/storySmokeRunner.tscn
```

The importer checks the source schemas, dimensions, terrain codes, visual index bounds, footprints, portal arrivals, and region-to-world terrain agreement. The map runner checks the five repaired river seams, Fire lava, the pass graph, authored settlement lots, and access to the existing service rooms. The story smoke runner checks in-game walk collision, doorstep returns, directional arrivals, and action costs.

For the painting-backed capitals, install Pillow and NumPy and pass the extracted design atlas directory to the dedicated importer. Reimport in Godot afterward. The checks below cover all 12 art registrations, room accessibility from each of the four roads, NPC spacing, and streamed seam stability. The exterior runner also walks the composed road graph from Starcut through valid gate lanes and verifies every unoccupied road tile is reachable. It exercises the Water Village 3 crossing and click-to-walk on an ordinary capital road. For Galehaven it also checks each unoccupied road cell, all four mainland crossings and a complete round trip through every registered doorway. The graphical walkthrough exercises the rear roof lane and all four gate arches. [Galehaven verification](galehaven_layout.md)

```text
python tools/import_capital_layouts.py path/to/Tianxu_Capital_Redesign
godot --headless --editor --path . --import --quit
godot --headless --path . --script res://tests/testMaps.gd
godot --headless --fixed-fps 60 --path . res://tests/exteriorRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/campaignReadinessRunner.tscn
```

The regional journey exercises all five sites from walking and NPC interactions. It reloads inspected evidence, verifies every dedicated mission and boss identity, and checks that the changed site state survives ascent and a save reload. Battles use controlled outcomes so the route checks can run independently of combat balance.

## Campaign candidate verification

The presentation regression also checks alternating mentor and hero turns. The portraits and name labels keep their sides while the dim tint follows the listener. The story smoke runner checks the dimmed hero during ordinary NPC dialogue.

Godot 4.7.2 on Windows was used for the candidate checks. The story-world runner follows all nine chapters from Fire and Sword with both hero appearances across those runs. It verifies travel and interactions, individual encounter IDs, blocked early entry, ward and evidence checkpoints, and all three endings. It seeds cultivation preparation and uses controlled battle outcomes. The chapter and presentation runners cover the exact Great Breach boundary, the eligible emergency finale and the early-failure outcome.

```sh
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --finale
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --finale --sword
godot --headless --fixed-fps 60 --path . res://tests/campaignReadinessRunner.tscn
```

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

## Practical limits

The automated chapter fixtures establish that story transitions and safeguards work. They resolve some legitimate active battle states directly instead of simulating a full campaign's combat decisions; they do not measure chapter difficulty, resource grind or completion time. The UI tests inspect actual layout/state and sprite resources in headless Godot, rather than substituting for a visual playthrough on every target device.

The new story missions use the existing quest panel, dialogue presentation, card battles and world assets. Separate escort AI, flood puzzles, voice acting and new cinematic maps are outside this implementation. Playtesting should focus on mission pacing, dialogue readability, boss difficulty, and whether each chapter's consequences feel sufficiently visible during exploration.
