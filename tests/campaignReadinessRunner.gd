extends Node

var _failed: bool = false


func _ready() -> void:
	_run.call_deferred()


func _check(label: String, passed: bool) -> void:
	print(("PASS: " if passed else "FAIL: ") + label)
	_failed = _failed or not passed


func _run() -> void:
	_check_all_starting_schools()
	_check_old_save()
	_check_region_performance()
	get_tree().quit(1 if _failed else 0)


func _check_all_starting_schools() -> void:
	var view: MapView = MapView.new()
	add_child(view)
	var world: TianxuMaps = TianxuMaps.new(0, TianxuWorld.settlements())
	var campaign: TianxuCampaign = TianxuCampaign.new()
	var cards: Dictionary = CardDatabase.get_all_cards()
	for school: String in TianxuWorld.GRID:
		var profile: PlayerProfile = PlayerProfile.new()
		TianxuCampaign.begin_profile(profile, school, "Balanced", "Lantern", 0)
		profile.campaign["prologue_done"] = true
		var home: String = StoryWorldBindings.home(profile)
		world.bind_profile(profile)
		var mentor: Dictionary = world.pillar_contact(school)
		var region_ok: bool = mentor["name"] == TianxuCast.instructor_name(school) and not AssetRegistry.sprite_preview(mentor["asset"]) == null
		for id: String in [home, school + "_village1", school + "_village2", school + "_village3"]:
			var map: MapDef = world.settlement(id)
			region_ok = _check_settlement_art(view, map) and region_ok
		_check("%s starting region and four settlement renders" % school.capitalize(), region_ok)
		campaign.profile = profile
		var legal: bool = DeckRules.validate(profile.deck, profile.realm, cards)["ok"]
		for realm: int in [1, 2, 3, 8]:
			var previous: Array[String] = profile.deck.duplicate()
			profile.realm = realm
			campaign._complete_campaign_deck()
			var rules: Dictionary = DeckRules.validate(profile.deck, realm, cards)
			if not rules["ok"]:
				print(school, " realm ", realm, " deck: ", rules["errors"])
			legal = legal and rules["ok"] and profile.deck.slice(0, previous.size()) == previous
			for card: String in profile.deck:
				legal = legal and campaign._card_unlocked(card) and profile.collection.get(card, 0) >= profile.deck.count(card)
		_check("%s starter cards remain equipped in legal decks through Ascension" % school.capitalize(), legal)
	campaign.free()
	view.queue_free()


func _check_settlement_art(view: MapView, map: MapDef) -> bool:
	if not view.render_map(map):
		print("No terrain renderer for ", map.id)
		return false
	for building: Dictionary in map.landmarks:
		var tile: Vector2i = building["tile"]
		var contact: Vector2 = (Vector2(tile) + OverworldArt.CELL_CONTACT) * Config.TILE_SIZE
		var bounds: Rect2 = view._fixture_bounds.get(tile, Rect2())
		var aligned: bool = bounds.has_point(contact) if building.get("painted", false) else (
			absf(bounds.end.y - contact.y) <= 1.0 and absf(bounds.get_center().x - contact.x) <= 1.0)
		if not bounds.has_area() or not aligned:
			print("Façade is off its door anchor: ", map.id, " ", building["source_name"])
			return false
		if view._uses_pixel_art(tile):
			var painted := view._exterior_ground.get_children().any(func(art): return art is Sprite2D and art.texture != null) \
				or view._exterior_ground.get_children().any(func(art): return art is GalehavenPixels)
			if not painted:
				print("No painted foundation under doorway: ", map.id, " ", tile)
				return false
		elif view.ground_layer.get_cell_source_id(tile) < 0:
			print("No foundation under doorway: ", map.id, " ", tile)
			return false
	var occupied: Dictionary = {}
	for actor: Dictionary in map.npcs:
		var tile: Vector2i = actor["pos"]
		if occupied.has(tile) or map.get_tile_char(tile) not in FixedMapAdapter.WALKABLE:
			print("Blocked or shared NPC tile: ", map.id, " ", actor["id"])
			return false
		occupied[tile] = true
		var art: String = actor.get("asset_id", "city_guard")
		if AssetRegistry.sprite_preview(art) == null:
			print("Missing NPC art: ", map.id, " ", actor["id"], " ", art)
			return false
	return true


