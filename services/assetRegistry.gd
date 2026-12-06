extends Node

const CARD_ART_ROOT: String = "res://assets/card_assets/"
const BATTLEBACK_ROOT: String = "res://assets/Background/"
const STATUS_ICON_ROOT: String = "res://assets/status_icons/"

var _manifest: Dictionary = {}
var _card_art: Dictionary = {}
var _status_descriptions: Dictionary = {}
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
	_card_art.clear()
	_status_descriptions.clear()
	_texture_cache.clear()
	_sprite_frames_cache.clear()
	_tile_set_cache.clear()
	_audio_cache.clear()
	_prop_frames.clear()
	_theme_cache = null
	_theme_loaded = false

	var file: FileAccess = FileAccess.open(Config.ASSET_MANIFEST_PATH, FileAccess.READ)
	if file != null:
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			_manifest = parsed
	_load_card_art()
	_load_battlebacks()
	_load_status_icons()


func _load_status_icons() -> void:
	var file: FileAccess = FileAccess.open(STATUS_ICON_ROOT + "status_icons_manifest.json", FileAccess.READ)
	if file == null:
		return
	var catalog: Variant = JSON.parse_string(file.get_as_text())
	if not catalog is Dictionary or not catalog.get("statuses") is Array:
		return
	for entry: Variant in catalog["statuses"]:
		if not entry is Dictionary or not entry.get("files") is Dictionary:
			continue
		var id: String = entry.get("id", "")
		var path: String = entry["files"].get("hud64Clean", "")
		if not id.is_empty():
			_status_descriptions[id] = str(entry.get("effectText", ""))
		if not id.is_empty() and not path.is_empty():
			_manifest["status_" + id] = STATUS_ICON_ROOT + path


func get_status_description(id: String) -> String:
	return _status_descriptions.get(id, "")


func _load_battlebacks() -> void:
	var file: FileAccess = FileAccess.open(BATTLEBACK_ROOT + "all_battlebacks.json", FileAccess.READ)
	if file == null:
		return
	var catalog: Variant = JSON.parse_string(file.get_as_text())
	if not catalog is Dictionary or not catalog.get("scenes") is Array:
		return
	for scene: Variant in catalog["scenes"]:
		if not scene is Dictionary:
			continue
		var id: String = scene.get("id", "")
		var full_hd: String = scene.get("path_1920x1080", "")
		if id.is_empty() or full_hd.is_empty():
			continue
		# The supplied pack stores the exported resolution variants in one directory.
		var flattened: String = "Wuxia_Xianxia_Pixel_Battlebacks_100_v1.0.0_%s_%s__%s" % [
			full_hd.get_slice("/", 0), full_hd.get_slice("/", 1), full_hd.get_file(),
		]
		var path: String = BATTLEBACK_ROOT + flattened
		if not ResourceLoader.exists(path, "Texture2D"):
			path = BATTLEBACK_ROOT + full_hd.get_file()
		_manifest["battleback_" + id] = path


func get_battleback(id: String) -> Texture2D:
	return get_texture("battleback_" + id)


func _load_card_art() -> void:
	var file: FileAccess = FileAccess.open(CARD_ART_ROOT + "cards_144_manifest.json", FileAccess.READ)
	if file == null:
		return
	var catalog: Variant = JSON.parse_string(file.get_as_text())
	if not catalog is Dictionary or not catalog.get("cards") is Array:
		return
	for entry: Variant in catalog["cards"]:
		if not entry is Dictionary:
			continue
		var school: String = str(entry.get("school", ""))
		var slot: String = str(entry.get("slot", "")).to_lower()
		if school.is_empty() or slot.is_empty():
			continue
		var path: String = str(entry.get("iconTransparentPath", ""))
		var id: String = "card_%s_%s" % [school, slot]
		if not path.is_empty() and not _manifest.has(id):
			_manifest[id] = CARD_ART_ROOT + path
		_card_art["%s_%s" % [school, slot]] = entry
	for realm: String in ["dark", "righteous", "spirit"]:
		var id: String = "card_frame_" + realm
		_manifest[id] = CARD_ART_ROOT + "realm_frames/%s_frame.svg" % realm


func get_card_art(card: CardDef) -> Dictionary:
	if card.id == "universal_qi_shield":
		var ward_art: Dictionary = _card_art.get("earth_s1", {})
		return {
			"realm": "spirit",
			"backgroundPath": ward_art.get("backgroundPath", ""),
			"iconTransparentPath": ward_art.get("iconTransparentPath", ""),
		}
	return _card_art.get(card.id, {})


func get_card_art_texture(art: Dictionary, field: String) -> Texture2D:
	var relative_path: String = art.get(field, "")
	if relative_path.is_empty():
		return null
	var path: String = CARD_ART_ROOT + relative_path
	_manifest[path] = path
	return get_texture(path)


func get_card_texture(card: CardDef) -> Texture2D:
	if card == null:
		return null
	var id: String = card.asset_id if not card.asset_id.is_empty() else "card_" + card.id
	return get_texture(id)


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
const AZURE_DISCIPLES: Array[String] = [
	"azure_cloud_youth", "azure_cloud_young_adult",
	"azure_cloud_middle_aged", "azure_cloud_elder",
]
const PROP_FRAME_COUNTS: Dictionary = {
	"rift_gate": 6, "lantern_tower": 4, "fountain": 4, "incense_censer": 4,
}
var _prop_frames: Dictionary = {}


func disciple_sprite(identity: String, role: String, azure: bool = false) -> String:
	var lineup: Array[String] = AZURE_DISCIPLES if azure else DISCIPLES
	if role in ["campaign_pillar", "campaign_instructor", "campaign_meditation"]:
		return lineup[3]
	return lineup[posmod(identity.hash(), lineup.size())]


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
