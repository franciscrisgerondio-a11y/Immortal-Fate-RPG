"""Partition the registered Galehaven painting into lossless render layers."""
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "assets/capital_maps"
GUIDES = ROOT / "tools/capital_art"


def guides(name):
    for line in (GUIDES / name).read_text().splitlines():
        key, *paths = line.split("|")
        yield key, [tuple(tuple(map(int, point.split(","))) for point in path.split())
                    for path in paths]


def main():
    source = Image.open(ART / "wind_city.png").convert("RGBA")
    structures = Image.new("L", source.size)
    roofs = Image.new("L", source.size)
    eaves = {key: paths[0] for key, paths in guides("galehaven_eaves.txt")}
    for key, (outline, *holes) in guides("galehaven_buildings.txt"):
        shape = Image.new("L", source.size)
        brush = ImageDraw.Draw(shape)
        brush.polygon(outline, fill=255)
        for hole in holes:
            brush.polygon(hole, fill=0)
        structures = ImageChops.lighter(structures, shape)
        contour = eaves.pop(key)
        top = Image.new("L", source.size)
        ImageDraw.Draw(top).polygon(((contour[0][0], 0), *contour, (contour[-1][0], 0)), fill=255)
        roofs = ImageChops.lighter(roofs, ImageChops.multiply(shape, top))
    assert not eaves

    # The bridge lanterns, piers and rails sit beside the deck, never across it.
    railings = ImageDraw.Draw(structures)
    railings.rectangle((559, 1083, 582, 1231), fill=255)
    railings.rectangle((683, 1083, 704, 1231), fill=255)
    bands = {
        "ground": ImageChops.invert(structures),
        "fixtures": ImageChops.subtract(structures, roofs),
        "overhead": roofs,
    }
    reconstructed = Image.new("RGBA", source.size)
    for name, alpha in bands.items():
        assert alpha.getbbox() is not None
        layer = Image.composite(source, Image.new("RGBA", source.size), alpha)
        layer.save(ART / f"wind_city_{name}.png", optimize=True)
        reconstructed = Image.alpha_composite(reconstructed, layer)
    assert reconstructed.tobytes() == source.tobytes(), "The split changed the reference artwork."


if __name__ == "__main__":
    main()
