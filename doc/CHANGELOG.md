# Project changelog

Record player-facing changes and significant implementation updates here, newest first.

## Unreleased

- Integrated all 144 replacement school card illustrations, including Crescent Cut, with the realm frames and live card rules. Removed duplicate full-card renders, separate frameless icons, copied backdrops, and the old raster card frames and back.
- Added Qi Shield’s dedicated illustration and deck icon. Its battle card uses the Spirit frame and live card rules.
- Gave the second fighter opening Shield equal to 10% of max HP while retaining the first-turn +1 Qi. Added Arena two-game sets with alternating openers and a seeded balance report by school and realm.
- Isolated AI search from the live hidden draw order and battle RNG. Both policies replan from the actual hand when a mid-turn draw resolves.
- Grounded duel sprites on the painted foreground across the 100 battle backgrounds. Added contact shadows and moved fighters inward on narrow platforms and the rope bridge.
- Reworked paths and settlement districts across all 12 capitals and 36 villages. Added connected canal bridges, public gardens, markets and work yards, furnished interiors, and moved residents to the street edges. The notice board and Lantern Tower interact directly from the map.
- Calibrated crop, scale and ground contact for 45 static overworld assets. Replaced the angled village gate with a front-facing open arch with level stone feet. Removed neighboring sprite fragments from prop crops, added contact shadows, and aligned actor depth sorting with fixture bases.
- Added directional town arrivals, readable road and gate signs, and a signed landmark with a supply chest in each dominion. The travel atlas shows the player's location, 48 settlements, and 17 Border Passes.
- Framed capital approaches and roadside landmarks with fixed planting and terrain beds. Softened grass, water and paving tints and gave mainland lava its own atlas cell.
- Replaced angled settlement façades with front-facing clinic, inn, hall, and house sprites. Their foundations join the street paving and the centered steps line up with the entrance tiles.
- Replaced curved mainland terrain and pass edges with tile-aligned rectangles and stepped corners. Forest floors are walkable between visible tree trunks, and canopies extend over nearby tiles.
- Made campaign maps fixed across encounter seeds. The mainland uses placed landscape features, settlements use fixed lots, lawns and connected streets, and Maw depth layouts replay from a single layout seed.
- Aligned each building warp with its painted door or stairs. Clicking the door approaches from the front, and exiting returns to the connected sidewalk. Existing saves recover to an arrival tile if a layout change blocks their saved position.
- Turned map characters toward each other for dialogue and pointed angled portraits inward. Kept field idle poses on one frame and skipped the small reference sprite in the male hero's upward walk to stop size flicker.
- Stretched dialogue across the full bottom edge and docked the character sprites directly on the upper border.
- Varied ground, water, and paving art by seed and tile position. Ground and water now show three FastNoiseLite elevation shades. Shallow water uses a continuous water tile and wider paths use solid paving.
- Grouped NPC portraits with their interaction buttons and aligned the dialogue portraits above the text box. Names appear below each portrait. The male hero preview skips the stray pixels at the top of its source sheet.
- Enlarged battle fighters and centered them above Basic Strike and End Turn, with their feet level with the raised card fan. Skill effects travel between the new fighter positions.
- Show the result of route and Border Pass duels over the walking map. Victory keeps the player on the battle's starting tile and shows XP and Spirit Stones earned. Defeat shows the result at the last settlement after recovery.
- Added a shared terrain generator using Godot's built-in FastNoiseLite, world-coordinate sampling, and layer seeds derived from the complete 64-bit world seed. Directional ledge metadata preserves south-facing ledges in legacy maps.
- Wired Fire into the mainland noise generator. Settlement anchors are fixed across seeds. Fire reserves settlement footprints before adding terrain and uses weighted A* for trails and pass roads. Fire's lava is blocked, with shallow springs and ash ground around it. Blocked mainland save positions recover to the last settlement's road.
- Replaced the removed Sword Jian resources with the Tianxu atlas, school buildings, settlement fixtures, Rift Gates, and pickups. Terrain reflects each dominion, and bridges and interior floors have their own tiles. The campaign and Azure Hamlet still use the same 16 × 16 movement grid.
- Added male and female hero appearances to New Story and used the saved choice for overworld movement, dialogue, and duels. Town services, Pillars, Maw beasts, and bosses use the replacement sprite sheets and portraits.
- Added fighter poses and 144 school-art effects to the main game's duels, with travel, hit, guard, and defeat visuals driven by battle events. Both fighters fit above the card hand. The dialogue panel, inventory frame, and battle action buttons use the new UI art.
- Fixed ending recovery to rebuild the campaign from the saved world seed and location. Harvest Day now opens the required path choice, and losing a final duel on the deadline ends the run.
- Refreshed dispatch progress when dialogue closes, enabled Thunder's Judgment Echo challenge, and counted evaded Basic Strikes for quests that forbid the action.
- Restored cave miasma and limited Maw beast placements to terrain reachable from the Rift Anchor. Earth now loses 25% of its Shield at turn start, and advanced Sword arts can spend stacks from starter cards.
- Limited breakthrough deck autofill to cards the player owns.

