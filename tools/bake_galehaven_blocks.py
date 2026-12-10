"""Draw the original 16 pixel Galehaven masonry, roofs and door modules."""
from pathlib import Path

from PIL import Image, ImageDraw

OUTPUT = Path(__file__).resolve().parents[1] / "assets/galehaven_blocks"


def draw_module(name, size, paint):
    image = Image.new("RGBA", size)
    paint(ImageDraw.Draw(image))
    image.save(OUTPUT / f"{name}.png", optimize=True)


def masonry(draw):
    draw.rectangle((0, 2, 15, 15), fill="#505a56")
    draw.rectangle((0, 0, 15, 4), fill="#a5aa91")
    for y, offset in ((5, 0), (10, -4)):
        for x in range(offset, 16, 8):
            draw.rectangle((x, y, x + 6, y + 3), fill="#788279")
    draw.line((0, 0, 15, 0), fill="#cad0ab")


def facade(draw):
    draw.rectangle((0, 0, 15, 31), fill="#655849")
    draw.rectangle((2, 2, 13, 25), fill="#c0ae85")
    draw.rectangle((4, 7, 11, 17), fill="#62554b")
    draw.rectangle((5, 8, 10, 15), fill="#d8b069")
    draw.line((7, 8, 7, 15), fill="#5c513f")
    draw.line((5, 12, 10, 12), fill="#5c513f")
    draw.rectangle((0, 25, 15, 31), fill="#929686")
    draw.line((0, 26, 15, 26), fill="#c4c6af")


def door(draw):
    draw.rectangle((0, 0, 15, 31), fill="#685a48")
    draw.rectangle((2, 0, 13, 31), fill="#352e29")
    draw.rectangle((3, 2, 12, 29), fill="#523a2e")
    draw.line((7, 2, 7, 28), fill="#211f20")
    draw.point((6, 17), fill="#ebc16f")
    draw.point((9, 17), fill="#ebc16f")
    draw.rectangle((0, 29, 15, 31), fill="#aaa795")


def roof(draw, bright, dark):
    draw.rectangle((0, 0, 15, 15), fill=dark)
    for x in (1, 5, 9, 13):
        draw.rectangle((x, 0, x + 1, 14), fill=bright)
    draw.line((0, 15, 15, 15), fill="#303935")


def steps(draw):
    draw.rectangle((0, 0, 15, 15), fill="#a2a595")
    for y in (3, 7, 11, 15):
        draw.line((0, y - 1, 15, y - 1), fill="#c2c3ae")
        draw.line((0, y, 15, y), fill="#747d74")


def pier(draw):
    draw.rectangle((4, 1, 11, 29), fill="#71604a")
    draw.rectangle((5, 1, 7, 29), fill="#ac8860")
    draw.rectangle((2, 0, 13, 4), fill="#b69765")
    draw.rectangle((2, 28, 13, 31), fill="#9c9d84")


if __name__ == "__main__":
    OUTPUT.mkdir(exist_ok=True)
    draw_module("wall", (16, 16), masonry)
    draw_module("garden", (16, 16), lambda d: d.rounded_rectangle((1, 3, 14, 14), 4, fill="#59734a", outline="#a2b274"))
    draw_module("facade", (16, 32), facade)
    draw_module("door", (16, 32), door)
    draw_module("pier", (16, 32), pier)
    draw_module("roof", (16, 16), lambda d: roof(d, "#677d69", "#3d574d"))
    draw_module("jade_roof", (16, 16), lambda d: roof(d, "#73978a", "#476f70"))
    draw_module("ridge", (16, 16), lambda d: roof(d, "#b6aa76", "#6b775b"))
    draw_module("beam", (16, 8), lambda d: d.rectangle((0, 0, 15, 7), fill="#aa8454"))
    draw_module("side_beam", (16, 16), lambda d: d.rectangle((4, 0, 11, 15), fill="#aa8454"))
    draw_module("steps", (16, 16), steps)
