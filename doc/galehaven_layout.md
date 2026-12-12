# Galehaven layout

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

## Verification

Run `godot --headless --path . --script res://tests/testMaps.gd` to check entrances, residents, fixtures and all four roads on the walking grid. The mainland check verifies Galehaven’s street data and art alignment in the streamed window. Other capitals use the registered painted image. Run `godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --finale --wind` to exercise all nine chapters from Galehaven.

After importing in Godot, run
`godot --headless --path . res://tests/exteriorRunner.tscn`.
Run `godot --headless res://tests/galehavenDensityProof.tscn` to reconstruct every close-view chunk, check the cumulative texel count, and verify texture installation and release when scrolling.

The exterior runner checks road connectivity, the path to all 54 entrances, the
story room IDs, the render layers, and an actual south-gate crossing.

## High-resolution drawing checkpoint

Run `python3 tools/draw_galehaven_3840.py Galehaven_3840_Blockout.png`
with Pillow to render a 3,840 × 2,880 review blockout from authored geometry.
The blockout checks connected pavement and entrance positions in image
space. The playable map continues to use the existing Godot renderer.

Run `godot --path . --rendering-method gl_compatibility res://tests/galehavenPixelProof.tscn`
with a display to render the native city without actors or UI. The scene
writes Galehaven_Native_Godot.png one directory above the project and
compares every RGB component to the source resource.

## Player scale measurements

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

## Gameplay rendering and route checks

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

## Approved close-view art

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
