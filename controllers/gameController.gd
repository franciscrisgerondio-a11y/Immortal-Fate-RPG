class_name GameController
extends Node

const Profiles = preload("res://ai/profiles.gd")

enum GameState {
	TITLE,
	OVERWORLD,
	DIALOGUE,
	BATTLE,
	MENU,
	BREAKTHROUGH,
	NPC_INTERACTION,
	CAMPAIGN_PANEL,
}

var _state: GameState = GameState.TITLE:
	set(value):
		_state = value
		if _quest_tracker != null:
			_quest_tracker.visible = value == GameState.OVERWORLD and _campaign != null
		if _wayfinding != null:
			_wayfinding.visible = value == GameState.OVERWORLD and _campaign != null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _profile: PlayerProfile = PlayerProfile.new()
var _realms: Array[RealmDef] = []
var _items: Dictionary = {}
var _enemies: Dictionary = {}
var _maps: Dictionary = {}
var _current_map: MapDef = null

var _world_viewport: SubViewport
var _world_root: Node2D = null
var _map_view: MapView = null
var _debug_overlay: DebugGridOverlay = null
var _galehaven_review: Node2D
var _galehaven_controls: HBoxContainer
var _galehaven_anchors: Button
var _galehaven_gate: Button
var _galehaven_status: Label
var _location_hud: PanelContainer
var _location_name: Label
var _location_details: Label
var _interact_prompt: Label
var _player_actor: PlayerActor = null
var _camera: Camera2D = null
var _npcs: Array[NpcActor] = []

var _quest_tracker: QuestTracker
var _wayfinding: WorldWayfinding
var _town_waypoint: Dictionary = {}
var _ui_layer: CanvasLayer = null
var _title_screen: TitleScreen = null
var _dialogue_box: DialogueBox = null
var _npc_interaction: NpcInteraction
var _selected_npc: NpcActor
var _facing_npc: NpcActor
var _prologue_mentor: NpcActor
var _prologue_narration_index: int = -1
var _story_scene_id: String = ""
var _battle_screen: BattleScreen = null
var _menu_screen: MenuScreen = null
var _shop_screen: ShopScreen = null
var _touch_controls: TouchControls = null
var _fade_rect: ColorRect = null

var _campaign: TianxuCampaign
var _campaign_places: Dictionary = {}
var _world_generator: TianxuMaps
var _exterior: TianxuExterior
var _exterior_view: MapDef
var _scenery_npcs: Array[NpcActor] = []
var _town_arrival: String = "arrival"
var _town_arrival_lane: Vector2i = Vector2i.ZERO
var _click_path: Array[Vector2i] = []
var _click_target: Vector2i = Vector2i(-1, -1)
var _maw_steps: int = 0
var _pending_world_duelist: NpcActor
var _frozen_tiles: Dictionary = {}
var _cultivation: CultivationController = null
var _battle_controller: BattleController = null

var _steps_since_encounter: int = 0
var _debug_user_override: int = -1
var _input_locked: bool = false
var _pending_battle_enemy_id: String = ""
var _pending_battle_flag_id: String = ""
var _pending_battle_tribulation: bool = false
var _dialogue_return_state: GameState = GameState.OVERWORLD


func _ready() -> void:
	_rng.seed = Config.DEFAULT_GAME_SEED + int(Time.get_unix_time_from_system())
	_realms = WorldCatalog.build_realms()
	_items = WorldCatalog.build_items()
	_enemies = WorldCatalog.build_enemies()
	_maps = WorldCatalog.build_maps()

	_cultivation = CultivationController.new()
	add_child(_cultivation)
	_cultivation.bind_profile(_profile)

	_build_world()
	_build_ui()

	_battle_controller = BattleController.new()
	add_child(_battle_controller)
	_battle_controller.setup(_battle_screen, _profile, _cultivation, _realms, _rng)
	_battle_controller.battle_completed.connect(_on_battle_completed)

	_enter_title()


func _build_world() -> void:
	var world_display: SubViewportContainer = SubViewportContainer.new()
	world_display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world_display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world_display.stretch = true
	world_display.stretch_shrink = Config.WORLD_RENDER_SCALE
	add_child(world_display)
	world_display.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_world_viewport = SubViewport.new()
	_world_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_world_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	world_display.add_child(_world_viewport)

	_world_root = Node2D.new()
	_world_root.visible = false
	_world_root.y_sort_enabled = true
	_world_viewport.add_child(_world_root)

	_map_view = MapView.new()
	_world_root.add_child(_map_view)

	_galehaven_review = preload("res://views/galehavenReview.gd").new()
	_world_root.add_child(_galehaven_review)

	_debug_overlay = DebugGridOverlay.new()
	_world_root.add_child(_debug_overlay)

	_player_actor = PlayerActor.new()
	_world_root.add_child(_player_actor)
	_player_actor.step_finished.connect(_on_player_step_finished)
	_player_actor.turned.connect(func(_direction: Vector2i) -> void: _update_interact_prompt())

	_camera = Camera2D.new()
	_camera.enabled = true
	_player_actor.add_child(_camera)


func _build_ui() -> void:
	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 20
	add_child(_ui_layer)

	_wayfinding = WorldWayfinding.new()
	_ui_layer.add_child(_wayfinding)
	_wayfinding.bind_camera(_world_root, _world_viewport)
	_quest_tracker = QuestTracker.new()
	_ui_layer.add_child(_quest_tracker)

	_location_hud = PanelContainer.new()
	_location_hud.hide()
	_location_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_location_hud.theme = StoryUi.menu_theme()
	_location_hud.add_theme_stylebox_override("panel", StoryUi.box(Color("#142220f2"), StoryUi.BRASS, 14))
	_ui_layer.add_child(_location_hud)
	StoryUi.bounds(_location_hud, Vector4(0.015, 0.025, 0.015, 0.025))
	var location_badge := HBoxContainer.new()
	location_badge.add_theme_constant_override("separation", 10)
	_location_hud.add_child(location_badge)
	var crest := StoryUi.artwork(location_badge, AssetRegistry.get_texture("sprite_marker_city"))
	crest.custom_minimum_size = Vector2(39, 45)
	var location_lines: VBoxContainer = VBoxContainer.new()
	location_badge.add_child(location_lines)
	_location_name = Label.new()
	_location_name.theme_type_variation = &"TianxuHeading"
	_location_name.add_theme_font_size_override("font_size", 28)
	location_lines.add_child(_location_name)
	_location_details = Label.new()
	_location_details.theme_type_variation = &"TianxuCaption"
	_location_details.add_theme_font_size_override("font_size", 20)
	location_lines.add_child(_location_details)
	_galehaven_controls = HBoxContainer.new()
	_galehaven_controls.hide()
	location_lines.add_child(_galehaven_controls)
	_galehaven_anchors = Button.new()
	_galehaven_anchors.text = "Design Anchors"
	_galehaven_anchors.toggle_mode = true
	_galehaven_anchors.focus_mode = Control.FOCUS_NONE
	_galehaven_anchors.toggled.connect(_galehaven_review.set_anchors)
	_galehaven_controls.add_child(_galehaven_anchors)
	_galehaven_gate = Button.new()
	_galehaven_gate.text = "Gate Walkthrough"
	_galehaven_gate.toggle_mode = true
	_galehaven_gate.focus_mode = Control.FOCUS_NONE
	_galehaven_gate.toggled.connect(func(enabled: bool) -> void:
		_galehaven_review.set_walkthrough(enabled, _player_actor.tile_pos))
	_galehaven_controls.add_child(_galehaven_gate)
	_galehaven_status = Label.new()
	_galehaven_status.hide()
	_galehaven_status.add_theme_font_size_override("font_size", 17)
	location_lines.add_child(_galehaven_status)
	_wayfinding.hud_panels.assign([_location_hud, _quest_tracker])

	_interact_prompt = Label.new()
	_interact_prompt.hide()
	_interact_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interact_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interact_prompt.theme = StoryUi.menu_theme()
	_interact_prompt.add_theme_stylebox_override("normal", StoryUi.box(Color("#142220f2"), StoryUi.BRASS, 12))
	_interact_prompt.add_theme_font_size_override("font_size", 24)
	_ui_layer.add_child(_interact_prompt)
	StoryUi.bounds(_interact_prompt, Vector4(0.31, 0.87, 0.69, 0.87))

	_title_screen = TitleScreen.new()
	_ui_layer.add_child(_title_screen)
	_title_screen.new_game_requested.connect(_on_new_game)
	_title_screen.continue_requested.connect(_on_continue_game)
	_title_screen.arena_requested.connect(_open_arena)
	_title_screen.story_requested.connect(_new_story)
	_title_screen.boss_duels_requested.connect(_open_boss_duels)

	_touch_controls = TouchControls.new()
	_touch_controls.visible = false
	_ui_layer.add_child(_touch_controls)

	_battle_screen = BattleScreen.new()
	_ui_layer.add_child(_battle_screen)

	_menu_screen = MenuScreen.new()
	_ui_layer.add_child(_menu_screen)
	_menu_screen.tab_selected.connect(func(_tab: String) -> void: _refresh_menu())
	_menu_screen.meditate_requested.connect(_on_menu_meditate)
	_menu_screen.stage_breakthrough_requested.connect(_on_menu_stage_breakthrough)
	_menu_screen.deck_add_requested.connect(_on_menu_deck_add)
	_menu_screen.deck_remove_requested.connect(_on_menu_deck_remove)
	_menu_screen.card_upgrade_requested.connect(_on_card_upgrade)
	_menu_screen.ending_requested.connect(_on_ending_requested)
	_menu_screen.path_requested.connect(_on_path_requested)
	_menu_screen.school_requested.connect(_on_school_requested)
	_menu_screen.respec_requested.connect(_on_respec_requested)
	_menu_screen.cooldown_requested.connect(_on_cooldown_requested)
	_menu_screen.save_requested.connect(_on_menu_save)
	_menu_screen.close_requested.connect(_close_menu)

	_shop_screen = ShopScreen.new()
	_ui_layer.add_child(_shop_screen)
	_shop_screen.buy_requested.connect(_on_buy_stage_pill)
	_shop_screen.close_requested.connect(_close_menu)

	_dialogue_box = DialogueBox.new()
	_ui_layer.add_child(_dialogue_box)
	_dialogue_box.dialogue_finished.connect(_on_dialogue_finished)
	_dialogue_box.line_changed.connect(_on_dialogue_line_changed)
	_npc_interaction = NpcInteraction.new()
	_ui_layer.add_child(_npc_interaction)
	_npc_interaction.talk_requested.connect(_talk_to_npc)
	_npc_interaction.attack_requested.connect(_attack_npc)
	_npc_interaction.dismiss_requested.connect(_dismiss_npc)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_fade_rect)
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _open_boss_duels() -> void:
	_title_screen.hide()
	var duels: BossDuelsScreen = BossDuelsScreen.new()
	_ui_layer.add_child(duels)
	duels.closed.connect(func() -> void:
		duels.queue_free()
		_enter_title()
	)


func _open_arena() -> void:
	_title_screen.hide()
	var arena: ArenaScreen = ArenaScreen.new()
	_ui_layer.add_child(arena)
	arena.closed.connect(func() -> void:
		arena.queue_free()
		_enter_title()
	)


func _enter_title() -> void:
	_state = GameState.TITLE
	_world_root.visible = false
	_touch_controls.visible = false
	_menu_screen.visible = false
	_battle_screen.visible = false
	_dialogue_box.visible = false
	_title_screen.present_main_menu()


func _new_story() -> void:
	TianxuCampaign.begin_profile(_profile, _title_screen.selected_school(), _title_screen.selected_preset(),
		_title_screen.story_name(), _title_screen.story_appearance())
	var seed_text: String = _title_screen._world_seed.text.strip_edges()
	var world_seed: int = seed_text.to_int() if seed_text.is_valid_int() else (_rng.randi() << 32) | _rng.randi()
	_profile.campaign["world_seed"] = str(world_seed)
	_open_campaign()