func _check_old_save() -> void:
	var old: PlayerProfile = PlayerProfile.new()
	TianxuCampaign.begin_profile(old, "wood", "Guardian", "Yun", 1)
	old.realm = 5
	old.campaign.erase("chapter_state")
	old.campaign["prologue_done"] = true
	old.campaign["world_seed"] = "-9223372036854775808"
	old.campaign["harvest_start"] = old.total_days - 470
	old.campaign["tasks"]["wood_village2"] = true
	var loaded: PlayerProfile = PlayerProfile.new()
	var persisted: bool = SaveService.save_game(old) and SaveService.load_game(loaded)
	var campaign: TianxuCampaign = TianxuCampaign.new()
	campaign.profile = loaded
	if persisted:
		campaign._complete_campaign_deck()
	_check("an older save keeps identity, deadline, signed seed, and side quests", persisted and loaded.appearance == 1
		and loaded.given_name == "Yun" and loaded.map_id == "wood_city" and loaded.campaign["world_seed"] == "-9223372036854775808"
		and loaded.campaign["tasks"].get("wood_village2", false) and campaign._days_left() == TianxuWorld.BREACH_DAYS - 470)
	_check("an older save acknowledges finished realms and supplies a legal current deck", persisted
		and ChapterProgress.chapter_completed(loaded, 4) and ChapterProgress.completed_quests(loaded) == 0
		and not ChapterProgress.identity_revealed(loaded) and DeckRules.validate(loaded.deck, loaded.realm, CardDatabase.get_all_cards())["ok"])
	campaign.free()


func _check_region_performance() -> void:
	var started: int = Time.get_ticks_usec()
	var world: TianxuMaps = TianxuMaps.new(0, TianxuWorld.settlements())
	var construction_ms: float = (Time.get_ticks_usec() - started) / 1000.0
	var timings: Array[int] = []
	var windows: Array[int] = []
	var stable: bool = true
	for school: String in TianxuWorld.GRID:
		var anchor: Vector2i = world.anchors[school + "_city"]
		var origin: Vector2i = TianxuMaps._origin(TianxuWorld.GRID.find(school))
		var first: MapDef = world.walk_window(anchor)
		var shifted: Vector2i = anchor + Vector2i(TianxuMaps.CHUNK_SIZE, 0)
		var next: MapDef = world.walk_window(shifted)
		var overlap := Rect2i(first.world_origin, Vector2i(96, 96)).intersection(Rect2i(next.world_origin, Vector2i(96, 96)))
		for y: int in range(overlap.position.y, overlap.end.y):
			for x: int in range(overlap.position.x, overlap.end.x):
				var tile := Vector2i(x, y)
				if first.get_terrain_char(tile - first.world_origin) != next.get_terrain_char(tile - next.world_origin):
					stable = false
		for y: int in range(10):
			for x: int in range(10):
				@warning_ignore("integer_division")
				var chunk: Vector2i = origin / TianxuMaps.CHUNK_SIZE + Vector2i(x, y)
				world._chunks.erase(chunk)
				started = Time.get_ticks_usec()
				var rows: Array[PackedStringArray] = world._chunk(chunk)
				timings.append(Time.get_ticks_usec() - started)
				stable = stable and rows.size() == TianxuMaps.CHUNK_SIZE and rows[0].size() == TianxuMaps.CHUNK_SIZE
		started = Time.get_ticks_usec()
		var repeated: MapDef = world.walk_window(anchor)
		windows.append(Time.get_ticks_usec() - started)
		stable = stable and first.rows == repeated.rows
	timings.sort()
	windows.sort()
	var p95: float = timings[floori(timings.size() * 0.95)] / 1000.0
	_check("overlapping stream windows agree and repeated windows keep their terrain", stable)
	_check("1200 region-warm chunks meet the 5 ms target at the 95th percentile", p95 < 5.0)
	print("PERF: catalog %.2f ms, chunk p95 %.3f ms, chunk max %.3f ms, warm window max %.2f ms" % [
		construction_ms, p95, timings[-1] / 1000.0, windows[-1] / 1000.0,
	])
