# Environment art and map checks

[Documentation](README.md) · [World rules](world_building.md) · [Cards and skills](#card-and-combat-art) · [Portraits](#portraits-and-dialogue) · [Shared terrain](#shared-terrain) · [Biomes](#mainland-biomes) · [Maw](#hollow-maw) · [Settlements](#settlements-routes-and-interiors) · [Effects](#interactive-objects-and-effects) · [Galehaven](#galehaven-layout) · [Walkthrough](#walkthrough-checks)

| Change | Check |
|---|---|
| Terrain, crops or foreground sorting | [Atlas and placement audit](#static-art-audit) · [Reference observations](#reference-observations) |
| Streets, doors or actor positions | [Map regression](testing.md#maps-and-settlement-access) · [Exterior checks](testing.md#connected-campaign-exteriors) |
| Galehaven art or collision | [Walking grid](../data/galehavenLayout.gd) · [Verification](#galehaven-verification) |

The checklist covers **21 biome tilesets** and shared art for buildings, interiors, objects and weather. The base tile is **16 × 16 px**. Large objects can span multiple tiles. The tables below include planned art. Verify installed resources against the [asset manifest](../assets/assetManifest.json).

## Terrain and map assets

The current Immortal Fate pack supplies 21 biome atlases, covering the 12 dominions and nine Hollow Maw zones. Each provides 25 terrain cells and a separate four-frame liquid strip. The [shared Tianxu atlas](../assets/tilesets/tileset_tianxu.png) supplies common paving, bridges, walls and fallback terrain. The renderer draws 32 × 32 px source cells on the 16 × 16 movement grid and tints Miasma on a separate layer.

Use seamless base cells for continuous lawns, paved streets and water. Garden beds and regional ground variants use deliberate patches. Hollow Maw ground and liquids retain elevation tints. Shallow shores select straight or corner art where the supplied kit matches the neighboring terrain, including at streamed map edges, and use tinted liquid for the other shapes. Azure Hamlet uses the Sword kit and Route One uses Spear.

Mainland and Border Pass rocks use biome stone for the top surface. Lower ground on a cliff's south side exposes a strip of face art. Lateral shadows and separate shelf tints make broad masses read at multiple heights. Forest stands use the registered pine, bamboo, blossom or burned trees according to the dominion. Every tree trunk on a fixed map has corresponding visible art. [Rock relief](../data/rockRelief.gd) · [Landform placements](../data/mainlandLandscape.gd)

Deep water uses a thin wet bank where it meets dry ground. The authored mainland and Border Pass maps share the Water kit's animated surface across boundaries. Shoreline reeds sit on sand next to water and the Frost Bridge cue is drawn over a real shallow-water tile. Use the shared plain wood plank for the bridge deck. The renderer draws rails on sides that face water, lava or void.

The open mainland road uses the packed earth tile from the current region. Water's overland paths use pale sand. Paved stone surrounds settlement approaches and continues through the local street network.

## Capital art and placement

Galehaven uses a city-local foot-contact grid, reference-derived geometry, and per-pixel depth ownership. [Galehaven layout and verification](#galehaven-layout)

The other eleven capital exteriors use the original paintings in [capital_maps](../assets/capital_maps/). Godot draws a WebP detail edition at its registered map bounds, then draws the gate roof from the same texture in the overhead pass. The detail editions reconstruct the original paintings at three times their width and height and enhance edges and tonal separation in foliage, masonry and woodwork. The paint and movement records are separate. Door targets and NPC posts follow the registered walkable surfaces while the perimeter road joins use the regional tiles. The village adapter still fits solid building bodies to modular façade crops. Water in Fire uses water art, while explicit lava cells use the Fire strip. [Capital registration](../tools/import_capital_layouts.py) · [Village adapter](../data/fixedMapAdapter.gd)

The runtime includes the source pack’s cropped smithy, crate and regional foliage sprites. Watchhouses, ferries, workshops, restaurants and market halls use their corresponding registered frontal art. Town perimeter walls use the shared stone tile and a contrasting coping strip. Façades retain the paving or grass beneath their sprite. Roads and bridge decking run through open map edges with equal widths on the town and mainland. The readiness runner checks the drawn contact point and ground cell for every settlement façade and checks that each NPC has a valid, distinct standing tile. [Placement profiles](../data/overworldArt.gd)

The nine Rift Gate thumbnails are rendered from the game’s own Maw maps. Regenerate them in a graphical Godot session after changing the map art or layout with `godot --path . res://tools/renderMawPreviews.tscn`. The previews use Depth 1 for the first eight regions and the Throne Threshold for the final card. The interface draws the lock over the finished preview.

Campaign exteriors share a nearest-filtered TileSet and separate ground, path and water layers. Packed earth and the common river surface each use 47 corner and edge combinations, with four water frames per shape. The exterior uses three depth bands. Terrain, water, and ground scenery form the first band. Characters and upright fixtures, including walls, bridge rails, and gate posts, form the middle band. Dedicated roof sprites draw above actors in the third band. Galehaven uses source-colored MultiMesh geometry and a higher-resolution detail field for magnified views. Other capitals use their complete painting with a registered overhead gate crop. The modular village gate has separate roof and post regions. Movement uses the map grid and fixture footprints. Rebuild the shared TileSet with `godot --headless --path . res://tools/bakeTianxuTiles.tscn` after importing its source textures. [Shared TileSet](../data/tianxu_tiles.tres)

## Card and combat art

The [asset manifest](../assets/assetManifest.json) records texture paths, frame dimensions and frame counts. Hero movement uses 300 × 300 px source frames and mirrors side art in the opposite direction. Residents use portraits and directional field sheets. Beasts use directional walks. Fighters use their battle sheets. Y-sorted buildings and fixtures sit on their existing interaction tiles. The separate battle backdrop pack supplies the scenery behind fighters.

All 144 school cards and the universal Qi Shield use clean illustrations from `assets/card_assets/unified_card_art/`. Each manifest entry gives the illustration path, deck icon, realm frame, and optional fallback battle backdrop. Battle cards compose the illustration and SVG frame with the live name, rules, Qi, cooldown, and required realm. Deck lists use `icons_transparent/`. Qi Shield’s illustration and icon live in the `00_universal/` subfolders and are linked to `universal_qi_shield` in the manifest. [Card art manifest](../assets/card_assets/cards_144_manifest.json)

For a card art replacement, update the image at its `illustrationPath`, update its transparent icon if the deck icon changes, and run the card art smoke check. The project needs only the clean illustration, the transparent icon, and the shared SVG frame. The renderer composes the full face in game.

Combat placement uses the visible bounds of the standing frame to size each fighter and align their feet. The battle backdrop's ground line and side insets are measured in normalized source-image coordinates. A shared placement covers open floors. Scene overrides keep feet on solid ground around bridges, cliffs and raised platforms. Contact shadows sit beneath the standing frame. Keep poses registered consistently within each combat sheet so attacks and reactions start from the same stance. [Battle backdrop placement](../data/battleBackdrops.gd)

School effects use eight-frame sheets with explicit `effectMotion` metadata. Use `projectile` for art that moves between fighters, `eruption` for upward art that grows from the ground, and `descent` for downward art that drops onto a fighter. Use `movement` for local movement around the caster and `target` for stationary effects such as seals and arrays. A stationary attack plays on the defender. A self-only effect plays on the caster. Set `effectAnchor` to `caster` for a directional stance such as Stone Stance whose main art belongs to the caster. A successful hit from one of these stances also shows a flash at the defender. Cards without a dedicated sheet use a shared strike, shield, or aura, depending on their gameplay effect. [Asset manifest](../assets/assetManifest.json) · [Battle stage](../views/battleStage.gd)

For projectiles, set `effectTrack` to `ground` for waves and other effects that move along the fighters’ feet, or `rising` for an upward slash that travels from low on the caster to high on the defender. For a descending effect with an angled point, set `effectDropSlope` to the horizontal travel per unit of fall. The sprite approaches from the caster’s side, mirrors with the caster, and lands at the defender’s feet. The leading part of the angled art follows the approach path, and the impact burst centers on the defender. Straight drops use the default slope of zero.

Use `projectile` for directional art on movement cards whose effect leaves the caster, as in Lightning Step and Shadow Step. The sheet travels across the arena while the card still grants its movement benefits to the caster. Reserve `movement` for local art such as the Flame Leap and Skirmisher’s Hop arcs.

The default release for an eight-frame sheet uses frames 1–5 and the impact uses frames 6–8. Set `effectReleaseFacing` to `left` if the flight art faces left in the source sheet. Set the one-based `effectContactFrame` to the first frame that shows the strike landing, such as when a shield or debris appears early. Each impact sequence plays once per skill. Additional hits repeat the impact flashes.

## Portraits and dialogue

Portrait previews can use an optional `previewRegion` in the asset manifest, expressed as x, y, width and height in source pixels. The replacement heroes use their dedicated neutral portraits.

Dialogue places the visible bottom of each portrait against the top of the full-width panel. The panel artwork is drawn from its visible bounds so its transparent source margins do not leave gaps at the viewport edges.

The dialogue portraits mirror inward based on the source artwork. The hero stays on the left and the current conversation partner stays on the right. The listener’s portrait dims while the speaker appears at full brightness. Field and battle idle loops use the manifest's facing and playback metadata. Field actors hold frame zero during dialogue and resume their loops when it closes. The hero combat atlas supplies martial attacks and guards for the six martial schools and casts for the six elemental schools.

Cast sheets place their wind-up in the first two frames. Anchored spells hold the wind-up pose until impact so a projectile drawn in a later pose frame remains exclusive to traveling releases.

## Story sites and interface

The opening conversation uses the portrait and directional idle art of the selected school’s mentor. The guest actor disappears when the dialogue switches to narration, and the scene releases the hero’s standing pose. [Opening conversation](../controllers/gameController.gd)

The Relief Shelter and Evacuation Road reuse Tianxu’s courtyard, camp, crossing and barricade art. Deng, Ruan, Ji, Xu and Duan use their registered character art. The Debt Collector’s Captain uses the guard sprite. Combatants with field art use its standing and side movement frames when battle idle art is missing. The road’s barricade and the shelter’s occupied bays reflect the saved rescue state. Story passages use a framed doorway and a map label. [Chapter 1 placement](../data/storyWorldBindings.gd)

The regional story maps use the library materials for records rooms, Fire’s lava tiles for the furnace, Water’s banks and crossings for the floodgate, and the Fangspine biome kit for the refuge. Changed fixtures use the same asset registry as their before states, including the cold furnace, flooded reserve, relief crates and corrected records. [Regional map placement](../data/storyRegionalMaps.gd)

Check campaign expedition and confrontation art against the corresponding site in [BattleBackdrops](../data/battleBackdrops.gd). Boss Duels keeps the altar set. The Fangspine Trial Guardian uses `depth_bone_dragon` in the field and in combat. Reserve `queen_vell` for Nhalira. School Hall challenges use the living instructor’s art for the school’s technique. The Lotus Guardian appears at the pond, the Judge Peak Guardian on the mountain and the Titan waves in the arena.

The final sites reuse the Throne Maw kit and each witness post has lit and unlit lantern art. The ending scenes place existing actors and fixtures in a home garden, a ward watch, or the protected retreat. [Final map placement](../data/storyFinalMaps.gd)

The shared interface theme supplies the panel palette, type, borders and control states. The title, Arena and Boss Duels use registered battlebacks. The campaign menu shades the current walking scene. Portraits, campaign section icons, atlas symbols and inventory card art come from the asset manifest and retain nearest-neighbor sampling. Building labels and quest markers draw above the pixel-art world at menu resolution. [Interface theme](../views/storyUi.gd) · [Asset manifest](../assets/assetManifest.json) · [Interface design](README.md#interface-design)

The opening splash layers the registered Shen Yu, Bai Qinglan, Tang Mingxia, and Ravak portraits over the Cloud Observatory battleback. The portrait shader fades the lower edge of each bust into the scenery while preserving the sprite’s pixel sampling. New Game draws its hero and mentor previews from the current appearance and school. [Splash composition](../views/titleSplash.gd)

The Ninth Oath renames cast display names while retaining existing sprite identifiers and PNG paths. `TianxuCast` maps the new names to the existing mentor, instructor, supporting-cast and boss art. In particular, the old `echo_of_the_seed` files now depict Gu Wuxiang, the Unwritten Judge; those filenames are compatibility keys, not an early revelation. Multi-speaker dialogue resolves portraits from explicit IDs. Historical generation prompts below retain their original working titles. [Current narrative](story.md) · [Implementation](chapters.md)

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

The runtime uses the supplied modular shore pieces and four-frame liquid loops at 0.5 seconds per frame. The full 47-mask transitions, seasonal terrain palettes, and animated flowers and banners remain on the asset checklist.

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

The campaign uses front-facing façades and each school's hall artwork. The renderer anchors the visible step at the bottom of the warp tile. The roof overhangs the original ground behind the building. Restaurants use a warmer version of the inn frontage. Houses, schools, clinics, alchemists, libraries and markets select their own floor, wall and furniture theme. [Settlement layout](../data/tianxuDistricts.gd) · [Map renderer](../views/mapView.gd)

The settlement directory uses the same façade art and source crops as the walking map, with compass labels derived from its actual door tiles. [Directory implementation](../controllers/tianxuCampaign.gd)

### Overworld art references

Use the references for readable pathways, grounded entrances, distinct walkable clearings, and a consistent camera angle. Tianxu uses its own maps and artwork. The reference review records the layout observations, atlas order, and coverage of the asset audit. [Overworld reference review](#reference-observations)

The original façade brief uses the former working title and records the front-facing projection and the centered step used to align entrances. The current replacement art follows those placement rules. [Clinic](../assets/props/facade_clinic.png) · [Inn](../assets/props/facade_inn.png) · [Hall](../assets/props/facade_hall.png) · [House](../assets/props/facade_house.png)

> Produce one original game sprite sheet of four different compact xianxia village building facades for a 2D tile RPG called the Twelve Lanterns of Tianxu. Genuinely transparent canvas. 2 by 2 grid in a square image with large transparent gutters and each building completely contained within its quadrant. Top left jade green roof clinic with warm ivory plaster and straight brown frame. Top right red and amber timber inn, upper lanterns, tiled brown-red roof. Bottom left pale warm-grey stone temple with blue slate tiled roof. Bottom right blue-green tiled roof timber and plaster dwelling. Each is a strictly orthographic downward-tilted north-south 2D video game view looking toward a south-facing facade. The center of the front wall and centered open entrance should be visible with a dark rectangular doorway, and straight façade wall, horizontal roof eaves and front foundation line all parallel to canvas bottom. Exactly horizontal base edges, vertical posts. Roofs can have gentle upturned eastern-eave tips but keep the frontal geometry parallel to the grid. No side walls, isometric corner view, no three-quarter turn, no angled stairs, no ground beyond a shallow straight masonry foundation. Each entrance rises from a straight horizontal stone step, center-bottom. Crisp retro 32-bit pixel art with hard-edged 2–4 px clusters, limited muted palette, restrained highlights, deep outlines. Shapes should still read when downsampled to 96 pixels wide. No text, labels, people, scenery, roads, floor, random debris, or border. Original assets. No existing game art.

The village and Border Pass markers use a frontal paifang. Its two stone feet share a baseline, and the open center shows the route beneath it. The brief below records the art direction for the original marker. [Frontal paifang](../assets/props/paifang_frontal.png)

> Create one original pixel art sprite for The Twelve Lanterns of Tianxu, a 2D tile RPG. Transparent background. A small xianxia village entrance paifang with exactly two vertical dark timber posts, matching gray stone column feet, a jade-green tiled roof and two tiny amber lanterns. It has an open central passage wider than either post. Strictly front-facing orthographic view, with both feet on the exact same horizontal baseline and with the opening centered above the baseline. All eaves and beams are horizontal, all posts vertical. Use the shallow downward viewing angle of a 32-bit tile RPG façade. Low-resolution pixel art with clear stepped edges, simple shaded clusters, subdued green and warm gray, and dark outlines, legible when cropped to around 64 pixels wide. Include the entire roof and both feet on the isolated sprite. Transparent space in the opening and around the object. No perspective vanishing lines, diagonal baseline, text, banners, stairs, cast shadow, terrain, people, extra gate, or neighboring artwork.

- **Building exteriors and roofs.** City gates, School Hall, Pillar Hall, dormitories, Library, Alchemy House or Alchemist, Meditation Hall, Breakthrough Altar, Clinic, Inn, Restaurant, Market Hall, Sparring Ring, Task Hall, Village Shop, and houses. Include entrances, walls, windows, roof edges, and corners. The design estimates **12 architecture styles**.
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

The renderer selects terrain by biome, tile code and shoreline neighbors. Prop profiles specify the visible crop, ground contact, width and contact shadow. Building façades use the center of the entry step. Landmark chests select closed and open sprites using saved pickup flags. The runtime manifest keeps the exports used by these systems, including the clean 64 px status icons with live stack counts. Battle backgrounds use the 100 full-HD scenes. [Static prop profiles](../data/overworldArt.gd) · [Map renderer](../views/mapView.gd)

In Galehaven, **Design Anchors** outlines the registered landmarks on the existing sprite layers. Point at an outline to identify it. **Gate Walkthrough** marks the route from the south bridge through the roofed gate to the avenue. Walk it with the normal movement controls. Both toggles are in the location HUD.

Mainland surface paintings use region coordinates that stay fixed as streamed
windows move. Village squares use flagstones and the mainland approaches use
packed earth and grass tinted to the region. Their coverage follows the live
road network and leaves bridge decks and capital art visible. Each village has a single original illustration drawn from its existing plots, paths and south-facing thresholds. It includes the roofs, façades, paving, walls, vegetation and fixed fixtures. The picture blends into the mainland ground art at its edges. The renderer uses the existing location records for interaction and renders actors and live pickups separately. Movement cells, entrances and bridge directions come
from the existing maps.

## Galehaven layout

Godot reconstructs the submitted 1,448 × 1,086 design from its decoded
RGB values in `data/galehavenColors.res`. A separate native overview texture preserves each original pixel. A pixel
ownership mask assigns ground, actor-sorted and overhead geometry. The
renderer combines adjacent pixels on a row when they share an owner and
chunk. This reduces the full map from 1,572,528 quads to 52,980. The playable artwork occupies 4,096 × 3,072 world pixels in a 256 × 256
local grid. The mainland approach uses the original 64 × 64 footprint.

[The reference coordinates](../data/galehavenReference.gd) record the traced
roads and entrance positions. The movement grid quantizes those coordinates
to 16-pixel cells. The four city exits retain their mainland transition
points. Approach links connect the northern and western seams to the visible
gates. The 54 entrances retain the 23 existing story room IDs.

[The pixel renderer](../views/galehavenPixels.gd) separates terrain and
paving, feet-sorted façades and gate piers, and overhead roofs. Design Anchors
shows the live entrance positions. Gate Walkthrough tracks a northbound
crossing of the south gate.

### Galehaven verification

Run `godot --headless --path . --script res://tests/testMaps.gd` to check entrances, residents, fixtures and all four roads on the walking grid. The mainland check verifies Galehaven’s street data and art alignment in the streamed window. Other capitals use the registered painted image. Run `godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --finale --wind` to exercise all nine chapters from Galehaven.

After importing in Godot, run
`godot --headless --path . res://tests/exteriorRunner.tscn`.
Run `godot --headless res://tests/galehavenDensityProof.tscn` to reconstruct every close-view chunk, check the cumulative texel count, and verify texture installation and release when scrolling.

The exterior runner checks road connectivity, the path to all 54 entrances, the
story room IDs, the render layers, and an actual south-gate crossing.

### High-resolution drawing checkpoint

Run `python3 tools/draw_galehaven_3840.py Galehaven_3840_Blockout.png`
with Pillow to render a 3,840 × 2,880 review blockout from authored geometry.
The blockout checks connected pavement and entrance positions in image
space. The playable map continues to use the existing Godot renderer.

Run `godot --path . --rendering-method gl_compatibility res://tests/galehavenPixelProof.tscn`
with a display to render the native city without actors or UI. The scene
writes Galehaven_Native_Godot.png one directory above the project and
compares every RGB component to the source resource.

### Player scale measurements

Run `godot --headless --path . res://tests/galehavenActorMeasurements.tscn`
after import to instantiate both playable appearances and print each field
frame's nontransparent bounds and scaled world size. The first front idle
frames measure 15.04 × 28.48 (male) and 15.04 × 26.24 (female) world pixels.
Walking frames reach 16.64 world pixels wide. Movement currently reserves
one 16 × 16 destination tile and anchors the sprite at the foot contact.

Reference measurements below use the top-left image origin. Painted edges
are approximate. The southwestern market alley has about 16 clear paving
pixels between its inner curbs at y=794, x≈374–389. Another alley at y=765
has about 24 across near x=200–223. The southern bridge has about 40 across
between its inner rails at y=986. The market door near x=184 has about 14
pixels of opening (y≈651–664). The western cave opening near x=115 has
about 20 from crown to threshold (y≈385–404).

Using the front idle male as the yardstick, the 16-pixel lane needs a
world/source factor of 2.82–4.70. A 14-pixel door needs 2.03. At that
door scale the lane is 2.16 characters wide. At the minimum road scale
the door is 1.39 characters tall. The cave opening needs an even smaller
factor. A larger canvas at the same proportions preserves the discrepancy.
House 2 provides the ordinary residential doorway used for the playable
scale. Its dark opening near source x=626 is about 10 pixels tall. At
4096/1448 world pixels per source pixel this is 28.29 world pixels, or
0.99 of the male standing height. The sampled 16- and 24-pixel lanes
span 45.26 and 67.89 world pixels (3.01 and 4.51 standing widths).
The auction building retains its taller opening. Walk and idle poses vary.

Mainland entry converts the original lane to the larger city grid. Leaving
maps the selected gate lane back to the mainland. Old in-city saves convert
once on load. Door and return cells use local coordinates.
The city-local street raster records passable foot-contact cells. Gate
piers, water, façades and planted islands occupy blocked cells. The
proxy road layout still handles the mainland approach.

### Gameplay rendering and route checks

The 7,240 × 5,430 WebP stores the original planting. Above five screen pixels per reference pixel, visible 64-pixel chunks are reconstructed on a worker into a continuous 21,720 × 16,290 sampling grid. Each chunk includes a one-reference-pixel guard for Lanczos filtering. Offscreen textures are released. The mainland approach swatches use the same reconstruction. Galehaven
uses 3× camera zoom. The close-view overlay samples the approved cottage at
House 2 and limits ceramic relief to dark, cool painted roofs. The street
mask includes paved stair landings, road shoulders and short gaps under
decorative pillars. The native overview still uses the original RGB values.

The ordered records in `data/galehavenSites.json` register entrances and
gate bases in reference pixels. `data/galehavenDepth.png` records the
ground, feet-sorted and overhead owner for each reference pixel. IDs
1–118 select the 59 base/roof pairs. Higher IDs sort smaller structures
and foliage into eight-source-pixel baseline bands.
`data/galehavenWalk.gd` stores 192 rows of 256 foot-contact cells. The
navigation test visits every unoccupied road cell with NPCs present and
excludes interior thresholds from through routes. It walks into all 54
locations and returns to their registered frontages.

For a graphical movement check run
`godot --fixed-fps 15 res://tests/galehavenWalkthrough.tscn -- /absolute/frame-directory`.
The scene records normal movement behind House 2 and through the south,
north, west and east gate arches. Each numbered JPEG sequence is 15 fps.
Omit the frame directory to run just the movement check.

The hero's normal sprite sorts at foot depth. A second pass draws the
same animation frame at 53% opacity over scenery in Galehaven. A grace
period of two physics ticks keeps consecutive steps on the walking cycle.
For an uninterrupted, 60 fps capture from behind House 2 to the south
bridge, run `godot --fixed-fps 60 res://tests/galehavenWalkthrough.tscn -- /absolute/frame-directory --continuous`.
The route uses real step and click-to-walk handling and checks the largest
displacement between rendered frames. Fixed-rate capture does not measure
hardware frame rate.

### Approved close-view art

The city texture measures 7,240 × 5,430 (five samples per original pixel on each axis). Approach paths and greenery use painted regions from the same texture.

All exterior MultiMesh batches use the same close-view finish. The coordinate
lattice is 60 samples per source pixel along each axis. The GPU evaluates
visible fragments at the player's current zoom. The original city footprint
and its 256 × 256 navigation grid determine road, entrance and actor scale.

House 2 registers the approved cottage painting over its corresponding
roof, beams, window and door. Across the city, the close-view texture combines 24 overlapping painted
sections aligned to the reference. The registration tracks local edges,
and overlap blending avoids straight joins at district boundaries.
Foliage, blossoms, roof courses, woodwork, steps, masonry and shorelines
draw their detail from this painting. The shader adds a light surface pass.

Run `godot res://tests/cityDetailReview.tscn -- /absolute/capture-directory`
with a display to capture seven gameplay views spanning the northern estate,
western caves, plaza, eastern gardens, residential market, waterfront and
southern gate. The pixel proof also compares the registered House 2 crop
with the approved painting, accounting for texture sampling.

The garden preview registers a masked detail painting over reference rectangle (392, 407), size 123 × 82. It blends into the existing planting and paving at the edges.

## Connected campaign exteriors

The campaign places the actual town and pass terrain beside the routes within one camera view. From Starcut’s west road you can see the first residence and smithy. Boulder Ford’s canal and doorways come into view before the crossing. At Spear–Sword, the bridge continues straight from the river into the pass road. [Essentials map connections](https://essentialsdocs.fandom.com/wiki/Connecting_maps) · [FireRed Route 1 map](https://bulbapedia.bulbagarden.net/wiki/File:Kanto_Route_1_FRLG.png)

Walk across each opening and back to compare the road, props and camera through the same sightline. The road shares one autotile surface until it reaches the street inside the town. Nearby road approaches retain the surrounding biome terrain and landmarks. [Campaign exterior layout](world_building.md#connected-campaign-exteriors)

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
- Follow the directory to the market or school. Click the front of a building to approach its center step, then exit to the same sidewalk. In the capitals, check the drawn service entrances, court stairs, stone bridge, and the covered passage below the south gate. The player should stay on the visible walks and disappear behind the roof while passing beneath it. The map and exterior suites check NPC spacing in all 48 settlements and verify that every unoccupied road tile connects to the mainland network through valid crossings. Click an ordinary paved tile to check that the player walks to it.
- Check one capital and one village for distinct school, market, housing and training districts. Talk to a guard on the road shoulder and the host inside a restaurant. Watch for props covering doorsteps or NPCs standing in the center of the street.
- Follow the pavement through a settlement edge, turn around and reenter. Check the matching side on return. Continue through a Border Pass and check the named road exit and arrival cost.
- In a home capital, read the building labels, select the Inn in the Town Directory, and follow the pin to its entrance. After the instructor's briefing, enter the Relief Shelter through the Inn's rear door and walk back through it to check the return point. Follow the quest marker from the Inn to Deng and later from the recovered order to Ruan.
- Cross Mistcross's bridge in both directions. Read its sign from the bank. Walk beside the pond to check that the shallow edge and bridge remain distinguishable.
- Walk toward Spear from the Sword bank. Check that the river color continues across the boundary, the rails stay at the sides of the deck, and the nearest entrance shows which pass you are approaching.
- Look north of Starcut for the grove, west of Cinderhold for the stepped ridge, and north of Springmere for the pond. Walk across a stream-window boundary and confirm that the rock edges and tree positions match on return.
- Follow the side road to Starwatch Cairn, read the marker and open the chest. Leaving the stream window and returning should retain the opened chest.
- Open the atlas with M. Select a dominion and confirm that the gold location ring stays on your position and the place list changes without moving the character.

## Reference observations

<details>
<summary>Design comparisons and external sources</summary>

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

FireRed and LeafGreen’s Route 1 reads as one continuous walk between settlements, with grass and ledges shaping the sides. Tianxu keeps the paving continuous across each edge opening and fits building collision to the façade. The Zenonia 4 return-route question shows why each road also carries its destination. [Route 1 walkthrough](https://bulbapedia.bulbagarden.net/wiki/Appendix:FireRed_and_LeafGreen_walkthrough/Section_2) · [Zenonia 4 return-route question](https://gamefaqs.gamespot.com/iphone/654711-zenonia-4-return-of-the-legend/answers/308420-how-can-i-return-to-the-jail-to-kill-leviathan)

Hoenn Routes 104 and 119 use woodland and water crossings to give each stretch of road a recognizable setting. Route 114 and Zenonia’s Canyon District show how a continuous rock mass reads through its top surface, face and banks. Tianxu places grouped terrain near its existing roads and marks exposed cliff faces while preserving the authored shorelines, crossings and routes. [Route 104](https://bulbapedia.bulbagarden.net/wiki/Hoenn_Route_104) · [Route 119](https://bulbapedia.bulbagarden.net/wiki/Hoenn_Route_119) · [Route 114](https://bulbapedia.bulbagarden.net/wiki/Route_114) · [Sunmin Kim’s environment art](https://sunkim.artstation.com/projects/b31bm)

Petalburg uses different routes at its east and west edges. In Verdanturf the east road and north tunnel each lead somewhere different. Zenonia 3’s walkthrough similarly distinguishes field routes by the side of the map they meet. Tianxu follows the same directional relationship by sending each town road to the corresponding mainland approach. [Petalburg City](https://bulbapedia.bulbagarden.net/wiki/Petalburg_City) · [Verdanturf Town](https://bulbapedia.bulbagarden.net/wiki/Verdanturf_Town) · [Zenonia 3 route walkthrough](https://gamefaqs.gamespot.com/iphone/628153-zenonia-3-the-midgard-story/faqs/62287)

Johto Route 47 uses a bridge and cliff-side paths to distinguish its openings from the terrain around them. Zenonia’s Swamp District treats the land-water boundary as part of the scene. Tianxu reserves transitions for visible roads and bridges and draws reeds and a wet edge along the banks. [Johto Route 47](https://bulbapedia.bulbagarden.net/wiki/Johto_Route_47) · [Sunmin Kim’s swamp environments](https://sunkim.artstation.com/projects/b31bm)

Hoenn Route 119’s bridges and the bridge shown in Zenonia 5’s opening terrain keep their walking surface distinct from the span’s edge. The Spear–Sword crossing uses continuous planks and edge rails, and both banks now share the same river animation. [Route 119 terrain map](https://www.pokebip.com/pages/jeuxvideo/rse/map_hoenn/route119.png) · [Zenonia 5 bridge screenshot](https://multiplayer.it/recensioni/113838-zenonia-5-buona-la-quinta.html)

Zenonia 3 gives routes distinct surroundings through areas like Shade Woods, Lorela River and Kanak Canyon. Tianxu’s 17 Border Passes each use two local landforms. Wood-side groves, Water-side ponds and the Blade–Fist rock shelves change what frames the road without obscuring the far exit. [Zenonia 3 route walkthrough](https://gamefaqs.gamespot.com/iphone/628153-zenonia-3-the-midgard-story/faqs/62287)

Hoenn’s Route 113 gives the longer walk a distinct volcanic setting, and Route 115 alternates beach and rocky terrain. Tianxu’s longer trails now pass flowering woods, volcanic ridges or water beside the road according to the dominion. [Route 113](https://bulbapedia.bulbagarden.net/wiki/Hoenn_Route_113) · [Route 115](https://bulbapedia.bulbagarden.net/wiki/Hoenn_Route_115)

Route 29 and Cherrygrove provide adjacent rural and town surfaces for comparison. Tianxu uses the local packed soil or sand palette farther from town and stone near the town’s road openings. [Johto Route 29 gameplay map](https://bulbapedia.bulbagarden.net/wiki/File:Johto_Route_29_HGSS.png) · [Cherrygrove terrain map](https://pokenoha.com/en/hgss/places/cherrygrove-city)

The continued Route 1 road through Pallet Town and the side exits around Zenonia 3’s towns make direction legible from the walkable path. The Starcut review surfaced a paved mouth that still stopped in grass. The mainland now joins those openings to the regional roads, and the matching lane carries across the boundary into town. The path and its shoulders identify the transition when the player approaches on foot. [FireRed route map](https://bulbapedia.bulbagarden.net/wiki/File:Kanto_Route_1_FRLG.png) · [Zenonia 3 town and field routes](https://www.neoseeker.com/zenonia-3/faqs/237959-walkthrough.html)

The Rift Gate uses image-led selection like Kirby 64’s level screen, with Tianxu’s own map renders and visible indicators for progression locks. [Kirby 64 level selection](https://www.mobygames.com/game/20578/kirby-64-the-crystal-shards/screenshots/n64/172617/)

</details>
