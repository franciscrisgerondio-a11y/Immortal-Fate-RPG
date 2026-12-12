# Tianxu environment sprite checklist

The environment needs **21 biome tilesets** across 12 mainland dominions and 9 Hollow Maw zones. It also needs shared sheets for buildings, interiors, interactive objects, and weather effects. The base tile is **16 × 16 px**. Trees, towers, gates, and other large objects can span multiple tiles.

The current Immortal Fate pack supplies 21 biome atlases, covering the 12 dominions and nine Hollow Maw zones. Each provides 25 terrain cells and a separate four-frame liquid strip. The [shared Tianxu atlas](../assets/tilesets/tileset_tianxu.png) supplies common paving, bridges, walls and fallback terrain. The renderer draws 32 × 32 px source cells on the 16 × 16 movement grid and tints Miasma on a separate layer.

Use seamless base cells for continuous lawns, paved streets and water. Garden beds and regional ground variants use deliberate patches. Hollow Maw ground and liquids retain elevation tints. Shallow shores select straight or corner art where the supplied kit matches the neighboring terrain, including at streamed map edges, and use tinted liquid for the other shapes. Azure Hamlet uses the Sword kit and Route One uses Spear.

Mainland and Border Pass rocks use biome stone for the top surface. Lower ground on a cliff's south side exposes a strip of face art. Lateral shadows and separate shelf tints make broad masses read at multiple heights. Forest stands use the registered pine, bamboo, blossom or burned trees according to the dominion. Every tree trunk on a fixed map has corresponding visible art. [Rock relief](../data/rockRelief.gd) · [Landform placements](../data/mainlandLandscape.gd)

Deep water uses a thin wet bank where it meets dry ground. The authored mainland and Border Pass maps share the Water kit's animated surface across boundaries. Shoreline reeds sit on sand next to water and the Frost Bridge cue is drawn over a real shallow-water tile. Use the shared plain wood plank for the bridge deck. The renderer draws rails on sides that face water, lava or void.

The open mainland road uses the packed earth tile from the current region. Water's overland paths use pale sand. Paved stone surrounds settlement approaches and continues through the local street network.

Galehaven uses a city-local foot-contact grid, reference-derived geometry, and per-pixel depth ownership. [Galehaven layout and verification](galehaven_layout.md)

The other capital exteriors use the original paintings in [capital_maps](../assets/capital_maps/). Godot draws a WebP detail edition at its registered map bounds, then draws the gate roof from the same texture in the overhead pass. The detail editions reconstruct the original paintings at three times their width and height and enhance edges and tonal separation in foliage, masonry and woodwork. The paint and movement records are separate. Door targets and NPC posts follow the registered walkable surfaces while the perimeter road joins use the regional tiles. The village adapter still fits solid building bodies to modular façade crops. Water in Fire uses water art, while explicit lava cells use the Fire strip. [Capital registration](../tools/import_capital_layouts.py) · [Village adapter](../data/fixedMapAdapter.gd)

The runtime includes the source pack’s cropped smithy, crate and regional foliage sprites. Watchhouses, ferries, workshops, restaurants and market halls use their corresponding registered frontal art. Town perimeter walls use the shared stone tile and a contrasting coping strip. Façades retain the paving or grass beneath their sprite. Roads and bridge decking run through open map edges with equal widths on the town and mainland. The readiness runner checks the drawn contact point and ground cell for every settlement façade and checks that each NPC has a valid, distinct standing tile. [Placement profiles](../data/overworldArt.gd)

The nine Rift Gate thumbnails are rendered from the game’s own Maw maps. Regenerate them in a graphical Godot session after changing the map art or layout with `godot --path . res://tools/renderMawPreviews.tscn`. The previews use Depth 1 for the first eight regions and the Throne Threshold for the final card. The interface draws the lock over the finished preview.

