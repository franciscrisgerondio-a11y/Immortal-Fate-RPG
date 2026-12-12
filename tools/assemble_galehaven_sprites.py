"""Bake the approved Galehaven sprite sheets at their registered design positions."""

import argparse
import json
import re
from io import BytesIO
from pathlib import Path
from zipfile import ZipFile

from PIL import Image, ImageDraw

CANVAS = (1263, 1245)

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "assets/capital_maps"
SHEETS = (
    ("Galehaven Civic Archive Sprite Sheet.png", ((495, 861), (540, 852), (473, 848))),
    ("Galehaven arena and terrace sprites.png", ((449, 850), (425, 828), (438, 807))),
    ("Galehaven Houses and Market Sprite Sheet.png", ((510, 760), (435, 816), (435, 802))),
    ("Galehaven Workshops and South Gate.png", ((459, 845), (430, 942), (539, 767))),
    ("Galehaven Gate, Galleries, and Stalls.png", ((575, 1038), (468, 1021), (517, 996))),
)
# Native pixels of the reviewed map. These are art bounds, not collision tiles.
ENVIRONMENT = {
    "avenue": [(601, 468, 655, 485), (575, 630, 686, 704)],
    "courtyard": [(1010, 259, 1140, 369)],
    "medallion": [(565, 489, 698, 623)],
    "stairs": [(573, 273, 686, 378), (574, 395, 685, 439), (573, 704, 685, 774)],
    "mossy-grass": [(218, 358, 263, 392)],
    "shallow-water": [(172, 162, 258, 194)],
    "deep-water": [(330, 1102, 494, 1164), (756, 1092, 947, 1152)],
    "lily-pond": [(163, 855, 310, 939), (1104, 828, 1181, 865)],
    "bank-north": [(159, 1033, 310, 1094), (870, 1033, 1021, 1094)],
    "bank-east": [(528, 1096, 565, 1221)],
    "bank-corner": [(691, 1167, 757, 1230)],
    "bridge-deck": [(581, 1059, 684, 1244)],
    "blossom-tree": [(85, 14, 142, 84), (475, 199, 533, 264), (861, 376, 906, 435),
                     (41, 212, 95, 281), (231, 314, 277, 372), (945, 165, 999, 225),
                     (481, 660, 537, 721), (721, 767, 770, 824), (1001, 841, 1055, 897)],
    "windbreak-tree": [(18, 474, 72, 521), (827, 910, 871, 954),
                       (0, 68, 90, 157), (40, 119, 116, 194), (262, 12, 355, 104),
                       (319, 8, 420, 109), (403, 29, 484, 120), (826, 0, 928, 107),
                       (907, 25, 1009, 127), (1139, 9, 1251, 127),
                       (1184, 206, 1263, 301), (0, 687, 45, 756),
                       (36, 900, 117, 985), (1122, 925, 1210, 1002)],
    "willow": [(255, 851, 304, 913)],
    "lotus-cluster": [(187, 895, 238, 925), (827, 1106, 884, 1152)],
    "moss-rock": [(318, 1101, 369, 1159)],
    "flower-planter": [(499, 482, 520, 505), (734, 482, 755, 505)],
    "stone-lantern": [(539, 1052, 561, 1094), (690, 1052, 712, 1094)],
    "waystone": [(99, 901, 118, 940)],
    "stone-railing": [(756, 355, 887, 376)],
    "cliff-ledge": [(122, 21, 179, 155), (222, 6, 283, 116)],
    "waterfall": [(173, 0, 269, 195)],
    "bridge-rail": [(408, 1031, 518, 1053), (749, 1031, 859, 1053)],
}
FIXTURES = {"flower-planter", "stone-lantern", "waystone", "stone-railing", "bridge-rail"}
CANOPIES = {"blossom-tree", "windbreak-tree", "willow"}
SOFT_EDGES = {"deep-water", "shallow-water", "lily-pond", "mossy-grass", "avenue",
              "courtyard", "bank-north", "bank-east", "bank-corner"}


def cleaned(image):
    image = image.convert("RGBA")
    alpha = image.getchannel("A").point(lambda value: 0 if value < 135 else 255)
    image.putalpha(alpha)
    bounds = alpha.getbbox()
    if not bounds:
        raise ValueError("Empty sprite")
    return image.crop(bounds)


