extends Node

const CARD_ART_ROOT: String = "res://assets/card_assets/"
const BATTLEBACK_ROOT: String = "res://assets/Background/"
const STATUS_ICON_ROOT: String = "res://assets/status_icons/"
const TOWN_RESIDENTS: Array[String] = [
	"farmer", "miner", "fisherman", "city_guard", "blacksmith", "village_elder",
	"alchemist", "clinic_healer", "general_shop_merchant", "inn_keeper",
	"village_task_giver", "notice_board_clerk",
]
const LEFT_FACING_BEASTS: Array[String] = [
	"galewing_hawk", "stormmane_qilin", "depth_black_water_leviathan",
]
const LEFT_FACING_PORTRAITS: Array[String] = ["general_shop_merchant_portrait", "village_elder_portrait"]

var _manifest: Dictionary = {}
var _sheets: Dictionary = {}
var _card_art: Dictionary = {}
var _status_descriptions: Dictionary = {}
var _texture_cache: Dictionary = {}
var _sprite_frames_cache: Dictionary = {}
var _animation_cache: Dictionary = {}


func _ready() -> void:
	reload_manifest()


func reload_manifest() -> void:
	_manifest.clear()
	_sheets.clear()
	_card_art.clear()
	_status_descriptions.clear()
	_texture_cache.clear()
	_sprite_frames_cache.clear()
	_animation_cache.clear()

	var file: FileAccess = FileAccess.open(Config.ASSET_MANIFEST_PATH, FileAccess.READ)
	if file != null:
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			for id: String in parsed:
				var entry: Variant = parsed[id]
				if entry is Dictionary and entry.has("path"):
					_index_sheet(id, entry)
	_load_card_art()
	_load_battlebacks()
	_load_status_icons()


func _index_sheet(id: String, entry: Dictionary) -> void:
	_manifest[id] = "res://assets/" + str(entry["path"])
	_sheets[id] = entry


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


func get_effect_motion(id: String) -> String:
	var entry: Dictionary = _sheets.get(id, {})
	var motion: String = str(entry.get("effectMotion", ""))
	return motion if motion in ["projectile", "target", "eruption", "descent", "movement"] else "target"


func effect_anchors_to_caster(id: String) -> bool:
	var entry: Dictionary = _sheets.get(id, {})
	return entry.get("effectAnchor") == "caster"


func get_effect_release(id: String, frames: Array[Texture2D]) -> Dictionary:
	var entry: Dictionary = _sheets.get(id, {})
	var default_contact: int = 6 if frames.size() == 8 else 1
	var impact_start: int = clampi(int(entry.get("effectContactFrame", default_contact)) - 1, 0, maxi(frames.size() - 1, 0))
	var release_frames: Array[Texture2D] = frames.slice(0, impact_start if impact_start > 0 else frames.size())
	return {
		"frames": release_frames,
		"impact_start": impact_start,
		"faces_left": entry.get("effectReleaseFacing") == "left",
		"track": str(entry.get("effectTrack", "")),
		"drop_slope": float(entry.get("effectDropSlope", 0.0)),
	}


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
		var card_id: String = entry.get("cardId", "")
		if card_id.is_empty():
			var school: String = str(entry.get("school", ""))
			var slot: String = str(entry.get("slot", "")).to_lower()
			if school.is_empty() or slot.is_empty():
				continue
			card_id = "%s_%s" % [school, slot]
		var path: String = str(entry.get("iconTransparentPath", ""))
		var id: String = "card_" + card_id
		if not path.is_empty() and not _manifest.has(id):
			_manifest[id] = CARD_ART_ROOT + path
		_card_art[card_id] = entry
	for realm: String in ["dark", "righteous", "spirit"]:
		var id: String = "card_frame_" + realm
		_manifest[id] = CARD_ART_ROOT + "realm_frames/%s_frame.svg" % realm


func get_card_art(card: CardDef) -> Dictionary:
	return _card_art.get(card.id, {})