func _open_campaign() -> void:
	_title_screen.hide()
	_campaign_places = TianxuWorld.settlements()
	if not _profile.campaign.has("world_seed"):
		_profile.campaign["world_seed"] = str(Config.DEFAULT_GAME_SEED)
		_profile.campaign.erase("walk_map")
	_world_generator = TianxuMaps.new(str(_profile.campaign["world_seed"]).to_int(), _campaign_places)
	_world_generator.bind_profile(_profile)
	_exterior = TianxuExterior.new(_world_generator)
	_profile.campaign.get_or_add("last_arrival", _profile.map_id)
	_maps = WorldCatalog.build_maps()
	var needs_prologue: bool = not bool(_profile.campaign.get("prologue_done", false))
	_campaign = TianxuCampaign.new()
	_campaign.profile = _profile
	_campaign.world = _world_generator
	_campaign.closed.connect(_close_campaign)
	_campaign.reload_requested.connect(_reload_campaign)
	_campaign.walk_requested.connect(_resume_campaign_walk)
	_campaign.maw_requested.connect(_walk_into_maw)
	_campaign.settlement_reached.connect(_visit_campaign_settlement)
	_campaign.panel_required.connect(_cover_campaign_walk)
	_campaign.world_encounter_finished.connect(_show_world_encounter_result)
	_campaign.story_scene_requested.connect(_show_campaign_story)
	_campaign.town_waypoint_requested.connect(_choose_town_waypoint)
	_ui_layer.add_child(_campaign)
	if _campaign._screen.visible:
		return
	_restore_campaign_walk()
	if _campaign_has_ended():
		_show_campaign_panel("Settlement")
	else:
		if needs_prologue:
			_campaign.hide()
			_enter_overworld()
			_show_prologue()
		else:
			# Deadline entry can start a mandatory scene or an ending; do this only
			# after the map and the selected hero's portrait have been restored.
			_campaign.check_deadline_after_load()
			if not _story_scene_id.is_empty() or _campaign._screen.visible:
				return
			if _campaign_has_ended():
				_show_campaign_panel("Quests")
			elif not _campaign.resume_story_scene():
				_resume_campaign_walk()


func _restore_campaign_walk() -> void:
	var walking_map: String = str(_profile.campaign.get("walk_map", _profile.map_id))
	var has_saved_tile: bool = _profile.campaign.has("walk_map")
	if StoryWorldBindings.site_realm(walking_map) >= 0 and not StoryWorldBindings.can_enter(_profile, walking_map):
		walking_map = _profile.map_id
		has_saved_tile = false
	if walking_map == TianxuMaps.WORLD_ID:
		_load_world_at(_exterior.restore_legacy_world(_saved_world_tile()))
		if not _can_restore_walk_tile(_profile.tile_pos):
			_load_world_at(_exterior.outside(_profile.map_id, "south"))
	else:
		var map: MapDef = _campaign_map(walking_map)
		var arrival: Vector2i = map.spawns.get("start", map.spawns.get("arrival", map.spawns.get("arrival_a", Vector2i.ZERO)))
		var saved: Vector2i = _profile.tile_pos
		if _world_generator.passes.has(walking_map) and not bool(_profile.campaign.get("exterior_coordinates", false)):
			saved = _exterior.restore_legacy_pass(walking_map, saved)
		if walking_map == "wind_city" and not _profile.campaign.get("galehaven_local", false):
			saved = GalehavenLayout.local_tile(saved)
		var spawn: Vector2i = saved if has_saved_tile and map.is_in_bounds(saved) else arrival
		_load_campaign_map(walking_map, spawn)
		if spawn != arrival and not _can_restore_walk_tile(spawn):
			_player_actor.place_at_tile(arrival)
			_profile.tile_pos = arrival
			_update_debug_overlay()


func _can_restore_walk_tile(tile: Vector2i) -> bool:
	var warp: Dictionary = _current_map.warps.get(_current_map.pos_key(tile), {})
	return _is_tile_walkable(tile) and (warp.is_empty() or warp.has("road_lane"))


func _campaign_map(id: String) -> MapDef:
	if not _maps.has(id):
		if StoryWorldBindings.site_realm(id) >= 0:
			var host: Dictionary = StoryWorldBindings.host_site(id, _profile)
			_maps[id] = StoryWorldBindings.build(id, _profile, _room_id(host["town"], host["service"]))
		elif id.contains("@"):
			_maps[id] = _world_generator.interior(id, _campaign_map(id.get_slice("@", 0)))
		elif _world_generator.passes.has(id):
			_maps[id] = _exterior.area(id)
		elif id == "wind_city":
			_maps[id] = GalehavenLayout.local_map(_exterior.area(id))
		elif id.begins_with("maw_"):
			_maps[id] = _world_generator.depth_map(id.get_slice("_", 1).to_int(), id.get_slice("_", 2).to_int())
		else:
			_maps[id] = _exterior.area(id)
	return _maps[id]


func _room_id(town_id: String, service: String) -> String:
	var town: MapDef = _campaign_map(town_id)
	for id: String in town.locations:
		if town.locations[id]["name"] == service:
			return id
	return ""


func _choose_town_waypoint(service: String) -> void:
	var town_id: String = _current_map.id.get_slice("@", 0)
	_town_waypoint = {} if service.is_empty() else StoryQuestTargets.room(town_id, service)
	_resume_campaign_walk()


func _refresh_wayfinding() -> void:
	if _campaign == null:
		return
	var target: Dictionary = _campaign.navigation_target() if _town_waypoint.is_empty() else _town_waypoint
	var marker: Dictionary = _quest_marker(target)
	_wayfinding.present(marker.get("tile", WorldWayfinding.NO_TILE), marker.get("label", ""),
		marker.get("object", false), marker.get("road", false))
	_quest_tracker.set_waypoint(marker.get("label", ""))


func _quest_marker(target: Dictionary) -> Dictionary:
	if target.is_empty() or _current_map == null:
		return {}
	var site_id: String = target.get("site", "")
	var town: String = target.get("town", "")
	if town.is_empty():
		var host: Dictionary = StoryWorldBindings.host_site(site_id, _profile)
		town = host.get("town", "")
	if town.is_empty():
		return {}
	var current: String = _current_map.id
	if current == TianxuMaps.WORLD_ID:
		return _mainland_marker(town)
	if _world_generator.passes.has(current):
		var exits: Dictionary = _world_generator.passes[current]
		var destination: Vector2i = _world_generator.anchors[town]
		var toward_a: bool = destination.distance_squared_to(exits["a"]) < destination.distance_squared_to(exits["b"])
		return _door_marker(TianxuMaps.WORLD_ID, "Exit the Border Pass", "pass_a" if toward_a else "pass_b")
	if current.begins_with("maw_"):
		var arrival: Vector2i = _current_map.spawns["arrival"]
		return {"tile": arrival + Vector2i.DOWN, "label": "Rift Anchor"}
	var destination_id: String = site_id if not site_id.is_empty() else _room_id(town, target["room"])
	if destination_id.is_empty():
		return {}
	if destination_id == current:
		return _local_object_marker(target)
	# Follow the actual door network up to the common parent and down to the destination.
	var child: String = destination_id
	while not child.is_empty():
		var parent: String = _wayfinding_parent(child)
		if parent == current:
			return _door_marker(child, _campaign_map(child).display_name)
		child = parent
	var exit_id: String = _wayfinding_parent(current)
	if exit_id == TianxuMaps.WORLD_ID:
		var delta: Vector2i = _world_generator.anchors[town] - _world_generator.anchors[current]
		var side: String = "east" if delta.x > 0 else "west"
		if absi(delta.y) > absi(delta.x):
			side = "south" if delta.y > 0 else "north"
		return _door_marker(exit_id, side.capitalize() + " Road", side)
	return _door_marker(exit_id, "Return to " + _campaign_map(exit_id).display_name) if not exit_id.is_empty() else {}


func _wayfinding_parent(id: String) -> String:
	if id.contains("@"):
		return id.get_slice("@", 0)
	if _campaign_places.has(id):
		return TianxuMaps.WORLD_ID
	match id:
		StoryWorldBindings.ROAD: return StoryWorldBindings.SHELTER
		StoryFinalMaps.THRONE: return StoryFinalMaps.WARDLINE
		StoryFinalMaps.ENDING: return StoryFinalMaps.THRONE
	var host: Dictionary = StoryWorldBindings.host_site(id, _profile)
	return _room_id(host["town"], host["service"]) if not host.is_empty() else ""


func _local_object_marker(target: Dictionary) -> Dictionary:
	if target.has("action"):
		for tile: Vector2i in _current_map.interactables:
			var fixture: Dictionary = _current_map.interactables[tile]
			if fixture["action"] == target["action"] and (not target.has("field") or fixture.get(target["field"]) == target["value"]):
				return {"tile": tile, "label": target["label"], "object": true}
	else:
		for npc: NpcActor in _npcs:
			if npc.npc_id == target.get("npc", "service"):
				return {"tile": npc.tile_pos, "label": target["label"], "object": true}
	return {}


func _door_marker(destination: String, label: String, spawn: String = "") -> Dictionary:
	for key: String in _current_map.warps:
		var warp: Dictionary = _current_map.warps[key]
		if warp["target_map"] == destination and (spawn.is_empty() or warp["target_spawn"] == spawn):
			var tile := Vector2i(key.get_slice(",", 0).to_int(), key.get_slice(",", 1).to_int())
			return {"tile": tile, "label": warp.get("label", label)}
	return {}


func _mainland_marker(town: String) -> Dictionary:
	var destination: Vector2i = _world_generator.anchors[town]
	var current: Vector2i = _current_map.world_origin + _player_actor.tile_pos
	var current_school: String = TianxuMaps.dominion_at(current)
	var goal_school: String = TianxuMaps.dominion_at(destination)
	var label: String = _campaign_places[town]["name"]
	if current_school == goal_school:
		var mouth: Vector2i = _exterior.nearest_road(town, current)
		return {"tile": mouth - _current_map.world_origin, "label": label, "road": true}
	var goal_region: Vector2i = TianxuMaps._origin(TianxuWorld.GRID.find(goal_school))
	var current_region: Vector2i = TianxuMaps._origin(TianxuWorld.GRID.find(current_school))
	var best_distance: float = INF
	for ends: Dictionary in _world_generator.passes.values():
		var schools: Array = ends["schools"]
		var side: int = schools.find(current_school)
		if side < 0:
			continue
		var neighbor: String = schools[1 - side]
		var region: Vector2i = TianxuMaps._origin(TianxuWorld.GRID.find(neighbor))
		var mouth: Vector2i = _exterior.outside("pass_%s_%s" % [schools[0], schools[1]], "a" if side == 0 else "b")
		var distance: float = current.distance_squared_to(mouth)
		if region.distance_squared_to(goal_region) < current_region.distance_squared_to(goal_region) and distance < best_distance:
			best_distance = distance
			destination = mouth
			label = "Pass to " + neighbor.capitalize()
	return {"tile": destination - _current_map.world_origin, "label": label}


func _set_map_labels() -> void:
	var labels: Array[Dictionary] = []
	for building: Dictionary in _current_map.landmarks:
		var room_id: String = "%s@%d" % [_current_map.id, building.get("index", -1)]
		var location: Dictionary = _current_map.locations.get(room_id, {})
		var label: String = location.get("name", building.get("source_name", ""))
		if not label.is_empty():
			labels.append({"tile": building["tile"], "label": label})
	for key: String in _current_map.warps:
		var warp: Dictionary = _current_map.warps[key]
		if warp.has("label") and warp.get("show_label", true) and StoryWorldBindings.site_realm(warp["target_map"]) <= _profile.realm:
			var tile := Vector2i(key.get_slice(",", 0).to_int(), key.get_slice(",", 1).to_int())
			var grouped: bool = warp.has("entry_direction") \
				or (_current_map.id == TianxuMaps.WORLD_ID and _world_generator.passes.has(warp["target_map"]))
			labels.append({"tile": tile, "label": warp["label"], "group": warp["target_map"] if grouped else ""})
	_wayfinding.entries = labels
	_wayfinding.queue_redraw()


func _load_campaign_map(id: String, tile: Vector2i) -> void:
	_campaign_map(id)
	_cancel_approach()
	if id == "wind_city":
		_profile.campaign["galehaven_local"] = true
	_profile.campaign["walk_map"] = id
	_profile.campaign["exterior_coordinates"] = true
	_load_map(id, tile)


