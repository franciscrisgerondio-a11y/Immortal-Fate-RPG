# Tianxu environment sprite checklist

The environment needs **21 biome tilesets** across 12 mainland dominions and 9 Hollow Maw zones. It also needs shared sheets for buildings, interiors, interactive objects, and weather effects. The base tile is **16 × 16 px**. Trees, towers, gates, and other large objects can span multiple tiles.

The [Tianxu atlas](../assets/tilesets/tileset_tianxu.png) provides ground for all 12 mainland dominions and shared Hollow Maw terrain. It also provides paths, cliffs, wood bridge decks, floors and walls. The renderer draws 32 × 32 px atlas cells on the 16 × 16 gameplay grid and tints miasma on a separate layer.

Use seamless base cells for continuous lawns, paved streets and water. Garden beds and regional ground variants use deliberate patches. Hollow Maw ground and water still use three brightness variants. Shallow water uses a full water cell. Dedicated shore edges and corners remain on the asset checklist.

The [asset manifest](../assets/assetManifest.json) records texture paths, frame dimensions and frame counts. Hero movement uses 300 × 300 px source frames and mirrors side art in the opposite direction. Humans, beasts, and bosses use their own field and battle art where available. Y-sorted buildings and fixtures sit on their existing interaction tiles. The separate battle backdrop pack supplies the scenery behind fighters.

All 144 school cards and the universal Qi Shield use clean illustrations from `assets/card_assets/unified_card_art/`. Each manifest entry gives the illustration path, deck icon, realm frame, and optional fallback battle backdrop. Battle cards compose the illustration and SVG frame with the live name, rules, Qi, cooldown, and required realm. Deck lists use `icons_transparent/`. Qi Shield’s illustration and icon live in the `00_universal/` subfolders and are linked to `universal_qi_shield` in the manifest. [Card art manifest](../assets/card_assets/cards_144_manifest.json)

For a card art replacement, update the image at its `illustrationPath`, update its transparent icon if the deck icon changes, and run the card art smoke check. The project needs only the clean illustration, the transparent icon, and the shared SVG frame. The renderer composes the full face in game.

Combat placement uses the visible bounds of the standing frame to size each fighter and align their feet. The battle backdrop's ground line and side insets are measured in normalized source-image coordinates. A shared placement covers open floors. Scene overrides keep feet on solid ground around bridges, cliffs and raised platforms. Contact shadows sit beneath the standing frame. Keep poses registered consistently within each combat sheet so attacks and reactions start from the same stance. [Battle backdrop placement](../data/battleBackdrops.gd)

Portrait previews can use an optional `previewRegion` in the asset manifest, expressed as x, y, width and height in source pixels. The male hero's neutral portrait uses this crop to exclude the stray strip above the character.

Dialogue places the visible bottom of each portrait against the top of the full-width panel. The panel artwork is drawn from its visible bounds so its transparent source margins do not leave gaps at the viewport edges.

The dialogue portraits mirror inward based on the source artwork. Field idles use the first standing frame of each directional strip. Sheets that contain reference poses among animation frames can list the zero-based `playbackFrames` to include. The male hero's upward walk skips the small reference frame.

## Shared terrain

| Sheet | Sprites needed |
|---|---|
| Ground | Base and alternate ground textures, bare patches, cracks, pebbles, puddles, and ground cover |
| Roads and paths | Straight sections, bends, T-junctions, crossroads, ends, edges, and ground transitions. Include village paths, city roads, and plaza paving |
| Water | Shallow and deep water, shorelines, corners, depth transitions, frozen ponds, ice edges, and temporary Frost Bridge tiles |
| Cliffs and ledges | Cliff tops, faces, bases, inner and outer corners, and north-, east-, south-, and west-facing ledges |
| Vegetation | Short and tall grass, flowers, shrubs, reeds, tree trunks, and separate overhead canopies and branches |
| Crossings and boundaries | Wooden bridges, boardwalks, stone crossings, rails, walls, fences, gates, stairs, and ramps |
| Hazards | Lava banks, deep void edges, thick forest boundaries, and Miasma ground |

The current atlas uses full terrain tiles and dedicated path and bridge pieces. The target calls for **47-tile autotile sets** for water, cliffs, paths, roads, and tall grass. Water is planned at **four frames** and 0.5 seconds per frame. Flowers and banners are planned at **two frames**. Plan spring, summer, autumn, and winter palettes for mainland biomes.

## Mainland biomes

