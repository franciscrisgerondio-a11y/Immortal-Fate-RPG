"""Draw the Galehaven blockout at native resolution. Pillow is the only dependency."""
import argparse
from pathlib import Path
from math import hypot
from random import Random

from PIL import Image, ImageDraw

SIZE = (3840, 2880)
SOURCE = (1448, 1086)
PLAYER_WIDTH = 16
PLAYER_HEIGHT = 32
ROAD_WIDTH = 64

# Positions are manually traced on Galehaven’s Connected City Map.webp.
# Widths of rendered spans and doorways are native output pixels.
ROADS = (
    (120, ((54, 554), (1394, 554))),
    (112, ((724, 1086), (724, 575))),
    (102, ((724, 475), (724, 194))),
    (64, ((724, 103), (724, 72))),
    (64, ((724, 200), (644, 195), (603, 168), (600, 137), (614, 108), (643, 86), (724, 86))),
    (64, ((724, 200), (804, 195), (845, 168), (848, 137), (834, 108), (805, 86), (724, 86))),
    (74, ((83, 175), (83, 118), (115, 83), (594, 83))),
    (74, ((854, 83), (1330, 83), (1363, 115), (1363, 182))),
    (76, ((83, 175), (93, 205), (123, 220), (517, 220), (551, 189), (601, 189), (662, 225), (724, 225),
          (786, 225), (847, 189), (897, 189), (931, 220), (1325, 220), (1355, 205), (1363, 182))),
    (64, ((249, 84), (249, 220))),
    (64, ((410, 83), (410, 220))),
    (64, ((1034, 83), (1034, 220))),
    (64, ((1197, 83), (1197, 220))),
    (66, ((251, 221), (294, 248), (349, 278), (476, 278), (511, 278), (550, 297), (724, 297),
          (900, 297), (937, 278), (1338, 278), (1363, 298), (1363, 511), (1394, 554))),
    (64, ((132, 325), (195, 357), (251, 387), (293, 383), (347, 350))),
    (64, ((120, 406), (170, 435), (211, 474), (245, 512), (263, 550))),
    (64, ((251, 387), (235, 414), (211, 474))),
    (64, ((319, 506), (319, 554))),
    (64, ((443, 403), (443, 441), (402, 460), (402, 554))),
    (64, ((443, 441), (570, 441), (609, 417), (644, 418), (724, 393))),
    (66, ((570, 441), (563, 490), (582, 526), (609, 552))),
    (64, ((927, 390), (927, 423), (871, 423), (849, 464), (874, 508), (875, 554))),
    (64, ((1020, 277), (1020, 391), (978, 410), (927, 423))),
    (64, ((1100, 277), (1100, 383), (1345, 383), (1363, 400))),
    (64, ((1180, 383), (1180, 550))),
    (64, ((121, 688), (91, 703), (79, 737), (79, 884), (106, 923), (600, 923), (641, 898), (724, 882))),
    (75, ((79, 813), (578, 813), (578, 923))),
    (68, ((122, 688), (537, 688), (569, 714), (569, 813), (640, 813), (724, 813))),
    (64, ((313, 554), (313, 688))),
    (64, ((199, 688), (199, 813))),
    (64, ((399, 688), (399, 923))),
    (64, ((496, 688), (496, 813))),
    (64, ((724, 680), (900, 680), (912, 731), (868, 778), (868, 883), (724, 883))),
    (64, ((1190, 554), (1190, 648), (1137, 675), (1106, 710), (1038, 729), (912, 731))),
    (70, ((868, 863), (916, 806), (954, 787), (1006, 790), (1065, 816), (1120, 816),
          (1187, 794), (1250, 781), (1321, 785), (1354, 749), (1393, 749))),
    (64, ((1065, 816), (1104, 858), (1132, 895), (1114, 932), (986, 932), (948, 898), (939, 853))),
)