func _campaign_has_ended() -> bool:
	return _profile.campaign.get("result", "") != "" and not bool(_profile.campaign.get("sovereign", false))


func _close_campaign() -> void:
	_story_scene_id = ""
	_clear_prologue_mentor()
	_prologue_narration_index = -1
	_town_waypoint.clear()
	_dialogue_box.hide()
	_campaign.hide()
	_campaign.queue_free()
	_campaign = null
	_exterior = null
	_exterior_view = null
	_enter_title()


func _reload_campaign() -> void:
	if not SaveService.load_game(_profile):
		return
	_close_campaign()
	_cancel_approach()
	_frozen_tiles.clear()
	_pending_world_duelist = null
	_maw_steps = 0
	_input_locked = false
	_open_campaign()


func _cover_campaign_walk() -> void:
	_state = GameState.CAMPAIGN_PANEL
	_touch_controls.hide()


func _show_campaign_panel(section: String, zone: int = -1) -> void:
	_cover_campaign_walk()
	_cancel_approach()
	if _current_map.id == TianxuMaps.WORLD_ID:
		_campaign.world_position = _current_map.world_origin + _player_actor.tile_pos
	elif _world_generator.passes.has(_current_map.id):
		_campaign.world_position = _current_map.world_origin + _player_actor.tile_pos
	else:
		_campaign.world_position = _world_generator.anchors[_profile.map_id]
	if section in ["Travel", "Lantern Network"]:
		_campaign._travel_school = ""
	var town_id: String = _current_map.id.get_slice("@", 0)
	var in_town: bool = _campaign_places.has(town_id)
	_campaign.settlement_map = _campaign_map(town_id) if in_town else null
	_campaign.settlement_tile = _player_actor.tile_pos
	if in_town and town_id != _current_map.id:
		var room: Dictionary = _campaign.settlement_map.locations.get(_current_map.id, {})
		_campaign.settlement_tile = room.get("outside", _campaign.settlement_map.spawns.get("arrival", Vector2i.ZERO))
	_campaign.present(section, in_town, zone)


func _show_world_encounter_result(summary: String) -> void:
	_resume_campaign_walk()
	if _state == GameState.OVERWORLD:
		var lines: Array[String] = []
		lines.assign(summary.split("\n", false))
		_show_dialogue(lines)


func _resume_campaign_walk() -> void:
	if _campaign_has_ended() or _campaign._screen.visible:
		return
	if not _campaign.pending_story_scene().is_empty():
		_campaign.resume_story_scene()
		return
	if _campaign._days_left() == 0 and _campaign._half_step() and _profile.campaign["path"] == "":
		_show_campaign_panel("Quests")
		return
	var saved_map: String = str(_profile.campaign.get("walk_map", _profile.map_id))
	if StoryWorldBindings.site_realm(saved_map) >= 0:
		_maps.erase(saved_map)
		_restore_campaign_walk()
	elif _current_map == null or _current_map.id != saved_map or _player_actor.tile_pos != _profile.tile_pos or saved_map.begins_with("maw_"):
		_load_campaign_map(saved_map, _profile.tile_pos)
	_campaign.hide()
	_enter_overworld()


func _show_campaign_world(side: String, lane: int = 0) -> void:
	if _campaign_has_ended():
		return
	if not _campaign_places.has(_current_map.id):
		return
	_load_world_at(_exterior.outside(_current_map.id, side, lane))
	_resume_campaign_walk()


func _walk_into_maw(zone: int, depth: int) -> void:
	if not _campaign_places.has(_current_map.id) or zone < 0 or zone > mini(_profile.realm, 7) or depth < 1 or depth > 10 or _campaign_has_ended():
		return
	var clears: Dictionary = _profile.campaign["clears"]
	if depth > 1 and int(clears.get("%d:%d" % [zone, depth - 1], 0)) < 3:
		return
	var map: MapDef = _campaign_map("maw_%d_%d" % [zone, depth])
	_maw_steps = 0
	_load_campaign_map(map.id, map.spawns["arrival"])
	_campaign.hide()
	_enter_overworld()


func _saved_world_tile() -> Vector2i:
	var fallback: Vector2i = _world_generator.anchors[_profile.map_id]
	return Vector2i(int(_profile.campaign.get("world_x", fallback.x)), int(_profile.campaign.get("world_y", fallback.y)))


func _record_world_tile(tile: Vector2i) -> void:
	_profile.campaign["world_x"] = tile.x
	_profile.campaign["world_y"] = tile.y


func _load_world_at(tile: Vector2i) -> void:
	var map: MapDef = _exterior_view if _exterior_view != null and _view_has_sightline(tile) else _exterior.window(tile)
	_maps[map.id] = map
	_record_world_tile(tile)
	_load_campaign_map(map.id, tile - map.world_origin)


func _visit_campaign_settlement(id: String) -> void:
	var map: MapDef = _campaign_map(id)
	_profile.campaign["last_arrival"] = id
	_profile.campaign["visited"][id] = true
	_load_campaign_map(id, (map.spawns[_town_arrival] as Vector2i) + _town_arrival_lane)
	_resume_campaign_walk()


func _is_connected_exterior() -> bool:
	return _campaign != null and _current_map != null and _current_map.id != "wind_city" and (_current_map.id == TianxuMaps.WORLD_ID or _exterior.areas.has(_current_map.id))


func _leave_exterior_map(tile: Vector2i, previous: Vector2i) -> bool:
	if _current_map.id == "wind_city" and not _current_map.is_in_bounds(tile):
		var exit: Dictionary = _current_map.warps[_current_map.pos_key(previous)]
		_load_world_at(_exterior.outside("wind_city", exit["target_spawn"], exit["road_lane"]))
		return true
	if not _is_connected_exterior():
		return false
	var id: String = _current_map.id
	var world_tile: Vector2i = _current_map.world_origin + tile
	var destination: String = _exterior.area_at(world_tile)
	if destination == id:
		return false
	if id != TianxuMaps.WORLD_ID and not _current_map.warps.get(_current_map.pos_key(previous), {}).has("road_lane"):
		return false
	if destination == TianxuMaps.WORLD_ID:
		_load_world_at(world_tile)
		return true
	var landing: Vector2i = world_tile - _exterior.areas[destination].position
	if destination == "wind_city":
		var proxy := _exterior.area(destination)
		var gate: Dictionary = proxy.warps.get(proxy.pos_key(landing), {})
		var outward: Vector2i = gate.get("entry_direction", Vector2i.ZERO)
		if outward.x != 0:
			landing = GalehavenLayout.side_lip(outward, gate["road_lane"]) - outward
		else:
			landing = GalehavenLayout.local_tile(landing)
	if _campaign_places.has(destination):
		_town_arrival = "arrival"
		_town_arrival_lane = landing - (_campaign_map(destination).spawns["arrival"] as Vector2i)
		if destination == str(_profile.campaign["last_arrival"]):
			_visit_campaign_settlement(destination)
		else:
			_campaign._take_trip(destination, 1)
		_town_arrival_lane = Vector2i.ZERO
	else:
		var before: int = _campaign._days_left()
		_cultivation.advance_time_slot()
		_campaign._after_action(before)
		if not _campaign_has_ended():
			_load_campaign_map(destination, landing)
	if _current_map.id == id:
		_player_actor.place_at_tile(previous)
		_profile.tile_pos = previous
	return true


func _present_exterior(spawn: Vector2i) -> bool:
	var center: Vector2i = _current_map.world_origin + spawn
	if _current_map.id == TianxuMaps.WORLD_ID:
		_exterior_view = _current_map
	elif _exterior_view == null or not _view_has_sightline(center):
		_exterior_view = _exterior.window(center)
	var offset: Vector2i = _exterior_view.world_origin - _current_map.world_origin
	var painted: bool = _map_view.render_map(_exterior_view, offset)
	for npc: NpcActor in _scenery_npcs:
		npc.queue_free()
	_scenery_npcs.clear()
	if _current_map.id != TianxuMaps.WORLD_ID:
		for entry: Dictionary in _exterior_view.npcs:
			var tile: Vector2i = entry["pos"] + offset
			if _current_map.is_in_bounds(tile):
				continue
			var projected: Dictionary = entry.duplicate()
			projected["pos"] = tile
			var actor := NpcActor.new()
			_world_root.add_child(actor)
			actor.configure(projected)
			_scenery_npcs.append(actor)
	return painted


func _view_has_sightline(center: Vector2i) -> bool:
	var full := Rect2i(_exterior_view.world_origin, Vector2i(_exterior_view.get_width(), _exterior_view.get_height()))
	var visible: Vector2i = Vector2i((Vector2(_world_viewport.size) / (_camera.zoom.x * Config.TILE_SIZE * 2.0)).ceil())
	var sightline := Rect2i(center - visible, visible * 2 + Vector2i.ONE).grow(3)
	return full.encloses(sightline.intersection(Rect2i(Vector2i.ZERO, TianxuMaps.WORLD_SIZE)))


func _enter_mapped_settlement(id: String, arrival_side: String = "", lane: int = 0) -> void:
	if TianxuMaps.TOWN_GATES.has(arrival_side):
		_town_arrival = arrival_side
		var outward: Vector2i = TianxuMaps.TOWN_GATES[arrival_side]
		_town_arrival_lane = Vector2i(-outward.y, outward.x) * lane
	elif _current_map.id == TianxuMaps.WORLD_ID:
		for side: String in TianxuMaps.TOWN_GATES:
			if TianxuMaps.TOWN_GATES[side] == -_player_actor.facing_dir:
				_town_arrival = side
				break
	if id != str(_profile.campaign["last_arrival"]):
		_campaign._take_trip(id, 1)
	else:
		_visit_campaign_settlement(id)
	_town_arrival = "arrival"
	_town_arrival_lane = Vector2i.ZERO


func _on_new_game() -> void:
	_profile.create_default()
	_profile.main_school = _title_screen.selected_school()
	_profile.schools = [_profile.main_school]
	_profile.stat_preset = _title_screen.selected_preset()
	_profile.initialize_collection()
	_profile.deck = RealmPreview.make_deck(_profile.main_school, 0)
	var preview_realm: int = _title_screen.selected_preview_realm()
	if preview_realm >= 0:
		_profile.realm = preview_realm
		_profile.stage = Config.STAGES_PER_REALM - 1
		_profile.xp = _profile.get_stage_max_xp()
		_profile.bottleneck = true
		RealmPreview.apply_unlocks(_profile)
		if preview_realm < Config.REALM_COUNT - 1:
			_profile.add_item(_realms[preview_realm].gate_item_id, RealmPreview.material_count(preview_realm))
			for element: String in RealmPreview.QI_TYPES:
				_profile.add_item("qi_" + element.to_lower(), 1)
			for treasure: String in RealmPreview.TREASURES:
				_profile.add_item(treasure, 1)
			_profile.add_item("core_orb", 4)
		_profile.stones = Config.stage_stone_cost(_profile.get_stage_index()) * 3
	_profile.hp = _profile.get_max_hp()
	_steps_since_encounter = 0
	_title_screen.visible = false
	_load_map(_profile.map_id, _profile.tile_pos)
	_enter_overworld()


func _on_continue_game() -> void:
	if SaveService.load_game(_profile):
		if _profile.is_campaign():
			_open_campaign()
			return
		_steps_since_encounter = 0
		_title_screen.visible = false
		_load_map(_profile.map_id, _profile.tile_pos)
		_enter_overworld()


func _enter_overworld() -> void:
	_state = GameState.OVERWORLD
	_world_root.visible = true
	_touch_controls.visible = DisplayServer.is_touchscreen_available()
	if _campaign != null:
		_quest_tracker.present(_campaign.main_objective(), _campaign.side_objectives())
	_update_debug_overlay()


