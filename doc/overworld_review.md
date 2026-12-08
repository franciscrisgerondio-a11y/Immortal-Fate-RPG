# Tianxu overworld reference review

This review covers original Tianxu map design, asset registration, and release checks. The current implementation and planned systems are in [World building](world_building.md) and [the environment art checklist](environment_sprites.md).

## Reference observations

| Reference | What to study | How Tianxu uses it |
|---|---|---|
| Pokémon HeartGold and SoulSilver | Route 29 uses terrain edges to frame a readable main path. Cherrygrove buildings line up with the street. Ecruteak's pond and landmarks give different parts of town individual shapes and recognizable approaches. [Nintendo brochure](https://www.nintendo.com/eu/media/downloads/migration_1/BROCHURE_POK_GOLD_SILVER_EN.pdf#page=7) · [Cherrygrove map](https://pokenoha.com/en/hgss/places/cherrygrove-city) · [Ecruteak map](https://pokenoha.com/en/hgss/maps/MAP_ECRUTEAK) | Compact intersections lead to sidewalks, yards and water courts. Building steps and warp tiles share an anchor. |
| Pokémon Ilex Forest | Open tracks run through solid obstacles. The player can see branches and points of interest while following the route. [Ilex Forest guide](https://bulbapedia.bulbagarden.net/wiki/Appendix%3AHeartGold_and_SoulSilver_walkthrough/Section_5) | Walkable ground runs between tree trunks. Each dominion has a named side road and supply chest. |
| Zenonia 2 | Settlement services and branching routes give the player places to leave from and return to. Barricades, gates and transitions make the route graph legible. [Screenshot gallery](https://www.gamestar.de/galerien/zenonia_2_the_lost_memories,56133.html) · [Walkthrough](https://gamefaqs.gamespot.com/iphone/990015-zenonia-2-the-lost-memories/faqs/60406) | Pass mouths and district entrances carry named destinations. The atlas shows the fixed pass positions. |
| Zenonia 3 | Towns act as recurring hubs with distinct services and exits. Edge-aligned scenery rules the composition of routes and rooms. [Screenshot gallery](https://www.rpgfan.com/gallery/zenonia-3-the-midgard-story-screenshots/) · [Walkthrough](https://gamefaqs.gamespot.com/iphone/628153-zenonia-3-the-midgard-story/faqs/62287) | The board and tower are usable fixtures. Town roads preserve the side the player approached or left through. Rooms have a clear aisle to the service. |
| Zenonia 4 | Town streets and their building fronts have a single camera projection and a repeatable relationship to doors and terrain. Chapters use named hubs, destinations and passages. [Screenshot gallery](https://www.gamestar.de/galerien/zenonia_4_return_of_the_legend,94835.html) · [Walkthrough](https://playtested.guide/zenonia-4/guides/walkthrough/) | Tianxu's front-facing artwork meets a straight foundation and a sidewalk. Prop insertion points control apparent depth. |
| Zenonia 5 | Ground and background art help distinguish areas. Large set pieces use darker bases, clear paths and visible edges to show where the player can stand. [App Store gallery](https://apps.apple.com/us/app/zenonia-5/id576235401) · [Additional screenshots](https://www.legendra.com/rpg/fiche-galerie-1-type-screen-rpg_id-6018-supports_id-97-so-galeries.html) | Lighting, cropped source art and a contact shadow help identify prop bases. Bridges have a continuous deck and approaches on both banks. |
| Stardew Valley and CrossCode | Pelican Town groups buildings by the streets and services they share. Rookie Harbor gives visible branches and services a reason to revisit them. [Pelican Town layout](https://stardewvalleywiki.com/Pelican_Town) · [Rookie Harbor points of interest](https://crosscode.fandom.com/wiki/Rookie_Harbor) | Training halls, shops, travel services, fishing courts, gardens, work yards and market spaces each occupy defined parts of a settlement. |

Keep locations that are important to progression recognizable from multiple approaches. A school gate, a road sign and a building interior should name or visually identify the same destination. Scene composition and reachable return paths also help side quests feel tied to a place. [Situating Quests](https://users.soe.ucsc.edu/~ejw/papers/smith-situating-quests-icids-2011.pdf)

FireRed and LeafGreen’s Route 1 reads as one continuous walk between settlements, with grass and ledges shaping the sides. Tianxu keeps the paving continuous across each edge opening and uses exposed masonry to identify collision near a building. The Zenonia 4 return-route question shows why each road also carries its destination. [Route 1 walkthrough](https://bulbapedia.bulbagarden.net/wiki/Appendix:FireRed_and_LeafGreen_walkthrough/Section_2) · [Zenonia 4 return-route question](https://gamefaqs.gamespot.com/iphone/654711-zenonia-4-return-of-the-legend/answers/308420-how-can-i-return-to-the-jail-to-kill-leviathan)

Hoenn Routes 104 and 119 use woodland and water crossings to give each stretch of road a recognizable setting. Route 114 and Zenonia’s Canyon District show how a continuous rock mass reads through its top surface, face and banks. Tianxu places grouped terrain near its existing roads and marks exposed cliff faces while preserving the authored shorelines, crossings and routes. [Route 104](https://bulbapedia.bulbagarden.net/wiki/Hoenn_Route_104) · [Route 119](https://bulbapedia.bulbagarden.net/wiki/Hoenn_Route_119) · [Route 114](https://bulbapedia.bulbagarden.net/wiki/Route_114) · [Sunmin Kim’s environment art](https://sunkim.artstation.com/projects/b31bm)

Petalburg uses different routes at its east and west edges. In Verdanturf the east road and north tunnel each lead somewhere different. Zenonia 3’s walkthrough similarly distinguishes field routes by the side of the map they meet. Tianxu follows the same directional relationship by sending each town road to the corresponding mainland approach. [Petalburg City](https://bulbapedia.bulbagarden.net/wiki/Petalburg_City) · [Verdanturf Town](https://bulbapedia.bulbagarden.net/wiki/Verdanturf_Town) · [Zenonia 3 route walkthrough](https://gamefaqs.gamespot.com/iphone/628153-zenonia-3-the-midgard-story/faqs/62287)

## Settlement drone review

The original drone views showed repeated street crosses, long building rows and scattered curbside residents. Current maps use authored offsets and service blocks. Starcut's sect court, Springmere's central quay, and Cinderhold's kiln yard give each city a landmark you can navigate by. Villages group market services, a school yard, housing and a named common around a stepped junction.

The 87 PNGs under `assets/maps/` record the replacement pixel pack before the wall, mainland approach and rock relief updates. The set includes a mainland overview, 12 dominion regions, six legacy playtest maps, 48 settlements, 17 Border Passes and depth one of Hollow Maw zones 1, 4 and 8. Individual maps use 16 pixels per tile. The mainland overview uses two and the regional images use three. Godot excludes this reference folder from runtime asset imports. [Preview manifest](../assets/maps/manifest.json)

The town-mapping reference groups buildings by their reason for being there. Ecruteak uses separate landmarks to orient the player, and the Zenonia town art shows how a district's terrain and façades identify its function. Tianxu uses these principles with its own layouts and assets. [RPG Maker town mapping](https://www.rpgmakerweb.com/blog/mapping-towns) · [Ecruteak landmarks](https://bulbapedia.bulbagarden.net/wiki/Ecruteak) · [Zenonia 2 town gallery](https://www.mobygames.com/game/52768/zenonia-2-the-lost-memories/screenshots/android/) · [Sunmin Kim’s Zenonia 4 and 5 environments](https://sunkim.artstation.com/projects/b31bm)

## Static art audit

The current placement table gives 42 base prop and object sprites individual crops, ground contacts, widths and shadows. The earlier audit found neighboring artwork in the paifang and stall sheets and tightened the crops for trees, towers, signs, wells and item sprites. Faces, roofs and canopies may extend above a tile. Actors and props sort at their ground contact. [Placement table](../data/overworldArt.gd) · [Godot Y sorting](https://docs.godotengine.org/en/stable/classes/class_canvasitem.html#class-canvasitem-property-y-sort-enabled) · [Tiled object origins](https://doc.mapeditor.org/en/stable/manual/objects/)

The current pack replaces the static props and character sheets and uses the shared atlas alongside 21 biome atlases. The renderer selects 32 px cells and scales them to the 16 px movement grid. Facing and idle-loop metadata live in the [asset manifest](../assets/assetManifest.json). The table below records the shared atlas order. [Atlas](../assets/tilesets/tileset_tianxu.png) · [Godot TileSets](https://docs.godotengine.org/en/stable/tutorials/2d/using_tilesets.html)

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
- Follow the directory to the market or school. Click the front of a building to approach its center step, then exit to the same sidewalk. Walk around the lot and confirm the masonry edge matches the building collision. The map suite checks that all four roads connect to the town's destinations and verifies NPC spacing across all 48 settlements.
- Check one capital and one village for distinct school, market, housing and training districts. Talk to a guard on the road shoulder and the host inside a restaurant. Watch for props covering doorsteps or NPCs standing in the center of the street.
- Follow the pavement through a settlement edge, turn around and reenter. Check the matching side on return. Continue through a Border Pass and check the named road exit and arrival cost.
- In a home capital, read the building labels, select the Inn in the Town Directory, and follow the pin to its entrance. After the instructor's briefing, enter the Relief Shelter through the Inn's rear door and walk back through it to check the return point. Follow the quest marker from the Inn to Deng and later from the recovered order to Ruan.
- Cross Mistcross's bridge in both directions. Read its sign from the bank. Walk beside the pond to check that the shallow edge and bridge remain distinguishable.
- Look north of Starcut for the grove, west of Cinderhold for the stepped ridge, and north of Springmere for the pond. Walk across a stream-window boundary and confirm that the rock edges and tree positions match on return.
- Follow the side road to Starwatch Cairn, read the marker and open the chest. Leaving the stream window and returning should retain the opened chest.
- Open the atlas with M. Select a dominion and confirm that the gold location ring stays on your position and the place list changes without moving the character.