# Door feet, façade span, roof tiers. Each row is an individual placement.
BUILDINGS = (
    (182, 194, 90, 2), (157, 133, 70, 1), (202, 133, 57, 1), (117, 165, 45, 1),
    (337, 209, 73, 1), (339, 146, 68, 1), (293, 158, 46, 1), (386, 162, 43, 1),
    (483, 183, 55, 4), (560, 139, 58, 1), (724, 166, 254, 2), (885, 141, 62, 1),
    (966, 182, 60, 4), (1121, 206, 77, 1), (1107, 146, 70, 1), (1061, 160, 46, 1),
    (1273, 207, 79, 1), (1250, 134, 64, 1), (1300, 137, 63, 1), (1340, 178, 46, 1),
    (365, 279, 70, 1), (595, 262, 120, 2), (856, 262, 127, 2), (1084, 278, 70, 1),
    (238, 322, 48, 1), (354, 357, 56, 1), (441, 414, 70, 4), (536, 356, 128, 1),
    (509, 435, 44, 1), (574, 431, 64, 2), (599, 412, 45, 1), (848, 413, 53, 2),
    (925, 355, 135, 1), (925, 401, 67, 2), (998, 405, 43, 1), (1048, 326, 55, 1),
    (1062, 388, 58, 2), (1020, 464, 129, 1), (922, 472, 69, 1), (942, 509, 61, 2),
    (1091, 496, 113, 2), (1152, 518, 42, 1), (1188, 509, 40, 2), (1227, 430, 62, 1),
    (1347, 420, 44, 1), (1310, 471, 100, 1), (178, 668, 180, 2), (105, 680, 47, 1),
    (264, 677, 45, 1), (348, 676, 97, 2), (429, 632, 77, 1), (484, 672, 96, 2),
    (536, 647, 43, 1), (615, 679, 107, 1), (605, 735, 79, 1), (607, 789, 82, 1),
    (612, 841, 102, 1), (150, 746, 78, 1), (254, 729, 73, 1), (299, 747, 61, 1),
    (397, 739, 62, 1), (452, 748, 62, 1), (526, 754, 64, 1), (117, 778, 66, 1),
    (173, 784, 67, 1), (263, 799, 64, 1), (318, 804, 76, 1), (432, 803, 66, 1),
    (484, 804, 67, 1), (152, 895, 138, 2), (308, 894, 86, 2), (381, 864, 71, 1),
    (381, 900, 58, 1), (485, 873, 105, 1), (451, 894, 50, 1), (532, 903, 50, 1),
    (830, 679, 110, 1), (824, 736, 87, 1), (824, 785, 91, 1), (831, 844, 95, 1),
    (932, 659, 90, 2), (1008, 707, 110, 2), (1092, 698, 60, 1), (1062, 641, 114, 1),
    (1189, 653, 92, 1), (1277, 645, 89, 1), (1079, 894, 89, 2),
)


def point(x, y):
    return round(x * SIZE[0] / SOURCE[0]), round(y * SIZE[1] / SOURCE[1])


def box(draw, x, y, w, h, fill):
    if w > 0 and h > 0:
        draw.rectangle((x, y, x + w - 1, y + h - 1), fill=fill)


def trace(draw, coordinates, width, color):
    vertices = [point(*p) for p in coordinates]
    draw.line(vertices, fill=color, width=width, joint="curve")
    radius = width // 2
    for x, y in vertices:
        draw.ellipse((x - radius, y - radius, x + radius - 1, y + radius - 1), fill=color)