Campaign exteriors share a nearest-filtered TileSet and separate ground, path and water layers. Packed earth and the common river surface each use 47 corner and edge combinations, with four water frames per shape. The exterior uses three depth bands. Terrain, water, and ground scenery form the first band. Characters and upright fixtures, including walls, bridge rails, and gate posts, form the middle band. Dedicated roof sprites draw above actors in the third band. Galehaven uses source-colored MultiMesh geometry and a higher-resolution detail field for magnified views. Other capitals use their complete painting with a registered overhead gate crop. The modular village gate has separate roof and post regions. Movement uses the map grid and fixture footprints. Rebuild the shared TileSet with `godot --headless --path . res://tools/bakeTianxuTiles.tscn` after importing its source textures. [Shared TileSet](../data/tianxu_tiles.tres)

The [asset manifest](../assets/assetManifest.json) records texture paths, frame dimensions and frame counts. Hero movement uses 300 × 300 px source frames and mirrors side art in the opposite direction. Residents use portraits and directional field sheets. Beasts use directional walks. Fighters use their battle sheets. Y-sorted buildings and fixtures sit on their existing interaction tiles. The separate battle backdrop pack supplies the scenery behind fighters.

All 144 school cards and the universal Qi Shield use clean illustrations from `assets/card_assets/unified_card_art/`. Each manifest entry gives the illustration path, deck icon, realm frame, and optional fallback battle backdrop. Battle cards compose the illustration and SVG frame with the live name, rules, Qi, cooldown, and required realm. Deck lists use `icons_transparent/`. Qi Shield’s illustration and icon live in the `00_universal/` subfolders and are linked to `universal_qi_shield` in the manifest. [Card art manifest](../assets/card_assets/cards_144_manifest.json)

For a card art replacement, update the image at its `illustrationPath`, update its transparent icon if the deck icon changes, and run the card art smoke check. The project needs only the clean illustration, the transparent icon, and the shared SVG frame. The renderer composes the full face in game.

Combat placement uses the visible bounds of the standing frame to size each fighter and align their feet. The battle backdrop's ground line and side insets are measured in normalized source-image coordinates. A shared placement covers open floors. Scene overrides keep feet on solid ground around bridges, cliffs and raised platforms. Contact shadows sit beneath the standing frame. Keep poses registered consistently within each combat sheet so attacks and reactions start from the same stance. [Battle backdrop placement](../data/battleBackdrops.gd)

School effects use eight-frame sheets with explicit `effectMotion` metadata. Use `projectile` for art that moves between fighters, `eruption` for upward art that grows from the ground, and `descent` for downward art that drops onto a fighter. Use `movement` for local movement around the caster and `target` for stationary effects such as seals and arrays. A stationary attack plays on the defender. A self-only effect plays on the caster. Set `effectAnchor` to `caster` for a directional stance such as Stone Stance whose main art belongs to the caster. A successful hit from one of these stances also shows a flash at the defender. Cards without a dedicated sheet use a shared strike, shield, or aura, depending on their gameplay effect. [Asset manifest](../assets/assetManifest.json) · [Battle stage](../views/battleStage.gd)

For projectiles, set `effectTrack` to `ground` for waves and other effects that move along the fighters’ feet, or `rising` for an upward slash that travels from low on the caster to high on the defender. For a descending effect with an angled point, set `effectDropSlope` to the horizontal travel per unit of fall. The sprite approaches from the caster’s side, mirrors with the caster, and lands at the defender’s feet. The leading part of the angled art follows the approach path, and the impact burst centers on the defender. Straight drops use the default slope of zero.

Use `projectile` for directional art on movement cards whose effect leaves the caster, as in Lightning Step and Shadow Step. The sheet travels across the arena while the card still grants its movement benefits to the caster. Reserve `movement` for local art such as the Flame Leap and Skirmisher’s Hop arcs.

