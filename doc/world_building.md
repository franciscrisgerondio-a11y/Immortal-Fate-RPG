# The Ninth Oath: World Building Mechanics

[Documentation](README.md) · [Story and places](story.md) · [Campaign rules](mechanics.md) · [Combat AI](combat_ai.md) · [Art checklist](environment_sprites.md)

## 1. Design Goals

The campaign uses an authored mainland and fixed Maw layouts. See [generation](#6-world-generation-pipeline), [settlements](#9-settlement-generation) and [verification](testing.md#connected-campaign-exteriors) for the implemented map. Proposed controls, route densities, schedules, events, audio and performance budgets below describe design targets. The [current game](README.md) and [mechanics](mechanics.md) cover what players can do today.

* The feel of Pokemon Gen 4 and Gen 5: top down view, tile grid movement in four directions, small readable maps, trainers who spot you, routes between towns, ledges, field obstacles that need special moves, day and season changes.
* Interaction is by left click on objects and people. There are no A or B buttons.
* Every story shares one campaign map. The 12 dominions, settlements, story places, and Maw depth layouts occupy the same tiles in every run.
* Everything the player does in the world connects to a rule in mechanics.md: walking is free, but arriving somewhere, fighting and meditating spend action slots.

## 2. Screen, Rendering and Camera

Overworld playfield:
* Target platform: PC with 16:9 screens.
* Art tile size: 16 by 16 pixels.
* Internal resolution: 480 by 270 pixels (16:9). This shows 30 tiles across and about 16.9 tiles down. The camera scrolls by pixel, so the bottom row may be partly cut off, which is fine.
* Whole number scales: 2 times is 960 by 540, 3 times is 1440 by 810 (default window), 4 times is 1920 by 1080 (default fullscreen) and 8 times is 3840 by 2160.
* Other screens (1366 by 768, 2560 by 1440 and so on): a Fit setting scales the picture to the screen with sharp pixel filtering. Players can switch it off to keep a whole number scale with a themed border around it.
* Ultrawide screens (21:9): the game keeps 16:9 and shows a themed border on the sides. An optional Wide View setting shows extra tile columns, up to 40 tiles across. This is my Decision.
* The border uses a lantern and cloud pattern in the school colors of the current dominion.
* Rendering uses nearest neighbor sampling with no smoothing.

In the playtest, the Tianxu atlas uses 32 × 32 source cells at half scale. Dominion terrain follows the world tile, including where a streamed window crosses a border. Bridge decks, interior floors, and Maw miasma have their own rendering. School buildings and service fixtures use art anchored to their map tiles. [Current environment art](environment_sprites.md)

Other scenes:
* Card battles, the deck builder, quest log and big menus use a 16:9 canvas of 1920 by 1080, scaled to fit the window.
* Battle backdrops follow the encounter location. Mainland duels use the dominion, settlement, or pass. Hollow Maw battles use the zone, and chapter realm bosses and the final gate use their own scenery. Fighters stand on the foreground shown in each scene, including the stone approach at the rope bridge.
* Dialogue boxes and small menus in the overworld are drawn on the pixel grid so they match the art.
* Scene changes (overworld to battle) use a 0.4 second swirl wipe. Entering a building uses a 0.25 second fade.

Camera:
* The player stays at the exact center of the screen.
* The camera scrolls smoothly as the player steps and stops at the edge of a map so the edge is never shown past.
* Frame rate 60 fps. Game logic runs at a fixed 60 updates per second.

Layers (drawn from back to front):
1. Ground
2. Ground decoration (flowers, cracks, puddles)
3. Objects (trees, walls, rocks, fences). These carry collision.
4. Characters and beasts, sorted by their y position
5. Overhead (tree tops, roofs, bridges)
6. Weather
7. Day and season tint
8. HUD
9. Dialogue and menus

## 3. Controls and Interaction

Movement:
* W A S D or arrow keys move one tile at a time in four directions.
* Hold Shift to run.
* There are no diagonals.

Left click is the main interact button:
* Click on an NPC, sign, door, chest, herb node, Rift Gate or beast to interact.
* Clicking a building door leads to its doorstep. Walking onto the painted threshold or using Interact from the doorstep enters the building. Leaving the interior returns to that doorstep.
* Walk across a road at the town boundary to continue to the corresponding mainland lane. Clicking the roadway opening approaches it and takes the last step across.
* The target must be on a tile next to the player. If the player is farther, the player walks to the nearest free tile next to the target and then interacts. This works up to 24 tiles of path. Beyond that the game shows the text "Too far."
* The player and NPC face each other when interaction or dialogue starts, and their map sprites hold steady idle poses while talking. Angled dialogue portraits face into the screen.
* Pressing any move key or right click while auto walking cancels it.
* Counters, such as shop counters, count as a reach of 2 tiles.
* Clicking on empty ground does nothing. It does not move the player.

Left click inside dialogue and menus:
* Advances text, picks a menu entry, presses a button.
* Holding the left button speeds text up.

Right click:
* Cancels, goes back and closes boxes. Right click on the overworld with nothing open does nothing.

Other keys:
* Esc opens the campaign panel while walking and closes it when open. Use the upper-right × to close it with the pointer. Save Story and Title Screen are in the Menu next to ×.
* M opens and closes the mainland atlas. Choose a dominion on the atlas to see its capital, villages, and visited state.
* Q opens the quest log.
* C opens the card collection and deck builder.
* B opens the bag.
* Space also advances text, for players who prefer the keyboard.

Cursor shapes (so the player knows what a click will do):
* Hand: an item, node or object
* Speech bubble: a person
* Door arrow: a door or exit
* Swirl: a Rift Gate
* Crossed swords: a beast or duelist
* Grey X: out of range or locked

Click priority: UI first, then the object nearest the cursor, then the tile.

### Connected campaign exteriors

The mainland displays the full town and village layouts around their atlas anchors. Each Border Pass occupies a strip across its two dominions. Its approach roads meet the local paths or bridge decks on both sides. The renderer composes a three-by-three chunk window with a terrain fringe for shores and cliff relief. Road openings keep the same lane across the boundary. Four short mainland road joins connect separated stretches, and roadside fixtures, residents, and pickups stay off those joins and gate approaches. The packed-earth approach tapers outdoors, and paved streets begin deeper inside the settlement. Watchhouses, rooftops and bridge rails are visible before the player crosses.

Settlement IDs and local addresses still describe service doors, quest targets and saved progress. Exterior rendering and camera bounds use the world grid, while houses, story rooms and Rift maps use their own entry rules. Older saves in a Border Pass are converted to its new orientation. Old mainland positions inside the expanded settlement footprint recover onto a nearby connected road. [Exterior composition](../data/tianxuExterior.gd) · [Bridge and terrain art](environment_sprites.md)

## 4. Movement Rules

* A step takes 16 frames when walking (about 3.75 tiles per second) and 8 frames when running (about 7.5 tiles per second).
* The player moves from tile center to tile center. Holding a key repeats steps without stopping.
* Turning in place takes 4 frames if the player taps a new direction while standing still.
* Collision uses one flag per tile.
* Ledges let the player hop down one tile in one direction. They can never be climbed.
* Walking into a door or a map edge exit changes maps. No click is needed.
* Walking is free and never uses action slots. Slots are spent as described in section 17.

## 5. World Structure and Scale

Scale: 1 area unit equals 32 by 32 tiles, which is 1,024 tiles.

The Twelve Dominions:
* Each dominion is 100 units, which is 320 by 320 tiles.
* They sit in a grid of 4 columns by 3 rows, giving a 1,280 by 960 tile overworld.
* North row from west to east: Wind, Thunder, Spear, Blade. Middle row: Wood, Palm, Sword, Fist. South row: Water, Earth, Finger, Fire.
* The dominions connect to each other through Border Passes (section 10).
* The east edge of Blade, Fist and Fire is the Seal Wall, a barrier of light that cannot be crossed on foot.

The Hollow Maw:
* 420 units in total, which is 430,080 tiles, or 35 percent of the Twelve Dominions combined.
* It is not part of the walkable overworld grid. It is reached only through Rift Gates.
* It is made of 9 zones. Each zone has 10 depth maps. See section 12 for sizes.

Map types:
* Overworld chunks (the 12 dominions, streamed in 32 by 32 tile chunks)
* Settlement maps (cities and villages)
* Interior maps (buildings)
* Border Pass maps
* Depth maps (the Maw)
* Ascension Maps (mechanics.md section 9)
* Special maps (Prologue gate, Whisper Archive story areas, Throne Maw)

## 6. World Generation Pipeline

Every story uses the corrected authored mainland, settlements, Border Passes, and routes. The conversion validates the region grids against the mainland mosaic and preserves the five repaired river crossings. It translates source terrain into the game’s movement and encounter codes before runtime. Maw depths use a fixed layout seed. The optional signed 64-bit encounter seed is saved as text and controls variation such as route duelist genomes and daily weather.

The mainland builder streams the converted 320 by 320 region rows in 32 by 32 chunks. The authored settlement center stays on the atlas and four nearby mainland approaches lead to the matching town edges. Border Pass entrances keep their authored coordinates. Each dominion has four fixed terrain sites around settlement roads and four larger formations between towns. Groves, meadows, ponds and ridges leave the paved network and building sites clear. Tree stands follow existing forest floor and small gardens break up large paved forecourts while preserving a loop of street around each plot. Route challengers, herbs and Field Art obstacles use nearby open tiles. The map regression checks that the 48 settlements and 17 passes are reachable by road. The campaign retains its nine native Maw layouts and six legacy Playtest maps. [Map adapter and data regeneration](testing.md#corrected-map-regression)

Continuing an existing story restores its saved location when the tile is safe. If the new layout blocks that tile or places a portal there, the game uses the corresponding map’s safe arrival. Mainland recovery returns the player to the road outside their current settlement.

## 7. Biomes by Dominion

Each dominion has a biome that sets its tileset, plants, weather and music. Names follow story.md.

* Blade (Crimson Moon Hall): red clay canyons, iron bamboo, dry riverbeds. Weather: dust.
* Spear (Azure Dragon Lodge): misty river valleys, terraced fields, pine. Weather: fog.
* Sword (Silent Star Pavilion): moonlit highlands, silver grass, pale birch, clear lakes. Weather: clear nights.
* Fist (Titan Gate Temple): granite foothills, boulder fields, snow caps. Weather: wind.
* Palm (Hollow Lotus Convent): lotus marsh, boardwalks, willows. Weather: rain.
* Finger (Needle Void Court): tall stone needles, salt flats, dry lakes. Weather: clear.
* Fire (Ember Throne Sect): volcanic basalt, ash fields, lava rivers and hot springs. The map uses `l` for blocked lava and `~` for water. Weather: ash.
* Water (Nine Springs Hall): lakes, springs, frozen shores. Weather: rain, snow.
* Thunder (Heavenly Tribulation Peak): copper plateau, lightning pylons. Weather: storm.
* Wind (Skyfall Gale Court): open grassland, windmills, a desert near Sandwhisper. Weather: wind, sandstorm.
* Earth (Mountain Bastion Hall): terraced mines, quarries, cave mouths. Weather: dust.
* Wood (Ten Thousand Flowers Garden): thick forest, flower meadows, giant trees. Weather: pollen.

Each biome has placed landscape features, ground tiles, a weather label, and a fallback color. Seasonal palettes and the full prop lists remain design targets.

## 8. Tile Data and Autotiling

Each tile has these fields:
* id and name
* walkable (yes or no)
* water depth (0 none, 1 shallow, 2 deep)
* ledge direction (none, N, E, S or W)
* encounter type (none, or Miasma, which is only used in the Maw)
* interaction type (none, sign, door, chest and so on)
* footstep sound (grass, stone, water, wood)
* overhead flag (draws over characters)

Rules for terrain types:
* Shallow water is walkable only with Wave Step. Deep water needs Sword Flight or Frost Bridge.
* Cliffs block movement. The `L` tile code uses the map's ledge direction to hop down across a cliff edge. Legacy ledges face south.
* Lava, deep void, and tree trunks are blocked. On the mainland `F` marks walkable forest floor and `T` marks a visible trunk. A canopy can cover nearby walkable tiles.
* Updraft tiles (Wind biome and cliffs) carry the player up one cliff level with Glide.

The renderer selects from 21 biome kits with 25 modular cells each, plus shared paving, bridge and wall art. Country roads use packed ground from the dominion’s kit, with stone paving around each settlement. Mainland water uses the same four-frame animation across dominions, with separate lava and void art. Shoreline pieces match cardinal neighbors where available. Bridge rails line the water-facing edges of the continuous deck. Mainland and Border Pass cliffs use rock caps, exposed faces and up to three stepped shelves. The renderer samples the neighborhood beyond the stream window so cliff and shoreline art join at its edges. Hollow Maw ground and liquid retain their own elevation shades. The map tile codes still define movement and depth. Full 47-mask transitions and animated flowers and banners remain design targets.

## 9. Settlement Generation

Eleven capitals use reviewed paintings on a 64 × 64 movement grid. [Galehaven](environment_sprites.md#galehaven-layout) retains the same footprint on the mainland and expands to 256 × 256 for local walking. Its 54 entrances lead to 23 rooms. Paving, stairs, bridges and named door thresholds register to the visible artwork. The source image is drawn with nearest-neighbor sampling. Its roof over the main gate draws above characters while they pass beneath it. Capital NPCs and fixtures leave the full walkable street network connected. Players can click a road or bridge tile within walking range to walk to it. Door placement follows the drawn entrances, and the service ID and return warp are preserved. Village buildings continue to use their authored lots, terrain, and façade profiles.

Each town has four road openings at its actual edges. Capitals use seven tiles across and villages use five. A capital verge connects the painting to the original road mouths. An edge crossing keeps the road’s side and lane. The streamed map and collision grid use the same world transform. [Capital layout](../data/capitalLayouts.gd) · [Map adapter](../data/fixedMapAdapter.gd) · [Art placement profiles](../data/overworldArt.gd)

### Capital streets and interiors

Capitals retain 23 accessible interiors across their sect, market, clinic, training, and residential districts. The corrected plans add other exterior building footprints such as stalls and workshops. Herb plots, courtyards and landmark gardens separate the busy streets from quieter spaces.

The civic court holds the Breakthrough Altar, Rift Gate, notice board, directory, spring and interactive Lantern Tower. Springmere's public district centers on its quay, Starcut's on its garden, and Cinderhold's on its kiln yard. The planned story-driven Lantern Tower visual states include dimming after the Prologue and relighting at Realm 9 Early.

On a new story, the home capital’s Rift Gate court stages the opening conversation. The selected mentor occupies a free neighboring tile during the conversation, then leaves for the seal fracture before the aftermath. After the opening, the home Pillar Hall uses the living instructor as steward; the mentor does not respawn there. [Opening and chapter story](story.md)

The Settlement panel illustrates local destinations and shows their compass districts based on the authored doors. Cultivation, purchases, audiences and tournaments are opened by their in-world attendants. [Settlement service assignments](mechanics.md#3-settlement-services)

### Village (32 by 32 tiles)

Villages retain ten accessible interiors, including the Task Hall, shop, school branch, inn, restaurant and five residences. The corrected plans place those destinations among local farms, ferries, caravan quarters and watch posts. The common area includes a Rift Gate and a notice board. Outdoor instructors and guards occupy fixed posts.

### Interiors

* Houses: 10 by 8 tiles (small), 14 by 10 (middle) or 18 by 12 (large).
* Shops, the Alchemist, the Inn, Restaurant and Clinic: 16 by 12.
* School Hall and Pillar Hall: 24 by 16.
* Each interior uses a fixed template for its building type. Furnishings follow the service or room type and leave the central aisle free. Restaurants have a hearth, two dining areas and a host who describes the local dish. Houses include an indoor resident. The door is on the south wall and acts as the exit.

## 10. Routes, Border Passes and the Seal Wall

Routes:
* The capital approach and the adjacent roadside landmark have fixed terrain framing. Each dominion has one named sign or monument and one persistent supply chest off the main road.
* Settlement mouths and Border Pass approaches carry destination signs. Use Interact while facing a sign or click its visible sprite to approach and read it for free.
* The original route design targeted 30 to 80 tiles between settlements. The authored terrain and road network determine the actual distance.
* Proposed encounter density per route is one duelist per 20 tiles, one visible item per 40 and one hidden item per 120. A side path behind an obstacle is an optional design goal.
* Signs mark each fork and show the destination name.

Border Passes:
* 17 passes in total: 9 between neighbors in a row and 8 between neighbors in a column.
* Each pass is its own 20 by 40 map with terrain from both adjoining schools. Follow the road or bridge opening through the rock or tree line to enter the pass for one action slot. Its far road returns to the next dominion.
* Two fixed roadside landforms give each pass its own scenery. Individual passes use a mix of tree stands, exposed rock, meadow or water while leaving the through-road and arrival positions open.
* A pass has a guard post (2 NPCs), a rest pavilion and 1 to 2 duelists.

The Seal Wall:
* The eastern edge of Blade, Fist and Fire spans 960 tiles. The following scenery and interactions are proposals.
* It is a line of lantern pillars. Beyond it the sky is red and the Maw is faintly visible.
* No one can cross. There is a Fort every 80 tiles with a few NPC guards and a Beast Tide defense spot.
* A wall interaction should describe the Twelvefold Seal and the Pillars who maintain it. Follow the [chapter disclosure rules](chapters.md#presentation-and-spoiler-boundaries).

## 11. Field Arts and Obstacles

Field Arts are movement tricks like the HM moves in Pokemon. Each is tied to a school. A Field Art is unlocked when the player has unlocked that school's Motion card (the home school's at Realm 1, others through the Visitor Trial from Realm 2). The player uses them by left clicking an obstacle that matches an art they own.

* Blade: Vine Cut. Cuts vines and thick brush.
* Spear: Vault. Jumps over low fences and wooden barricades.
* Sword: Sword Flight. Crosses deep water or gaps up to 8 tiles in a straight line.
* Fist: Boulder Push. Moves round boulders one tile at a time.
* Palm: Wave Step. Walks over shallow water.
* Finger: Seal Break. Opens sealed doors and chests that have a seal mark.
* Fire: Burn Brush. Burns brambles and cobwebs.
* Water: Frost Bridge. Freezes up to 6 tiles of water into ice for 60 seconds. Marked Frost Bridge spots in the Water Dominion lie on shallow banks with dry access and deep water ahead.
* Thunder: Spark. Powers dead lightning pylons, which opens gates.
* Wind: Glide. Rides updraft tiles up one cliff level.
* Earth: Rock Smash. Breaks cracked rocks.
* Wood: Sprout Bridge. Grows vines over gaps of up to 3 tiles.

Rules:
* Obstacles never block the main network (section 6 step 11).
* About 1 obstacle per 25 route tiles. They guard side branches, hidden hollows, Treasure Caches and shortcuts.
* The best hollows need two different arts.
* A used obstacle stays open for the rest of the game.

## 12. The Hollow Maw Generation

Layout for each zone:
* Zone sizes in units: 1 is 20, 2 is 25, 3 is 30, 4 is 35, 5 is 40, 6 is 45, 7 is 55, 8 is 70 and 9 is 100.
* Each zone has 10 depth maps of equal size. One depth map covers zone units times 102.4 tiles (the zone's tiles divided by 10), and it is a square, so its width and height equal the square root of that number.
* Depth map sizes: Zone 1 is 45 by 45, Zone 2 is 51 by 51, Zone 3 is 55 by 55, Zone 4 is 60 by 60, Zone 5 is 64 by 64, Zone 6 is 68 by 68, Zone 7 is 75 by 75, Zone 8 is 85 by 85 and Zone 9 is 101 by 101.

Generation style by zone:
* Open fields (Zones 1, 2, 3, 5): noise based fields with ponds, bone piles and rock clusters.
* Cave (Zones 4, 6): cellular automata. Start with 45 percent walls, run 4 smoothing passes.
* Ruin (Zone 7): rooms and corridors from splitting space into rectangles. Rooms hold shelves and ink pools.
* Void (Zone 8): floating islands joined by bridges that generate during the map build.
* Throne (Zone 9): a hand drawn map with corridors that only opens for the final act.

Tile palettes by zone: 1 ash grass and dry bone, 2 black marsh and roots, 3 crystal shards, 4 basalt and lava, 5 black water and floating isles, 6 giant bone ridges, 7 ruined library, 8 broken sky and void, 9 red stone and flesh.

Steps for each depth map:
1. Build the base layout. Retry up to 8 times if the largest connected area is below 70 percent of the walkable tiles.
2. Place the Rift Anchor (7 by 7 platform) on the edge of the largest area. This is where the player appears, and clicking the anchor returns the player to the settlement gate they came from.
3. Place Miasma patches (red mist ground) over about 15 percent of the walkable tiles using noise.
4. Place resource nodes at about 1 per 250 walkable tiles.
5. Place chests at 1 per 800 tiles and hidden items at 1 per 1,200.
6. Spawn beasts (section 13).
7. For depth 10, find the farthest reachable tile from the anchor and build the Depth Lord arena there.

Depth layouts use the same internal layout seed in every story. Beasts, nodes and chests refresh at each day change (section 17).

The playtest applies cave miasma after shaping the cave and reserves the entry corridor. Regular beast spawn tiles are chosen from the Rift Anchor's reachable component.

Click a Rift Gate to open the Maw preview grid. Pick a region and depth to arrive at that map’s Rift Anchor. Locked regions show a padlock and their unlock requirement. Leaving is free. [Maw access rules](mechanics.md#6-the-hollow-maw-zones-and-depths)

Quick Hunt uses the selected region and depth. It skips walking and starts one battle against a random beast of that depth, using the same slot cost.

## 13. Beast Generation

Clans: 12 clans match the 12 schools. Each has a base creature.
* Blade: Gashfang wolf
* Spear: Thornback boar
* Sword: Razorwing crane
* Fist: Stonehide ape
* Palm: Lotus serpent
* Finger: Needle spider
* Fire: Emberhide drake
* Water: Tidecoil eel
* Thunder: Stormhorn ram
* Wind: Galetalon hawk
* Earth: Quakeback tortoise
* Wood: Briarhorn stag

Species:
* Each clan has one species per zone, which is 108 in total. The name is the zone prefix plus the creature. Prefixes: Ashgrass, Hollowroot, Glasshide, Cinder, Drowned, Fangspine, Whisper, Voidtooth, Throne.
* Voidtooth’s Earth and Fist beasts also carry the Armored prefix. They share the local Depth Lord’s opening Stone Skin. The [Hollow Maw rules](mechanics.md) describe the Spear challenges and the distinct Fangspine material trials.
* The size class grows with the zone: small (16 by 16) for Zones 1 to 3, middle (32 by 32) for Zones 4 to 6, large (48 by 48) for Zones 7 to 9.
* Art is made with 12 base sprites in 3 sizes, recolored per zone (9 palettes), plus small overlays such as horns and flames.

Stats and deck:
* Regular Maw encounters use a reviewed offline profile for the chosen school and zone when available. Otherwise the encounter seed selects a fixed tactical preset. Depth Lords retain their authored decks and stats. [Combat profiles](combat_ai.md#reports-and-deployment)
* Its stage index comes from the depth rule in mechanics.md section 6. Stats scale with B(k).
* Minimax reads tactical weights from the selected profile. The campaign never trains or mutates a genome.

Spawn rules:
* Count per depth map: walkable tiles divided by 150, with a minimum of 8 and a maximum of 60.
* Each depth mixes 3 clans (chosen once per depth when the world is made).
* Spawn tiers: Common 90 percent, Elite 8 percent (glowing outline, Alpha suffix, 2 times the drop rolls) and Wandering Spirit 1 percent (appears in the third slot of the day only, its first Comprehension roll always succeeds). The remaining 1 percent is empty.
* Each of Zones 1–8 has one named Depth Lord at Depth 10. In order they are the Ash Wolf King, Poison Root Hydra, Crystal Lizard, Kharuz, Black Water Leviathan, Fangspine Trial Guardian, Vezhar and Void-Fanged Horror. The guardian uses the bone dragon artwork. Nhalira remains an ally and witness. Zone 9 belongs to the final quest. Quick Hunt and the walking map use the same clan names and Lord roster. [Hunt rewards](mechanics.md)

Overworld behavior:
* States: Sleep, Idle, Wander (random walk within 4 tiles of home), Alert, Chase and Return.
* Sight range: Common 3 tiles, Elite 5, Lord 7, in a 90 degree cone in front.
* Chase speed equals the player's walking speed, so running escapes it. A beast gives up after 12 tiles and returns.
* Contact starts a battle. The beast acts first and the player gets the second player Qi bonus.
* Ambush: left clicking a sleeping or back turned beast that stands next to the player starts a battle where the player acts first and the beast gets the Qi bonus. This is my Decision.
* The fighter who goes second also starts with the Shield defined in the [current battle rules](mechanics.md#current-battle-rules-and-controls). The current hunt flow still uses the player as opener while contact and ambush priority are pending.

Miasma encounters (like tall grass):
* After 4 steps on Miasma, each step has an 8 percent chance of starting a battle against a random beast of the depth. It is guaranteed by 20 steps.
* Warding Incense turns this off for 100 steps.

Every battle costs 1 action slot (mechanics.md section 4).

Beast Tides:
* A tide has 5 waves with 4, 5, 6, 7 beasts, and wave 5 adds one Elite.
* Stage index for tide beasts equals the player's current stage minus 1 (Decision).
* Each wave is one battle and costs 1 slot, so a tide uses 5 slots. The player may fight them across days.

## 14. NPC Generation

NPC groups:
* Story NPCs: the 12 Pillars, the 12 Instructors, the recurring refugee, healer and archive cast. They are fixed and never generated.
* Service NPCs: Alchemist, Healer, Innkeeper, Shopkeepers, Altar Keeper, Librarian, Meditation Master, Gatekeepers, Task Givers.
* Disciples: students of the dominion's school (outer disciples, inner disciples, elders).
* Villagers: ordinary mortals.
* Wanderers: visiting cultivators from other dominions.
* Duelists: any NPC who fights (section 16).

Population:
* City: two stationed gate wardens, a sect disciple, market steward, training instructor, apothecary assistant, gardeners and a visitor have outdoor posts. The Pillar, Instructor, shop staff, restaurant host and household residents work or live indoors.
* Village: a gate warden, market steward, training instructor and kitchen gardener have outdoor posts. The task giver, school instructor, other service staff and household residents are inside. Outdoor posts are spaced and kept off doors and gate arrivals.
* Border Pass: 2 guards and up to 2 wanderers.
* Disciple ranks in each school roster: outer 60 percent, inner 25 percent, elders 8 percent, instructors and others 7 percent.

NPC data:
* id, name, dominion, settlement, role, rank, age group (child, adult, elder)
* appearance, traits, schedule
* home building, dialogue pool
* duelist flag and genome id
* rematch timer, shop stock id, quest flags

Names:
* Family name from a pool of 60 and given name from a pool of 120 syllable pairs, following Chinese style naming.
* Each school has a sect syllable that outer and inner disciples put in their given name: Blade Xue, Spear Long, Sword Xing, Fist Tai, Palm Lian, Finger Zhen, Fire Yan, Water Quan, Thunder Lei, Wind Feng, Earth Shan, Wood Hua.
* Names are unique across the world. Collisions are rerolled.

Appearance (a layered sprite, 16 by 32 pixels, 4 directions and 3 walking frames):
* Body: 6 (3 builds, 2 base looks)
* Hair: 14 styles in 8 colors
* Robe: 12 schools, each with 2 rank palettes (outer and inner), plus plain clothes for villagers in 6 palettes
* Accessory: 12 school emblems, plus extras such as hats, satchels and hairpins

Traits (3 axes, 3 values each):
* Warmth: warm, neutral or cold
* Courage: brave, steady or timid
* Rumor: knows nothing, has heard of the gate fracture, or suspects Rift contamination. Ordinary NPCs never know or announce the protagonist's true origin before the final quest.

Rumor stage grows with the player's realm: Realms 1 to 3 only the Pillars know. Realms 4 to 6 about 20 percent of NPCs have heard rumors. Realms 7 to 9 about 60 percent do. Hardliner Pillars always know.

Dialogue selection, from highest priority to lowest:
1. Quest dialogue for the player's current quest
2. Event lines (Beast Tide, tournament, Clock omen)
3. Rumor lines (if rumor stage is above 0)
4. Reputation lines (the player's Reputation with that dominion)
5. Weather and season lines
6. Role lines (4 to 6 per role)
7. The NPC's signature line (always fixed, 1 per NPC)

The same line is not repeated within 3 conversations.

Schedules:
* Each NPC has a place for each of the three day slots (Morning, Afternoon, Evening). Example: a disciple trains in the courtyard in the morning, works in the library in the afternoon and rests at the dormitory in the evening.
* When the slot changes, NPCs that are not in view move to their next place at once. NPCs in view walk there.
* Shops are open in the first two slots. The Inn is busy in the third.

Death and injury:
* NPCs never die from beast attacks except in scripted story events. Injured NPCs stay in the Clinic for 3 days.

## 15. School Generation

The 12 schools are fixed content. Each capital has its own school, academy and training districts. A school branch and a smaller training ground serve each village.

Campus layout (inside the city, about 40 by 24 tiles):
* Gate Arch with the school banner
* Training Court (Sparring Ring)
* School Hall (Instructor and card quests)
* 2 Dormitories
* Library
* Alchemy House
* Pillar Hall at the back of the campus
* Memorial Garden. In the home school, after the Prologue, it holds the mentor's grave.

Each sect court uses its school's front-facing hall sprite. Inns, clinics and houses share service façades with fixed placements and color accents. The gate arch and memorial for the home mentor remain story targets.

School data:
* name, sect syllable, primary and secondary colors, banner icon
* architecture style, home biome
* the Pillar, the Instructor and the field art
* a frontline flag (true for Blade, Fist, Fire)
* a sparring doctrine, which sets how its Elders pick their decks

School colors:
* Blade crimson and black, Spear azure and silver, Sword silver and navy, Fist brown and gold, Palm lotus pink and white, Finger violet and grey, Fire orange and charcoal, Water teal and white, Thunder yellow and copper, Wind pale green and cream, Earth ochre and grey, Wood green and rose.

Reputation presence in the world:
* At Reputation 0 to 1 the gatekeeper asks for a visitor pass at the school gate. The pass is free and takes 1 click.
* At Reputation 3 and above, outer disciples greet the player.
* At Reputation 5 the Pillar invites the player to the Pillar Hall.

## 16. Duelists and Encounters

Duelists are NPCs who challenge the player to a card battle.

Placement:
* On routes and Border Passes at 1 per 20 tiles. In cities, only Elders in the Sparring Ring and tournament entrants.
* Rank: Disciple (most), Senior (some) and Master (rare, 1 per route at most).

Sight:
* A duelist with sight range 3 to 5 tiles faces a direction. If the player steps into the line, an exclamation mark appears for 0.5 seconds and the duelist walks over. After a click to advance the dialogue, the battle starts. Duelists who face a wall or sit down can also be started by a left click.

Genome and level:
* A route duelist uses a profile for the local school and the adjusted realm. The NPC's identity determines a stage offset of -2, -1 or +1, clamped to stages 1 through 27. The world seed, NPC and rematch count select a fallback style when no champion is bundled.
* The duelist stays at that stage until the rematch.
* Rematches use the current adjusted stage and school profile. A rematch can change the fallback style.

Rules:
* Each duelist battle costs 1 slot.
* Winning a duel on a route or in a Border Pass shows the result and rewards over the same tile. Dismiss the result to resume walking.
* Rewards follow the XP multiplier from the notes. Elders in Sparring Rings give extra Comprehension chance but no Spirit Stones.
* Pillars and story NPCs cannot be fought, except at story duels.
* Losing sends the player to the last visited settlement, where the player recovers and sees the result. The battle still costs its action slot.

## 17. Time, Day, Seasons and Weather

Time (follows mechanics.md section 4):
* A day has 3 action slots: Morning, Afternoon and Evening. The screen tint changes with the current slot: bright, warm and dusk blue.
* Slots are spent by meditation, a battle, and arriving at a new settlement or Border Pass. Walking, talking, shopping and opening menus are free.
* A trip is charged when the player arrives, not when they leave. Turning back before arriving costs nothing.
* When all 3 slots are used, a night scene plays, the day count rises and the day starts at Morning. If the player is on a route, the screen shows a short camp scene. If the player is in the Maw, all beasts disappear and respawn behind a fade.
* Seclusion and breakthrough waits advance many days at once and show a short montage.

At every day change:
* Beasts, herb nodes and chests refresh. Opened treasure caches never refresh.
* Weather is rolled.
* NPC schedules reset.
* Events are checked (section 18).

Seasons (by day of the year, 365 days):
* Spring 1 to 91, Summer 92 to 182, Autumn 183 to 273, Winter 274 to 365.
* Each biome has a palette for each season. Winter freezes small ponds so they can be walked on, except in Fire.
* Some herbs only grow in one season.

Weather (rolled for each dominion each day from its biome list, with a stable seed):
* Clear, rain, storm, snow, fog, dust, ash, wind, pollen.
* Weather is mostly cosmetic. Rain and storm slow nothing. It does affect which herb nodes appear and some NPC lines.
* Weather never changes combat.

Clock omens (from the Great Breach countdown):
* At 10 years left, the sky has a faint red edge at dusk.
* At 5 years left, the Breach Bell tolls once at the start of each day.
* At 1 year left, the sky stays red and NPCs speak of the end.

## 18. World Events

* Beast Tide: every 30 days a random village is attacked. See section 13.
* Market Day: every 10 days merchants set up stalls in cities, and shops offer rare stock.
* Tournament: every 90 days each city holds a bracket of 3 duels against genome NPCs. A win gives +1 Reputation (once per 90 days) and a prize.
* Lantern Rite: the Pillar Hall holds a ceremony at the start of each year. It is a small cutscene with story updates.
* Story events: the opening and nine realm chapters use the saved main-quest sequence in `ChapterStory` and `ChapterProgress`. Chapter 1 connects each home capital's Inn to the Relief Shelter and Mill Road. The intact or cleared barricade, rescued families, and repaired ward follow quest progress. The archive and Void Relic scenes preserve the mystery, and the final quest reveals the origin. [Quest and scene rules](chapters.md)
* Chapters 2–6 use separate sites connected by named doors inside local capital service buildings. Each return uses the same doorway. The middle campaign changes the registry, furnace, lakeside reserve stores, Fangspine crossing and archive as each chapter resolves. Revisiting reads the current saved story state. [Regional routes](chapters.md#chapters-26--regional-routes)
* Chapters 7–9 lead through the home Relief Council and Needlegate tribunal to the Outer Witness Line. The final story entrance checks the four confirmed wards and cultivation. The Throne passage opens onto a separate homecoming, watch or retreat area according to the chosen oath. [Final route](chapters.md#final-quest-and-revelation)

## 19. Items, Nodes and Treasure Placement

Nodes (click to gather, respawn at day change):
* Herbs for pills
* Ore and Mountain Stones
* Spirit Seeds
* Qi Essence springs: one per element. Six elements, six springs. Each spring sits in its element's dominion, behind a guarded hollow.
* Wind Spirits and Lightning Stones in the Maw zones named in quests.

Treasure:
* Each of the eight huntable Depth Lords grants a Maw Treasure and a Depth Lord Core on victory. Regular deep hunts can also grant Maw Treasures.
* Each dominion has 3 Treasure Caches in hidden hollows (36 total).
* Some quests give a Treasure (see mechanics.md section 8).
* Repeated hunts can supply the treasures required for realm gates.

Chests and hidden items:
* Chests may hold Spirit Stones, pills, herbs and sometimes a rare card pack.
* Hidden items are shown as a faint sparkle only when the player is within 2 tiles.

## 20. Quest and Reputation Hooks in the World

* The School Hall gives card unlock quests. The home School Hall and village branches use a registrar. The chosen school's named instructor stays at the home Pillar Hall after the opening. [Settlement services](mechanics.md#3-settlement-services)
* Each village has one Task Giver who offers one task with a template: Defend (Beast Tide), Fetch (gather nodes), Escort (walk with an NPC along a route), Deliver (carry a message to another settlement) or Find (a missing NPC in a hollow).
* Each dominion always has at least one Defend, one Fetch and one other.
* A task gives +1 Reputation once. The player can repeat it after 30 days for Spirit Stones only.
* Quest items only spawn in their target place while the quest is active.
* A gold diamond identifies the next main quest door, contact or object. The map uses an arrow and tile distance for offscreen waypoints. Town Directory pins can temporarily guide the player to any building with an interior.

## 21. HUD and Town Map

The current overworld HUD uses jade panels and brass accents shared with the campaign menus. The location plaque shows the area, weather, time of day, remaining action slots and the map shortcut. The campaign profile header shows realm, stage XP, Spirit Stones and the Great Breach countdown.

* The right-side overworld tracker separates the Main Quest from active Side Quests. It shows up to two side quests at a time. Open the quest log with Q for the full list.
* Nearby doors and landmarks display names. The Town tab shows a local map with the current position and building entrances. Selecting a pin sets a walking waypoint. **Follow Main Quest** restores objective guidance.

World Map (M key):
* Shows the 12 dominions, 17 marked Border Passes, all 48 settlement locations, and the player's current mainland position or nearest portal.
* Select a dominion with the pointer or use the arrow keys when the atlas has focus. The detail panel lists its settlements and visited status, and the atlas legend shows the marker art used for capitals, villages, passes and the player. Visit an unlocked Lantern Tower at Realm 4 or later to travel to a previously visited capital for one action slot.
* Rift Gate menus show the Maw zones and available depths.

## 22. Audio

* Each dominion has one day theme and one night theme, in the instrument style of its school (Blade drums, Water flute, Thunder percussion and so on).
* Cities and villages have their own softer theme.
* The Maw has one theme per zone.
* Routes use a short travel loop.
* A bell sound plays when the Great Breach countdown reaches an omen threshold.
* Footstep sounds follow the tile footstep field.
* Interface sounds: click, cancel, quest accepted and quest done.

## 23. Saving, Streaming and Performance

Saving:
* Save the encounter seed and only the changes: opened chests, used obstacles, collected nodes, NPC states, rematch timers, beast kill times, quest flags and the day count. Chapter state additionally records the pending dialogue, mission/boss victories, completed resolutions and ascent transactions. [Save recovery](chapters.md)

Streaming:
* Chunks of 32 by 32 tiles. Keep the player's chunk and the 8 around it loaded, and prepare the next ring when the player is within 16 tiles of a chunk edge. Unload chunks that are 3 or more away.
* World startup reads the compact portal index. The first visit loads the dominion’s terrain and placements, and chunk streaming slices the prepared rows. Measure the 5 ms chunk target separately from region loading and complete walking-window work. [Streaming measurements](testing.md#campaign-candidate-verification)
* At most 120 active NPCs and beasts are updated at a time. NPCs outside the loaded area only keep their schedule and do not move.
* Click to interact path finding uses A star limited to 400 nodes.
* Texture atlas limit: 2048 by 2048 per biome.

Generation time target: under 10 seconds for the whole world on a middle range PC.

## 24. Asset Counts (estimate)

* Biome tilesets: 12 overworld and 9 Maw, with 4 season palettes for each overworld biome
* Building exteriors: 12 architecture styles with about 10 building types each
* Interior tilesets: 6
* NPC sprite parts: 6 bodies, 14 hair styles, 12 school robes with 2 palettes, 12 emblems
* Beast sprites: 12 clan bases in 3 sizes, 4 directions and 3 frames, with 9 palettes
* UI: dialogue box, cursors, HUD, Town Map
* Effects: weather (9), swirl wipe, exclamation mark, sparkle, Rift Gate glow

## 25. Values to Playtest

* Walk and run speed (the wider 30 tile view may need faster steps) and the 480 by 270 resolution
* Auto walk limit of 24 tiles, encounter chance of 8 percent and grace of 4 steps
* Obstacle density and side branch frequency
* Duelist offsets (minus 2, minus 1, plus 1), rematch time of 7 days
* Beast density (1 per 150 tiles) and elite rate of 8 percent
* Tide frequency of 30 days, tournament frequency of 90 days
* NPC counts per city and village
* Generation time and chunk loading distance

## 26. Original build order

This sequence records the prototype plan. The current campaign already connects all twelve dominions. See the [remaining work](README.md#remaining-work-and-verification) for current priorities.

1. Tile map, movement, camera and left click interaction on a test map
2. Dialogue box, doors and map connections
3. Chunk streaming and the generator for one dominion
4. Settlement generator and interiors
5. NPC generation, schedules and dialogue
6. Rift Gate, Maw depth map generation and beasts
7. Duelists, Field Arts and obstacles
8. Time, weather, seasons and events
9. All 12 dominions, Border Passes and the Seal Wall
10. Audio, art pass and playtest
