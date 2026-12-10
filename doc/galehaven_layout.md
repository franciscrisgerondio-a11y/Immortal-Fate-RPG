# Galehaven layout

Galehaven's exterior is drawn directly in Godot from integer-pixel spans and
shapes. Paving, masonry, timber, roofs, stair treads, waterways, garden beds,
and the boat are assembled from code-defined pieces. The city renderer uses
the original concept as a placement guide and has no map atlas or city art
image dependencies. The artwork is a simplified redraw of the concept.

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
