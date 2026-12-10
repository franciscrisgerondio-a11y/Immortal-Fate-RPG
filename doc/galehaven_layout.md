# Galehaven layout

Godot reconstructs the submitted 1,448 × 1,086 design from its decoded
RGB values in `data/galehavenColors.res`. Each source pixel supplies one
colored unit square. MultiMesh batches group nearby squares for culling.
The renderer assigns each square to ground, an actor-sorted structure, or
an overhead section using approximate footprint masks. The city fits the
existing 1,024 × 768 world-space bounds. Gameplay zoom affects sampling.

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

After importing in Godot, run
`godot --headless --path . res://tests/exteriorRunner.tscn`.
The runner checks road connectivity, the path to all 54 entrances, the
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
Select a visual priority before changing the art or finalizing navigation
and occlusion against it.