func get_card_illustration(art: Dictionary) -> Texture2D:
	var relative_path: String = art.get("illustrationPath", "")
	if relative_path.is_empty():
		return null
	var path: String = CARD_ART_ROOT + relative_path
	if not ResourceLoader.exists(path, "Texture2D"):
		return null
	# Let visible cards hold large illustrations for as long as they use them.
	return ResourceLoader.load(path, "Texture2D") as Texture2D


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


func sprite_preview(id: String) -> Texture2D:
	var sheet_id: String = "sprite_" + id + "_portrait"
	var portrait: Texture2D = get_texture(sheet_id)
	if portrait == null:
		sheet_id += "_neutral"
		portrait = get_texture(sheet_id)
	if portrait == null:
		return null
	var crop: Variant = _sheets.get(sheet_id, {}).get("previewRegion")
	if not crop is Array or crop.size() != 4:
		return portrait
	var region: Rect2 = Rect2(float(crop[0]), float(crop[1]), float(crop[2]), float(crop[3]))
	if not region.has_area() or not Rect2(Vector2.ZERO, portrait.get_size()).encloses(region):
		return portrait
	var cache_key: String = "preview/" + sheet_id
	if not _texture_cache.has(cache_key):
		var trimmed: AtlasTexture = AtlasTexture.new()
		trimmed.atlas = portrait
		trimmed.region = region
		trimmed.filter_clip = true
		_texture_cache[cache_key] = trimmed
	return _texture_cache[cache_key]


func hero_sprite(appearance: int) -> String:
	return "hero_female" if appearance == 1 else "hero_male"


func portrait_faces_left(art: Texture2D) -> bool:
	while art is AtlasTexture:
		art = (art as AtlasTexture).atlas
	if art == null:
		return false
	var basename: String = art.resource_path.get_file().get_basename()
	var entry: Dictionary = _sheets.get("sprite_" + basename, {})
	return str(entry["pixelSuiteFacing"]) == "left" if entry.has("pixelSuiteFacing") else basename in LEFT_FACING_PORTRAITS


func faces_left(id: String, field: bool = false) -> bool:
	var suffix: String = "_idle_side" if field else "_idle"
	if not field and not _sheets.has("sprite_" + id + suffix):
		suffix = "_idle_side"
	var entry: Dictionary = _sheets.get("sprite_" + id + suffix, {})
	if field and not entry.has("pixelSuiteFacing"):
		entry = _sheets.get("sprite_" + id + "_walk_side", {})
	if entry.has("pixelSuiteFacing"):
		return str(entry["pixelSuiteFacing"]) == "left"
	return id in LEFT_FACING_BEASTS or (field and id.begins_with("hero_"))


func resident_sprite(serial: int) -> String:
	return TOWN_RESIDENTS[posmod(serial, TOWN_RESIDENTS.size())]


func get_field_frames(id: String) -> SpriteFrames:
	var cache_key: String = "field/" + id
	if _sprite_frames_cache.has(cache_key):
		return _sprite_frames_cache[cache_key]
	var prefix: String = "sprite_" + id
	var frames: SpriteFrames = SpriteFrames.new()
	for action: String in ["idle", "walk"]:
		for direction: String in ["down", "side", "up"]:
			var pose: String = action + "_" + direction
			var candidates: Array[String] = [pose]
			if action == "idle":
				candidates.append("walk_" + direction)
			if direction != "down":
				candidates.append(action + "_down")
			candidates.append(action)
			for candidate: String in candidates:
				var textures: Array[Texture2D] = get_sheet_frames(prefix + "_" + candidate)
				if textures.is_empty():
					continue
				var walking: bool = action == "walk"
				var entry: Dictionary = _sheets.get(prefix + "_" + candidate, {})
				var idle_cycle: bool = candidate.begins_with("idle") and bool(entry.get("pixelSuiteLoop", false))
				var loop: bool = walking or idle_cycle
				_add_animation(frames, pose, textures, 6.0 if walking else 3.0, loop, textures.size() if loop else 1)
				break
	if frames.has_animation(&"idle_down"):
		frames.remove_animation(&"default")
		var front: Texture2D = frames.get_frame_texture(&"idle_down", 0)
		frames.set_meta("source_feet", front.get_image().get_used_rect().end.y)
	else:
		var prop: Texture2D = get_texture(prefix)
		if prop == null:
			return null
		frames.add_frame(&"default", prop)
	_sprite_frames_cache[cache_key] = frames
	return frames


