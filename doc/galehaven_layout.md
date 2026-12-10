# Galehaven layout

Galehaven occupies a fixed 64 × 64 movement grid with 16 world pixels per tile.
The main roads use three movement tiles, or 48 world pixels. The existing
mainland seams retain their wider approaches. Standard door façades are 32
world pixels high, matching the character's nominal standing height.

The central teleportation plaza connects every district. Roads and narrower
door approaches link 54 entrances and four perimeter gates. The northern
avenue splits around the City Lord's Mansion. The southeast district uses
bridges for paths over water. The original 23 story room IDs and service names
are preserved.

The renderer assembles façades, roofs, stairs, walls and gates from small
transparent PNG modules. Gates have solid pier tiles and overhead beams.
Design Anchors shows building lots and major landmarks. Gate Walkthrough
tracks a northbound crossing of the south gate.

The fixed coordinates are in [the Galehaven layout](../data/galehavenLayout.gd).
The modules live in [the block kit](../assets/galehaven_blocks/). To regenerate
them with Python and Pillow, run `python3 tools/bake_galehaven_blocks.py` from
the repository root.

## Verification

After importing the project in Godot, run
`godot --headless --path . res://tests/exteriorRunner.tscn`. The runner checks
the path from the plaza to every entrance and gate, the story room IDs,
render-layer separation, and the south-gate walkthrough.
