# The Twelve Lanterns of Tianxu

Current game plan for the testing branch. Tianxu is a single-player xianxia RPG with a tile-based overworld, turn-based card duels, and cultivation progression. The AI implementation is the project's focus. The campaign puts the agents into gameplay, and the Arena lets players observe and compare them directly.

## Design sources

- The [original corrected notes](original_design_notes.md) preserve the combat formulas, 144-card catalog, AI design, and original verification targets.
- [Story](story.md), [mechanics](mechanics.md), and [world building](world_building.md) describe Tianxu’s campaign and overworld requirements. This plan describes the current implementation and remaining work.
- The [Tale of Immortal reference](tale_of_immortal_reference.md) supplies genre context. Its ten realms, skill IDs, controls, and locations belong to that game.
- The [decision history](DECISIONS.md) records earlier prototypes and subsequent changes.

## Current game modes

| Mode | What it provides |
|---|---|
| New Story | Starts in the selected school’s capital. Choose a name, school, build, hero appearance, and optional world seed. |
| Continue | Loads the existing save slot. Campaign saves retain the world seed, location, cultivation, cards, and quest progress. |
| AI Arena | Offers a tutorial, human and AI matches, starter deck editing, spectator play, match comparisons, battle history, and same-seed rematches. |
| Boss Duels | Replays saved campaign victories against Tribulation Echoes and Depth Lords. Completed endings unlock their final bosses immediately. Trial opens the entire roster and supplies a realm-matched starter deck. Exhibition battles grant no campaign rewards or progression. |
| Playtest | Opens the legacy Hamlet prototype with selectable realm previews. |

## Overworld and interaction

- The seeded mainland measures 1,280 × 960 tiles across 12 fixed dominions. It connects 12 capitals at 64 × 64, 36 villages at 32 × 32, and 17 separate Border Passes at 20 × 40. Terrain is streamed in 32 × 32 chunks. Settlements have enterable interiors.
- Move with WASD or arrows and hold Shift to run. Left-click an NPC or object to approach and interact. Manual movement or right-click cancels the approach. The NPC interaction menu offers Talk, Attack where available, and Nevermind.
- Walking and building doors cost no action slots. Entering a Border Pass costs one slot and entering a different settlement costs another. Days have three action slots.
- The Hollow Maw uses separate depth maps reached through settlement Rift Gates. Gate menus offer exploration and Quick Hunts. Zone access follows cultivation, depths unlock through clears, and the ninth zone is reserved for the final act.
- The 16 × 16 overworld tiles render at 480 × 270 inside the 1920 × 1080 interface. The default window is 1440 × 810. The Tianxu atlas supplies dominion ground, paths, forest, water, cliffs, bridge decks, and interior floors.
- New Story uses the saved hero appearance for walking, dialogue, and battles. Generated residents use the townsfolk roster, while service NPCs and named characters use matching art where available. Su Lanqing appears as the Azure Innkeeper in the legacy playtest.

## Cultivation, quests, and story

- The campaign has nine standard realms, each with Early, Mid, and Late stages. Meditation and combat earn XP. Breakthrough chains, materials, and Tribulation Echoes gate realm advancement.
- The right-side overworld tracker shows the main objective and up to two active side quests. Q opens the quest log. Main quests cover breakthroughs and the Harvest. School Hall Instructors offer card unlock quests.
- Village Task Givers start dispatch quests. Deliver each dispatch to the capital Notice Board in the same dominion to earn 15 spirit stones once. Acceptance and turn-in are free. Standard travel costs apply.
- The Harvest Clock drives the campaign deadline. The final paths are Bind, Obey, and Defy. The campaign includes the Harvested outcome and Sovereign free roam.
- On Harvest Day, the Half-Step player must choose a path if one is still pending. Losing the final duel on the deadline ends the run. Loading the last save from an ending restores its world seed and location.

## Combat and AI

- Duels use the twelve-school card system, with Qi, Shield, cooldowns, deck construction, and school effects. Implementation choices for card effects and tuning are recorded in [DECISIONS.md](DECISIONS.md).
- Heaven’s Wrath starts in round 12 and applies true damage at each fighter’s own turn start. Round 20 is the backstop.
- Minimax samples hidden hands and searches the current turn, a reply, and a follow-up within its budget. Random is an Arena comparison baseline. Both agents use the same End Turn recovery as the player.
- Battles use location-specific backgrounds, layered card artwork, and 28 status icons with live counts and hover descriptions. Basic Strike and End Turn flank the card fan. The hand lowers during skill animations and enemy turns, with click-to-inspect during the enemy turn.
- Story, Arena, Boss Duels, and legacy encounters use fighter sprites and event-driven combat effects. All 144 school arts use their own effect sheets. Basic Strike and Qi Shield have separate effects.
- Campaign battles use configured enemies and genomes derived from the Genetic Algorithm. Offline evolution exists in code. A pretrained hall of fame and full balance validation remain open.

## Remaining work and verification

The [game logic audit](game_logic_audit.md) records findings from this branch, with proposed fixes, a review of all 96 school quests, and acceptance checks for each system.

- Expand the [overworld sprite coverage](environment_sprites.md) with terrain transitions, more prop states, and weather art. Add battle audio.
- Complete detailed NPC schedules, beast behavior and spawn tiers, seasonal event presentation, and bespoke encounters where the campaign uses representative battles.
- Use side-swapped AI matches and the original verification checklist to measure search performance, pacing, and school balance before final tuning.

From the project root, import the assets and run the four regression suites.

```powershell
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/run_tests.gd
godot --headless --path . --script res://tests/testMaps.gd
godot --headless --fixed-fps 60 --path . res://tests/smokeRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/storySmokeRunner.tscn
```

In New Story, choose each appearance and check both horizontal directions and the dialogue portrait. Enter a school building, cross a pass, and explore a Maw depth to check that art lines up with doors, terrain and beast positions. In the Arena tutorial, play Qi Shield and Twin Gleam to see a self-effect and two damage reactions. Open Boss Duels to check that the Echo and Maw bosses use their own fighter art.

### Combat animation showcase

The separate Godot 4.7.2 animation package previews 144 skills across 514 fighters. Tianxu uses its effect sheets from `assets/fx/school_arts`.

To run the standalone showcase, extract the animation package separately and open its `project.godot`. Press F5, select an attacker, skill, and defender, then choose **Play Skill Sequence**. Its bundled `README_GODOT_4.7.2.md` describes the preview controls and original sprite library.