| Dominion | Ground and water | Distinctive props |
|---|---|---|
| Blade | Red clay, canyon cliffs, dry riverbeds | Iron bamboo, clay boulders, canyon debris |
| Spear | Riverbanks, fertile soil, terraced fields, valley water | Pines, crop rows, terrace retaining walls |
| Sword | Moonlit highland ground, pale rock, clear lakeshores | Silver grass, pale birch, highland rocks |
| Fist | Granite foothills, scree, rocky trails, snowy summits | Boulder clusters, pushable boulders, snow-covered rocks |
| Palm | Marsh mud, shallow pools, deep channels, boardwalks | Lotus flowers and pads, willows, reeds |
| Finger | Salt flats, cracked lakebeds, stone shelves | Stone needles, salt deposits, seal-marked doors and chests |
| Fire | Basalt, ash, lava rivers, hot springs | Volcanic rocks, ash deposits, spring vents, brambles |
| Water | Lakebeds, spring pools, wet shores, frozen banks | Spring outlets, ice formations, reeds |
| Thunder | Copper plateau, exposed cliffs, rocky paths | Inactive and powered lightning pylons, connected gates |
| Wind | Open grassland, sandy tracks, dunes near Sandwhisper | Windmills, dry grasses, updraft markers |
| Earth | Mine terraces, quarry floors, exposed rock seams | Cave mouths, ore deposits, cracked rocks, quarry debris |
| Wood | Forest floor, flower meadows, root-covered paths | Giant trees with separate canopies, flower clusters, vines, sprout bridges |

Fire's ash fields, basalt, cliffs and lava use dedicated cells in the shared atlas. Lava banks and hot spring edges remain on the checklist.

## Hollow Maw

All nine zones share a Rift Anchor platform, Miasma, resource nodes, chests, and hidden-item markers.

| Zone | Sprites needed |
|---|---|
| 1 · Ashgrass | Ash grass, dry ground, bone piles, rocks, pond edges |
| 2 · Hollowroot | Black marsh, tangled roots, wet soil, dark pools |
| 3 · Glasshide | Crystal ground, crystal shards and clusters, rock piles |
| 4 · Cinder | Basalt cave floors, cave walls, lava channels and banks |
| 5 · Drowned | Black water, floating isles, island shores, waterlogged debris |
| 6 · Fangspine | Bone ridges, rib arches, bone-strewn floors, cavern walls |
| 7 · Whisper | Ruined library floors, room walls, corridors, broken shelves, rubble, ink pools |
| 8 · Voidtooth | Floating island tops and sides, void edges, bridge spans and ends |
| 9 · Throne | Red stone, organic walls and floors, corridors, throne, arena platform |

## Settlements, routes, and interiors

The campaign uses four front-facing façade sprites with a centered doorway and base. The renderer anchors the visible step at the bottom of the warp tile, over a stone foundation connected to the sidewalk. Use a horizontal foundation and the same south-facing projection for new façades. [Settlement layout](../data/tianxuMaps.gd) · [Map renderer](../views/mapView.gd)

### Overworld art references

Use the references for readable pathways, grounded entrances, distinct walkable clearings, and a consistent camera angle. Tianxu uses its own maps and artwork. The reference review records the layout observations, atlas order, and coverage of the asset audit. [Overworld reference review](overworld_review.md)

The four façade assets were generated with built-in ImageGen and cropped into 96-pixel-wide textures for the game. [Clinic](../assets/props/facade_clinic.png) · [Inn](../assets/props/facade_inn.png) · [Hall](../assets/props/facade_hall.png) · [House](../assets/props/facade_house.png)

> Produce one original game sprite sheet of four different compact xianxia village building facades for a 2D tile RPG called the Twelve Lanterns of Tianxu. Genuinely transparent canvas. 2 by 2 grid in a square image with large transparent gutters and each building completely contained within its quadrant. Top left jade green roof clinic with warm ivory plaster and straight brown frame. Top right red and amber timber inn, upper lanterns, tiled brown-red roof. Bottom left pale warm-grey stone temple with blue slate tiled roof. Bottom right blue-green tiled roof timber and plaster dwelling. Each is a strictly orthographic downward-tilted north-south 2D video game view looking toward a south-facing facade. The center of the front wall and centered open entrance should be visible with a dark rectangular doorway, and straight façade wall, horizontal roof eaves and front foundation line all parallel to canvas bottom. Exactly horizontal base edges, vertical posts. Roofs can have gentle upturned eastern-eave tips but keep the frontal geometry parallel to the grid. No side walls, isometric corner view, no three-quarter turn, no angled stairs, no ground beyond a shallow straight masonry foundation. Each entrance rises from a straight horizontal stone step, center-bottom. Crisp retro 32-bit pixel art with hard-edged 2–4 px clusters, limited muted palette, restrained highlights, deep outlines. Shapes should still read when downsampled to 96 pixels wide. No text, labels, people, scenery, roads, floor, random debris, or border. Original assets. No existing game art.

