"""Compile the corrected atlas into native terrain records. Requires Python 3."""

import argparse
import base64
import json
from pathlib import Path
import struct


SCHOOLS = "wind thunder spear blade wood palm sword fist water earth finger fire".split()
TERRAIN = {
    "g": ".", "G": "g", "d": ".", "t": "q", "s": ":", "p": ":", "P": ":",
    "S": ",", "b": "=", "f": "F", "j": "g", "_": ".", "^": "#", ":": ":",
    "o": ".", "F": "T", "~": "~", "l": "l", "v": "W", "X": "#",
}
WALKABLE = frozenset(".g:,=F")
TILE_IDS = str.maketrans(TERRAIN)


def read(directory, map_id):
    source = directory / f"{map_id}.json"
    record = json.loads(source.read_text(encoding="utf-8"))
    if record["id"] != map_id or record["schema_version"] != 2:
        raise ValueError(f"{source}: invalid ID or schema")
    return record


def validate(record, size, atlas_size):
    map_id = record["id"]
    width, height = size
    rows = record["rows"]
    if (record["width"], record["height"]) != size or len(rows) != height:
        raise ValueError(f"{map_id}: invalid dimensions")
    if any(len(row) != width or set(row) - TERRAIN.keys() for row in rows):
        raise ValueError(f"{map_id}: invalid terrain rows")
    visual = base64.b64decode(record["visual_tiles_le16"], validate=True)
    if len(visual) != 2 * width * height or any(i >= atlas_size for (i,) in struct.iter_unpack("<H", visual)):
        raise ValueError(f"{map_id}: invalid visual atlas indices")

    def cell(point):
        x, y = point
        if not (0 <= x < width and 0 <= y < height):
            raise ValueError(f"{map_id}: {point} is out of bounds")
        return TERRAIN[rows[y][x]]

    if cell(record["spawn"]) not in WALKABLE:
        raise ValueError(f"{map_id}: blocked spawn")
    for placement in record["placements"]:
        cell(placement["tile"])
        if placement["kind"] == "building":
            x, y, w, h = placement["footprint"]
            cell((x, y))
            cell((x + w - 1, y + h - 1))
            if cell(placement["door"]) not in WALKABLE:
                raise ValueError(f"{map_id}: blocked building door {placement['name']}")
    for portal in record["portals"]:
        if cell(portal["tile"]) not in WALKABLE:
            raise ValueError(f"{map_id}: blocked portal {portal['id']}")


def write(output, record):
    map_id = record["id"]
    fields = ("spawn", "placements", "districts")
    metadata = {field: record[field] for field in fields}
    metadata["portals"] = [portal for portal in record["portals"] if not portal["preview_only"]]
    write_resource(output / f"{map_id}.tres", metadata, (row.translate(TILE_IDS) for row in record["rows"]))


def write_resource(path, metadata, terrain=()):
    def encode(value):
        return json.dumps(value, ensure_ascii=False, separators=(",", ":"))

    rows = ",\n".join(encode(row) for row in terrain)
    payload = (
        '[gd_resource type="Resource" script_class="FixedMapRecord" load_steps=2 format=3]\n\n'
        '[ext_resource type="Script" path="res://data/fixedMapRecord.gd" id="1"]\n\n'
        f'[resource]\nscript = ExtResource("1")\nrows = PackedStringArray(\n{rows}\n)\n'
        f'metadata_json = {encode(encode(metadata))}\n'
    )
    path.write_text(payload, encoding="utf-8", newline="\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pack", type=Path)
    parser.add_argument("--output", type=Path, default=Path("data/fixed_maps"))
    args = parser.parse_args()
    directory = args.pack / "map_data"
    world = read(directory, "tianxu_world")
    # The atlas metadata, rather than its visual PNG, defines valid indices.
    registry = json.loads((args.pack / "art" / "registry.json").read_text(encoding="utf-8"))
    atlas_sizes = registry["slot_counts"]
    validate(world, (1280, 960), max(atlas_sizes.values()))
    records = {}
    for index, school in enumerate(SCHOOLS):
        region = read(directory, f"region_{school}")
        x, y = index % 4 * 320, index // 4 * 320
        if region["rows"] != [row[x:x + 320] for row in world["rows"][y:y + 320]]:
            raise ValueError(f"{school}: region differs from the world mosaic")
        records[region["id"]] = (region, (320, 320))
        for suffix, side in [("city", 64), *((f"village{i}", 32) for i in range(1, 4))]:
            town = read(directory, f"{school}_{suffix}")
            records[town["id"]] = (town, (side, side))
    for index, school in enumerate(SCHOOLS):
        neighbors = []
        if index % 4 != 3:
            neighbors.append(index + 1)
        if index < 8:
            neighbors.append(index + 4)
        for neighbor in neighbors:
            border = read(directory, f"pass_{school}_{SCHOOLS[neighbor]}")
            records[border["id"]] = (border, (20, 40))
    for record, size in records.values():
        validate(record, size, atlas_sizes.get(record["terrain_theme"], max(atlas_sizes.values())))
        for portal in record["portals"]:
            if portal["preview_only"]:
                continue
            destination, (width, height) = records[portal["to"]]
            x, y = portal["arrival"]
            if not (0 <= x < width and 0 <= y < height) or TERRAIN[destination["rows"][y][x]] not in WALKABLE:
                raise ValueError(f"{portal['id']}: blocked or invalid arrival")
    args.output.mkdir(parents=True, exist_ok=True)
    for record, _size in records.values():
        write(args.output, record)
    links = {
        map_id: [portal for portal in record["portals"] if not portal["preview_only"]]
        for map_id, (record, _) in records.items() if map_id.startswith(("region_", "pass_"))
    }
    write_resource(args.output / "world_links.tres", links)
    print(f"Imported {len(records)} campaign maps. The mainland is stored once in the 12 region records.")


if __name__ == "__main__":
    main()
