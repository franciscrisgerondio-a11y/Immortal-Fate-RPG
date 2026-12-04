extends Node

var _manifest: Dictionary = {}
var _texture_cache: Dictionary = {}
var _sprite_frames_cache: Dictionary = {}
var _tile_set_cache: Dictionary = {}
var _audio_cache: Dictionary = {}
var _theme_cache: Theme = null
var _theme_loaded: bool = false


func _ready() -> void:
	reload_manifest()


func reload_manifest() -> void:
	_manifest.clear()
	_texture_cache.clear()
	_sprite_frames_cache.clear()
	_tile_set_cache.clear()
	_audio_cache.clear()
	_theme_cache = null
	_theme_loaded = false

	if not FileAccess.file_exists(Config.ASSET_MANIFEST_PATH):
		return
	var file: FileAccess = FileAccess.open(Config.ASSET_MANIFEST_PATH, FileAccess.READ)
	if file == null:
		return
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		_manifest = parsed


func has_asset(id: String) -> bool:
	if id.is_empty():
		return false
	return _manifest.has(id)


func get_texture(id: String) -> Texture2D:
	if id.is_empty() or not _manifest.has(id):
		return null
	if _texture_cache.has(id):
		return _texture_cache[id]
	var path: String = str(_manifest[id])
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = ResourceLoader.load(path)
	if res is Texture2D:
		_texture_cache[id] = res
		return res
	return null


func get_sprite_frames(id: String) -> SpriteFrames:
	if id.is_empty() or not _manifest.has(id):
		return null
	if _sprite_frames_cache.has(id):
		return _sprite_frames_cache[id]
	var path: String = str(_manifest[id])
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = ResourceLoader.load(path)
	if res is SpriteFrames:
		_sprite_frames_cache[id] = res
		return res
	return null


func get_tile_set(id: String) -> TileSet:
	if id.is_empty() or not _manifest.has(id):
		return null
	if _tile_set_cache.has(id):
		return _tile_set_cache[id]
	var path: String = str(_manifest[id])
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = ResourceLoader.load(path)
	if res is TileSet:
		_tile_set_cache[id] = res
		return res
	return null


func get_audio(id: String) -> AudioStream:
	if id.is_empty() or not _manifest.has(id):
		return null
	if _audio_cache.has(id):
		return _audio_cache[id]
	var path: String = str(_manifest[id])
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = ResourceLoader.load(path)
	if res is AudioStream:
		_audio_cache[id] = res
		return res
	return null


func get_theme() -> Theme:
	if _theme_loaded:
		return _theme_cache
	_theme_loaded = true
	if not _manifest.has("ui_theme"):
		return null
	var path: String = str(_manifest["ui_theme"])
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = ResourceLoader.load(path)
	if res is Theme:
		_theme_cache = res
	return _theme_cache