func _load_map(map_id: String, spawn_tile: Vector2i) -> void:
	_release_dialogue_pose()
	_current_map = _maps[map_id]
	if not _town_waypoint.is_empty() and map_id == _room_id(_town_waypoint["town"], _town_waypoint["room"]):
		_town_waypoint.clear()
	_set_map_labels()
	_world_root.modulate = Color.WHITE
	if _campaign == null or _campaign_places.has(map_id):
		_profile.map_id = map_id
	_profile.tile_pos = spawn_tile

	for npc: NpcActor in _npcs:
		npc.queue_free()
	_npcs.clear()

	var exterior: bool = _is_connected_exterior()
	var has_tileset: bool = _present_exterior(spawn_tile) if exterior else _map_view.render_map(_current_map)
	if not exterior:
		for npc: NpcActor in _scenery_npcs:
			npc.queue_free()
		_scenery_npcs.clear()
	if _debug_user_override == -1:
		_debug_overlay.set_debug_visible(not has_tileset)
	else:
		_debug_overlay.set_debug_visible(_debug_user_override == 1)

	var defeated_beasts: Dictionary = _profile.campaign.get("beast_defeated_day", {})
	for npc_data: Dictionary in _current_map.npcs:
		if int(defeated_beasts.get(str(npc_data["id"]), 0)) == _profile.total_days:
			continue
		if exterior and map_id == TianxuMaps.WORLD_ID and _exterior.area_at(_current_map.world_origin + npc_data["pos"]) != map_id:
			var actor := NpcActor.new()
			_world_root.add_child(actor)
			actor.configure(npc_data)
			_scenery_npcs.append(actor)
			continue
		_add_map_npc(npc_data)

	_player_actor.asset_id = AssetRegistry.hero_sprite(_profile.appearance)
	_player_actor.portrait = AssetRegistry.sprite_preview(_player_actor.asset_id)
	_player_actor.place_at_tile(spawn_tile)
	_player_actor.refresh_sprite_frames()
	_player_actor.set_galehaven_visibility(map_id == "wind_city")

	var map_size: Vector2 = Vector2(TianxuMaps.WORLD_SIZE) * Config.TILE_SIZE if exterior \
		else Vector2(_current_map.get_width(), _current_map.get_height()) * Config.TILE_SIZE
	var corner: Vector2i = -_current_map.world_origin * Config.TILE_SIZE if exterior else Vector2i.ZERO
	_camera.position = (Vector2.ONE * 0.5 - OverworldArt.CELL_CONTACT) * Config.TILE_SIZE
	_camera.zoom = Vector2.ONE * (3.0 if map_id == "wind_city" else Config.WORLD_CAMERA_ZOOM)
	_camera.limit_left = corner.x
	_camera.limit_top = corner.y
	_camera.limit_right = corner.x + int(map_size.x)
	_camera.limit_bottom = corner.y + int(map_size.y)
	_camera.force_update_scroll()
	_update_debug_overlay()


func _add_map_npc(data: Dictionary) -> NpcActor:
	var npc := NpcActor.new()
	_world_root.add_child(npc)
	npc.configure(data)
	_npcs.append(npc)
	return npc


func _process(_delta: float) -> void:
	_process_galehaven_review()
	if _location_hud != null:
		_location_hud.visible = _campaign != null and _state == GameState.OVERWORLD
		_interact_prompt.visible = _location_hud.visible and not _interact_prompt.text.is_empty()
	if _wayfinding != null:
		_wayfinding.update_view(_player_actor.tile_pos)


func _update_interact_prompt() -> void:
	if _interact_prompt == null or _current_map == null:
		return
	var faced: Vector2i = _player_actor.tile_pos + _player_actor.facing_dir
	var target: String = ""
	match _current_map.get_tile_char(faced):
		"D":
			var building: Dictionary = _building_at_door(faced)
			if not building.is_empty():
				target = "Enter " + str(building["name"])
			else:
				var warp: Dictionary = _current_map.warps.get(_current_map.pos_key(faced), {})
				var destination: String = warp.get("target_map", "")
				if warp.has("label"):
					target = "Closed passage" if StoryWorldBindings.site_realm(destination) > _profile.realm else warp["label"]
				elif destination == TianxuMaps.WORLD_ID:
					target = "Exit to mainland"
				elif _campaign_places.has(destination):
					target = "Enter " + str(_campaign_places[destination]["name"])
				elif _world_generator != null and _world_generator.passes.has(destination):
					target = _campaign_map(destination).display_name
		"R":
			target = "Return to settlement" if _current_map.biome == "maw" else "Rift Gate"
		"h":
			target = "Gather spirit herb"
	if _current_map.interactables.has(faced):
		target = _current_map.interactables[faced]["name"]
	for npc: NpcActor in _npcs:
		if npc.tile_pos == faced:
			target = npc.npc_name
			break
	var control: String = "Interact" if DisplayServer.is_touchscreen_available() else "Space"
	_interact_prompt.text = "" if target.is_empty() else "%s   |   %s" % [control, target]


func _update_debug_overlay() -> void:
	if _debug_overlay == null or _current_map == null:
		return
	var at_galehaven: bool = _current_map.id == "wind_city"
	if _galehaven_controls.visible != at_galehaven:
		_galehaven_anchors.set_pressed_no_signal(false)
		_galehaven_gate.set_pressed_no_signal(false)
		_galehaven_controls.visible = at_galehaven
	_galehaven_review.bind_map(_current_map if at_galehaven else null)
	_galehaven_review.track_tile(_player_actor.tile_pos)
	_map_view.update_pickups(_profile.picked_up_flags)
	_update_interact_prompt()
	_refresh_wayfinding()
	var npc_tiles: Array[Vector2i] = []
	for npc: NpcActor in _npcs:
		npc_tiles.append(npc.tile_pos)
	var pickup_tiles: Array[Vector2i] = []
	for p: Dictionary in _current_map.pickups:
		var f_id: String = str(p.get("flag_id", ""))
		if not _profile.is_picked_up(f_id):
			var p_pos: Variant = p.get("pos", Vector2i.ZERO)
			if p_pos is Vector2i:
				pickup_tiles.append(p_pos)
	_debug_overlay.update_state(
		_current_map,
		_player_actor.tile_pos,
		npc_tiles,
		pickup_tiles,
		_steps_since_encounter,
		_profile.defeated_flags
	)
	if _campaign != null:
		var school: String = _current_map.biome
		if _current_map.id == TianxuMaps.WORLD_ID:
			school = TianxuMaps.dominion_at(_current_map.world_origin + _player_actor.tile_pos)
		var weather: String = str(TianxuMaps.BIOMES.get(school, ["Miasma"])[0])
		var hours: Array[String] = ["Morning", "Afternoon", "Evening"]
		var day_of_year: int = posmod(_profile.total_days - 1, 365) + 1
		var seasons: Array[String] = ["Spring", "Summer", "Autumn", "Winter"]
		var season: String = seasons[mini(3, floori((day_of_year - 1) / 91.0))]
		var lighting: Array[Color] = [Color.WHITE, Color("#ffe4be"), Color("#acb3d9")]
		_world_root.modulate = lighting[_profile.time_slot]
		if _campaign._days_left() <= 365:
			_world_root.modulate = _world_root.modulate.lerp(Color("#dc8781"), 0.4)
		if weather != "Miasma" and posmod((school + str(_profile.total_days) + str(_world_generator.seed_value)).hash(), 3) == 0:
			weather = "Clear"
		if school == "water" and season == "Winter" and weather == "Rain":
			weather = "Snow"
		_location_name.text = _current_map.display_name if _current_map.id != TianxuMaps.WORLD_ID else school.capitalize()
		_location_details.text = "%s %s  |  %s  |  %d/3 slots  |  M Map" % [
			season, weather, hours[_profile.time_slot], 3 - _profile.time_slot,
		]



func _process_galehaven_review() -> void:
	if _galehaven_status == null:
		return
	var active: bool = _galehaven_controls.visible and _state == GameState.OVERWORLD \
		and (_galehaven_anchors.button_pressed or _galehaven_gate.button_pressed)
	_galehaven_status.visible = active
	if active:
		_galehaven_status.text = _galehaven_review.status()


func _input(event: InputEvent) -> void:
	if _campaign == null or not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed):
		return
	if _state == GameState.OVERWORLD or _state == GameState.NPC_INTERACTION or _state == GameState.DIALOGUE or (_state == GameState.CAMPAIGN_PANEL and not _campaign._screen.visible):
		_cancel_approach()
		match _state:
			GameState.DIALOGUE:
				if not is_instance_valid(_pending_world_duelist):
					_dialogue_box.cancel()
			GameState.NPC_INTERACTION: _dismiss_npc()
			GameState.CAMPAIGN_PANEL: _resume_campaign_walk()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_ev: InputEventKey = event
		if key_ev.pressed and not key_ev.echo and key_ev.keycode == KEY_F3:
			var next_vis: bool = not _debug_overlay.visible
			_debug_user_override = 1 if next_vis else 0
			_debug_overlay.set_debug_visible(next_vis)
			get_viewport().set_input_as_handled()
			return

	if _state == GameState.DIALOGUE:
		if event.is_action_pressed("interact"):
			_dialogue_box.advance()
			get_viewport().set_input_as_handled()
		return

	if _state == GameState.NPC_INTERACTION:
		if event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel"):
			_dismiss_npc()
			get_viewport().set_input_as_handled()
		return

	if _state == GameState.CAMPAIGN_PANEL:
		var atlas_key: bool = event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_M
		if _campaign != null and (event.is_action_pressed("menu") or (atlas_key and _campaign._section == "Travel")):
			_resume_campaign_walk()
			get_viewport().set_input_as_handled()
		return

	if _state == GameState.MENU:
		if event.is_action_pressed("menu"):
			_close_menu()
			get_viewport().set_input_as_handled()
		return

	if _state == GameState.OVERWORLD and not _input_locked:
		if _campaign != null and event is InputEventKey and event.pressed and not event.echo:
			var section: String = {KEY_M: "Travel", KEY_Q: "Quests", KEY_C: "Deck", KEY_B: "Bag"}.get(event.physical_keycode, "")
			if not section.is_empty():
				_show_campaign_panel(section)
				get_viewport().set_input_as_handled()
				return
		if _campaign != null and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_begin_approach(_screen_to_tile(event.position))
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("menu"):
			if _campaign != null:
				_show_campaign_panel("Quests")
			else:
				_open_menu()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("interact") and not _player_actor.is_moving:
			_try_interact()
			get_viewport().set_input_as_handled()
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			if _player_actor.is_moving:
				return
			var clicked_tile: Vector2i = _screen_to_tile(event.position)
			if _try_interact_with_npc(clicked_tile):
				get_viewport().set_input_as_handled()


func _screen_to_tile(screen: Vector2) -> Vector2i:
	var scale_factor: Vector2 = Vector2(_world_viewport.size) / get_viewport().get_visible_rect().size
	var world_point: Vector2 = _world_root.get_global_transform_with_canvas().affine_inverse() * (screen * scale_factor)
	return Vector2i((world_point / Config.TILE_SIZE).floor())


func _cancel_approach() -> void:
	_click_path.clear()
	_click_target = Vector2i(-1, -1)


func _building_at_door(tile: Vector2i) -> Dictionary:
	var warp: Dictionary = _current_map.warps.get(_current_map.pos_key(tile), {})
	return _current_map.locations.get(warp.get("target_map", ""), {})


func _road_heading(tile: Vector2i) -> Vector2i:
	if _current_map.id == TianxuMaps.WORLD_ID:
		var road: Dictionary = _current_map.exterior_roads.get(tile, {})
		return road["direction"] if road.get("lip", false) else Vector2i.ZERO
	var exit: Dictionary = _current_map.warps.get(_current_map.pos_key(tile), {})
	return exit["entry_direction"] if exit.has("road_lane") else Vector2i.ZERO


