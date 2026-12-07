class_name TianxuLandscape
extends RefCounted

# Rectangles use local dominion tile coordinates. Later features paint over earlier ones.
const FEATURES: Dictionary = {
	"wind": [
		["g", Rect2i(16, 44, 108, 152)],
		["F", Rect2i(180, 200, 112, 80)],
		["#", Rect2i(192, 36, 96, 40)],
		["s", Rect2i(84, 224, 52, 28)],
	],
	"thunder": [
		["#", Rect2i(28, 44, 120, 56)],
		["O", Rect2i(188, 32, 80, 96)],
		["F", Rect2i(156, 196, 108, 88)],
		["s", Rect2i(60, 196, 36, 44)],
	],
	"spear": [
		["F", Rect2i(28, 40, 88, 128)],
		[".", Rect2i(60, 100, 20, 16)],
		["F", Rect2i(196, 204, 104, 88)],
		["s", Rect2i(164, 60, 112, 68)],
		["~", Rect2i(172, 64, 104, 60)],
	],
	"blade": [
		["#", Rect2i(40, 44, 104, 64)],
		["#", Rect2i(212, 152, 68, 132)],
		["O", Rect2i(36, 220, 84, 52)],
		["F", Rect2i(204, 40, 56, 48)],
	],
	"wood": [
		["F", Rect2i(16, 32, 100, 176)],
		["F", Rect2i(192, 140, 112, 156)],
		["g", Rect2i(164, 172, 88, 44)],
		["s", Rect2i(68, 228, 64, 44)],
		["~", Rect2i(72, 232, 56, 36)],
	],
	"palm": [
		["F", Rect2i(36, 36, 88, 68)],
		["s", Rect2i(48, 156, 140, 120)],
		["~", Rect2i(56, 180, 104, 92)],
		["s", Rect2i(208, 40, 72, 140)],
		["~", Rect2i(224, 44, 56, 112)],
	],
	"sword": [
		["F", Rect2i(32, 36, 100, 60)],
		[".", Rect2i(64, 60, 16, 20)],
		["#", Rect2i(28, 204, 104, 56)],
		["s", Rect2i(192, 176, 96, 84)],
		["~", Rect2i(200, 184, 84, 72)],
	],
	"fist": [
		["#", Rect2i(32, 36, 144, 64)],
		["O", Rect2i(200, 152, 88, 124)],
		["F", Rect2i(28, 196, 84, 72)],
		["s", Rect2i(224, 52, 40, 48)],
	],
	"water": [
		["s", Rect2i(32, 48, 92, 160)],
		["~", Rect2i(36, 52, 84, 148)],
		["s", Rect2i(168, 192, 116, 88)],
		["~", Rect2i(176, 200, 104, 76)],
		["F", Rect2i(176, 36, 112, 64)],
	],
	"earth": [
		["O", Rect2i(32, 32, 104, 92)],
		["#", Rect2i(40, 40, 88, 72)],
		["#", Rect2i(184, 184, 96, 96)],
		["F", Rect2i(64, 184, 80, 100)],
		["s", Rect2i(216, 60, 40, 40)],
	],
	"finger": [
		["O", Rect2i(56, 36, 64, 104)],
		["O", Rect2i(188, 204, 100, 64)],
		["#", Rect2i(224, 184, 16, 64)],
		["#", Rect2i(248, 220, 20, 44)],
		["s", Rect2i(68, 228, 60, 40)],
	],
	"fire": [
		["g", Rect2i(108, 44, 164, 88)],
		["#", Rect2i(216, 48, 72, 56)],
		["O", Rect2i(32, 148, 96, 116)],
		["~", Rect2i(160, 216, 116, 40)],
		["s", Rect2i(112, 64, 40, 40)],
	],
}
const GROVE_PATTERNS: Array = [
	[Vector2i(2, 2), Vector2i(4, 3), Vector2i(3, 5), Vector2i(12, 8), Vector2i(14, 9), Vector2i(12, 11), Vector2i(5, 13)],
	[Vector2i(3, 5), Vector2i(5, 6), Vector2i(9, 2), Vector2i(12, 3), Vector2i(11, 5), Vector2i(12, 12), Vector2i(9, 13)],
	[Vector2i(2, 4), Vector2i(5, 3), Vector2i(6, 5), Vector2i(11, 7), Vector2i(13, 8), Vector2i(11, 10), Vector2i(5, 12)],
]
const APPROACHES: Dictionary = {
	"blade": ["g", [Rect2i(-13, -10, 8, 10), Rect2i(5, 3, 10, 7)]],
	"spear": ["F", [Rect2i(-12, -11, 8, 8), Rect2i(6, 0, 9, 8)]],
	"sword": ["F", [Rect2i(-12, -10, 8, 13), Rect2i(5, 3, 8, 8)]],
	"fist": ["g", [Rect2i(-11, -9, 8, 10), Rect2i(5, 2, 9, 9)]],
	"palm": ["F", [Rect2i(-14, -9, 9, 7), Rect2i(4, 3, 12, 7)]],
	"finger": ["g", [Rect2i(-13, -10, 8, 8), Rect2i(4, 4, 11, 6)]],
	"fire": ["g", [Rect2i(-14, -10, 10, 10), Rect2i(6, 3, 10, 6)]],
	"water": ["F", [Rect2i(-13, -9, 8, 8), Rect2i(4, 4, 9, 8)]],
	"thunder": ["g", [Rect2i(-14, -9, 10, 7), Rect2i(6, 0, 9, 8)]],
	"wind": ["g", [Rect2i(-13, -13, 8, 13), Rect2i(4, 3, 10, 7)]],
	"earth": ["g", [Rect2i(-12, -9, 8, 9), Rect2i(5, 3, 9, 8)]],
	"wood": ["F", [Rect2i(-15, -9, 11, 11), Rect2i(4, 3, 11, 10)]],
}


static func paint(grid: Array[PackedStringArray], school: String) -> void:
	for feature: Array in FEATURES[school]:
		MapBuilder.fill_rect(grid, feature[1], feature[0])


static func frame_approach(grid: Array[PackedStringArray], capital: Vector2i, school: String, landmark: Vector2i) -> void:
	var planting: Array = APPROACHES[school]
	for patch: Rect2i in planting[1]:
		MapBuilder.fill_rect(grid, Rect2i(capital + patch.position, patch.size), planting[0])
	MapBuilder.fill_rect(grid, Rect2i(landmark - Vector2i(6, 7), Vector2i(13, 6)), planting[0])


static func plant_trees(grid: Array[PackedStringArray]) -> void:
	# Place small clusters with gaps for walking beneath and between their canopies.
	const GROVE_SIZE: int = 16
	for y: int in range(0, grid.size(), GROVE_SIZE):
		for x: int in range(0, grid[y].size(), GROVE_SIZE):
			@warning_ignore("integer_division")
			var pattern: Array = GROVE_PATTERNS[(x / GROVE_SIZE + 2 * (y / GROVE_SIZE)) % GROVE_PATTERNS.size()]
			for offset: Vector2i in pattern:
				var tile: Vector2i = Vector2i(x, y) + offset
				if grid[tile.y][tile.x] == "F":
					grid[tile.y][tile.x] = "T"