The default release for an eight-frame sheet uses frames 1–5 and the impact uses frames 6–8. Set `effectReleaseFacing` to `left` if the flight art faces left in the source sheet. Set the one-based `effectContactFrame` to the first frame that shows the strike landing, such as when a shield or debris appears early. Each impact sequence plays once per skill. Additional hits repeat the impact flashes.

Portrait previews can use an optional `previewRegion` in the asset manifest, expressed as x, y, width and height in source pixels. The replacement heroes use their dedicated neutral portraits.

Dialogue places the visible bottom of each portrait against the top of the full-width panel. The panel artwork is drawn from its visible bounds so its transparent source margins do not leave gaps at the viewport edges.

The dialogue portraits mirror inward based on the source artwork. The hero stays on the left and the current conversation partner stays on the right. The listener’s portrait dims while the speaker appears at full brightness. Field and battle idle loops use the manifest's facing and playback metadata. Field actors hold frame zero during dialogue and resume their loops when it closes. The hero combat atlas supplies martial attacks and guards for the six martial schools and casts for the six elemental schools.

Cast sheets place their wind-up in the first two frames. Anchored spells hold the wind-up pose until impact so a projectile drawn in a later pose frame remains exclusive to traveling releases.

The opening conversation uses the portrait and directional idle art of the selected school’s mentor. The guest actor disappears when the dialogue switches to narration, and the scene releases the hero’s standing pose. [Opening conversation](../controllers/gameController.gd)

The Relief Shelter and Evacuation Road reuse Tianxu’s courtyard, camp, crossing and barricade art. Deng, Ruan, Ji, Xu and Duan use their registered character art. The Debt Collector’s Captain uses the guard sprite. Combatants with field art use its standing and side movement frames when battle idle art is missing. The road’s barricade and the shelter’s occupied bays reflect the saved rescue state. Story passages use a framed doorway and a map label. [Chapter 1 placement](../data/storyWorldBindings.gd)

The regional story maps use the library materials for records rooms, Fire’s lava tiles for the furnace, Water’s banks and crossings for the floodgate, and the Fangspine biome kit for the refuge. Changed fixtures use the same asset registry as their before states, including the cold furnace, flooded reserve, relief crates and corrected records. [Regional map placement](../data/storyRegionalMaps.gd)

Check campaign expedition and confrontation art against the corresponding site in [BattleBackdrops](../data/battleBackdrops.gd). Boss Duels keeps the altar set. The Fangspine Trial Guardian uses `depth_bone_dragon` in the field and in combat. Reserve `queen_vell` for Nhalira. School Hall challenges use the living instructor’s art for the school’s technique. The Lotus Guardian appears at the pond, the Judge Peak Guardian on the mountain and the Titan waves in the arena.

The final sites reuse the Throne Maw kit and each witness post has lit and unlit lantern art. The ending scenes place existing actors and fixtures in a home garden, a ward watch, or the protected retreat. [Final map placement](../data/storyFinalMaps.gd)

The shared interface theme supplies the panel palette, type, borders and control states. The title, Arena and Boss Duels use registered battlebacks. The campaign menu shades the current walking scene. Portraits, campaign section icons, atlas symbols and inventory card art come from the asset manifest and retain nearest-neighbor sampling. Building labels and quest markers draw above the pixel-art world at menu resolution. [Interface theme](../views/storyUi.gd) · [Asset manifest](../assets/assetManifest.json) · [Interface design](game_design.md#interface-design)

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

Use the references for readable pathways, grounded entrances, distinct walkable clearings, and a consistent camera angle. Tianxu uses its own maps and artwork. The reference review records the layout observations, atlas order, and coverage of the asset audit. [Overworld reference review](overworld_review.md)

The original façade brief below records the front-facing projection and the centered step used to align entrances. The current replacement art follows those placement rules. [Clinic](../assets/props/facade_clinic.png) · [Inn](../assets/props/facade_inn.png) · [Hall](../assets/props/facade_hall.png) · [House](../assets/props/facade_house.png)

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