The village and Border Pass markers use a frontal paifang generated with built-in ImageGen. Its two stone feet align on the same baseline, with a transparent center over the route. The sprite was cropped and scaled to 96 × 73 pixels. [Frontal paifang](../assets/props/paifang_frontal.png)

> Create one original pixel art sprite for The Twelve Lanterns of Tianxu, a 2D tile RPG. Transparent background. A small xianxia village entrance paifang with exactly two vertical dark timber posts, matching gray stone column feet, a jade-green tiled roof and two tiny amber lanterns. It has an open central passage wider than either post. Strictly front-facing orthographic view, with both feet on the exact same horizontal baseline and with the opening centered above the baseline. All eaves and beams are horizontal, all posts vertical. Use the shallow downward viewing angle of a 32-bit tile RPG façade. Low-resolution pixel art with clear stepped edges, simple shaded clusters, subdued green and warm gray, and dark outlines, legible when cropped to around 64 pixels wide. Include the entire roof and both feet on the isolated sprite. Transparent space in the opening and around the object. No perspective vanishing lines, diagonal baseline, text, banners, stairs, cast shadow, terrain, people, extra gate, or neighboring artwork.

- **Building exteriors and roofs.** City gates, School Hall, Pillar Hall, dormitories, Library, Alchemy House or Alchemist, Meditation Hall, Breakthrough Altar, Clinic, Inn, General Shop, Sparring Ring, Task Hall, Village Shop, and houses. Include entrances, walls, windows, roof edges, and corners. The design estimates **12 architecture styles**.
- **Plazas and villages.** Rift Gate, Gate Shrine, Notice Board, fountain, market stalls, lit and dark Lantern Tower, lamps, wells, meditation mats, fences, gardens, and fields.
- **Village props.** Farm crops and tools, mining carts and crates, fishing nets and docks, shrine offerings, herbalist drying racks, and guard-post equipment.
- **Routes and passes.** Direction signs, entrance markers, guard posts, rest pavilions, hidden-hollow entrances, and side paths.
- **Seal Wall.** Repeatable lantern pillars, barrier segments, fort entrances and walls, defense-area props, and the red sky backdrop.
- **Interiors.** Floor and wall tiles, corners, south-facing exit doors, counters, shelves, beds, tables, chairs, storage, clinic cots, alchemy braziers, altar fixtures, and training props. The design estimates **six interior tilesets**.

## Interactive objects and effects

| Group | Sprites and states |
|---|---|
| Field Arts | Vines and cut brush, vaultable fence, deep- and shallow-water crossings, pushable boulder, sealed door or chest, burned brush, temporary ice bridge, inactive and powered pylon, updraft, cracked and broken rock, and unbuilt and grown sprout bridge |
| Gatherables | Herbs, ore, Mountain Stones, Spirit Seeds, six elemental Qi Essence springs, Wind Spirits, and Lightning Stones. Include available and depleted states where applicable |
| Loot | Visible pickup, hidden-item sparkle, closed and open chest, closed and open Treasure Cache |
| Environmental effects | Rain, storm lightning, snow, fog, dust, ash, wind streaks, pollen, and sandstorm. Include Rift Gate glow, Miasma mist, and Seal Wall light. Clear skies need no particles |
| World indicators | Gold quest exclamation mark, silver turn-in question mark, and duelist or beast alert mark. Keep these separate from character sprites |

The renderer selects from the shared atlas by biome and tile code. Prop profiles specify the visible crop, offset to the ground contact, width and size of the contact shadow in source and world pixels. Place new art so the contact aligns with the fixture's interaction or collision tile. Building façades use the center of the entry step. Landmark chests have persistent closed and open states. Room types use furnishings from the audited prop set. Additional terrain transitions, specialized furniture, weather palettes and prop states remain on the checklist. [Static prop profiles](../data/overworldArt.gd) · [Map renderer](../views/mapView.gd)
