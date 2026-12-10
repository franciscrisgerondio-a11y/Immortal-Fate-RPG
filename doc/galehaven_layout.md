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