def feather_edges(image):
    width, height = image.size
    radius = min(14, width // 4, height // 4)
    alpha = Image.new("L", image.size)
    alpha.putdata([
        min(255, 255 * min(x, width - 1 - x, y, height - 1 - y) // radius)
        for y in range(height) for x in range(width)
    ])
    image.putalpha(alpha)


def building_sprites(directory):
    for (name, row_splits), y_splits in zip(SHEETS, ((385, 865), (435, 820), (460, 835), (380, 795), (350, 690)), strict=True):
        sheet = Image.open(directory / name)
        ys = (0, *y_splits, sheet.height)
        for j, splits in enumerate(row_splits):
            xs = (0, *splits, sheet.width)
            for i in range(3):
                yield cleaned(sheet.crop((xs[i], ys[j], xs[i + 1], ys[j + 1])))


def source_shapes():
    guide = ROOT / "tools/capital_art/galehaven_buildings.txt"
    for line in guide.read_text().splitlines():
        name, *paths = line.split("|")
        shapes = [tuple(tuple(map(int, p.split(","))) for p in path.split()) for path in paths]
        yield name, shapes


def split(sprite, base, above, xy, fraction):
    height = round(sprite.height * fraction)
    above.alpha_composite(sprite.crop((0, 0, sprite.width, height)), xy)
    base.alpha_composite(sprite.crop((0, height, sprite.width, sprite.height)), (xy[0], xy[1] + height))


def tiled(texture, size):
    texture = texture.resize(size, Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", CANVAS)
    for y in range(0, CANVAS[1], texture.height):
        for x in range(0, CANVAS[0], texture.width):
            canvas.paste(texture, (x, y))
    return canvas


def build_ground(environment):
    """Paint the registered road and water geometry with approved terrain tiles."""
    record = (ROOT / "data/capital_maps/wind_city.tres").read_text()
    rows = re.findall(r'"([MDF~OB]{64})"', record)
    art_line = next(line for line in record.splitlines() if line.startswith("metadata_json = "))
    left, top, width, height = json.loads(json.loads(art_line.partition(" = ")[2]))["art_rect"]
    assert len(rows) == 64 and left + width <= 64 and top + height <= 64

    ground = tiled(environment["mossy-grass"].crop((114, 96, 280, 258)), (172, 168))
    paving = tiled(environment["courtyard"], (183, 183))
    water = tiled(environment["deep-water"], (220, 220))
    street_mask = Image.new("L", CANVAS)
    water_mask = Image.new("L", CANVAS)
    streets, waterways = ImageDraw.Draw(street_mask), ImageDraw.Draw(water_mask)

    # The bridge and the three main paved axes follow the reviewed map.
    for bounds in ((565, 216, 691, 1244), (330, 170, 373, 945),
                   (882, 170, 922, 945), (0, 504, 1262, 544), (0, 978, 1262, 1030),
                   (423, 381, 849, 410), (500, 475, 760, 705)):
        streets.rectangle(bounds, fill=255)
    waterways.polygon(((0, 1062), (265, 1071), (553, 1060), (710, 1060),
                       (1010, 1081), (1262, 1048), (1262, 1244), (0, 1244)), fill=255)
    for gy in range(height):
        y1, y2 = (round(gy * CANVAS[1] / height), round((gy + 1) * CANVAS[1] / height) - 1)
        for gx in range(width):
            x1, x2 = (round(gx * CANVAS[0] / width), round((gx + 1) * CANVAS[0] / width) - 1)
            code = rows[top + gy][left + gx]
            bounds = (x1, y1, x2, y2)
            if code in "MDOB":
                streets.rectangle(bounds, fill=255)
                waterways.rectangle(bounds, fill=0)
            elif code == "~" and (y1 >= 1040 or (
                150 <= x1 < 315 and (y1 < 210 or 840 < y1 < 945)
            ) or (1100 <= x1 < 1190 and 820 < y1 < 890)):
                waterways.rectangle(bounds, fill=255)

    ground.paste(paving, mask=street_mask)
    ground.paste(water, mask=water_mask)
    return ground

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("approved", type=Path, help="Directory containing the five approved building sheets and environment ZIP")
    approved = parser.parse_args().approved
    fixtures = Image.new("RGBA", CANVAS)
    roofs = Image.new("RGBA", CANVAS)
    records = list(source_shapes())

    with ZipFile(approved / "Galehaven_Environment_and_Placement.zip") as archive:
        names = {Path(name).stem for name in archive.namelist() if name.startswith("environment/")}
        assert names == ENVIRONMENT.keys(), "All 24 approved assets must be assigned."
        environment = {
            name: Image.open(BytesIO(archive.read(f"environment/{name}.png"))).convert("RGBA")
            for name in names
        }
    ground = build_ground(environment)

    for name, bounds in ENVIRONMENT.items():
        item = environment[name]
        if name in FIXTURES | CANOPIES | {"lotus-cluster", "moss-rock", "cliff-ledge", "waterfall"}:
            item = cleaned(item)
        for x, y, right, bottom in bounds:
            sprite = item.resize((right - x, bottom - y), Image.Resampling.LANCZOS)
            if name in SOFT_EDGES:
                feather_edges(sprite)
            if name in CANOPIES:
                split(sprite, fixtures, roofs, (x, y), 0.70)
            else:
                (fixtures if name in FIXTURES else ground).alpha_composite(sprite, (x, y))

    for ((name, (outline, *_)), item) in zip(records, building_sprites(approved), strict=True):
        xs, ys = zip(*outline)
        x, y, right, bottom = min(xs), min(ys), max(xs), max(ys)
        sprite = item.resize((right - x, bottom - y), Image.Resampling.LANCZOS)
        fraction = 0.55 if name == "south-ceremonial-gate" else 0.62
        split(sprite, fixtures, roofs, (x, y), fraction)

    assert roofs.getpixel((632, 931))[3] == 255, "The gate eaves must be overhead."
    assert fixtures.getpixel((575, 998))[3] == 255, "The gate piers belong at character height."
    assert all(layer.getpixel((632, 999))[3] == 0 for layer in (fixtures, roofs)), "The gate opening must be clear."

    for name, image in (("ground", ground), ("fixtures", fixtures), ("overhead", roofs)):
        image.save(ART / f"wind_city_{name}.png", optimize=True)
    print(f"Registered {len(records)} rebuilt buildings and {len(environment)} environment sprites.")


if __name__ == "__main__":
    main()