- Added a game logic audit covering overworld generation, quests, cultivation, story, combat, saves, interface, and AI. The report includes reproduced failures, proposed fixes, and acceptance checks for all 96 school card quests. Updated the current mode description to reflect the fixed player appearance in New Story.

- Integrated the higher-resolution Sword Jian terrain atlas and character sheets while preserving the overworld movement grid. The Azure Cloud variants appear in the Azure Hamlet playtest, and Su Lanqing's sprite and portrait are used for the Azure Innkeeper.
- Removed the floating Play label from battle cards and centered the Qi, cooldown, and realm values in their frame medallions. Mulligan keeps its Swap and Selected labels.
- Added descriptions to status tooltips. The hand slides down and straightens during skill animations and enemy turns. During enemy turns, clicking a card raises the hand for inspection and clicking it again lowers the hand.
- Added 28 combat status icons with live stack counts and tooltips for both fighters.
- Enlarged skill illustrations within battle cards by 18%.
- Battles now use backgrounds matched to their map, dominion, Hollow Maw zone, altar, or arena.
- Battle cards combine skill illustrations, scene backgrounds, and realm frames with live card stats. The battle hand fans out, and hovering or focusing a card brings it forward. The deck menu shows skill icons.
- Enlarged battle cards and placed Basic Strike and End Turn on either side of the hand. End Turn now grants 2 Qi and draws a card, subject to the usual caps and Clear Spirit bonus.
- Tempest Cage now requires five wins in four rounds or fewer, since battle Meditate was removed.
- Added regression checks for End Turn recovery, the card catalog, biome backdrops, status icons, and hand interaction during enemy turns.
- Added repository instructions for keeping the changelog and affected Markdown files current. Ignored Godot's generated translations from the battle backdrop catalog CSV.

## 2026-12-06 · Tianxu overworld art and interactions

- Replaced placeholder terrain in the overworld with the Sword Jian tileset. Terrain edges connect across neighboring tiles, and Maw maps use a separate miasma layer.
- Added animated player and Sword disciple sprites, character portraits, and settlement props such as sect halls, herb stalls, shrines, bridges, and Rift Gates.
- Updated settlement layouts to account for building footprints and prop placement. The camera zooms in on the pixel art, and characters and props render in depth order.
- Added contextual interaction prompts and expanded click targets for buildings and Rift Gate arches. Updated the location HUD, dialogue, quest tracker, and title screen styling.
- Updated the story smoke test to cover walking to a Rift Gate before its interaction panel opens.

## Earlier milestones

- `cb65a99` Added campaign boss rematches and unlocked boss trials.
- `bd9d19c` Expanded the Tianxu campaign, battle interface, and AI playtesting.
- `bac105e` Introduced the playable cultivation RPG preview.