func _begin_approach(tile: Vector2i) -> void:
	_cancel_approach()
	if not _current_map.is_in_bounds(tile):
		return
	tile = _map_view.fixture_at(tile)
	# The gate art extends above its tile. Accept a click on the arch as well.
	if _current_map.get_tile_char(tile) in [".", ":"] and _current_map.get_tile_char(tile + Vector2i.DOWN) == "R":
		tile += Vector2i.DOWN
	for landmark: Dictionary in _current_map.landmarks:
		var lot: Rect2i = landmark["lot"]
		if lot.has_point(tile):
			tile = landmark["tile"]
			break
	var code: String = _current_map.get_tile_char(tile)
	var warp: Dictionary = _current_map.warps.get(_current_map.pos_key(tile), {})
	var road: Vector2i = _road_heading(tile)
	var usable: bool = road != Vector2i.ZERO or not warp.is_empty() or code in ["D", "R", "h", "~"] \
		or TianxuMaps.FIELD_ARTS.has(code) or _current_map.interactables.has(tile)
	for npc: NpcActor in _npcs:
		if npc.tile_pos == tile:
			usable = true
	for pickup: Dictionary in _current_map.pickups:
		if pickup["pos"] == tile and not _profile.is_picked_up(str(pickup["flag_id"])):
			usable = true
	var walk_to_road: bool = not usable and code in [":", "="] and _is_tile_walkable(tile)
	if not usable and not walk_to_road:
		return
	if _player_actor.tile_pos == tile:
		if code == "R":
			_enter_rift_gate()
		elif road != Vector2i.ZERO and _current_map.id != TianxuMaps.WORLD_ID:
			_player_actor.face_direction(road, false)
			_handle_move_input(road)
		return
	var start: Vector2i = _player_actor.tile_pos
	var goals: Array[Vector2i] = []
	var directions: Array[Vector2i] = TianxuMaps.CARDINAL
	var building: Dictionary = _building_at_door(tile)
	if walk_to_road:
		directions = [Vector2i.ZERO]
	elif not building.is_empty():
		directions = [(building["outside"] as Vector2i) - tile]
	elif road != Vector2i.ZERO:
		directions = [-road]
	elif warp.has("entry_direction"):
		directions = [-(warp["entry_direction"] as Vector2i)]
	for direction: Vector2i in directions:
		var neighbor: Vector2i = tile + direction
		if neighbor == start or (_is_tile_walkable(neighbor) and not _current_map.warps.has(_current_map.pos_key(neighbor))):
			goals.append(neighbor)
	var open: Array[Vector2i] = [start]
	var cost: Dictionary = {start: 0}
	var previous: Dictionary = {}
	var span := GalehavenLayout.LOCAL_SCALE if _current_map.id == "wind_city" else 1
	var search_limit := Config.WORLD_CLICK_SEARCH_LIMIT * span * span
	for examined: int in range(search_limit):
		if open.is_empty():
			break
		var best: int = 0
		var best_score: int = search_limit
		for index: int in range(open.size()):
			var distance: Vector2i = (open[index] - tile).abs()
			var score: int = int(cost[open[index]]) + distance.x + distance.y - 1
			if score < best_score:
				best_score = score
				best = index
		var current: Vector2i = open.pop_at(best)
		if goals.has(current):
			if not walk_to_road:
				_click_target = tile
			while current != start:
				_click_path.push_front(current)
				current = previous[current]
			return
		var next_cost: int = int(cost[current]) + 1
		if next_cost > Config.WORLD_CLICK_RANGE * span:
			continue
		for direction: Vector2i in TianxuMaps.CARDINAL:
			var next: Vector2i = current + direction
			if (next == tile and not walk_to_road) or next_cost >= int(cost.get(next, search_limit)):
				continue
			if not _is_tile_walkable(next) or _current_map.warps.has(_current_map.pos_key(next)):
				continue
			previous[next] = current
			cost[next] = next_cost
			if not open.has(next):
				open.append(next)
	_show_dialogue(["Too far."])


func _physics_process(_delta: float) -> void:
	if _state != GameState.OVERWORLD or _input_locked or _player_actor.is_moving:
		return
	_player_actor.is_running = Input.is_action_pressed("run")
	var dir: Vector2i = _read_move_direction()
	if dir != Vector2i.ZERO:
		_cancel_approach()
		_handle_move_input(dir)
	elif not _click_path.is_empty():
		var next: Vector2i = _click_path.pop_front()
		if _is_tile_walkable(next):
			_player_actor.face_direction(next - _player_actor.tile_pos, false)
			_player_actor.step_to_tile(next, Config.RUN_STEP_SEC if _player_actor.is_running else Config.WALK_STEP_SEC)
		else:
			_cancel_approach()
	elif _click_target.x >= 0:
		var target: Vector2i = _click_target
		var offset: Vector2i = target - _player_actor.tile_pos
		_cancel_approach()
		if absi(offset.x) + absi(offset.y) == 1:
			_player_actor.face_direction(offset, false)
			var road: Vector2i = _road_heading(target)
			if road != Vector2i.ZERO and _is_tile_walkable(target):
				await _player_actor.step_to_tile(target, Config.WALK_STEP_SEC)
				if _current_map.id != TianxuMaps.WORLD_ID and _player_actor.tile_pos == target and _can_cross_exterior_edge(target + road, road):
					_handle_move_input(road)
			else:
				_try_interact()


func _read_move_direction() -> Vector2i:
	if Input.is_action_pressed("move_up"):
		return Vector2i(0, -1)
	if Input.is_action_pressed("move_down"):
		return Vector2i(0, 1)
	if Input.is_action_pressed("move_left"):
		return Vector2i(-1, 0)
	if Input.is_action_pressed("move_right"):
		return Vector2i(1, 0)
	return Vector2i.ZERO


func _handle_move_input(dir: Vector2i) -> void:
	if _player_actor.facing_dir != dir:
		await _player_actor.face_direction(dir, true)
		return

	var target: Vector2i = _player_actor.tile_pos + dir
	if not _current_map.is_in_bounds(target):
		if _can_cross_exterior_edge(target, dir):
			await _player_actor.step_to_tile(target, Config.RUN_STEP_SEC if _player_actor.is_running else Config.WALK_STEP_SEC)
		return

	var ch: String = _current_map.get_tile_char(target)
	if ch == "L":
		if dir == _current_map.ledge_direction(target):
			var landing: Vector2i = target + dir
			if _is_tile_walkable(landing):
				await _player_actor.step_to_tile(landing, Config.WALK_STEP_SEC)
		return

	if ch == "B":
		var key: String = _current_map.pos_key(target)
		if _current_map.barriers.has(key):
			var b: Dictionary = _current_map.barriers[key]
			var req_r: int = int(b.get("required_realm", 0))
			var req_s: int = int(b.get("required_stage", 0))
			if _profile.realm < req_r or (_profile.realm == req_r and _profile.stage < req_s):
				_show_dialogue([str(b.get("message", "You cannot pass yet."))])
				return

	if not _is_tile_walkable(target):
		return

	var dur: float = Config.RUN_STEP_SEC if _player_actor.is_running else Config.WALK_STEP_SEC
	await _player_actor.step_to_tile(target, dur)


func _can_cross_exterior_edge(target: Vector2i, direction: Vector2i) -> bool:
	if _current_map.id == "wind_city":
		var warp: Dictionary = _current_map.warps.get(_current_map.pos_key(target - direction), {})
		return warp.has("road_lane") and warp["entry_direction"] == direction
	if not _is_connected_exterior() or _current_map.id == TianxuMaps.WORLD_ID:
		return false
	var lip: Vector2i = target - direction
	var exit: Dictionary = _current_map.warps.get(_current_map.pos_key(lip), {})
	if not exit.has("road_lane") or exit.get("entry_direction") != direction:
		return false
	var display_tile: Vector2i = _current_map.world_origin + target - _exterior_view.world_origin
	return _exterior_view.get_tile_char(display_tile) in [":", "="]


func _is_tile_walkable(pos: Vector2i) -> bool:
	if _current_map == null or not _current_map.is_in_bounds(pos):
		return false
	var ch: String = _current_map.get_tile_char(pos)
	if ch in ["#", "T", "I", "M", "L", "W", "O", "l", "q"] or (ch == "~" and _campaign == null):
		return false
	if _campaign != null:
		var art_key: String = _obstacle_key(pos)
		if ch in ["~", "s", "i"] and int(_frozen_tiles.get(art_key, 0)) > Time.get_ticks_msec():
			return true
		if ch == "~":
			return _profile.is_picked_up(art_key)
		if TianxuMaps.FIELD_ARTS.has(ch) and not _profile.is_picked_up(art_key):
			if ch != "s" or (not _has_field_art("palm") and not _is_winter_water()):
				return false
	if ch == "B":
		var key: String = _current_map.pos_key(pos)
		if _current_map.barriers.has(key):
			var b: Dictionary = _current_map.barriers[key]
			var req_r: int = int(b.get("required_realm", 0))
			var req_s: int = int(b.get("required_stage", 0))
			if _profile.realm < req_r or (_profile.realm == req_r and _profile.stage < req_s):
				return false
	for npc: NpcActor in _npcs:
		if npc.tile_pos == pos:
			return false
	for p: Dictionary in _current_map.pickups:
		if not _profile.is_picked_up(str(p.get("flag_id", ""))) and p["pos"] == pos:
			return false
	return true


func _on_player_step_finished(tile: Vector2i) -> void:
	var previous: Vector2i = _profile.tile_pos
	_profile.tile_pos = tile

	if _leave_exterior_map(tile, previous):
		return
	_update_debug_overlay()
	if _campaign != null and _current_map.id == TianxuMaps.WORLD_ID:
		_record_world_tile(_current_map.world_origin + tile)
	var warp: Dictionary = _current_map.warps.get(_current_map.pos_key(tile), {})
	if not warp.is_empty() and not warp.has("road_lane") and warp.get("entry_direction", tile - previous) == tile - previous:
		await _perform_warp(str(warp["target_map"]), str(warp["target_spawn"]), int(warp.get("road_lane", 0)))
		return

	if _campaign != null:
		if _is_connected_exterior():
			var position_in_world: Vector2i = _current_map.world_origin + tile
			if not _view_has_sightline(position_in_world):
				if _current_map.id == TianxuMaps.WORLD_ID:
					_load_world_at(position_in_world)
				else:
					_present_exterior(tile)
		if _current_map.id == TianxuMaps.WORLD_ID or _world_generator.passes.has(_current_map.id):
			if await _check_world_duelist():
				return
		elif _current_map.id.begins_with("maw_"):
			if await _update_maw_beasts():
				return
		if _current_map.id.begins_with("maw_") and _current_map.get_tile_char(tile) == "m":
			_maw_steps += 1
			if _maw_steps >= 20 or (_maw_steps >= 4 and _rng.randf() < 0.08):
				_start_maw_hunt()
		return

	if await _check_trainer_los():
		return

	if _current_map.get_tile_char(tile) == "g":
		_steps_since_encounter += 1
		_update_debug_overlay()
		if _steps_since_encounter >= Config.GRASS_SAFE_STEPS and _rng.randf() < Config.GRASS_ENCOUNTER_CHANCE:
			_steps_since_encounter = 0
			_update_debug_overlay()
			var enemy_id: String = _pick_weighted_encounter(_current_map.encounter_table)
			if _rng.randf() < 0.25:
				var rival: EnemyGenome = Profiles.random_rival(_profile.realm, _profile.main_school, _rng, CardDatabase.get_all_cards())
				_enemies[rival.id] = rival
				enemy_id = rival.id
			if not enemy_id.is_empty():
				await _start_battle_with_fade(enemy_id, "", false, true)


func _perform_warp(target_map_id: String, target_spawn_name: String, road_lane: int = 0) -> void:
	if _campaign != null:
		_cancel_approach()
		if StoryWorldBindings.site_realm(target_map_id) >= 0:
			await _enter_story_site(target_map_id, target_spawn_name)
		elif StoryWorldBindings.site_realm(_current_map.id) >= 0:
			var destination: MapDef = _campaign_map(target_map_id)
			await _walk_through_door(target_map_id, destination.spawns.get(target_spawn_name, destination.spawns["arrival"]))
		elif target_map_id == TianxuMaps.WORLD_ID:
			if _world_generator.passes.has(_current_map.id):
				_load_world_at(_exterior.outside(_current_map.id, target_spawn_name, road_lane))
			else:
				_show_campaign_world(target_spawn_name, road_lane)
		elif _world_generator.passes.has(target_map_id):
			var before: int = _campaign._days_left()
			_cultivation.advance_time_slot()
			_campaign._after_action(before)
			if not _campaign_has_ended():
				var pass_map: MapDef = _campaign_map(target_map_id)
				_load_campaign_map(target_map_id, pass_map.spawns[target_spawn_name])
		elif target_spawn_name == "interior_exit" or target_map_id.contains("@"):
			var destination: MapDef = _campaign_map(target_map_id)
			var entry: Vector2i = destination.locations[_current_map.id]["outside"] if target_spawn_name == "interior_exit" else destination.spawns["arrival"]
			await _walk_through_door(target_map_id, entry)
		else:
			_enter_mapped_settlement(target_map_id, target_spawn_name, road_lane)
		return
	_input_locked = true
	if _current_map.id in ["hamlet", "route_one", "tribulation_hall"] and target_map_id in ["hamlet", "route_one", "tribulation_hall"]:
		_cultivation.advance_time_slot()
	await _fade(1.0)
	var dest_map: MapDef = _maps[target_map_id]
	var raw_spawn: Variant = dest_map.spawns.get(target_spawn_name, Vector2i(1, 1))
	var spawn_pos: Vector2i = raw_spawn if raw_spawn is Vector2i else Vector2i(1, 1)
	_load_map(target_map_id, spawn_pos)
	await _fade(0.0)
	_input_locked = false