func get_combat_frames(id: String) -> SpriteFrames:
	var cache_key: String = "combat/" + id
	if _sprite_frames_cache.has(cache_key):
		return _sprite_frames_cache[cache_key]
	var frames: SpriteFrames = SpriteFrames.new()
	for pose: String in ["idle", "attack", "cast", "guard", "hurt", "ko"]:
		var sheet_id: String = "sprite_" + id + "_" + pose
		var textures: Array[Texture2D] = get_sheet_frames(sheet_id)
		if not textures.is_empty():
			var idle_cycle: bool = pose == "idle" and bool(_sheets[sheet_id].get("pixelSuiteLoop", false))
			_add_animation(frames, pose, textures, 4.0 if idle_cycle else 12.0, pose == "idle",
				textures.size() if pose != "idle" or idle_cycle else 1)
	if not frames.has_animation(&"idle"):
		var field_idle: Array[Texture2D] = get_sheet_frames("sprite_" + id + "_idle_side")
		if field_idle.is_empty():
			field_idle = get_sheet_frames("sprite_" + id + "_idle_down")
		if field_idle.is_empty():
			return null
		_add_animation(frames, &"idle", field_idle, 4.0, true, 1)
		var field_step: Array[Texture2D] = get_sheet_frames("sprite_" + id + "_walk_side")
		if not field_step.is_empty() and not frames.has_animation(&"attack"):
			_add_animation(frames, &"attack", field_step, 12.0, false, field_step.size())
	if id in ["hero_male", "hero_female"]:
		for school: String in SchoolCards.NAMES:
			for action: String in ["attack", "cast", "guard"]:
				var pose: String = action + "_" + school
				var textures: Array[Texture2D] = get_sheet_frames("sprite_" + id + "_" + pose)
				if not textures.is_empty():
					_add_animation(frames, pose, textures, 12.0, false, textures.size())
	frames.remove_animation(&"default")
	_sprite_frames_cache[cache_key] = frames
	return frames


func _add_animation(
	frames: SpriteFrames, animation: StringName, textures: Array[Texture2D],
	fps: float, loop: bool, count: int
) -> void:
	frames.add_animation(animation)
	frames.set_animation_speed(animation, fps)
	frames.set_animation_loop(animation, loop)
	for i: int in range(count):
		frames.add_frame(animation, textures[i])


func get_sheet_frames(id: String) -> Array[Texture2D]:
	if _animation_cache.has(id):
		return _animation_cache[id]
	var textures: Array[Texture2D] = []
	if not _sheets.has(id):
		return textures
	var sheet: Texture2D = get_texture(id)
	if sheet == null:
		return textures
	var entry: Dictionary = _sheets[id]
	var extent: Vector2i = Vector2i(int(entry["frameWidth"]), int(entry["frameHeight"]))
	var count: int = int(entry["frameCount"])
	var size: Vector2i = Vector2i(sheet.get_size())
	if extent.x <= 0 or extent.y <= 0 or count <= 0:
		return textures
	@warning_ignore("integer_division")
	var columns: int = size.x / extent.x
	@warning_ignore("integer_division")
	var rows: int = size.y / extent.y
	if count > columns * rows:
		return textures
	var playback: Array = entry.get("playbackFrames", range(count))
	for source_index: Variant in playback:
		var i: int = int(source_index)
		if i < 0 or i >= count:
			continue
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = sheet
		@warning_ignore("integer_division")
		frame.region = Rect2(Vector2i(i % columns, i / columns) * extent, extent)
		frame.filter_clip = true
		textures.append(frame)
	_animation_cache[id] = textures
	return textures
