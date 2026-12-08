# The Ninth Oath: verification record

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

The campaign uses 77 converted records. The world mosaic is represented by its 12 region grids, alongside 48 settlements and 17 passes. To regenerate from the supplied standalone pack, run the following from the repository root.

```text
python tools/import_fixed_maps.py assets/Immortal_Fate_Fixed_Maps
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/testMaps.gd
godot --headless --fixed-fps 60 --path . res://tests/storySmokeRunner.tscn
```

The importer checks the source schemas, dimensions, terrain codes, visual index bounds, footprints, portal arrivals, and region-to-world terrain agreement. The map runner checks the five repaired river seams, Fire lava, the pass graph, authored settlement lots, and access to the existing service rooms. The story smoke runner checks in-game walk collision, doorstep returns, directional arrivals, and action costs.

The regional journey exercises all five sites from walking and NPC interactions. It reloads inspected evidence, verifies every dedicated mission and boss identity, and checks that the changed site state survives ascent and a save reload. Battles use controlled outcomes so the route checks can run independently of combat balance.

Use a separate operating-system user-data directory for these runners because the integration suites intentionally create and overwrite save fixtures. The verified Linux runs set `XDG_DATA_HOME` to a distinct temporary directory per suite.

When fixtures invoke the final battle callback directly, they set the defeated fighter’s HP to zero, record the winner and mark the battle complete so the campaign’s result guard accepts the callback.

## Practical limits

The automated chapter fixtures establish that story transitions and safeguards work. They resolve some legitimate active battle states directly instead of simulating a full campaign's combat decisions; they do not measure chapter difficulty, resource grind or completion time. The UI tests inspect actual layout/state and sprite resources in headless Godot, rather than substituting for a visual playthrough on every target device.

The new story missions use the existing quest panel, dialogue presentation, card battles and world assets. Separate escort AI, flood puzzles, voice acting and new cinematic maps are outside this implementation. Playtesting should focus on mission pacing, dialogue readability, boss difficulty, and whether each chapter's consequences feel sufficiently visible during exploration.