func _walk_through_door(id: String, entry: Vector2i) -> void:
	_input_locked = true
	await _fade(1.0, Config.BUILDING_FADE_SEC * 0.5)
	_load_campaign_map(id, entry)
	await _fade(0.0, Config.BUILDING_FADE_SEC * 0.5)
	_input_locked = false


func _enter_story_site(id: String, spawn_name: String = "arrival") -> void:
	if not StoryWorldBindings.can_enter(_profile, id):
		var realm: int = StoryWorldBindings.site_realm(id)
		var reason: String = "This route opens in Chapter %d." % (realm + 1)
		if realm == 0:
			reason = "Speak to the living instructor in your home Pillar Hall first."
		elif id == StoryFinalMaps.THRONE:
			reason = StoryFinalMaps.objective(_profile, ChapterProgress.completed_quests(_profile, 8))
		_show_dialogue([reason])
		return
	_maps.erase(id)
	var destination: MapDef = _campaign_map(id)
	await _walk_through_door(id, destination.spawns.get(spawn_name, destination.spawns["arrival"]))
	_enter_overworld()


func _check_world_duelist() -> bool:
	for npc: NpcActor in _npcs:
		if npc.role != "world_duelist" or not _can_attack_npc(npc):
			continue
		var approach: Array[Vector2i] = []
		var sight: int = 3 + posmod(npc.npc_id.hash(), 3)
		for distance: int in range(1, sight + 1):
			var tile: Vector2i = npc.tile_pos + npc.facing_dir * distance
			if tile == _player_actor.tile_pos:
				_cancel_approach()
				_input_locked = true
				npc.show_alert(true)
				await get_tree().create_timer(0.5).timeout
				npc.show_alert(false)
				for next: Vector2i in approach:
					await npc.step_to_tile(next, Config.WALK_STEP_SEC)
				_input_locked = false
				_pending_world_duelist = npc
				_show_npc_dialogue(npc, ["A duel, fellow cultivator?"])
				return true
			if not _is_tile_walkable(tile) or _current_map.warps.has(_current_map.pos_key(tile)):
				break
			approach.append(tile)
	return false


func _start_world_duel(npc: NpcActor) -> void:
	var school: String = _current_map.biome
	if _current_map.id == TianxuMaps.WORLD_ID:
		school = TianxuMaps.dominion_at(_current_map.world_origin + npc.tile_pos)
	var ranks: Array[int] = [-2, -2, -2, -1, 1]
	var level: int = clampi(_profile.get_stage_index() + ranks[posmod(npc.npc_id.hash(), ranks.size())], 1, 27) - 1
	var realm: int = floori(level / 3.0)
	var seed_text := "%s/%s/%d" % [_world_generator.seed_value, npc.npc_id, int(_profile.campaign.get("duelist_rematches", {}).get(npc.npc_id, 0))]
	var enemy: EnemyGenome = Profiles.rival(school, realm, CardDatabase.get_all_cards(), seed_text.hash())
	enemy.stage = level % 3
	enemy.display_name = npc.npc_name
	enemy.asset_id = "mentor"
	_campaign._encounter = {
		"kind": "world_duel", "enemy": enemy, "npc": npc.npc_id,
		"backdrop": BattleBackdrops.for_map(_current_map, npc.tile_pos),
	}
	_campaign._begin_battle()


func _update_maw_beasts() -> bool:
	for npc: NpcActor in _npcs:
		if not npc.role.begins_with("maw_") or npc.is_moving:
			continue
		var delta: Vector2i = _player_actor.tile_pos - npc.tile_pos
		var distance: int = absi(delta.x) + absi(delta.y)
		var sight: int = 7 if npc.role == "maw_lord" else 3
		var forward: int = delta.x * npc.facing_dir.x + delta.y * npc.facing_dir.y
		if distance == 0 or distance > sight or forward <= 0 or distance - forward > forward:
			continue
		_cancel_approach()
		_input_locked = true
		npc.show_alert(true)
		await get_tree().create_timer(0.25).timeout
		npc.show_alert(false)
		for step: int in range(sight):
			delta = _player_actor.tile_pos - npc.tile_pos
			if absi(delta.x) + absi(delta.y) == 1:
				_input_locked = false
				_start_maw_hunt(npc)
				return true
			var next: Vector2i = npc.tile_pos + (Vector2i(signi(delta.x), 0) if absi(delta.x) > absi(delta.y) else Vector2i(0, signi(delta.y)))
			if not _is_tile_walkable(next):
				break
			npc.face_direction(next - npc.tile_pos, false)
			await npc.step_to_tile(next, Config.RUN_STEP_SEC)
		_input_locked = false
	return false


func _check_trainer_los() -> bool:
	for npc: NpcActor in _npcs:
		if not npc.is_trainer:
			continue
		if _profile.is_defeated(npc.flag_id):
			continue
		var spotted: bool = false
		var approach_tiles: Array[Vector2i] = []
		for dist: int in range(1, Config.TRAINER_LOS_TILES + 1):
			var check_pos: Vector2i = npc.tile_pos + npc.facing_dir * dist
			if not _current_map.is_in_bounds(check_pos):
				break
			var ch: String = _current_map.get_tile_char(check_pos)
			if ch in ["#", "T", "~", "B", "I", "M"]:
				break
			if check_pos == _player_actor.tile_pos:
				spotted = true
				break
			approach_tiles.append(check_pos)
		if spotted:
			_input_locked = true
			npc.show_alert(true)
			var timer: SceneTreeTimer = get_tree().create_timer(Config.TRAINER_ALERT_SEC)
			await timer.timeout
			npc.show_alert(false)
			for step_tile: Vector2i in approach_tiles:
				await npc.step_to_tile(step_tile, Config.WALK_STEP_SEC)
			_update_debug_overlay()
			_pending_battle_enemy_id = npc.enemy_id
			_pending_battle_flag_id = npc.flag_id
			_pending_battle_tribulation = false
			_input_locked = false
			_show_npc_dialogue(npc, npc.dialogue_lines)
			return true
	return false


func _enter_rift_gate() -> void:
	if _campaign == null:
		return
	if _current_map.biome == "maw":
		var settlement: MapDef = _campaign_map(_profile.map_id)
		_load_campaign_map(settlement.id, settlement.spawns["rift"])
	else:
		_show_campaign_panel("Rift Gate")


func _try_interact() -> void:
	if _campaign != null and _current_map.get_tile_char(_player_actor.tile_pos) == "R":
		_enter_rift_gate()
		return
	var faced: Vector2i = _player_actor.tile_pos + _player_actor.facing_dir
	if not _current_map.is_in_bounds(faced):
		return
	if _current_map.interactables.has(faced):
		_use_fixture(_current_map.interactables[faced])
		return

	for p: Dictionary in _current_map.pickups:
		var flag_id: String = str(p.get("flag_id", ""))
		if not _profile.is_picked_up(flag_id) and p["pos"] == faced:
			_profile.set_picked_up(flag_id, true)
			_profile.add_item(str(p["item_id"]), int(p["count"]))
			if p.has("bonus_item_id"):
				_profile.add_item(str(p["bonus_item_id"]), int(p["bonus_count"]))
			_update_debug_overlay()
			_show_dialogue([str(p.get("message", "Picked up an item."))])
			return

	if _try_interact_with_npc(faced):
		return

	var ch: String = _current_map.get_tile_char(faced)
	if ch == "R" and _campaign != null:
		_enter_rift_gate()
	elif ch == "l" and _campaign != null:
		_show_dialogue(["The lava blocks the way."])
	elif _campaign != null and (TianxuMaps.FIELD_ARTS.has(ch) or ch == "~"):
		_use_field_art(faced, ch)
	elif _campaign != null and ch == "h":
		var point: Vector2i = _current_map.world_origin + faced
		var flag: String = "herb_%d_%d" % [point.x, point.y]
		var gathered: Dictionary = _profile.campaign.get_or_add("gathered_today", {})
		if int(gathered.get(flag, 0)) != _profile.total_days:
			gathered[flag] = _profile.total_days
			_profile.add_item("world_herb", 1)
			_show_dialogue(["Gathered a spirit herb."])
	elif _campaign != null and _current_map.warps.has(_current_map.pos_key(faced)):
		var warp: Dictionary = _current_map.warps.get(_current_map.pos_key(faced), {})
		if not warp.has("road_lane") and warp.get("entry_direction", _player_actor.facing_dir) == _player_actor.facing_dir:
			await _perform_warp(str(warp["target_map"]), str(warp["target_spawn"]))
	elif ch == "I":
		_profile.hp = _profile.get_max_hp()
		_profile.respawn_map_id = _current_map.id
		_profile.respawn_tile_pos = _player_actor.tile_pos
		_cultivation.advance_time_slot()
		_show_dialogue(["Rested at the Inn. HP restored to full, respawn set, 1 time slot used."])
	elif ch == "M":
		_show_dialogue(["Azure Market [Stub]: Goods arrive in a future expansion."])
	elif ch == "B":
		var key: String = _current_map.pos_key(faced)
		if _current_map.barriers.has(key):
			_show_dialogue([str(_current_map.barriers[key].get("message", "A spiritual barrier."))])


func _use_fixture(fixture: Dictionary) -> void:
	match fixture["action"]:
		"story_order":
			_campaign.read_evacuation_order()
			_show_dialogue([fixture["line"]], GameState.OVERWORLD, fixture["name"])
		"story_evidence":
			_campaign.inspect_regional_record(fixture["realm"], fixture["index"])
			_show_dialogue([fixture["line"]], GameState.OVERWORLD, fixture["name"])
		"story_authenticate":
			_show_dialogue([_campaign.authenticate_archive()], GameState.OVERWORLD, fixture["name"])
		"story_void_anchor":
			_show_dialogue([_campaign.prepare_void_anchor()], GameState.OVERWORLD, fixture["name"])
		"story_ward":
			var recorded: bool = _campaign.confirm_witness_ward(fixture["ward"])
			if recorded:
				for bearer: NpcActor in _npcs:
					if bearer.npc_id == StoryFinalMaps.WARDLINE + ":" + str(fixture["ward"]):
						bearer.dialogue_lines.assign([fixture["line"]])
				var tile: Vector2i = _player_actor.tile_pos + _player_actor.facing_dir
				for prop: Dictionary in _current_map.props:
					if prop["tile"] == tile:
						prop["asset"] = "lantern_tower_lit"
				_map_view._render_props()
			var response: String = fixture["line"] if recorded else "The ward confirmation could not be saved. Please try again."
			_show_dialogue([response], GameState.OVERWORLD, fixture["name"])
		"story_final":
			_continue_throne()
		"story_ending":
			if not _campaign._request_story_resolution(true):
				_show_dialogue([fixture["line"]], GameState.OVERWORLD, fixture["name"])
		"network":
			_show_campaign_panel("Lantern Network")
		"notice":
			var delivered: int = _campaign.deliver_village_dispatches()
			if delivered > 0:
				_show_dialogue(["Delivered %d dispatch(es). Earned %d spirit stones." % [
					delivered, delivered * Config.VILLAGE_DISPATCH_REWARD]], GameState.OVERWORLD, fixture["name"])
			else:
				_show_campaign_panel("Quests")
		"read":
			_show_dialogue([fixture["line"]], GameState.OVERWORLD, fixture["name"])


func _obstacle_key(tile: Vector2i) -> String:
	var position: Vector2i = _current_map.world_origin + tile
	return "%s_obstacle_%d_%d" % [_current_map.id, position.x, position.y]


