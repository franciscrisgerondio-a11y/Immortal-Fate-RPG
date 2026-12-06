class_name MapDef
extends Resource

var world_origin: Vector2i = Vector2i.ZERO
var locations: Dictionary = {}
var biome: String = ""
var exit_biome: String = ""
var props: Array[Dictionary] = []
var landmarks: Array[Dictionary] = []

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


func pos_key(pos: Vector2i) -> String:
	return "%d,%d" % [pos.x, pos.y]
