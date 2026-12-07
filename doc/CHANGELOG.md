# Project changelog

Record player-facing changes and significant implementation updates here, newest first.

## Unreleased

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