func _has_field_art(school: String) -> bool:
	return school == _profile.main_school or int(_profile.collection.get(school + "_m", 0)) > 0


func _is_winter_water() -> bool:
	var school: String = _current_map.biome
	if _current_map.id == TianxuMaps.WORLD_ID:
		school = TianxuMaps.dominion_at(_current_map.world_origin + _player_actor.tile_pos)
	return school not in ["fire", "maw"] and posmod(_profile.total_days - 1, 365) >= 273


func _use_field_art(tile: Vector2i, code: String) -> void:
	var key: String = _obstacle_key(tile)
	if _profile.is_picked_up(key):
		return
	var ability: Array = TianxuMaps.FIELD_ARTS.get(code, ["sword", "Sword Flight"])
	if code == "~" and not _has_field_art("sword") and _has_field_art("water"):
		ability = TianxuMaps.FIELD_ARTS["i"]
	var school: String = ability[0]
	var art: String = ability[1]
	if not _has_field_art(school):
		_show_dialogue(["Requires %s." % art])
		return
	var direction: Vector2i = _player_actor.facing_dir
	if school == "water":
		for distance: int in range(6):
			var position: Vector2i = tile + direction * distance
			if _current_map.get_tile_char(position) not in ["~", "s", "i"]:
				break
			_frozen_tiles[_obstacle_key(position)] = Time.get_ticks_msec() + 60000
		return
	if school in ["sword", "spear", "wind"]:
		var maximum: int = 8 if school == "sword" else 1
		for stride: int in range(1, maximum + 1):
			var landing: Vector2i = tile + direction * stride
			if _is_tile_walkable(landing) and not _current_map.warps.has(_current_map.pos_key(landing)):
				await _player_actor.step_to_tile(landing, Config.RUN_STEP_SEC)
				return
			if _current_map.get_tile_char(landing) not in ["~", "w"]:
				break
		_show_dialogue(["There is no safe landing."])
		return
	if school == "fist" and not _is_tile_walkable(tile + direction):
		_show_dialogue(["There is no room to push the boulder."])
		return
	_profile.set_picked_up(key, true)
	_update_debug_overlay()


func _start_maw_hunt(npc: NpcActor = null) -> void:
	_maw_steps = 0
	_cancel_approach()
	_cover_campaign_walk()
	_campaign._hunt(_current_map.id.get_slice("_", 1).to_int(), _current_map.id.get_slice("_", 2).to_int(), "hunt",
		npc.beast_roll if npc != null else -1, npc.npc_name if npc != null else "", npc.npc_id if npc != null else "",
		npc == null or npc.role == "maw_beast")


func _try_interact_with_npc(tile: Vector2i) -> bool:
	var offset: Vector2i = tile - _player_actor.tile_pos
	if absi(offset.x) + absi(offset.y) != 1:
		return false
	for npc: NpcActor in _npcs:
		if npc.tile_pos == tile:
			if _campaign != null and npc.role.begins_with("maw_"):
				_player_actor.face_direction(offset, false)
				_start_maw_hunt(npc)
			else:
				_open_npc_interaction(npc)
			return true
	return false


func _open_npc_interaction(npc: NpcActor) -> void:
	_face_npc(npc, true)
	_selected_npc = npc
	_state = GameState.NPC_INTERACTION
	_touch_controls.hide()
	_npc_interaction.show_npc(npc.npc_name, _can_attack_npc(npc), npc.portrait)


func _can_attack_npc(npc: NpcActor) -> bool:
	if _campaign != null and npc.role == "world_duelist":
		var rematches: Dictionary = _profile.campaign.get("duelist_rematches", {})
		return _profile.total_days >= int(rematches.get(npc.npc_id, 0))
	return npc.is_tribulation_boss or (
		npc.is_trainer and _enemies.has(npc.enemy_id) and not _profile.is_defeated(npc.flag_id)
	)


func _dismiss_npc() -> void:
	_release_dialogue_pose()
	_npc_interaction.hide()
	_selected_npc = null
	_enter_overworld()


func _talk_to_npc() -> void:
	if _selected_npc == null:
		return
	var npc: NpcActor = _selected_npc
	_dismiss_npc()
	match npc.role:
		"campaign_village":
			_campaign._message = _campaign.offer_village_dispatch()
			_show_campaign_panel("Village Tasks")
		"campaign_shop":
			_show_campaign_panel("Alchemy" if _current_map.display_name in ["Alchemist", "Alchemy House"] else "Market")
		"campaign_meditation":
			_show_campaign_panel("Cultivation")
		"campaign_rest":
			var news := StoryWorldBindings.local_news(_profile, _profile.map_id)
			if not bool(_campaign_places[_profile.map_id]["city"]):
				_show_campaign_panel("Cultivation")
			elif not news.is_empty():
				_show_npc_dialogue(npc, [news])
			elif _current_map.display_name == "Inn":
				_show_npc_dialogue(npc, ["The inn is quiet tonight. The Meditation Hall has rooms for seclusion."])
			else:
				_show_npc_dialogue(npc, ["Rest here a moment. You'll find stage pills at the general shop."])
		"campaign_sparring":
			_show_campaign_panel("Training Ground")
		"campaign_instructor":
			_show_campaign_panel("Instructor")
		"campaign_altar":
			_show_campaign_panel("Quests")
		"campaign_pillar":
			var home_instructor: bool = _profile.realm == 0 and _current_map.id.get_slice("@", 0) == StoryWorldBindings.home(_profile)
			if not home_instructor or not _campaign.request_world_story_action("briefing"):
				_show_campaign_panel("Pillar Hall")
		"story_contact":
			_talk_to_story_contact(npc)
		"story_final":
			_continue_throne()
		"innkeeper":
			_profile.hp = _profile.get_max_hp()
			_profile.respawn_map_id = _current_map.id
			_profile.respawn_tile_pos = _current_map.spawns["door"]
			_cultivation.advance_time_slot()
			_show_npc_dialogue(npc, ["You are fully rested. The Inn is now your respawn point."])
		"merchant":
			_open_shop()
		"", "world_guard":
			var news := ""
			if _campaign != null and _current_map.id.ends_with("_city"):
				news = StoryWorldBindings.local_news(_profile, _current_map.id)
			if news.is_empty():
				_show_npc_dialogue(npc, npc.dialogue_lines)
			else:
				_show_npc_dialogue(npc, [news])
		_:
			_show_npc_dialogue(npc, npc.dialogue_lines)


func _talk_to_story_contact(npc: NpcActor) -> void:
	var regional_realm: int = StoryRegionalMaps.realm_for(_current_map.id)
	if regional_realm >= 0:
		_talk_to_regional_contact(npc, regional_realm)
		return
	var count: int = ChapterProgress.completed_quests(_profile, 0)
	var lines: Array[String] = npc.dialogue_lines
	if _profile.realm == 0:
		match npc.npc_id:
			"c01_deng":
				if _campaign.request_world_story_action("expedition"):
					return
			"c01_ruan":
				if count == 2:
					if _profile.campaign["story_flags"].get(StoryWorldBindings.ORDER_FLAG, false):
						if _campaign.request_world_story_action("testimony"):
							return
					else:
						lines = ["Read the patrol’s order at the record stand in the west bay. Then we can hear the witnesses together."]
				elif count == 4 and _campaign.request_world_story_action("resolution"):
					return
			"c01_duan":
				if count == 3:
					if _campaign.request_world_story_action("challenge"):
						return
					var blocker: String = _campaign._gate_blocker(true)
					if not blocker.is_empty():
						lines = [blocker]
				else:
					lines = ["Hear the witnesses at the shelter before confronting Duan."]
	_show_npc_dialogue(npc, lines)


func _talk_to_regional_contact(npc: NpcActor, realm: int) -> void:
	if _profile.realm != realm:
		_show_npc_dialogue(npc, npc.dialogue_lines)
		return
	var action: String = npc.npc_id.get_slice(":", 1)
	if action == "testimony":
		var unread: PackedStringArray = StoryRegionalMaps.unread_records(_profile, realm)
		if not unread.is_empty():
			_show_npc_dialogue(npc, ["Read %s first. I’ll wait here." % " and ".join(unread)])
			return
	if _campaign.request_world_story_action(action):
		return
	var blocker: String = _campaign._gate_blocker(true) if action == "challenge" else ""
	_show_npc_dialogue(npc, npc.dialogue_lines if blocker.is_empty() else [blocker])


func _continue_throne() -> void:
	_campaign._start_final(true)
	if _story_scene_id.is_empty() and not _campaign._screen.visible:
		_show_campaign_panel("Quests")


func _attack_npc() -> void:
	if _selected_npc == null or not _can_attack_npc(_selected_npc):
		return
	var npc: NpcActor = _selected_npc
	_dismiss_npc()
	_face_npc(npc)
	if _campaign != null and npc.role == "world_duelist":
		_start_world_duel(npc)
		return
	if npc.is_tribulation_boss:
		if _profile.is_campaign():
			_show_campaign_panel("Quests")
			return
		var check: Dictionary = _cultivation.check_tribulation_ready(_realms)
		if not bool(check["ok"]):
			_show_npc_dialogue(npc, [str(check["reason"])])
			return
		var guardian: EnemyGenome = RealmPreview.guardian(_profile.realm + 1)
		_enemies[guardian.id] = guardian
		await _start_battle_with_fade(guardian.id, guardian.id, true)
	else:
		await _start_battle_with_fade(npc.enemy_id, npc.flag_id, false)


func _face_npc(npc: NpcActor, hold_pose: bool = false) -> void:
	var offset: Vector2i = npc.tile_pos - _player_actor.tile_pos
	var direction: Vector2i = Vector2i(signi(offset.x), 0) if absi(offset.x) >= absi(offset.y) else Vector2i(0, signi(offset.y))
	_player_actor.face_direction(direction, false)
	npc.face_direction(-direction, false)
	if hold_pose:
		_facing_npc = npc
		_player_actor.set_dialogue_pose(true)
		npc.set_dialogue_pose(true)


func _release_dialogue_pose() -> void:
	if not is_instance_valid(_facing_npc):
		return
	_facing_npc.set_dialogue_pose(false)
	_player_actor.set_dialogue_pose(false)
	_facing_npc = null


func _show_npc_dialogue(npc: NpcActor, lines: Array[String]) -> void:
	_face_npc(npc, true)
	_show_dialogue(lines, GameState.OVERWORLD, npc.npc_name, npc.portrait)


func _show_prologue() -> void:
	var mentor: String = TianxuCast.mentor_name(_profile.main_school)
	var entries: Array[Dictionary] = ChapterStory.scene("prologue")
	if entries.is_empty() or ChapterStory.scene("prologue_aftermath").is_empty():
		push_error("The opening story scene is missing; the opening remains unfinished.")
		return
	_prologue_narration_index = entries.size()
	entries.append_array(ChapterStory.scene("prologue_aftermath"))
	for direction: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
		var tile: Vector2i = _player_actor.tile_pos + direction
		if _is_tile_walkable(tile) and _current_map.get_tile_char(tile) in [".", ":", "g"]:
			_prologue_mentor = _add_map_npc({"id": "prologue_mentor", "name": mentor, "pos": tile,
				"asset_id": TianxuCast.mentor_asset(_profile.main_school)})
			_update_debug_overlay()
			_face_npc(_prologue_mentor, true)
			break
	_story_scene_id = "prologue"
	_dialogue_return_state = GameState.OVERWORLD
	_state = GameState.DIALOGUE
	_touch_controls.hide()
	SaveService.save_game(_profile)
	_dialogue_box.start_scene(_resolve_story_entries(entries))


func _story_text(value: String) -> String:
	var tokens: Dictionary = {
		"{player}": _profile.given_name,
		"{mentor}": TianxuCast.mentor_name(_profile.main_school),
		"{instructor}": TianxuCast.instructor_name(_profile.main_school),
		"{sect}": TianxuWorld.DOMINIONS[_profile.main_school][0],
		"{school}": _profile.main_school.capitalize(),
	}
	var matcher: RegEx = RegEx.new()
	matcher.compile("\\{(?:player|mentor|instructor|sect|school)\\}")
	var matches: Array[RegExMatch] = matcher.search_all(value)
	# Replace from the end so a custom name containing braces stays literal.
	for index: int in range(matches.size() - 1, -1, -1):
		var found: RegExMatch = matches[index]
		value = value.substr(0, found.get_start()) + str(tokens[found.get_string()]) + value.substr(found.get_end())
	return value


