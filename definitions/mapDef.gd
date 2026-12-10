class_name MapDef
extends Resource

enum Elevation { MID, LOW, HIGH }
const ELEVATION_TINTS: Array[Color] = [Color.WHITE, Color(1.10, 1.10, 1.10), Color(0.77, 0.77, 0.77)]

var world_origin: Vector2i = Vector2i.ZERO
var locations: Dictionary = {}
var biome: String = ""
var exit_biome: String = ""
var fixed_geography: bool = false
var interior_theme: String = ""
var props: Array[Dictionary] = []
var interactables: Dictionary[Vector2i, Dictionary] = {}
var landmarks: Array[Dictionary] = []
var exterior_art: Array[Dictionary] = []
var ledges: Dictionary[Vector2i, Vector2i] = {}
var terrain_underlays: Dictionary[Vector2i, String] = {}
var terrain_fringe: Dictionary[Vector2i, String] = {}
var connected_exterior: bool = false
var exterior_roads: Dictionary[Vector2i, Dictionary] = {}
var elevation_bands: PackedByteArray = []

@export var id: String = ""
@export var display_name: String = ""
@export var asset_id: String = ""
@export var rows: Array[String] = []
@export var spawns: Dictionary = {}
@export var warps: Dictionary = {}
@export var barriers: Dictionary = {}
@export var encounter_table: Array[Dictionary] = []
@export var npcs: Array[Dictionary] = []
@export var pickups: Array[Dictionary] = []


func get_width() -> int:
	if rows.is_empty():
		return 0
	return rows[0].length()


func get_height() -> int:
	return rows.size()


func is_in_bounds(pos: Vector2i) -> bool:
	return pos.y >= 0 and pos.y < rows.size() and pos.x >= 0 and pos.x < rows[pos.y].length()


func get_tile_char(pos: Vector2i) -> String:
	if not is_in_bounds(pos):
		return "#"
	return rows[pos.y].substr(pos.x, 1)


func get_terrain_char(pos: Vector2i) -> String:
	if not is_in_bounds(pos):
		return terrain_fringe.get(pos, "#")
	return terrain_underlays.get(pos, rows[pos.y][pos.x])


func ledge_direction(pos: Vector2i) -> Vector2i:
	return ledges.get(pos, Vector2i.DOWN)


func elevation_band(pos: Vector2i) -> int:
	if elevation_bands.is_empty() or not is_in_bounds(pos):
		return Elevation.MID
	return elevation_bands[pos.y * get_width() + pos.x]


func pos_key(pos: Vector2i) -> String:
	return "%d,%d" % [pos.x, pos.y]