def masonry(draw, coordinates, width):
    trace(draw, coordinates, width + 8, "#584e42")
    trace(draw, coordinates, width, "#a29986")
    trace(draw, coordinates, 8, "#daced1")
    start, end = [point(*p) for p in coordinates]
    vertical = start[0] == end[0]
    length = end[1] - start[1] if vertical else end[0] - start[0]
    for offset in range(0, length - 10, 24):
        x, y = start
        if vertical:
            box(draw, x - width // 2 - 2, y + offset, width + 4, 9, "#d4cbb7")
        else:
            box(draw, x + offset, y - width // 2 - 2, 14, 11, "#d4cbb7")


def roof(draw, x, y, width, tall):
    for band, inset, color in (
        (0, 18, "#c99c4e"), (4, 15, "#76917d"),
        (9, 12, "#567869"), (15, 9, "#426359"),
        (22, 5, "#3b544d"), (28, 0, "#263e38"),
    ):
        box(draw, x + inset, y + band + band * tall // 8, width - inset * 2, 5 + tall, color)
    for u in range(x + 18, x + width - 16, 7):
        box(draw, u, y + 7, 2, 20 + tall, "#718a75")
    box(draw, x, y + 25 + tall, 9, 5, "#bd8e49")
    box(draw, x + width - 9, y + 25 + tall, 9, 5, "#bd8e49")


def building(draw, source_x, source_y, span, tiers):
    x, feet = point(source_x, source_y)
    width = point(span, 0)[0]
    left = x - width // 2
    door_top = feet - PLAYER_HEIGHT
    box(draw, left + 9, feet - 3, width - 18, 10, "#aa9c86")
    box(draw, left + 6, feet - 1, width - 12, 4, "#ede0c5")
    box(draw, left + 10, feet - 60, width - 20, 57, "#ae8053")
    for u in range(left + 17, left + width - 14, 23):
        box(draw, u, feet - 54, 5, 49, "#684729")
        box(draw, u + 5, feet - 51, 2, 44, "#d9ae66")
        if abs(u - x) > 22:
            box(draw, u + 8, feet - 36, 8, 12, "#61462f")
            box(draw, u + 9, feet - 35, 6, 9, "#e1b66a")
    box(draw, x - 12, door_top - 3, 24, PLAYER_HEIGHT + 3, "#d6b47d")
    box(draw, x - 9, door_top, 18, PLAYER_HEIGHT, "#382f2b")
    for tier in range(tiers):
        inset = tier * 12
        roof(draw, left + inset, feet - 81 - tier * 23, width - 2 * inset, 2)


def frontage(x, y):
    """Return the closest point on an authored road centreline."""
    target = (x, y)
    distance = float("inf")
    for _, coordinates in ROADS:
        for (ax, ay), (bx, by) in zip(coordinates, coordinates[1:]):
            dx, dy = bx - ax, by - ay
            weight = ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy)
            weight = max(0, min(1, weight))
            tx, ty = round(ax + weight * dx), round(ay + weight * dy)
            delta = hypot(tx - x, ty - y)
            if delta < distance:
                target, distance = (tx, ty), delta
    return target


def vegetation(draw, x, y, pink, size):
    palette = ("#6f4969", "#b67592", "#dc9cae", "#f0bbbf") if pink else (
        "#314d32", "#4c6c36", "#719544", "#9aaa52")
    box(draw, x - 2, y - 5, 5, 11, "#6c5034")
    for dx, dy, w, h, tone in (
        (-9, -9, 18, 11, 0), (-11, -13, 20, 8, 1), (-6, -17, 14, 12, 1),
        (-5, -18, 11, 9, 2), (-10, -12, 7, 5, 2),
        (0, -14, 7, 6, 2), (-5, -17, 6, 3, 3), (1, -12, 4, 2, 3),
    ):
        box(draw, x + dx * size, y + dy * size, w * size, h * size, palette[tone])


def draw_district_details(draw):
    for x, y in ((129, 317), (111, 397), (146, 408)):
        u, v = point(x, y)
        for row in range(22):
            inset = max(0, 9 - row)
            box(draw, u - 18 + inset, v - 23 + row, 36 - inset * 2, 1, "#61564a")
            box(draw, u - 14 + inset, v - 21 + row, 28 - inset * 2, 1, "#cfb186")
            box(draw, u - 9 + inset // 2, v - 18 + row, 18 - inset, 1, "#49392d")
    for x, y in ((157, 310), (269, 307), (176, 398), (162, 495), (903, 901)):
        u, v = point(x, y)
        box(draw, u - 10, v - 38, 20, 55, "#286c76")
        box(draw, u - 5, v - 39, 10, 53, "#53b3cc")
        box(draw, u + 2, v - 38, 3, 39, "#c4efeb")
        box(draw, u - 13, v + 12, 27, 3, "#a4dbdf")
    for x in (1113, 1169, 1216, 1273):
        u, v = point(x, 311)
        box(draw, u, v, 107, 153, "#746047")
        for col in range(10, 105, 13):
            box(draw, u + col, v + 4, 7, 143, "#477449")
            for row in range(9, 145, 14):
                box(draw, u + col + 1, v + row, 4, 4, "#bbad56" if x != 1216 else "#c88eac")
    for x, y, radius in ((323, 467, 96), (1255, 786, 118), (1000, 846, 76)):
        u, v = point(x, y)
        for inset, fill in ((0, "#80755f"), (9, "#e1d1b1"), (17, "#a0997a"), (23, "#d3c5a4")):
            r = radius - inset
            draw.ellipse((u - r, v - r, u + r, v + r), fill=fill)
    u, v = point(1253, 727)
    for row in range(19):
        box(draw, u - 113 + row * 2, v + row, 226 - row * 4, 1, "#8f6437")
    for sx, height in ((u - 49, 115), (u + 24, 82), (u + 63, 64)):
        box(draw, sx, v - height, 4, height, "#735438")
        for row in range(height - 11):
            box(draw, sx - row // 2 - 2, v - height + row, row // 2 + 1, 1, "#ead6a4")
    box(draw, u - 113, v, 226, 4, "#cda65d")


def plant_city(draw, water, road_mask):
    random = Random(37)
    exclusions = []
    for x, y, span, tiers in BUILDINGS:
        u, v = point(x, y)
        half_width = point(span, 0)[0] // 2
        exclusions.append((u - half_width - 9, v - 95 - (tiers - 1) * 23, u + half_width + 9, v + 10))
    for y in range(30, SIZE[1] - 16, 53):
        for x in range(17, SIZE[0] - 16, 45):
            u, v = x + random.randrange(-11, 12), y + random.randrange(-12, 13)
            if any(a <= u <= c and b <= v <= d for a, b, c, d in exclusions):
                continue
            if any(road_mask.getpixel(p) or water.getpixel(p) for p in (
                    (u, v), (max(0, u - 16), v), (u + 13, v),
                    (u, max(0, v - 32)), (u, v + 8))):
                continue
            if random.randrange(5):
                vegetation(draw, u, v, random.randrange(13) == 0, random.choice((1, 2)))


def draw_map():
    image = Image.new("RGB", SIZE, "#6a814c")
    draw = ImageDraw.Draw(image)
    random = Random(113)
    for _ in range(24000):
        x, y = random.randrange(SIZE[0]), random.randrange(SIZE[1])
        box(draw, x, y, random.randrange(2, 10), 2, random.choice(("#536f3f", "#748b4d", "#859652")))
    water_edge = ((1448, 583), (1345, 586), (1359, 619), (1323, 672), (1190, 687),
                  (1147, 732), (1081, 746), (1065, 816), (1132, 895), (1114, 932), (1448, 989))
    river = ((0, 991), (211, 1000), (398, 995), (578, 1002), (715, 994), (1006, 997),
             (1229, 989), (1448, 980), (1448, 1086), (0, 1086))
    water = Image.new("1", SIZE)
    for boundary in (water_edge, river):
        ImageDraw.Draw(water).polygon([point(*p) for p in boundary], fill=1)
    image.paste("#357e84", mask=water)
    for _ in range(9000):
        x, y = random.randrange(SIZE[0]), random.randrange(SIZE[1])
        if water.getpixel((x, y)):
            box(draw, x, y, random.randrange(2, 13), 1, "#61a6a5")
    road_mask = Image.new("1", SIZE)
    approaches = ((ROAD_WIDTH, ((x, y), frontage(x, y))) for x, y, _, _ in BUILDINGS)
    for width, coordinates in (*ROADS, *approaches):
        trace(draw, coordinates, width + 10, "#9e967e")
        trace(ImageDraw.Draw(road_mask), coordinates, width, 1)
    check_roads(road_mask)
    image.paste("#e1d1b1", mask=road_mask)
    for y in range(6, SIZE[1], 11):
        for x in range(7 + 8 * (y % 2), SIZE[0], 26):
            if road_mask.getpixel((x, y)) and road_mask.getpixel((min(x + 10, SIZE[0] - 1), y)):
                box(draw, x, y, 10, 1, "#cab99b")
    plant_city(draw, water, road_mask)
    draw_district_details(draw)
    for a, b, width in (
        ((54, 61), (635, 61), 71), ((813, 61), (1393, 61), 71),
        ((54, 958), (628, 958), 114), ((818, 958), (1394, 958), 114),
        ((54, 61), (54, 491), 70), ((54, 578), (54, 958), 70),
        ((1393, 61), (1393, 491), 70), ((1393, 578), (1393, 958), 70),
    ):
        masonry(draw, (a, b), width)
    for x, y, span in ((54, 560, 86), (1393, 560, 86), (724, 79, 176),
                       (724, 350, 140), (724, 975, 199)):
        gate_x, feet = point(x, y)
        gate_width = point(span, 0)[0]
        for side in (-1, 1):
            pier = gate_x + side * (gate_width // 3) - 12
            box(draw, pier - 4, feet - 9, 32, 12, "#d6c4a3")
            box(draw, pier, feet - 63, 24, 55, "#875632")
            box(draw, pier + 5, feet - 61, 6, 48, "#c99551")
        roof(draw, gate_x - gate_width // 2, feet - 89, gate_width, 5)
    for item in sorted(BUILDINGS, key=lambda site: site[1]):
        building(draw, *item)
    cx, cy = point(725, 519)
    for radius, color in ((158, "#776b55"), (148, "#d8c8a8"), (134, "#617c60"),
                          (108, "#d7caa9"), (99, "#639984"), (64, "#4bba9f"),
                          (52, "#a3e8c3"), (46, "#4bba9f")):
        draw.ellipse((cx - radius, cy - radius, cx + radius, cy + radius), fill=color)
    return image


def check_roads(mask):
    reached = mask.copy()
    ImageDraw.floodfill(reached, point(724, 554), 0)
    if reached.getbbox() is not None:
        raise ValueError(f"Disconnected pavement in native pixel bounds {reached.getbbox()}")
    for x, y, _, _ in BUILDINGS:
        if not mask.getpixel(point(x, y)):
            raise ValueError(f"Dry approach missing at reference coordinate {(x, y)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    assert 3 * PLAYER_WIDTH <= min(ROAD_WIDTH, *(width for width, _ in ROADS)) <= 5 * PLAYER_WIDTH
    draw_map().save(args.output)


if __name__ == "__main__":
    main()
