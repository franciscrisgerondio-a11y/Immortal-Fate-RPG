"""Bake the approved Galehaven sprite sheets at their registered design positions."""

import argparse
from io import BytesIO
from pathlib import Path
from zipfile import ZipFile

from PIL import Image, ImageDraw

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
    "blossom-tree": [(85, 14, 142, 84), (475, 199, 533, 264), (861, 376, 906, 435)],
    "windbreak-tree": [(18, 474, 72, 521), (827, 910, 871, 954)],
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


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("approved", type=Path, help="Directory containing the five approved building sheets and environment ZIP")
    approved = parser.parse_args().approved
    source = Image.open(ART / "wind_city.png").convert("RGBA")
    ground = source.copy()
    fixtures = Image.new("RGBA", source.size)
    roofs = Image.new("RGBA", source.size)
    mask = Image.new("L", source.size)
    records = list(source_shapes())
    for _, (outline, *holes) in records:
        pen = ImageDraw.Draw(mask)
        pen.polygon(outline, fill=255)
        for hole in holes:
            pen.polygon(hole, fill=0)

    with ZipFile(approved / "Galehaven_Environment_and_Placement.zip") as archive:
        names = {Path(name).stem for name in archive.namelist() if name.startswith("environment/")}
        assert names == ENVIRONMENT.keys(), "All 24 approved assets must be assigned."
        environment = {
            name: Image.open(BytesIO(archive.read(f"environment/{name}.png"))).convert("RGBA")
            for name in names
        }
    paving = environment["courtyard"].resize((125, 125), Image.Resampling.LANCZOS)
    fill = Image.new("RGBA", source.size)
    for y in range(0, source.height, paving.height):
        for x in range(0, source.width, paving.width):
            fill.paste(paving, (x, y))
    ground.paste(fill, mask=mask)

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
