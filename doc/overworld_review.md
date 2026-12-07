# Tianxu overworld reference review

This review covers original Tianxu map design, asset registration, and release checks. The current implementation and planned systems are in [World building](world_building.md) and [the environment art checklist](environment_sprites.md).

## Reference observations

| Reference | What to study | How Tianxu uses it |
|---|---|---|
| Pokémon HeartGold and SoulSilver | Route 29 uses terrain edges to frame a readable main path. Cherrygrove buildings line up with the street. Ecruteak's pond and landmarks give different parts of town individual shapes and recognizable approaches. [Nintendo brochure](https://www.nintendo.com/eu/media/downloads/migration_1/BROCHURE_POK_GOLD_SILVER_EN.pdf#page=7) · [Cherrygrove map](https://pokenoha.com/en/hgss/places/cherrygrove-city) · [Ecruteak map](https://pokenoha.com/en/hgss/maps/MAP_ECRUTEAK) | Compact intersections lead to sidewalks, yards and water courts. Building steps and warp tiles share an anchor. |
| Pokémon Ilex Forest | Open tracks run through solid obstacles. The player can see branches and points of interest while following the route. [Ilex Forest guide](https://bulbapedia.bulbagarden.net/wiki/Appendix%3AHeartGold_and_SoulSilver_walkthrough/Section_5) | Walkable ground runs between tree trunks. Each dominion has a named side road and supply chest. |
| Zenonia 2 | Settlement services and branching routes give the player places to leave from and return to. Barricades, gates and transitions make the route graph legible. [Screenshot gallery](https://www.gamestar.de/galerien/zenonia_2_the_lost_memories,56133.html) · [Walkthrough](https://gamefaqs.gamespot.com/iphone/990015-zenonia-2-the-lost-memories/faqs/60406) | Pass mouths and district entrances carry named destinations. The atlas shows the fixed pass positions. |
| Zenonia 3 | Towns act as recurring hubs with distinct services and exits. Edge-aligned scenery rules the composition of routes and rooms. [Screenshot gallery](https://www.rpgfan.com/gallery/zenonia-3-the-midgard-story-screenshots/) · [Walkthrough](https://gamefaqs.gamespot.com/iphone/628153-zenonia-3-the-midgard-story/faqs/62287) | The board and tower are usable fixtures. Town gates preserve the side the player approached or left through. Rooms have a clear aisle to the service. |
| Zenonia 4 | Town streets and their building fronts have a single camera projection and a repeatable relationship to doors and terrain. Chapters use named hubs, destinations and passages. [Screenshot gallery](https://www.gamestar.de/galerien/zenonia_4_return_of_the_legend,94835.html) · [Walkthrough](https://playtested.guide/zenonia-4/guides/walkthrough/) | Tianxu's front-facing artwork meets a straight foundation and a sidewalk. Prop insertion points control apparent depth. |
| Zenonia 5 | Ground and background art help distinguish areas. Large set pieces use darker bases, clear paths and visible edges to show where the player can stand. [App Store gallery](https://apps.apple.com/us/app/zenonia-5/id576235401) · [Additional screenshots](https://www.legendra.com/rpg/fiche-galerie-1-type-screen-rpg_id-6018-supports_id-97-so-galeries.html) | Lighting, cropped source art and a contact shadow help identify prop bases. Bridges have a continuous deck and approaches on both banks. |
| Stardew Valley and CrossCode | Pelican Town groups buildings by the streets and services they share. Rookie Harbor gives visible branches and services a reason to revisit them. [Pelican Town layout](https://stardewvalleywiki.com/Pelican_Town) · [Rookie Harbor points of interest](https://crosscode.fandom.com/wiki/Rookie_Harbor) | Training halls, shops, travel services, fishing courts, gardens, work yards and market spaces each occupy defined parts of a settlement. |

Keep locations that are important to progression recognizable from multiple approaches. A school gate, a road sign and a building interior should name or visually identify the same destination. Scene composition and reachable return paths also help side quests feel tied to a place. [Situating Quests](https://users.soe.ucsc.edu/~ejw/papers/smith-situating-quests-icids-2011.pdf)

## Static art audit

All 39 prop and 6 object PNGs have individual runtime crop, ground contact, width and shadow settings. Source images are preserved. The original paifang and stall files contained neighboring objects. Several trees, towers, signs, wells and item sprites also needed tighter source crops. Faces, roofs and canopies may extend above a tile. Actors and props sort at their ground contact. [Placement table](../data/overworldArt.gd) · [Godot Y sorting](https://docs.godotengine.org/en/stable/classes/class_canvasitem.html#class-canvasitem-property-y-sort-enabled) · [Tiled object origins](https://doc.mapeditor.org/en/stable/manual/objects/)

The 48 loose terrain PNGs pixel-match the 48 cells of the shared atlas. The asset audit also checked the listed frame dimensions and counts of 121 hero, townsfolk, NPC and creature idle and directional walk files against their PNGs. Character preview crops and playable frame selection remain in the [asset manifest](../assets/assetManifest.json). The atlas layout below follows source order left to right. [Atlas](../assets/tilesets/tileset_tianxu.png) · [Godot TileSets](https://docs.godotengine.org/en/stable/tutorials/2d/using_tilesets.html)

| Row | Cells 0–7 |
|---|---|
| 0 | Blade ground A, Blade ground B, Spear grass, Spear flowers, Sword marble, Sword frost moss, Fist sandstone, Fist scorched |
| 1 | Palm bamboo loam, Palm jade stones, Finger inkstone, Finger amethyst, Fire basalt, Fire magma, Earth stone, Earth sand |
| 2 | Water deep, Water shallow, Water lily pads, Water pebbles, Thunder slate, Thunder charged, Wind meadow, Wind limestone |
| 3 | Wood moss, Wood roots, Wood ferns, Abyss void stone, Town cobble, Town plank, Wood bridge, Temple carpet |
| 4 | Thunder cliff, Earth cliff, Fire cliff, Abyss cliff, Horizontal dirt path, Vertical dirt path, Stone crossing, Grass shore |
| 5 | Grey wall, Red temple wall, Slate roof, Gold roof, Farm soil, Rice paddy, Bamboo ground, Ash wasteland |

## Walkthrough checks

- Start at Starcut. Read the directory, inspect the Rift Gate and fountain, and use the notice board. Check that fixtures rest on their plinth or ground and can be activated at their feet.
- Reach the Clinic from the east and west along the frontage. Enter at the center step and exit to the same sidewalk.
- Walk through a settlement gate, turn around and reenter. The arrival should match the gate used. Continue through a Border Pass and check the destination sign and arrival cost.
- Cross Mistcross's bridge in both directions. Read its sign from the bank. Walk beside the pond to check that the shallow edge and bridge remain distinguishable.
- Follow the side road to Starwatch Cairn, read the marker and open the chest. Leaving the stream window and returning should retain the opened chest.
- Open the atlas with M. Select a dominion and confirm that the gold location ring stays on your position and the place list changes without moving the character.
