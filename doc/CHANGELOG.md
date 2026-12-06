# Project changelog

Record player-facing changes and significant implementation updates here, newest first.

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
