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
| New Story | Starts in the selected school’s capital on the fixed campaign map. Choose a name, school, build, hero appearance, and optional encounter seed. |
| Continue | Loads the existing save slot. Campaign saves retain the encounter seed, location, cultivation, cards, and quest progress. |
| AI Arena | Offers a tutorial, human and AI matches, starter deck editing, spectator play, match comparisons, battle history, and same-seed rematches. |
| Boss Duels | Replays saved campaign victories against Tribulation Echoes and Depth Lords. Completed endings unlock their final bosses immediately. Trial opens the entire roster and supplies a realm-matched starter deck. Exhibition battles grant no campaign rewards or progression. |
| Playtest | Opens the legacy Hamlet prototype with selectable realm previews. |

## Overworld and interaction

- The mainland measures 1,280 × 960 tiles across 12 fixed dominions. It connects 12 capitals at 64 × 64, 36 villages at 32 × 32, and 17 separate Border Passes at 20 × 40. Terrain is streamed in 32 × 32 chunks. Each dominion has placed landscape features and the routes connect the same places in every story.
- Press M to survey the mainland. The map marks your position and each settlement and pass. Selecting a dominion shows all four settlements and their visited state. Using a Lantern Tower adds travel for eligible visited capitals after the Realm 4 unlock.
- The signed 64-bit encounter seed is saved as text. Continuing from a blocked mainland tile places the player on the road outside their last settlement. Blocked local positions recover to the map's arrival or starting tile.
- Move with WASD or arrows and hold Shift to run. Left-click an NPC or object to approach and interact. Manual movement or right-click cancels the approach. The NPC interaction menu offers Talk, Attack where available, and Nevermind.
- Walk into a building’s painted threshold, click the door to approach, or use Interact while facing the door. The doorstep prompt names the building, and exiting returns to that spot. Walking and building doors cost no action slots. Entering a Border Pass costs one slot and entering a different settlement costs another. Days have three action slots.
- North, east, south and west settlement gates correspond to the matching approach tiles outside the mainland portal. Signs name the gates and destinations. Each dominion has a signed roadside landmark and a one-time supply chest.
- Route and Border Pass duel victories show the result over the tile where the battle started. Dismiss the result to resume walking. Defeat returns the player to the last settlement before showing the result.
- The Hollow Maw uses separate depth maps reached through settlement Rift Gates. Gate menus offer exploration and Quick Hunts. Zone access follows cultivation, depths unlock through clears, and the ninth zone is reserved for the final act.
- The 16 × 16 overworld tiles render at 480 × 270 inside the 1920 × 1080 interface. The default window is 1440 × 810. The Tianxu atlas supplies dominion ground, paths, forest, water, cliffs, bridge decks, and interior floors.
- Fixed settlement districts group services, gardens and work yards beside narrower streets. Canal bridges connect two banks. Front-facing façades join the street through straight stone foundations, and interior furnishings leave a clear aisle to the service. The mainland uses grid-aligned shores and cliffs, and forest floors are walkable between visible trunks. FastNoiseLite shapes and shades the Hollow Maw depth maps from a single layout seed. [Reference review and asset audit](overworld_review.md)
- New Story uses the saved hero appearance for walking, dialogue, and battles. Generated residents use the townsfolk roster, while service NPCs and named characters use matching art where available. Su Lanqing appears as the Azure Innkeeper in the legacy playtest.
- NPC interaction shows the portrait beside Talk, Attack, and Nevermind. Characters turn toward each other on the map and hold their idle poses. The dialogue box spans the full width at the bottom, with character portraits resting on its top border and the speaker named inside. Angled portraits face inward.

## Cultivation, quests, and story

- The campaign has nine standard realms, each with Early, Mid, and Late stages. Meditation and combat earn XP. Breakthrough chains, materials, and Tribulation Echoes gate realm advancement.
- The right-side overworld tracker shows the main objective and up to two active side quests. Q opens the quest log. Main quests cover breakthroughs and the Harvest. School Hall Instructors offer card unlock quests.
- Village Task Givers start dispatch quests. Interact with the capital Notice Board in the same dominion to deliver each dispatch for 15 spirit stones once. Acceptance and turn-in are free. Standard travel costs apply.
- The Harvest Clock drives the campaign deadline. The final paths are Bind, Obey, and Defy. The campaign includes the Harvested outcome and Sovereign free roam.
- On Harvest Day, the Half-Step player must choose a path if one is still pending. Losing the final duel on the deadline ends the run. Loading the last save from an ending restores its encounter seed and location.

## Combat and AI

- Duels use the twelve-school card system, with Qi, Shield, cooldowns, deck construction, and school effects. Implementation choices for card effects and tuning are recorded in [DECISIONS.md](DECISIONS.md).
- Heaven’s Wrath starts in round 12 and applies true damage at each fighter’s own turn start. Round 20 is the backstop.
- Minimax samples hidden hands and searches the current turn, a reply, and a follow-up within its budget. Random is an Arena comparison baseline. Both agents use the same End Turn recovery as the player.
- Battles use location-specific backgrounds, layered card artwork, and 28 status icons with live counts and hover descriptions. Basic Strike and End Turn flank the card fan. The hand lowers during skill animations and enemy turns, with click-to-inspect during the enemy turn.
- Story, Arena, Boss Duels, and legacy encounters place fighters on the painted foreground beside the card fan. Narrow platforms pull fighters inward. Contact shadows and skill effects follow the fighters when the scene or window changes. All 144 school arts use their own effect sheets. Basic Strike and Qi Shield have separate effects.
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

Check a rope bridge, an open courtyard, and a narrow ice arena. The feet and contact shadows should stay on the painted platform while the hand lowers and rises. Story smoke checks the foreground anchors for these types of scenes and for the fallback backdrop.

The map runner checks a walkable path from each settlement center to its four gates, building doorsteps and interactive fixtures. Story smoke verifies all 45 static crop profiles, the frontal gate's open center, sign interaction, the local gate round trip, and selecting a dominion on the atlas. The [overworld walkthrough checks](overworld_review.md#walkthrough-checks) cover placement and readability in the renderer.

Open the interaction menu and choose Talk. Verify that the dialogue box reaches both side edges and the bottom, and that portraits sit directly on its top border and face inward. Approach an NPC from different sides. Confirm both map sprites turn toward each other and hold a steady size. Check the male hero portrait for stray pixels above his hair.

Start two stories with different encounter seeds and compare Starcut and its surrounding routes. Cross a chunk boundary and back to check that the terrain aligns. Walk through a grove and verify that the trunks block movement while the floor and canopy overhangs are passable. Check that the clinic base sits on the paving, click its door, and verify that leaving returns to the same doorstep. The map regression checks the road network across all 48 settlements and 17 passes.

With the hand raised, check each fighter's feet against the top of the cards and their center against the action button below. Inspect the hand during the enemy turn and check that the fighters stay in place as the cards rise and lower.

Win a duel against a Traveling Disciple to verify that the result displays XP and Spirit Stones over the same route tile. Dismiss it and take another step. Lose a Border Pass duel to verify that the result appears at the last settlement's arrival tile.

### Combat animation showcase

The separate Godot 4.7.2 animation package previews 144 skills across 514 fighters. Tianxu uses its effect sheets from `assets/fx/school_arts`.

To run the standalone showcase, extract the animation package separately and open its `project.godot`. Press F5, select an attacker, skill, and defender, then choose **Play Skill Sequence**. Its bundled `README_GODOT_4.7.2.md` describes the preview controls and original sprite library.