func _story_portrait(id: String, speaker: String) -> Texture2D:
	match id:
		"player": return _player_actor.portrait
		"mentor": return AssetRegistry.sprite_preview(TianxuCast.mentor_asset(_profile.main_school))
		"instructor": return AssetRegistry.sprite_preview(TianxuCast.instructor_asset(_profile.main_school))
	if id.is_empty():
		id = TianxuCast.asset_for_name(speaker)
	return AssetRegistry.sprite_preview(id) if not id.is_empty() else null


func _resolve_story_entries(entries: Array[Dictionary]) -> Array[Dictionary]:
	var resolved: Array[Dictionary] = []
	var last_speaker: String = ""
	var last_art: Texture2D = null
	for entry: Dictionary in entries:
		var speaker_key: String = str(entry.get("speaker", "Narrator"))
		var portrait_id: String = str(entry.get("portrait", ""))
		var speaker_on_left: bool = speaker_key == "{player}" or portrait_id == "player"
		var speaker: String = _story_text(speaker_key)
		var art: Texture2D = _player_actor.portrait if speaker_on_left else _story_portrait(portrait_id, speaker)
		var listener: String = _profile.given_name
		var listener_art: Texture2D = _player_actor.portrait
		if speaker_on_left:
			listener = last_speaker
			listener_art = last_art
		elif speaker_key == "Narrator":
			listener = ""
			listener_art = null
			art = null
		else:
			last_speaker = speaker
			last_art = art
		resolved.append({"speaker": speaker, "text": _story_text(str(entry.get("text", ""))),
			"listener": listener, "speaker_art": art, "listener_art": listener_art, "speaker_on_left": speaker_on_left})
	return resolved


func _show_campaign_story(scene_id: String) -> void:
	if _campaign == null or not _story_scene_id.is_empty():
		return
	var entries: Array[Dictionary] = ChapterStory.scene(scene_id)
	if entries.is_empty():
		push_error("Missing chapter scene: " + scene_id)
		return
	_cancel_approach()
	_campaign.hide()
	_story_scene_id = scene_id
	_dialogue_return_state = GameState.CAMPAIGN_PANEL
	_state = GameState.DIALOGUE
	_touch_controls.hide()
	_dialogue_box.start_scene(_resolve_story_entries(entries))


func _on_dialogue_line_changed(index: int) -> void:
	if index == _prologue_narration_index:
		_clear_prologue_mentor()


func _clear_prologue_mentor() -> void:
	if not is_instance_valid(_prologue_mentor):
		return
	_release_dialogue_pose()
	_npcs.erase(_prologue_mentor)
	_prologue_mentor.hide()
	_prologue_mentor.queue_free()
	_prologue_mentor = null
	_update_debug_overlay()


func _show_dialogue(
	lines: Array[String], return_state: GameState = GameState.OVERWORLD, speaker: String = "", speaker_art: Texture2D = null
) -> void:
	_dialogue_return_state = return_state
	_state = GameState.DIALOGUE
	_touch_controls.visible = false
	_dialogue_box.start_dialogue(lines, speaker, _profile.given_name if _campaign != null else "", speaker_art, _player_actor.portrait)


func _on_dialogue_finished() -> void:
	var completed_scene: String = _story_scene_id
	_story_scene_id = ""
	_clear_prologue_mentor()
	_prologue_narration_index = -1
	_release_dialogue_pose()
	if completed_scene == "prologue":
		_profile.campaign["prologue_done"] = true
		_profile.campaign["story_flags"]["prologue_done"] = true
		_campaign._save()
		_enter_overworld()
		return
	if not completed_scene.is_empty() and _campaign != null:
		var from_world: bool = _campaign.story_scene_returns_to_world()
		_state = GameState.CAMPAIGN_PANEL
		_campaign.complete_story_scene(completed_scene)
		if _story_scene_id.is_empty() and not _campaign._screen.visible:
			if from_world and completed_scene == "c09_choice":
				_show_campaign_panel("Quests")
			elif from_world and not _campaign_has_ended():
				_resume_campaign_walk()
			else:
				_show_campaign_panel("Quests")
		return
	if is_instance_valid(_pending_world_duelist):
		var npc: NpcActor = _pending_world_duelist
		_pending_world_duelist = null
		_start_world_duel(npc)
		return
	if not _pending_battle_enemy_id.is_empty():
		var e_id: String = _pending_battle_enemy_id
		var f_id: String = _pending_battle_flag_id
		var is_trib: bool = _pending_battle_tribulation
		_pending_battle_enemy_id = ""
		_pending_battle_flag_id = ""
		_pending_battle_tribulation = false
		await _start_battle_with_fade(e_id, f_id, is_trib)
		return
	_state = _dialogue_return_state
	if _campaign != null and _state == GameState.OVERWORLD:
		_quest_tracker.present(_campaign.main_objective(), _campaign.side_objectives())
		_refresh_wayfinding()
	_touch_controls.visible = _state == GameState.OVERWORLD and DisplayServer.is_touchscreen_available()


func _start_battle_with_fade(
	enemy_id: String, flag_id: String, is_tribulation: bool, scale_wild: bool = false
) -> void:
	if is_tribulation and _profile.is_campaign():
		_show_campaign_panel("Quests")
		return
	_input_locked = true
	_state = GameState.BATTLE
	_touch_controls.visible = false
	await _fade(1.0)
	_world_root.visible = false
	var enemy: EnemyGenome = _enemies[enemy_id]
	if scale_wild:
		enemy = enemy.duplicate() as EnemyGenome
		enemy.realm = _profile.realm
		enemy.stage = _profile.stage
	var backdrop: String = BattleBackdrops.TRIBULATION if is_tribulation else BattleBackdrops.for_map(
		_current_map, _player_actor.tile_pos
	)
	_battle_controller.start_battle(enemy, flag_id, is_tribulation, backdrop)
	await _fade(0.0)
	_input_locked = false


func _on_battle_completed(won: bool, summary: String, _is_tribulation: bool, _flag_id: String) -> void:
	_world_root.visible = true
	if not won:
		_load_map(_profile.respawn_map_id, _profile.respawn_tile_pos)
	else:
		_update_debug_overlay()
	_show_dialogue([summary], GameState.OVERWORLD)


func _open_menu() -> void:
	_state = GameState.MENU
	_touch_controls.visible = false
	_menu_screen.set_feedback("")
	_refresh_menu()
	_menu_screen.visible = true


func _open_shop() -> void:
	_state = GameState.MENU
	_touch_controls.visible = false
	_shop_screen.render(_profile)
	_shop_screen.visible = true


func _on_buy_stage_pill() -> void:
	if _state != GameState.MENU or not _shop_screen.visible:
		return
	var price: int = Config.pill_price(_profile.get_stage_index())
	if _profile.stones < price:
		return
	_profile.stones -= price
	_profile.add_item("stage_pill", 1)
	_shop_screen.render(_profile)


func _close_menu() -> void:
	_shop_screen.visible = false
	_menu_screen.visible = false
	_enter_overworld()


func _refresh_menu() -> void:
	_menu_screen.render(_profile, _realms, _items, _cultivation)


func _on_menu_meditate() -> void:
	var msg: String = _cultivation.meditate()
	_menu_screen.set_feedback(msg)
	_refresh_menu()


func _on_menu_stage_breakthrough() -> void:
	_state = GameState.BREAKTHROUGH
	var msg: String = _cultivation.attempt_stage_breakthrough(_rng)
	_state = GameState.MENU
	_menu_screen.set_feedback(msg)
	_refresh_menu()


func _on_menu_deck_add(card_id: String) -> void:
	if not Config.DECK_EDITING_ENABLED:
		return
	var capacity: int = Config.deck_size(_profile.realm)
	if _profile.deck.size() >= capacity:
		_menu_screen.set_feedback("Deck is full (%d cards)." % capacity)
		return
	var card: CardDef = CardDatabase.get_card(card_id)
	if card == null or card.required_realm > _profile.realm + 1 or int(_profile.collection.get(card_id, 0)) == 0:
		return
	if card.school_id != "universal" and card.school_id not in _profile.schools:
		return
	var copies: int = 0
	for cid: String in _profile.deck:
		if cid == card_id:
			copies += 1
	if copies >= mini(Config.MAX_COPIES_PER_CARD, int(_profile.collection.get(card_id, 0))):
		_menu_screen.set_feedback("Max %d copies per card." % Config.MAX_COPIES_PER_CARD)
		return
	var next_deck: Array[String] = _profile.deck.duplicate()
	next_deck.append(card_id)
	_profile.deck = next_deck
	_menu_screen.set_feedback("Added card to deck.")
	_refresh_menu()


func _on_menu_deck_remove(index: int) -> void:
	if not Config.DECK_EDITING_ENABLED:
		return
	if index < 0 or index >= _profile.deck.size():
		return
	if _profile.deck.size() <= 1:
		_menu_screen.set_feedback("Deck must keep at least 1 card.")
		return
	var next_deck: Array[String] = _profile.deck.duplicate()
	next_deck.remove_at(index)
	_profile.deck = next_deck
	_menu_screen.set_feedback("Removed card from deck.")
	_refresh_menu()


func _on_card_upgrade(card_id: String) -> void:
	if _profile.upgrade_card(card_id):
		_menu_screen.set_feedback("Manual upgraded.")
		_refresh_menu()


func _on_school_requested(slot: int, school: String) -> void:
	if slot <= 0 or slot >= _profile.schools.size() or school in _profile.schools or not SchoolCards.NAMES.has(school):
		return
	var previous: String = _profile.schools[slot]
	for id: String in _profile.deck:
		if id.begins_with(previous + "_"):
			_menu_screen.set_feedback("Unequip that school's cards before changing this slot.")
			_refresh_menu()
			return
	_profile.schools[slot] = school
	for card_slot: String in ["a1", "a2", "a3", "m"]:
		var id: String = school + "_" + card_slot
		_profile.collection[id] = maxi(1, int(_profile.collection.get(id, 0)))
	_refresh_menu()


func _on_respec_requested(preset: String) -> void:
	if _profile.realm == 0 or _profile.last_respec_realm == _profile.realm:
		return
	if preset not in ["Balanced", "Vanguard", "Guardian", "Mystic"]:
		return
	var hp_ratio: float = float(_profile.hp) / _profile.get_max_hp()
	_profile.stat_preset = preset
	_profile.hp = maxi(1, roundi(_profile.get_max_hp() * hp_ratio))
	_profile.last_respec_realm = _profile.realm
	_refresh_menu()


func _on_cooldown_requested(card_id: String) -> void:
	if _profile.realm >= 2 and (card_id.is_empty() or card_id in _profile.deck):
		_profile.cooldown_card = card_id


func _on_path_requested(choice: String) -> void:
	if _profile.stage != Config.STAGES_PER_REALM - 1 or not RealmPreview.can_choose(_profile, choice):
		return
	_profile.next_gate_choice = choice
	_menu_screen.set_feedback("Selected " + choice + " for the next Tribulation.")
	_refresh_menu()


func _on_ending_requested(ending: String) -> void:
	if _profile.realm != Config.REALM_COUNT - 1 or not _profile.ending.is_empty():
		return
	_profile.ending = ending
	_refresh_menu()


func _on_menu_save() -> void:
	var ok: bool = SaveService.save_game(_profile)
	_menu_screen.set_feedback("Game saved." if ok else "Failed to save game.")


func _pick_weighted_encounter(table: Array[Dictionary]) -> String:
	var total_weight: int = 0
	for row: Dictionary in table:
		total_weight += int(row.get("weight", 0))
	if total_weight <= 0:
		return ""
	var roll: int = _rng.randi_range(1, total_weight)
	var acc: int = 0
	for row: Dictionary in table:
		acc += int(row.get("weight", 0))
		if roll <= acc:
			return str(row.get("enemy_id", ""))
	return ""


func _fade(target_alpha: float, duration: float = Config.FADE_DURATION_SEC) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_fade_rect, "color:a", target_alpha, duration)
	await tween.finished
