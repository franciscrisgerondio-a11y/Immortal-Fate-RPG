## Resolves optional resources from the project manifest.
extends Node

const MANIFEST_PATH: String = "res://data/assetManifest.json"

var _manifest: Dictionary = {}


func _ready() -> void:
	var file: FileAccess = FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		_manifest = parsed


func get_texture(id: String) -> Texture2D:
	return _get_resource(id) as Texture2D


func get_sprite_frames(id: String) -> SpriteFrames:
	return _get_resource(id) as SpriteFrames


func get_tile_set(id: String) -> TileSet:
	return _get_resource(id) as TileSet


func get_audio(id: String) -> AudioStream:
	return _get_resource(id) as AudioStream


func get_theme(id: String = "ui_theme") -> Theme:
	return _get_resource(id) as Theme


func _get_resource(id: String) -> Resource:
	var path: Variant = _manifest.get(id)
	if not (path is String) or not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path)
