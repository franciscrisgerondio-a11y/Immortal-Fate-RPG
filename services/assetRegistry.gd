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
	_prop_frames.clear()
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

const DISCIPLES: Array[String] = [
	"sword_disciple_youth", "sword_disciple_young_adult",
	"sword_disciple_middle_aged", "sword_disciple_elder",
]
const PROP_FRAME_COUNTS: Dictionary = {
	"rift_gate": 6, "lantern_tower": 4, "fountain": 4, "incense_censer": 4,
}
var _prop_frames: Dictionary = {}


func disciple_sprite(identity: String, role: String) -> String:
	if role in ["campaign_pillar", "campaign_instructor", "campaign_meditation"]:
		return DISCIPLES[3]
	return DISCIPLES[posmod(identity.hash(), DISCIPLES.size())]


func sprite_preview(id: String) -> Texture2D:
	var frames: SpriteFrames = get_sprite_frames(id)
	if frames == null or not frames.has_animation(&"idle_down"):
		return null
	return frames.get_frame_texture(&"idle_down", 0)


func prop_frames(id: String) -> SpriteFrames:
	if _prop_frames.has(id):
		return _prop_frames[id]
	var sheet: Texture2D = get_texture(id)
	if sheet == null:
		return null
	var frames: SpriteFrames = SpriteFrames.new()
	var count: int = PROP_FRAME_COUNTS.get(id, 1)
	var extent: Vector2 = sheet.get_size() / Vector2(count, 1)
	frames.set_animation_speed(&"default", 5.0)
	for index: int in range(count):
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = sheet
		frame.region = Rect2(Vector2(index * extent.x, 0), extent)
		frame.filter_clip = true
		frames.add_frame(&"default", frame)
	_prop_frames[id] = frames
	return frames
