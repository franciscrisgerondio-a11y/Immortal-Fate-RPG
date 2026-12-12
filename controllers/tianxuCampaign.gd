class_name TianxuCampaign
extends Control

const Profiles = preload("res://ai/profiles.gd")

signal closed()
signal reload_requested()
signal walk_requested()
signal maw_requested(zone: int, depth: int)
signal settlement_reached(id: String)
signal panel_required()
signal world_encounter_finished(summary: String)
signal story_scene_requested(scene_id: String)
signal town_waypoint_requested(service: String)

var profile: PlayerProfile
var world: TianxuMaps
var settlement_map: MapDef
var settlement_tile: Vector2i = Vector2i(-1, -1)
var world_position: Vector2i
var _cultivation: CultivationController
var _battle: BattleController
var _screen: BattleScreen
var _settlements: Dictionary = TianxuWorld.settlements()
var _realms: Array[RealmDef] = WorldCatalog.build_realms()
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _hub: MarginContainer
var _header: Label
var _place_heading: Label
var _section_heading: Label
var _navigation: Dictionary[String, Button] = {}
var _game_menu: PopupMenu
var _close_button: Button
var _news: Label
var _list: VBoxContainer
var _page_scroll: ScrollContainer
var _rendered_section: String = ""
var _section: String = "Settlement"
var _at_settlement: bool = true
var _at_rift_gate: bool = false
var _at_lantern: bool = false
var _message: String = ""
var _travel_school: String
var _zone: int = 0
var _rift_depth: int = 1
var _encounter: Dictionary = {}
var _arena_intro: AcceptDialog
var _intro_text: Label
var _arena_tiles: GridContainer
var _breakthrough_prompt: ConfirmationDialog
var _scene_in_flight: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ChapterProgress.normalize(profile)
	ChapterProgress.clear_interrupted_attempt(profile)
	_complete_campaign_deck()
	profile.campaign.get_or_add("harvest_start", profile.total_days)
	_rng.seed = Config.DEFAULT_GAME_SEED + profile.total_days
	_build_hub()
	_cultivation = CultivationController.new()
	add_child(_cultivation)
	_cultivation.bind_profile(profile)
	_screen = BattleScreen.new()
	add_child(_screen)
	_battle = BattleController.new()
	add_child(_battle)
	_battle.setup(_screen, profile, _cultivation, _realms, _rng)
	_battle.campaign_completed.connect(_resolve_battle)
	_arena_intro = AcceptDialog.new()
	_arena_intro.theme = _hub.theme
	_arena_intro.get_ok_button().text = "Begin Duel"
	_arena_intro.confirmed.connect(_begin_battle)
	_arena_intro.close_requested.connect(_cancel_battle_preview)
	add_child(_arena_intro)
	var intro: VBoxContainer = VBoxContainer.new()
	_arena_intro.add_child(intro)
	_arena_tiles = GridContainer.new()
	intro.add_child(_arena_tiles)
	_intro_text = Label.new()
	_intro_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_intro_text.custom_minimum_size.x = 640
	intro.add_child(_intro_text)
	_breakthrough_prompt = ConfirmationDialog.new()
	_breakthrough_prompt.theme = _hub.theme
	_breakthrough_prompt.get_ok_button().text = "Accept"
	_breakthrough_prompt.get_cancel_button().text = "Not yet"
	_breakthrough_prompt.confirmed.connect(_prepare_echo)
	add_child(_breakthrough_prompt)

	_render()



static func begin_profile(player: PlayerProfile, school: String, preset: String, name_text: String, appearance_id: int) -> void:
	player.create_default()
	player.given_name = name_text.strip_edges().left(24)
	if player.given_name.is_empty():
		player.given_name = TianxuCast.DEFAULT_PLAYER_NAME
	player.appearance = appearance_id
	player.main_school = school
	player.schools = [school]
	player.stat_preset = preset
	player.map_id = school + "_city"
	player.campaign = {
		"reputation": {school: 3}, "visited": {player.map_id: true}, "tasks": {}, "clears": {},
		"quests": {}, "story_flags": {}, "unlock_cards": {}, "path": "", "result": "",
	}
	player.initialize_collection()
	player.deck = RealmPreview.make_deck(school, 0)
	player.hp = player.get_max_hp()
	ChapterProgress.normalize(player)


func check_deadline_after_load() -> void:
	if _days_left() == 0 and pending_story_scene().is_empty():
		_after_action(0)


func pending_story_scene() -> String:
	return ChapterProgress.pending_scene(profile)


func resume_story_scene() -> bool:
	var scene_id: String = pending_story_scene()
	if scene_id.is_empty() or _scene_in_flight or _screen.visible:
		return false
	if ChapterStory.scene(scene_id).is_empty():
		ChapterProgress.state(profile)["pending_scene"] = {}
		_message = "That story scene is unavailable. Your quest progress has been retained."
		_render()
		return false
	_scene_in_flight = true
	story_scene_requested.emit(scene_id)
	return true


func _checkpoint_story() -> bool:
	profile.campaign["harvest_days_left"] = _days_left()
	profile.campaign["highest_zone"] = profile.realm + 1
	if SaveService.save_game(profile):
		return true
	_message = "Your progress could not be saved. Try Save Story before continuing."
	return false


func _request_story_scene(scene_id: String, purpose: String, from_world: bool = false) -> bool:
	if _scene_in_flight or not _encounter.is_empty() or _screen.visible:
		return false
	if _days_left() == 0 and purpose != "replay" and not ChapterProgress.final_prerequisites(profile):
		_after_action(0)
		return false
	if not ChapterProgress.request_scene(profile, scene_id, purpose):
		return false
	if from_world:
		ChapterProgress.state(profile)["pending_scene"]["from_world"] = true
	if not _checkpoint_story():
		ChapterProgress.state(profile)["pending_scene"] = {}
		_render()
		return false
	return resume_story_scene()


func complete_story_scene(scene_id: String) -> void:
	if scene_id != pending_story_scene():
		return
	var pending: Dictionary = ChapterProgress.state(profile)["pending_scene"]
	var from_world: bool = pending.get("from_world", false)
	if pending.get("purpose") == "resolution" and profile.realm < 8 and not _gate_blocker(true).is_empty():
		_scene_in_flight = false
		_message = _gate_blocker(true)
		_render()
		return
	var purpose: String = ChapterProgress.finish_scene(profile, scene_id)
	if purpose.is_empty():
		return
	_scene_in_flight = false
	_section = "Quests"
	match purpose:
		"resolution":
			if profile.realm < 8:
				_win_echo()
			else:
				_win_final()
			return
		"expedition":
			if _checkpoint_story():
				_start_story_mission(from_world)
			return
		"challenge":
			if _checkpoint_story():
				_prepare_echo(from_world)
			return
		"revelation":
			if _checkpoint_story():
				_request_story_scene("c09_choice", "choice", from_world)
			return
	_checkpoint_story()
	_render()


func _request_story_resolution(from_world: bool = false) -> bool:
	if not pending_story_scene().is_empty():
		return resume_story_scene()
	var scene_id: String = ChapterProgress.chapter_id(profile.realm) + "_resolution"
	if profile.realm == 8:
		scene_id = str(ChapterStory.ending(ChapterProgress.final_choice(profile)).get("scene", "c09_resolution"))
	return _request_story_scene(scene_id, "resolution", from_world)


func story_scene_returns_to_world() -> bool:
	return ChapterProgress.state(profile).get("pending_scene", {}).get("from_world", false)


func request_world_story_action(action: String) -> bool:
	if not StoryWorldBindings.integrated(profile.realm) or not str(profile.campaign.get("result", "")).is_empty():
		return false
	var count: int = ChapterProgress.completed_quests(profile)
	var prefix: String = ChapterProgress.chapter_id(profile.realm)
	match action:
		"briefing":
			return count == 0 and _request_story_scene(prefix + "_briefing", "briefing", true)
		"expedition":
			if count != 1:
				return false
			if ChapterProgress.scene_seen(profile, prefix + "_expedition"):
				_start_story_mission(true)
				return _screen.visible
			return _request_story_scene(prefix + "_expedition", "expedition", true)
		"testimony":
			if count != 2 or not StoryWorldBindings.evidence_read(profile):
				return false
			return _request_story_scene(prefix + "_testimony", "testimony", true)
		"challenge":
			if count != 3 or not _gate_blocker(true).is_empty():
				return false
			_prepare_echo(true)
			return _screen.visible or _scene_in_flight
		"resolution":
			return count == 4 and (profile.realm == 8 or _gate_blocker(true).is_empty()) and _request_story_resolution(true)
	return false


func read_evacuation_order() -> bool:
	if profile.realm != 0 or ChapterProgress.completed_quests(profile) != 2:
		return false
	return _save_story_inspection(StoryWorldBindings.ORDER_FLAG)


func inspect_regional_record(realm: int, index: int) -> void:
	if profile.realm == realm and StoryRegionalMaps.SITES.has(realm) and index >= 0 \
			and index < StoryRegionalMaps.SITES[realm]["records"].size() and ChapterProgress.completed_quests(profile) == 2:
		_save_story_inspection(StoryRegionalMaps.evidence_key(realm, index))


func authenticate_archive() -> String:
	if profile.realm != 5 or ChapterProgress.completed_quests(profile) < 3 or profile.get_item_count("dao_fragment") < 3:
		return "Bring three Dao Fragments from the material expedition after hearing the archive witnesses."
	var flags: Dictionary = profile.campaign["quests"]
	if flags.get("scribe", false):
		return "The recovered index is authenticated."
	flags["scribe"] = true
	if not _checkpoint_story():
		flags.erase("scribe")
		return "The authentication could not be saved. Try again."
	return "The recovered index is authenticated. Its evidence can be presented at the tribunal."


func prepare_void_anchor() -> String:
	if profile.realm != 6 or ChapterProgress.completed_quests(profile) != 3:
		return "Bring the supply accounts to the council after hearing the witnesses."
	if profile.get_item_count("void_relic") > 0:
		return "The Void anchor is ready for the hearing."
	var flags: Dictionary = profile.campaign["quests"]
	flags["relic"] = true
	profile.add_item("void_relic", 1)
	if not _checkpoint_story():
		flags.erase("relic")
		profile.add_item("void_relic", -1)
		return "The anchor could not be saved. Try again."
	return "The council has issued a warded Void anchor for the hearing."


func confirm_witness_ward(id: String) -> bool:
	return StoryFinalMaps.can_confirm(profile, id) and _save_story_inspection(StoryFinalMaps.ward_key(id))


func _save_story_inspection(key: String) -> bool:
	var flags: Dictionary = profile.campaign["story_flags"]
	if flags.get(key, false):
		return true
	flags[key] = true
	if _checkpoint_story():
		return true
	flags.erase(key)
	return false


func _cancel_battle_preview() -> void:
	_encounter.clear()
	ChapterProgress.clear_interrupted_attempt(profile)
	_checkpoint_story()
	_render()


func _start_story_mission(from_world: bool = false) -> void:
	if not _encounter.is_empty() or not pending_story_scene().is_empty() or _screen.visible or _days_left() == 0:
		return
	var names: Array[String] = [StoryWorldBindings.ROAD_CAPTAIN, "Registry Enforcer", "Furnace Convoy Overseer",
		"Floodgate Warden", "Hunting Detachment Leader", "Archive Custodian", "Storehouse Guard Captain",
		"Tribunal Vault Sentinel", "Throne Guard"]
	var schools: Array[String] = ["spear", "water", "fire", "wood", "fist", "wind", "earth", "thunder", "fire"]
	var enemy: EnemyGenome = EnemyGenome.new()
	enemy.id = "story_mission_" + ChapterProgress.chapter_id(profile.realm)
	enemy.display_name = names[profile.realm]
	enemy.asset_id = "depth_armored_beast_guard" if profile.realm == 8 else "city_guard"
	enemy.realm = profile.realm
	enemy.stage = profile.stage
	enemy.main_school = schools[profile.realm]
	enemy.schools = [enemy.main_school]
	enemy.deck = RealmPreview.make_deck(enemy.main_school, enemy.realm)
	var token: Dictionary = ChapterProgress.begin_attempt(profile, "story_mission", enemy.id)
	if token.is_empty():
		return
	_encounter = {"kind": "story_mission", "enemy": enemy, "story_attempt": token,
		"location": StoryWorldBindings.battle_location(profile.realm, false),
		"backdrop": BattleBackdrops.EXPEDITIONS[profile.realm], "from_world": from_world}
	if not _checkpoint_story():
		_encounter.clear()
		ChapterProgress.clear_interrupted_attempt(profile)
		return
	_begin_battle()


func _final_quest_panel(from_world: bool = false) -> void:
	if not _half_step():
		_line("Reach Ascension Late to begin the final quest, The Ninth Oath.")
		return
	if not ChapterProgress.identity_revealed(profile):
		_button("Begin the final quest · The Ninth Oath", _start_final.bind(from_world))
		return
	if not bool(ChapterProgress.chapter_state(profile).get("choice_scene_done", false)):
		_button("Hear the witnesses", _start_final.bind(from_world))
		return
	var choice: String = ChapterProgress.final_choice(profile)
	if choice.is_empty():
		_line("The truth is before you. Choose the oath you will carry into the confrontation.")
		for path: String in ["Defy", "Bind", "Obey"]:
			_button(path, choose_final_path.bind(path, from_world))
	else:
		_line("Chosen oath · " + str(ChapterProgress.FINAL_PATHS[choice]))
		_button("Confront · " + ChapterStory.boss_name(8), _start_final.bind(from_world))


func choose_final_path(path: String, from_world: bool = false) -> void:
	if from_world and not _at_throne():
		return
	if not ChapterProgress.choose_final(profile, path):
		return
	if _checkpoint_story():
		_start_final(from_world)


func _build_hub() -> void:
	var shade := ColorRect.new()
	shade.color = Color("#0b1415c9")
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hub = StoryUi.margins(22)
	_hub.theme = StoryUi.menu_theme()
	add_child(_hub)
	StoryUi.bounds(_hub, Vector4(0.052, 0.045, 0.948, 0.945))
	var layout: VBoxContainer = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	_hub.add_child(layout)
	var banner_frame := PanelContainer.new()
	StoryUi.framed(banner_frame, 14)
	layout.add_child(banner_frame)
	var banner: HBoxContainer = HBoxContainer.new()
	banner_frame.add_child(banner)
	banner.add_theme_constant_override("separation", 18)
	var portrait := StoryUi.artwork(banner, AssetRegistry.sprite_preview(AssetRegistry.hero_sprite(profile.appearance)))
	portrait.custom_minimum_size = Vector2(84, 84)
	var campaign_header := VBoxContainer.new()
	campaign_header.alignment = BoxContainer.ALIGNMENT_CENTER
	campaign_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner.add_child(campaign_header)
	_place_heading = StoryUi.heading(campaign_header, "", 36)
	_header = StoryUi.caption(campaign_header, "")
	_header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var game_button := MenuButton.new()
	game_button.text = "Game"
	game_button.tooltip_text = "Save Story or return to the title screen"
	game_button.custom_minimum_size = Vector2(106, 54)
	game_button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	game_button.focus_mode = Control.FOCUS_ALL
	banner.add_child(game_button)
	_game_menu = game_button.get_popup()
	_game_menu.add_item("Save Story", 0)
	_game_menu.add_item("Title Screen", 1)
	_game_menu.id_pressed.connect(func(id: int) -> void:
		if id == 0:
			_save()
		else:
			closed.emit()
	)
	_close_button = Button.new()
	_close_button.text = "×"
	_close_button.tooltip_text = "Close and return to walking (Esc)"
	_close_button.accessibility_name = "Close and return to walking"
	_close_button.theme_type_variation = &"TianxuQuiet"
	_close_button.add_theme_font_size_override("font_size", 33)
	_close_button.custom_minimum_size = Vector2(56, 54)
	_close_button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_close_button.pressed.connect(func() -> void: walk_requested.emit())
	banner.add_child(_close_button)
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 6)
	layout.add_child(nav)
	var navigation_art: Dictionary = {
		"Quests": ["Quests", "sprite_notice_board"], "Settlement": ["Town", "sprite_marker_city"],
		"Travel": ["World Map", "sprite_marker_pass"], "Rift Gate": ["Rift Gate", "sprite_rift_gate_glowing"],
		"Side Quests": ["Requests", "sprite_marker_village"], "Deck": ["Deck", "card_sword_a1"],
		"Bag": ["Bag", "sprite_chest_closed"], "Journal": ["Journal", "sprite_stone_stele"],
	}
	for caption: String in navigation_art:
		var art: Array = navigation_art[caption]
		var tab := _button(art[0], func() -> void: _section = caption; _render(), true, nav)
		tab.theme_type_variation = &"TianxuTab"
		tab.toggle_mode = true
		tab.alignment = HORIZONTAL_ALIGNMENT_CENTER
		tab.icon = AssetRegistry.get_texture(art[1])
		tab.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_navigation[caption] = tab
	var page := PanelContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	StoryUi.framed(page, 24)
	layout.add_child(page)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	page.add_child(content)
	_section_heading = StoryUi.heading(content, "", 36)
	content.add_child(HSeparator.new())
	_page_scroll = ScrollContainer.new()
	_page_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_page_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_page_scroll.follow_focus = true
	content.add_child(_page_scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_scroll.add_child(_list)
	_list.add_theme_constant_override("separation", 9)
	_news = StoryUi.caption(content, "")
	_news.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_news.max_lines_visible = 2
	_news.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS


func present(section: String, at_settlement: bool, maw_zone: int = -1) -> void:
	_at_settlement = at_settlement
	_at_rift_gate = section == "Rift Gate"
	_at_lantern = section == "Lantern Network"
	_section = "Travel" if _at_lantern else section
	if maw_zone >= 0:
		_zone = maw_zone
		_rift_depth = 1
	_render()
	show()


func _button(caption: String, action: Callable, enabled: bool = true, parent: Container = null) -> Button:
	var button: Button = Button.new()
	button.text = caption
	button.disabled = not enabled
	if parent is HBoxContainer or parent is GridContainer:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if parent == null:
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.theme_type_variation = &"TianxuRoster"
	button.pressed.connect(action)
	(_list if parent == null else parent).add_child(button)
	return button


func _line(value: String, parent: Container = null) -> void:
	var label: Label = Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(_list if parent == null else parent).add_child(label)


func _save() -> void:
	profile.campaign["harvest_days_left"] = _days_left()
	profile.campaign["highest_zone"] = profile.realm + 1
	_news.text = "Story saved." if SaveService.save_game(profile) else "The save could not be written."
	_news.show()


func _days_left() -> int:
	return maxi(0, TianxuWorld.HARVEST_DAYS - profile.total_days + int(profile.campaign.get("harvest_start", profile.total_days)))


func _half_step() -> bool:
	return profile.realm == 8 and profile.stage == 2


func _after_action(previous_days: int) -> void:
	if bool(profile.campaign.get("sovereign", false)) or not str(profile.campaign["result"]).is_empty():
		_render()
		return
	for threshold: int in TianxuWorld.WARNING_DAYS:
		if previous_days > threshold and _days_left() <= threshold:
			_message += "\nThe Twelvefold Seal trembles. %d year(s) remain before the Great Breach." % floori(threshold / 365.0)
	_update_tide(previous_days)
	if _days_left() == 0:
		if profile.realm == 8 and ChapterProgress.completed_quests(profile) == 4:
			_request_story_resolution()
			return
		if not ChapterProgress.final_prerequisites(profile):
			_end_story("breach", str(ChapterStory.ending("breach")["text"]))
			return
		_section = "Quests"
		_at_settlement = true
		panel_required.emit()
		show()
		_start_final()
		return
	_render()


func _render() -> void:
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	if _rendered_section != _section:
		_rendered_section = _section
		_page_scroll.scroll_vertical = 0
	var place: Dictionary = _settlements[settlement_map.id if settlement_map != null else profile.map_id]
	var days: int = _days_left()
	var remainder: int = days % 365
	var clock: String = "%dy %dm %dd left" % [floori(days / 365.0), floori(remainder / 30.0), remainder % 30]
	var realm_name: String = _realms[profile.realm].display_name
	var stage_name: String = profile.get_stage_label()
	if bool(profile.campaign.get("sovereign", false)):
		realm_name = "Sovereign"
		stage_name = ""
		clock = "Free roam"
	_place_heading.text = "%s · %s" % [profile.given_name, place["name"]]
	_header.text = "%s %s   ·   XP %d/%d   ·   %d Stones\nDay %d   ·   %d/3 slots used   ·   %s" % [
		realm_name, stage_name, profile.xp,
		profile.get_stage_max_xp(), profile.stones, profile.total_days, profile.time_slot, clock,
	]
	_news.text = _message
	_news.visible = not _news.text.is_empty()
	_section_heading.text = "Lantern Network" if _at_lantern else {"Settlement": "Town Directory", "Travel": "World Map", "Side Quests": "Requests"}.get(_section, _section)
	for caption: String in _navigation:
		_navigation[caption].set_pressed_no_signal(caption == _section)
	var ended: bool = profile.campaign["result"] != "" and not bool(profile.campaign.get("sovereign", false))
	_game_menu.set_item_disabled(_game_menu.get_item_index(0), ended)
	_close_button.disabled = ended
	if ended:
		_line(ChapterProgress.ending_title(str(profile.campaign["result"])))
		_line(str(profile.campaign.get("ending_text", "")))
		_button("Load Last Save", func() -> void:
			var saved: PlayerProfile = PlayerProfile.new()
			if SaveService.load_game(saved) and saved.is_campaign():
				reload_requested.emit()
			else:
				_news.text = "No story save is available."
				_news.show()
		, SaveService.has_save())
		return
	match _section:
		"Settlement":
			if _at_settlement:
				_settlement(place)
			else:
				_line("Enter a settlement to use its services.")
		"Travel": _travel()
		"Rift Gate": _rift_gate()
		"Quests":
			if _at_settlement or _at_throne():
				_quests(place)
			else:
				_quest_overview()
		"Side Quests":
			var objectives: VBoxContainer = _content_panel(_list, "Active Requests")
			var entries: Array[String] = side_objectives()
			if entries.is_empty():
				_line("Talk to a village Task Giver or ask about techniques at a School Hall.", objectives)
			for entry: String in entries:
				_line(entry, objectives)
			if _at_settlement:
				_delivery_tasks()
		"Instructor": _instructor(str(place["school"]))
		"Cultivation": _cultivation_service(bool(place["city"]))
		"Market", "Alchemy": _market_service(place)
		"Pillar Hall": _pillar_service()
		"Training Ground":
			if bool(place["city"]):
				_button("City Tournament", func() -> void: _school_duel("tournament"))
			else:
				_line("The village disciples practice their forms here. Ask the Task Giver about village challenges.")
		"Village Tasks":
			_button("Village Challenge", func() -> void: _school_duel("village"), not profile.campaign["tasks"].has(profile.map_id))
		"Deck": _deck()
		"Bag":
			var contents: VBoxContainer = _content_panel(_list, "%d Spirit Stones" % profile.stones)
			if profile.bag.is_empty():
				StoryUi.caption(contents, "Your bag is empty.")
			for item_id: String in profile.bag:
				_line("%s × %d" % [_item_name(item_id), profile.get_item_count(item_id)], contents)
		"Journal": _journal()


func _journal() -> void:
	var opening: VBoxContainer = _content_panel(_list, ChapterStory.TITLE)
	for paragraph: String in TianxuWorld.prologue(profile):
		_line(paragraph, opening)
	for realm: int in range(profile.realm + 1):
		var chapter: Dictionary = ChapterStory.chapter(realm)
		var page: VBoxContainer = _content_panel(_list, "Chapter %d · %s" % [realm + 1, chapter["title"]])
		_line(str(chapter["summary"]), page)
		if bool(ChapterProgress.chapter_state(profile, realm).get("legacy_import", false)):
			_line("Your earlier journey through this realm is acknowledged.", page)
		for quest: Dictionary in chapter["quests"]:
			var scene_id: String = str(quest["scene"])
			if scene_id == "c09_resolution":
				scene_id = str(ChapterStory.ending(ChapterProgress.final_choice(profile)).get("scene", ""))
			if scene_id.begins_with("c09_") and quest["kind"] in ["finale", "resolution"] and not ChapterProgress.identity_revealed(profile):
				continue
			if not scene_id.is_empty() and ChapterProgress.scene_seen(profile, scene_id):
				_button("Read · " + str(quest["title"]), _request_story_scene.bind(scene_id, "replay"), true, page)
			if scene_id == "c09_revelation" and ChapterProgress.scene_seen(profile, "c09_choice"):
				_button("Read · The informed choice", _request_story_scene.bind("c09_choice", "replay"), true, page)
	if not str(profile.campaign["result"]).is_empty():
		_line(str(profile.campaign.get("ending_text", "")), _content_panel(_list, ChapterProgress.ending_title(str(profile.campaign["result"]))))


func _settlement(place: Dictionary) -> void:
	var school: String = place["school"]
	StoryUi.caption(_list, "%s · Reputation %d/5" % [TianxuWorld.DOMINIONS[school][0], int(profile.campaign["reputation"].get(school, 0))])
	_render_tide(place)
	if settlement_map == null:
		return
	var directory := HBoxContainer.new()
	directory.add_theme_constant_override("separation", 24)
	directory.custom_minimum_size.y = 492.0
	_list.add_child(directory)
	var atlas := TownDirectoryMap.new()
	directory.add_child(atlas)
	atlas.building_selected.connect(func(service: String) -> void: town_waypoint_requested.emit(service))
	var details := VBoxContainer.new()
	details.custom_minimum_size.x = 480.0
	directory.add_child(details)
	StoryUi.caption(details, "Choose a destination to mark its entrance.")
	var building_list := ScrollContainer.new()
	building_list.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	building_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	building_list.follow_focus = true
	details.add_child(building_list)
	var buttons := GridContainer.new()
	buttons.columns = 2
	buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_theme_constant_override("h_separation", 10)
	buttons.add_theme_constant_override("v_separation", 8)
	building_list.add_child(buttons)
	var services := {
		"School Hall": "School techniques", "Pillar Hall": "Pillar audience and builds",
		"Meditation Hall": "Meditation and seclusion", "Breakthrough Altar": "Realm breakthrough",
		"Alchemist": "Special pills and elixirs", "General Shop": "Stage pills", "Village Shop": "Stage pills",
		"Inn": "Meditation" if not bool(place["city"]) else "Lodging", "Restaurant": "Local dishes",
		"Sparring Ring": "City tournament", "Task Hall": "Village requests and challenges",
		"Clinic": "Healer", "Library": "Archives", "Alchemy House": "Alchemy supplies",
	}
	var pins: Dictionary[Vector2i, String] = {}
	for landmark: Dictionary in settlement_map.landmarks:
		var key: String = "%s@%d" % [settlement_map.id, landmark["index"]]
		if not settlement_map.locations.has(key):
			continue
		var building: String = settlement_map.locations[key]["name"]
		pins[landmark["tile"]] = building
		var button: Button = _button(building, func() -> void: town_waypoint_requested.emit(building), true, buttons)
		button.tooltip_text = services.get(building, "Mark the entrance to %s" % building)
	atlas.present(settlement_map, settlement_tile, pins)
	_button("Follow Main Quest", func() -> void: town_waypoint_requested.emit(""), true, details)


func _cultivation_service(city: bool) -> void:
	_button("Meditate", _meditate)
	if city:
		var periods := HBoxContainer.new()
		periods.add_theme_constant_override("separation", 12)
		StoryUi.heading(_list, "Seclusion", 29)
		_list.add_child(periods)
		for duration: int in TianxuWorld.SECLUSION_DAYS:
			_button("%d days" % duration, func() -> void: _seclude(duration), true, periods)
	if not bool(profile.campaign.get("sovereign", false)):
		_button("Stage Breakthrough", _stage_breakthrough, profile.bottleneck and profile.stage < 2)


func _market_service(place: Dictionary) -> void:
	var price: int = Config.pill_price(profile.get_stage_index())
	if _section == "Market":
		var stock_day: int = int(profile.campaign.get("shop_recovery", {}).get(profile.map_id, 0))
		_button("Buy Stage Pill · %d Stones" % price, func() -> void: _buy("stage_pill", price), profile.stones >= price and profile.total_days >= stock_day)
		return
	if not bool(place["city"]):
		return
	if profile.realm == 0:
		_button("Buy Foundation Pill · %d Stones" % price, func() -> void: _buy("foundation_pill", price), profile.stones >= price)
	elif profile.realm == 1:
		_button("Brew Condensation Elixir", _brew_elixir, profile.get_item_count("maw_treasure") >= 4 and profile.get_item_count("condensation_elixir") == 0)
	elif profile.realm == 3:
		_button("Buy Soul Elixir · %d Stones" % price, func() -> void: _buy("soul_elixir", price), profile.stones >= price)
	else:
		_line("The alchemist has no preparations available for your realm.")


func _pillar_service() -> void:
	_button("Request an Audience", _audience)
	if profile.realm > 0 and profile.last_respec_realm != profile.realm:
		_line("Respec once this realm")
		for preset: String in ["Balanced", "Vanguard", "Guardian", "Mystic"]:
			_button(preset, func() -> void:
				profile.stat_preset = preset
				profile.last_respec_realm = profile.realm
				profile.hp = profile.get_max_hp()
				_render()
			, preset != profile.stat_preset)


func _meditate() -> void:
	var before: int = _days_left()
	_message = _cultivation.meditate()
	_after_action(before)


func _seclude(days: int) -> void:
	var before: int = _days_left()
	_cultivation.grant_xp(days * 2 * _cultivation.meditation_xp())
	_cultivation.advance_days(days)
	_message = "You emerge after %d days of seclusion." % days
	_after_action(before)


func _stage_breakthrough() -> void:
	var before: int = _days_left()
	if before <= 3 and not _half_step() and profile.bottleneck and profile.stage < 2:
		if profile.stones >= _cultivation.get_stage_breakthrough_stone_cost() and profile.get_item_count("stage_pill") >= Config.BREAKTHROUGH_PILL_COST:
			profile.stones -= _cultivation.get_stage_breakthrough_stone_cost()
			profile.add_item("stage_pill", -Config.BREAKTHROUGH_PILL_COST)
			_cultivation.advance_days(before)
			_after_action(before)
			return
	_message = _cultivation.attempt_stage_breakthrough(_rng)
	if _half_step():
		_message += "\nThe final quest is within reach. Complete the witnesses' testimony at the seal."
	_after_action(before)


func _buy(id: String, price: int) -> void:
	if profile.stones < price:
		return
	profile.stones -= price
	profile.add_item(id, 1)
	_message = "Bought " + id.replace("_", " ").capitalize() + "."
	_render()


func _brew_elixir() -> void:
	if profile.get_item_count("maw_treasure") >= 4 and profile.get_item_count("condensation_elixir") == 0:
		profile.add_item("condensation_elixir", 1)
		_message = "The Alchemist brews your Condensation Elixir. Bring it and the treasures to the altar."
		_render()


func _travel() -> void:
	if world == null:
		return
	_line("Lantern Network · Twelve Dominions" if _at_lantern else "Twelve Dominions")
	var layout: HBoxContainer = HBoxContainer.new()
	layout.add_theme_constant_override("separation", 24)
	_list.add_child(layout)
	var atlas: TianxuAtlas = TianxuAtlas.new()
	atlas.name = "DominionMap"
	atlas.world = world
	atlas.player_tile = world_position
	atlas.visited = profile.campaign["visited"]
	atlas.selected = _travel_school if not _travel_school.is_empty() else TianxuMaps.dominion_at(world_position)
	atlas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	atlas.size_flags_stretch_ratio = 2.4
	atlas.dominion_selected.connect(_select_dominion)
	layout.add_child(atlas)
	var details: VBoxContainer = VBoxContainer.new()
	details.custom_minimum_size.x = 360.0
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 12)
	layout.add_child(details)
	_line("%s Dominion · Reputation %d/5" % [
		atlas.selected.capitalize(), int(profile.campaign["reputation"].get(atlas.selected, 0)),
	], details)
	var from: Dictionary = _settlements[profile.map_id]
	for id: String in _settlements:
		var place: Dictionary = _settlements[id]
		if place["school"] != atlas.selected:
			continue
		var visited: bool = profile.campaign["visited"].has(id)
		var uses_network: bool = profile.realm >= 3 and bool(from["city"]) and bool(place["city"])
		_line("%s · %s · %s" % [
			place["name"], "Capital" if bool(place["city"]) else "Village", "Visited" if visited else "Unvisited",
		], details)
		if _at_lantern and visited and uses_network and profile.map_id != id:
			_button("Travel to %s · 1 slot" % place["name"], func() -> void: _take_trip(id, 1, true), true, details)
	var legend := HFlowContainer.new()
	legend.add_theme_constant_override("h_separation", 22)
	_list.add_child(legend)
	var marker_labels := {"player": "Your location", "city": "Capital", "village": "Village", "pass": "Border Pass"}
	for marker: String in marker_labels:
		var entry := HBoxContainer.new()
		legend.add_child(entry)
		var icon: TextureRect = StoryUi.artwork(entry, AssetRegistry.get_texture("sprite_marker_" + marker))
		icon.custom_minimum_size = Vector2(24, 24)
		StoryUi.caption(entry, marker_labels[marker])


func _select_dominion(school: String) -> void:
	var focused_atlas: bool = get_viewport().gui_get_focus_owner() is TianxuAtlas
	_travel_school = school
	_render()
	if focused_atlas:
		var atlas: Node = _list.find_child("DominionMap", true, false)
		if atlas is TianxuAtlas:
			atlas.grab_focus.call_deferred()


func _take_trip(id: String, cost: int, uses_network: bool = false) -> void:
	var before: int = _days_left()
	for trip: int in range(cost):
		if _days_left() == 0 and not bool(profile.campaign.get("sovereign", false)):
			_after_action(before)
			return
		_cultivation.advance_time_slot()
	var quests: Dictionary = profile.campaign["quests"]
	if quests.has("wind_s4") and not uses_network:
		var crossed: Dictionary = quests.get("wind_s4_crossed", {})
		crossed[str(_settlements[id]["school"])] = true
		quests["wind_s4_crossed"] = crossed
		quests["wind_s4"] = crossed.size()
	if quests.has("water_d1") and uses_network:
		quests["water_d1_vial"] = false
	profile.map_id = id
	profile.campaign["visited"][id] = true
	settlement_reached.emit(id)
	_section = "Settlement"
	_message = "Arrived at %s." % _settlements[id]["name"]
	_after_action(before)


func _max_zone() -> int:
	return mini(profile.realm, 7)


func _rift_gate() -> void:
	_zone = clampi(_zone, 0, _max_zone())
	_line("Choose a region and depth. Gate entry is free." if _at_rift_gate
		else "Approach a settlement Rift Gate to enter or start a Quick Hunt.")
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 12)
	_list.add_child(controls)
	_rift_depth_picker(controls)
	var enter: Button = _button("Enter Map", func() -> void: maw_requested.emit(_zone, _rift_depth), _at_rift_gate, controls)
	enter.name = "EnterMaw"
	enter.theme_type_variation = &"TianxuPrimary"
	var hunt: Button = _button("Quick Hunt", func() -> void: _hunt(_zone, _rift_depth, "hunt"), _at_rift_gate, controls)
	hunt.name = "QuickHunt"

	var grid := GridContainer.new()
	grid.name = "MawRegions"
	grid.columns = 4 if _page_scroll.size.x >= 1160 else 3
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	grid.resized.connect(func() -> void: grid.columns = 4 if grid.size.x >= 1160 else 3)
	_list.add_child(grid)
	for zone: int in range(TianxuWorld.MAW_NAMES.size()):
		var restriction: String = ""
		if zone == 8:
			restriction = "Final act"
		elif zone > _max_zone():
			restriction = "Requires Realm %d" % (zone + 1)
		var card := MawRegionCard.new()
		card.configure(zone, TianxuWorld.MAW_NAMES[zone], restriction, zone == _zone)
		card.pressed.connect(_select_maw_region.bind(zone))
		grid.add_child(card)


func _select_maw_region(zone: int) -> void:
	if zone != _zone:
		_zone = zone
		_rift_depth = 1
	_render()
	var selected: Button = _list.find_child("MawRegion%d" % zone, true, false)
	var focus := func() -> void:
		if is_instance_valid(selected) and selected.is_inside_tree():
			selected.grab_focus()
	focus.call_deferred()


func _rift_depth_picker(parent: HBoxContainer) -> void:
	var depths := OptionButton.new()
	depths.name = "MawDepth"
	depths.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	depths.size_flags_stretch_ratio = 2.0
	depths.fit_to_longest_item = false
	parent.add_child(depths)
	for depth: int in range(1, 11):
		var key: String = "%d:%d" % [_zone, depth]
		var clears: int = int(profile.campaign["clears"].get(key, 0))
		var previous: int = int(profile.campaign["clears"].get("%d:%d" % [_zone, depth - 1], 0))
		var open: bool = depth == 1 or previous >= 3
		var caption: String = "Depth %d · %d clears" % [depth, clears]
		if depth == 10:
			caption = "Depth 10 · %d Lord victories" % clears
		if not open:
			caption = "Depth %d · Requires 3 clears of depth %d" % [depth, depth - 1]
		depths.add_item(caption, depth)
		depths.set_item_disabled(depth - 1, not open)
	if depths.is_item_disabled(_rift_depth - 1):
		_rift_depth = 1
	depths.select(_rift_depth - 1)
	depths.item_selected.connect(func(index: int) -> void: _rift_depth = depths.get_item_id(index))


func _hunt(zone: int, depth: int, kind: String, roll: int = -1, beast_name: String = "", beast_id: String = "", roaming: bool = false) -> void:
	var enemy: EnemyGenome = TianxuWorld.hunt_enemy(zone, depth, _rng.randi_range(0, 2) if roll == -1 else roll, roaming)
	if not beast_name.is_empty():
		enemy.display_name = beast_name
	if not enemy.is_boss:
		var evolved: EnemyGenome = Profiles.rival(enemy.main_school, zone, CardDatabase.get_all_cards(), _rng.randi())
		evolved.stage = enemy.stage
		evolved.id = enemy.id
		evolved.display_name = enemy.display_name
		evolved.asset_id = enemy.asset_id
		evolved.armored = enemy.armored
		enemy = evolved
	elif kind == "quest_hunt" and zone == 5:
		# Like the other material expeditions, these trials face the next realm
		# at Mid stage. The normal Fangspine Depth Lord remains Late.
		enemy.stage = 1
		var trial: int = mini(2, profile.get_item_count("spirit_trial"))
		var titles: Array[String] = ["Ironhide Trial", "Rushing Spirit Trial", "Fangspine Duel"]
		enemy.display_name = titles[trial]
		enemy.starting_shield_fraction = 0.10 if trial == 0 else 0.0
		enemy.starting_qi = 2 if trial == 1 else 0
	_encounter = {"kind": kind, "enemy": enemy, "zone": zone, "depth": depth, "beast": beast_id, "start_day": profile.total_days}
	_begin_battle()


func _update_tide(previous_days: int) -> void:
	var now: int = TianxuWorld.HARVEST_DAYS - _days_left()
	var before: int = TianxuWorld.HARVEST_DAYS - previous_days
	var pending: Dictionary = profile.campaign.get("tide", {})
	var recovery: Dictionary = profile.campaign.get("shop_recovery", {})
	if not pending.is_empty() and profile.total_days >= int(pending["expires"]):
		recovery[str(pending["settlement"])] = int(pending["expires"]) + 10
		profile.campaign["shop_recovery"] = recovery
		pending = {}
		profile.campaign["tide"] = pending
	if pending.is_empty() and floori(now / 30.0) > floori(before / 30.0):
		var school: String = TianxuWorld.GRID[_rng.randi_range(0, TianxuWorld.GRID.size() - 1)]
		var id: String = "%s_village%d" % [school, _rng.randi_range(1, 3)]
		profile.campaign["tide"] = {"settlement": id, "wave": 1, "expires": profile.total_days + 10}
		_message += "\nA Beast Tide threatens %s." % _settlements[id]["name"]


func _render_tide(place: Dictionary) -> void:
	var tide: Dictionary = profile.campaign.get("tide", {})
	if tide.get("settlement") == profile.map_id:
		var wave: int = int(tide["wave"])
		_button("Defend %s · Wave %d/5" % [place["name"], wave], func() -> void:
			var enemy: EnemyGenome = TianxuWorld.hunt_enemy(profile.realm, mini(10, wave * 2), wave % 3)
			_encounter = {"kind": "tide", "enemy": enemy, "wave": wave}
			_begin_battle()
		)
	elif not tide.is_empty():
		_line("Beast Tide · %s" % _settlements[tide["settlement"]]["name"])


func _advance_tide() -> void:
	var tide: Dictionary = profile.campaign.get("tide", {})
	if int(tide.get("wave", 0)) < 5:
		tide["wave"] = int(tide.get("wave", 1)) + 1
		return
	_reputation(str(_settlements[profile.map_id]["school"]))
	profile.add_item("maw_treasure", 1)
	profile.campaign["tide"] = {}
	_message += " All five waves repelled."


func _delivery_tasks() -> void:
	var quests: Dictionary = profile.campaign["quests"]
	if profile.map_id == "finger_village2" and quests.has("finger_s5") and int(quests["finger_s5"]) < 3:
		_button("Deliver 3 Qi Orbs", func() -> void:
			profile.add_item("core_orb", -3)
			quests["finger_s5"] = 3
			_render()
		, profile.get_item_count("core_orb") >= 3)
	if quests.has("water_d1") and int(quests["water_d1"]) == 0:
		if profile.map_id == "water_city":
			_button("Collect the Spring Vial", func() -> void:
				quests["water_d1_vial"] = true
				_render()
			, not bool(quests.get("water_d1_vial", false)))
		elif profile.map_id == "water_village3":
			_button("Deliver the Spring Vial", func() -> void:
				quests["water_d1"] = 1
				quests["water_d1_vial"] = false
				_render()
			, bool(quests.get("water_d1_vial", false)))


func _reputation(school: String) -> void:
	var scores: Dictionary = profile.campaign["reputation"]
	scores[school] = mini(5, int(scores.get(school, 0)) + 1)


func _audience() -> void:
	var school: String = _settlements[profile.map_id]["school"]
	var task: String = "audience_" + school
	if not profile.campaign["tasks"].has(task):
		_reputation(school)
		profile.campaign["tasks"][task] = true
	if school == profile.main_school:
		profile.campaign["quests"]["audience_%d" % profile.realm] = true
	_message = "The Pillar Hall receives %s of %s." % [profile.given_name, profile.main_school.capitalize()]
	_render()


func _lotus_meditation() -> void:
	var quests: Dictionary = profile.campaign["quests"]
	if profile.map_id != TianxuQuests.TRIAL_TOWNS["palm_d1"] or quests.get("palm_d1", -1) != 0 \
			or quests.get("lotus_meditation", false):
		return
	quests["lotus_meditation"] = true
	_seclude(TianxuQuests.LOTUS_DAYS)


func _school_duel(kind: String, manual: String = "") -> void:
	var school: String = _settlements[profile.map_id]["school"]
	var enemy: EnemyGenome = EnemyGenome.new()
	enemy.main_school = school
	enemy.display_name = school.capitalize() + " Challenger"
	enemy.realm = profile.realm
	enemy.stage = profile.stage
	enemy.deck = RealmPreview.make_deck(school, profile.realm)
	if not manual.is_empty():
		if not TianxuQuests.trial_ready(profile, manual) or manual.get_slice("_", 0) != school:
			return
		var quests: Dictionary = profile.campaign["quests"]
		var progress: int = int(quests.get(manual, -1))
		if progress < 0 or progress >= int(TianxuQuests.OBJECTIVES[manual][1]):
			return
		enemy.id = "school_trial_" + manual
		enemy.display_name = TianxuQuests.TRIAL_NAMES[manual]
		enemy.asset_id = TianxuCast.instructor_asset(school)
		if manual == "fist_d1":
			enemy.display_name += " · Wave %d/%d" % [int(quests.get("titan_waves", 0)) + 1, TianxuQuests.TITAN_WAVES]
		elif manual == "thunder_d1":
			enemy.display_name += " · Ascent %d/5" % (progress + 1)
	_encounter = {"kind": kind, "enemy": enemy, "school": school, "manual": manual}
	_begin_battle()


func _begin_battle() -> void:
	if _encounter.is_empty() or _screen.visible or _scene_in_flight or not pending_story_scene().is_empty():
		return
	var enemy: EnemyGenome = _encounter["enemy"]
	var encounter_kind: String = str(_encounter["kind"])
	if encounter_kind in ["story_mission", "echo", "final"]:
		var valid: bool = ChapterProgress.attempt_matches(profile, _encounter.get("story_attempt", {}), enemy.id)
		if encounter_kind == "echo":
			valid = valid and _gate_blocker(true).is_empty()
		if encounter_kind == "final":
			valid = valid and ChapterProgress.final_prerequisites(profile) and ChapterProgress.identity_revealed(profile)
		if not valid:
			_cancel_battle_preview()
			return
	_complete_campaign_deck()
	panel_required.emit()
	show()
	_hub.hide()
	var kind: String = _encounter["kind"]
	var location: String = str(_settlements[profile.map_id]["name"])
	var backdrop: String = BattleBackdrops.TRAINING
	if kind == "echo":
		location = StoryWorldBindings.battle_location(profile.realm, true)
		backdrop = BattleBackdrops.CONFRONTATIONS[profile.realm]
	elif kind == "final":
		location = StoryFinalMaps.THRONE_NAME + " · " + str(profile.campaign["path"])
		backdrop = BattleBackdrops.FINAL_GATE
	elif kind == "story_mission":
		location = str(_encounter["location"])
		backdrop = str(_encounter["backdrop"])
	elif _encounter.has("zone"):
		location = "%s · Depth %d" % [TianxuWorld.MAW_NAMES[int(_encounter["zone"])], _encounter["depth"]]
		backdrop = BattleBackdrops.for_maw(int(_encounter["zone"]))
	elif kind == "tide":
		backdrop = "BB10-07"
	elif kind == "manual":
		match _encounter["manual"]:
			"palm_d1":
				location += " · Lotus Pond"
				backdrop = "BB03-06"
			"thunder_d1":
				location += " · Judge Peak"
				backdrop = BattleBackdrops.TRIBULATION
			"fist_d1":
				location += " · Titan Trial"
				backdrop = BattleBackdrops.ARENA
			_:
				location += " · School Hall"
	elif kind == "tournament":
		backdrop = BattleBackdrops.ARENA
	elif kind == "village":
		backdrop = BattleBackdrops.SETTLEMENT
	elif kind == "world_duel":
		backdrop = _encounter.get("backdrop", BattleBackdrops.WILDS)
	_screen.set_location(location)
	var assist_cards: Array[String] = []
	if kind == "final" and profile.campaign["path"] == "Defy" and not bool(_encounter.get("assist_used", false)):
		for school: String in TianxuWorld.GRID:
			if school != profile.main_school:
				for slot: String in ["s1", "s2", "s3", "s4", "s5", "s6"]:
					assist_cards.append(school + "_" + slot)
	_battle.configure_campaign_assist(assist_cards, maxi(1, 7 - int(_encounter.get("round_offset", 0))))
	_battle.start_battle(enemy, "", false, backdrop)


func _resolve_battle(won: bool, state: BattleState, events: Array[BattleEvent]) -> void:
	if _encounter.is_empty():
		return
	var before: int = _days_left()
	var enemy: EnemyGenome = _encounter["enemy"]
	var kind: String = str(_encounter["kind"])
	var story_battle: bool = kind in ["story_mission", "echo", "final"]
	var world_story: bool = story_battle and bool(_encounter.get("from_world", false))
	var token: Dictionary = _encounter.get("story_attempt", {})
	if story_battle and (state != _battle._state or not state.battle_over or won != (state.winner_side == 0)
		or not ChapterProgress.attempt_matches(profile, token, enemy.id)):
		return
	if kind == "final" and won and ChapterProgress.final_choice(profile) == "defy" and int(_encounter.get("phase", 1)) == 1:
		var phase_token: Dictionary = ChapterProgress.advance_final_phase(profile, token)
		if phase_token.is_empty():
			return
		_encounter["phase"] = 2
		_encounter["story_attempt"] = phase_token
		_encounter["assist_used"] = _battle.campaign_assist_used
		_encounter["round_offset"] = state.round_number
		_encounter["enemy"] = TianxuWorld.final_enemy("defy", 2)
		profile.hp = maxi(1, int(state.combatants[0]["hp"]))
		if _checkpoint_story():
			_begin_battle.call_deferred()
		return
	if story_battle and not ChapterProgress.finish_attempt(profile, token, enemy.id, won):
		return
	_cultivation.advance_time_slot()
	_message = ("Victory over " if won else "Defeat against ") + enemy.display_name + "."
	profile.hp = profile.get_max_hp()
	if won and kind not in ["echo", "final"]:
		var k: int = enemy.realm * 3 + enemy.stage + 1
		var gap: float = clampf(1.0 - 0.25 * (profile.realm - enemy.realm), 0.0, 1.25)
		var previous_xp: int = profile.xp
		var stones: int = Config.battle_stones(k)
		_cultivation.grant_xp(roundi(20.0 * pow(1.22, k - 1) * gap))
		profile.stones += stones
		match kind:
			"hunt", "quest_hunt":
				_hunt_rewards(enemy, int(_encounter["zone"]), int(_encounter["depth"]))
				var beast_id: String = str(_encounter.get("beast", ""))
				if not beast_id.is_empty():
					var defeated: Dictionary = profile.campaign.get_or_add("beast_defeated_day", {})
					defeated[beast_id] = int(_encounter["start_day"])
			"village", "tournament":
				var school: String = _encounter["school"]
				var task_id: String = profile.map_id if kind == "village" else "tournament_" + school
				if not profile.campaign["tasks"].has(task_id):
					profile.campaign["tasks"][task_id] = true
					_reputation(school)
			"world_duel":
				var rematches: Dictionary = profile.campaign.get_or_add("duelist_rematches", {})
				rematches[str(_encounter["npc"])] = profile.total_days + 7
				_message += " Gained %d XP and %d Spirit Stones." % [profile.xp - previous_xp, stones]
			"visitor": _visitor_reward(str(_encounter["school"]))
			"tide": _advance_tide()
		_record_card_quests(state, events)
	elif not won and kind == "manual":
		if _encounter["manual"] == "fist_d1":
			profile.campaign["quests"]["titan_waves"] = 0
			_message += " Restart the Titan Trial at wave one."
		elif _encounter["manual"] == "thunder_d1":
			profile.campaign["quests"]["thunder_d1"] = 0
			_message += " Restart the climb at the foot of Judge Peak."
	elif not won and kind == "echo":
		profile.tribulation_cooldown_until_day = profile.total_days + 1
		_message += " Gate materials kept. Retry after one day."
	if not won and kind in ["world_duel", "hunt"] and profile.campaign.get("walk_map", "") != profile.map_id:
		settlement_reached.emit(profile.map_id)
		if kind == "world_duel":
			_message += " You recovered at %s." % _settlements[profile.map_id]["name"]
	if kind == "tide" and not won:
		profile.campaign.get("tide", {})["wave"] = 1
	_encounter.clear()
	_hub.show()
	if kind == "final" and not won and _days_left() == 0:
		_end_story("breach", str(ChapterStory.ending("breach")["text"]))
		return
	if won and kind in ["echo", "final"] and not world_story and (kind == "final" or _days_left() > 0):
		_request_story_resolution()
		return
	if story_battle and _days_left() > 0:
		_checkpoint_story()
	if kind == "world_duel" or world_story:
		hide()
	_after_action(before)
	# The deadline may open a required panel or begin the final quest.
	if (kind == "world_duel" or world_story) and not visible:
		world_encounter_finished.emit(_message)


func _hunt_rewards(enemy: EnemyGenome, zone: int, depth: int) -> void:
	var clears: Dictionary = profile.campaign["clears"]
	var key: String = "%d:%d" % [zone, depth]
	# Boss Duels uses the last floor's clear count to unlock a rematch.
	if depth < 10 or enemy.is_boss:
		clears[key] = int(clears.get(key, 0)) + 1
	var victories: int = int(profile.campaign.get("hunt_wins", 0))
	profile.campaign["hunt_wins"] = victories + 1
	if depth >= 4 or _encounter["kind"] == "quest_hunt":
		profile.add_item("maw_treasure", 1)
		profile.add_item("qi_" + str(RealmPreview.QI_TYPES[victories % 6]).to_lower(), 1)
		if zone >= 2:
			profile.add_item("core_orb", 1)
		if zone == 4:
			profile.add_item("soul_aura", 1)
		if zone == 5 and enemy.is_boss:
			profile.add_item("spirit_trial", 1)
		if zone == 6:
			profile.add_item("dao_fragment", 1)
	if enemy.is_boss:
		profile.add_item("depth_lord_core", 1)
	var eligible: Array[String] = []
	var cards: Dictionary = CardDatabase.get_all_cards()
	for id: String in enemy.deck:
		var card: CardDef = cards.get(id)
		if card != null and id not in eligible and card.required_realm <= profile.realm + 1 and (
			enemy.is_boss or _rng.randf() < Config.LOOT_CHANCE
		):
			eligible.append(id)
	if not eligible.is_empty():
		profile.learn_copy(eligible[_rng.randi_range(0, eligible.size() - 1)])


func main_objective() -> String:
	if not str(profile.campaign.get("result", "")).is_empty():
		return ChapterProgress.ending_title(str(profile.campaign["result"]))
	var chapter: Dictionary = ChapterStory.chapter(profile.realm)
	var count: int = ChapterProgress.completed_quests(profile)
	var heading: String = "Chapter %d · %s" % [profile.realm + 1, chapter["title"]]
	if count >= 5:
		return heading + "\n" + _story_instruction()
	var quest: Dictionary = chapter["quests"][count]
	return heading + "\n" + str(quest["title"]) + "\n" + _story_instruction()


func navigation_target() -> Dictionary:
	if not bool(profile.campaign.get("prologue_done", false)) or not pending_story_scene().is_empty():
		return {}
	if ChapterProgress.completed_quests(profile) == 3 and profile.realm < 8:
		var preparation: Dictionary = _gate_status(true)
		if not preparation.is_empty():
			return preparation.get("target", {})
	return StoryQuestTargets.current(profile)


func _story_instruction() -> String:
	var count: int = ChapterProgress.completed_quests(profile)
	if not pending_story_scene().is_empty():
		return "Continue the pending scene."
	if count >= 5:
		return "Complete realm ascent in the quest log." if profile.realm < 8 else "Complete the final oath in the quest log."
	if count == 3 and profile.realm < 8:
		var preparation: String = _gate_blocker(true)
		if not preparation.is_empty():
			return preparation
	var destination: String = StoryWorldBindings.destination(profile)
	if not destination.is_empty():
		return destination
	return str(ChapterStory.chapter(profile.realm)["quests"][count]["objective"])


func side_objectives() -> Array[String]:
	var entries: Array[String] = []
	var deliveries: Dictionary = profile.campaign.get("village_dispatches", {})
	for origin: String in deliveries:
		if deliveries[origin] == "active":
			var place: Dictionary = _settlements[origin]
			var destination: Dictionary = _settlements[str(place["school"]) + "_city"]
			entries.append("Dispatch from %s\nTalk to the Notice Board in %s." % [place["name"], destination["name"]])
	var quests: Dictionary = profile.campaign["quests"]
	for id: String in TianxuQuests.OBJECTIVES:
		if quests.has(id) and not _card_unlocked(id):
			var card: CardDef = CardDatabase.get_card(id)
			var target: int = int(TianxuQuests.OBJECTIVES[id][1])
			var progress: int = int(quests[id])
			var objective: String = "%d/%d · %s" % [progress, target, TianxuQuests.OBJECTIVES[id][0]]
			if progress >= target and id in TianxuQuests.DELIVERY_TOWNS:
				objective = "Deliver to the School Hall in %s." % _settlements[TianxuQuests.DELIVERY_TOWNS[id]]["name"]
			elif progress >= target:
				var school := id.get_slice("_", 0)
				objective = "Claim at a %s School Hall, including the one in %s." % [school.capitalize(), TianxuWorld.DOMINIONS[school][1]]
			elif id == "fist_d1":
				objective = "%d/%d waves · %s" % [int(quests.get("titan_waves", 0)), TianxuQuests.TITAN_WAVES, TianxuQuests.OBJECTIVES[id][0]]
			elif id == "palm_d1" and quests.get("lotus_meditation", false):
				objective = "Meditation complete. Challenge the Lotus Guardian through the Lotusrise School Hall."
			entries.append("%s\n%s" % [card.display_name, objective])
	return entries


func offer_village_dispatch() -> String:
	var deliveries: Dictionary = profile.campaign.get_or_add("village_dispatches", {})
	var origin: String = profile.map_id
	if deliveries.get(origin) == "complete":
		return "The city received our dispatch. Thank you."
	var destination: Dictionary = _settlements[str(_settlements[origin]["school"]) + "_city"]
	var prefix: String = "Side quest accepted. " if not deliveries.has(origin) else ""
	deliveries[origin] = "active"
	return prefix + "Take our dispatch to the Notice Board in %s." % destination["name"]


func deliver_village_dispatches() -> int:
	var deliveries: Dictionary = profile.campaign.get("village_dispatches", {})
	var delivered: int = 0
	for origin: String in deliveries:
		if deliveries[origin] == "active" and str(_settlements[origin]["school"]) + "_city" == profile.map_id:
			deliveries[origin] = "complete"
			delivered += 1
	profile.stones += delivered * Config.VILLAGE_DISPATCH_REWARD
	return delivered


func _quests(place: Dictionary) -> void:
	if bool(profile.campaign.get("sovereign", false)):
		_line("Sovereign Mode · Free roam and hunts")
		return
	_quest_overview()
	if not pending_story_scene().is_empty():
		_button("Continue the story", resume_story_scene)
		return
	var count: int = ChapterProgress.completed_quests(profile)
	if count < 5:
		if count == 3:
			if profile.realm < 8:
				_realm_chain(place)
			elif _at_throne() or _days_left() == 0:
				_final_quest_panel(_at_throne())
		return
	if profile.realm < 8:
		_button("Complete realm ascent", _win_echo)
	else:
		_button("Complete the final oath", _win_final)


func _quest_overview() -> void:
	var chapter: Dictionary = ChapterStory.chapter(profile.realm)
	var completed: int = ChapterProgress.completed_quests(profile)
	var titles: Array = chapter["quests"]
	var title: String = str(titles[completed]["title"]) if completed < titles.size() else str(chapter["title"])
	var active: VBoxContainer = _content_panel(_list, title)
	_line(_story_instruction(), active)
	if not navigation_target().is_empty():
		StoryUi.caption(active, "◆  Follow the gold marker while walking.").add_theme_color_override("font_color", StoryUi.GOLD)
	var progress: VBoxContainer = _content_panel(_list, "Chapter %d · %s" % [profile.realm + 1, chapter["title"]])
	_add_gate_objectives(progress, profile.realm)


func _add_gate_objectives(parent: VBoxContainer, realm: int) -> void:
	var completed: int = ChapterProgress.completed_quests(profile, realm)
	var quests: Array = ChapterStory.chapter(realm)["quests"]
	for index: int in range(quests.size()):
		var status: String = "✓" if index < completed else ("◆" if index == completed else "◇")
		var title: Label = StoryUi.caption(parent, "%s    %s" % [status, quests[index]["title"]])
		var ink: Color = StoryUi.JADE if index < completed else (StoryUi.GOLD if index == completed else StoryUi.MUTED)
		title.add_theme_color_override("font_color", ink)


func _realm_chain(place: Dictionary) -> void:
	var realm: int = profile.realm
	var objectives: VBoxContainer = _content_panel(_list, "%s · Realm preparation" % _realms[realm].display_name)
	StoryUi.caption(objectives, "Defeat %s, then return to the witnesses to ascend to %s." % [ChapterStory.boss_name(realm), _realms[realm + 1].display_name])
	if profile.stage < 2 or not profile.bottleneck:
		return
	var quest_flags: Dictionary = profile.campaign["quests"]
	if _path_options().is_empty():
		profile.next_gate_choice = ""
	if realm in [1, 2, 3, 4, 5]:
		var depth: int = 10 if realm == 4 else 4
		if realm != 4 or profile.get_item_count("spirit_trial") < 3:
			var zone: int = mini(realm + 1, 6)
			_button("Material expedition · " + TianxuWorld.MAW_NAMES[zone], func() -> void: _hunt(zone, depth, "quest_hunt"))
	match realm:
		0: _line("Buy a Foundation Pill from a city alchemist. Depth 4 or deeper in the Hollow Maw yields treasures and Qi Essences.")
		1: _line("Gather four Maw Treasures on the material expedition, then have a city alchemist brew the Condensation Elixir.")
		3: _line("The Drowned Sky Lake expedition yields a Soul Aura. Buy a Soul Elixir from a city alchemist.")
		4: _line("Win three Depth 10 trials on Fangspine Ridge to earn the Spirit Trials.")
	if realm == 5 and not bool(quest_flags.get("scribe", false)):
		_line("Bring three Dao Fragments to the Authentication Desk in the Whisper Archive.")
	if realm == 6 and profile.get_item_count("void_relic") < 1:
		_line("Collect the Void anchor from your home capital’s Relief Council.")
	for option: String in _path_options():
		var chosen: bool = profile.next_gate_choice == option
		_button(("%s (selected)" if chosen else "%s") % option, func() -> void:
			profile.next_gate_choice = option
			_render()
		, _has_items(_choice_items(option)))
		var cost: String = _missing_gate_items(_choice_items(option))
		if not cost.is_empty():
			_line("Still needed for %s · %s" % [option, cost])
	if not _gate_blocker(false).is_empty():
		return
	var prepared: String = "seclusion_%d" % realm
	if not bool(quest_flags.get(prepared, false)):
		var duration: int = 7 if realm == 0 else 30
		_button("Prepare for the realm boss · Seclude %d days" % duration, func() -> void:
			_seclude(duration)
			if str(profile.campaign["result"]).is_empty():
				quest_flags[prepared] = true
				_checkpoint_story()
				_render()
		, bool(place["city"]) and place["school"] == profile.main_school)
	elif not StoryWorldBindings.integrated(realm):
		_button("Challenge · " + ChapterStory.boss_name(realm), _offer_breakthrough)


func _path_options() -> Array[String]:
	if profile.realm == 2:
		return ["5th Grade", "4th Grade", "3rd Grade", "2nd Grade", "1st Grade"]
	if profile.realm == 3:
		return ["Mortal Soul", "Earth Soul", "Heaven Soul"]
	return RealmPreview.path_options(profile)


func _choice_items(choice: String) -> Dictionary:
	var required: Dictionary = {}
	if profile.realm == 2:
		var grade: int = _path_options().find(choice)
		if grade >= 0:
			required["maw_treasure"] = grade + 2
			required["core_orb"] = [0, 2, 3, 4, 6][grade]
	elif profile.realm == 0 or profile.realm == 3:
		if choice in ["Heavenly", "Heaven Soul"]:
			required["maw_treasure"] = 3
			for element: String in RealmPreview.QI_TYPES:
				required["qi_" + element.to_lower()] = 1
		elif choice in ["Earthly", "Earth Soul"]:
			for element: String in RealmPreview.QI_TYPES:
				var id: String = "qi_" + element.to_lower()
				if profile.get_item_count(id) > 0:
					required[id] = 1
					if required.size() == 3:
						break
			if required.size() < 3:
				required["additional_qi_essence_types"] = 3 - required.size()
	return required


func _gate_items() -> Dictionary:
	var required: Dictionary = _choice_items(profile.next_gate_choice)
	match profile.realm:
		0: required["foundation_pill"] = 1
		1:
			required["maw_treasure"] = 4
			required["condensation_elixir"] = 1
		3:
			required["soul_aura"] = 1
			required["soul_elixir"] = 1
		4: required["spirit_trial"] = 3
		5: required["dao_fragment"] = 3
		6: required["void_relic"] = 1
	return required


func _has_items(required: Dictionary) -> bool:
	for id: String in required:
		if profile.get_item_count(id) < int(required[id]):
			return false
	return true


static func _item_name(id: String) -> String:
	match id:
		"core_orb": return "Qi Orb"
		"void_relic": return "Void Anchor"
		"spirit_trial": return "Spirit Trial Token"
		"additional_qi_essence_types": return "additional Qi Essence types"
	if id.begins_with("qi_"):
		return id.trim_prefix("qi_").capitalize() + " Qi Essence"
	return id.capitalize()


func _missing_gate_items(required: Dictionary) -> String:
	var missing: PackedStringArray = []
	for id: String in required:
		var count: int = int(required[id]) - profile.get_item_count(id)
		if count > 0:
			missing.append("%d %s" % [count, _item_name(id)])
	return ", ".join(missing)


func _gate_blocker(require_prepared: bool) -> String:
	return _gate_status(require_prepared).get("message", "")


func _gate_status(require_prepared: bool) -> Dictionary:
	if profile.realm < 0 or profile.realm >= Config.REALM_COUNT - 1:
		return {"message": "This realm has no further realm ascent."}
	if not str(profile.campaign.get("result", "")).is_empty() or _days_left() == 0:
		return {"message": "The Twelvefold Seal can no longer support this ascent."}
	if ChapterProgress.completed_quests(profile) < 3:
		return {"message": "Complete this chapter's briefing, field mission, and testimony first."}
	var capital: String = StoryWorldBindings.home(profile)
	var altar: Dictionary = StoryQuestTargets.room(capital, "Breakthrough Altar")
	if profile.stage < 2 or not profile.bottleneck:
		return {"message": "Reach Late stage at the Meditation Hall, then fill the Late-stage XP bar.",
			"target": StoryQuestTargets.room(capital, "Meditation Hall")}
	if profile.total_days < profile.tribulation_cooldown_until_day:
		return {"message": "Recover until day %d." % profile.tribulation_cooldown_until_day}
	var options: Array[String] = _path_options()
	var quests: Dictionary = profile.campaign["quests"]
	if profile.realm in [2, 3] and not bool(quests.get("audience_%d" % profile.realm, false)):
		return {"message": "Choose Request an Audience at your home Pillar Hall.", "target": StoryQuestTargets.room(capital, "Pillar Hall")}
	if profile.realm == 5 and not bool(quests.get("scribe", false)):
		if profile.get_item_count("dao_fragment") < 3:
			return {"message": "Use Material expedition in Quests for 3 Dao Fragments. Take them to the Whisper Archive’s Authentication Desk.", "target": altar}
		return {"message": "Use the Authentication Desk in the Whisper Archive to verify the recovered index.",
			"target": StoryQuestTargets.site(StoryRegionalMaps.SITES[5]["id"], "Authentication Desk", {"action": "story_authenticate"})}
	if profile.realm == 6 and profile.get_item_count("void_relic") < 1:
		return {"message": "Collect the Void anchor at the Void Anchor Station in your home capital’s Relief Council.",
			"target": StoryQuestTargets.site(StoryRegionalMaps.SITES[6]["id"], "Void Anchor Station", {"action": "story_void_anchor"})}
	var missing: String = _missing_gate_items(_gate_items())
	if not missing.is_empty():
		var supply_stop: Dictionary = altar
		if (profile.realm == 0 and profile.get_item_count("foundation_pill") == 0) or \
			(profile.realm == 1 and profile.get_item_count("maw_treasure") >= 4) or \
			(profile.realm == 3 and profile.get_item_count("soul_aura") > 0 and profile.get_item_count("soul_elixir") == 0):
			supply_stop = StoryQuestTargets.room(capital, "Alchemist")
		return {"message": "Gather %s for the breakthrough. See Quests for preparation." % missing, "target": supply_stop}
	if not options.is_empty() and profile.next_gate_choice not in options:
		return {"message": "Choose a breakthrough path in Quests at a settlement.", "target": altar}
	if options.is_empty() and not profile.next_gate_choice.is_empty():
		return {"message": "Open Quests at a settlement to clear the old breakthrough path.", "target": altar}
	if require_prepared and not bool(quests.get("seclusion_%d" % profile.realm, false)):
		return {"message": "At your home Breakthrough Altar, select the %d-day realm preparation seclusion." % (7 if profile.realm == 0 else 30), "target": altar}
	return {}


func _offer_breakthrough() -> void:
	if not _gate_blocker(true).is_empty() or ChapterProgress.completed_quests(profile) != 3:
		return
	_breakthrough_prompt.dialog_text = "The chapter's evidence is ready. Challenge %s? Realm ascent follows only after victory and the chapter's resolution." % ChapterStory.boss_name(profile.realm)
	_breakthrough_prompt.popup_centered(Vector2i(850, 0))


func _prepare_echo(from_world: bool = false) -> void:
	if not _gate_blocker(true).is_empty() or not _encounter.is_empty() or ChapterProgress.completed_quests(profile) != 3:
		return
	var scene_id: String = ChapterProgress.chapter_id(profile.realm) + "_challenge"
	if not ChapterProgress.scene_seen(profile, scene_id):
		_request_story_scene(scene_id, "challenge", from_world)
		return
	var enemy: EnemyGenome = TianxuWorld.echo(profile)
	var token: Dictionary = ChapterProgress.begin_attempt(profile, "echo", enemy.id)
	if token.is_empty():
		return
	_encounter = {"kind": "echo", "enemy": enemy, "story_attempt": token, "from_world": from_world}
	if not _checkpoint_story():
		_encounter.clear()
		ChapterProgress.clear_interrupted_attempt(profile)
		return
	if from_world:
		_begin_battle()
		return
	var map: MapDef = TianxuWorld.ascension_map(profile.realm)
	_arena_intro.title = StoryWorldBindings.battle_location(profile.realm, true)
	_intro_text.text = "%s awaits. This duel will decide the chapter's final dispute." % enemy.display_name
	_render_ascension_map(map)
	_arena_intro.popup_centered(Vector2i(850, 0))


func _render_ascension_map(map: MapDef) -> void:
	for child: Node in _arena_tiles.get_children():
		_arena_tiles.remove_child(child)
		child.queue_free()
	_arena_tiles.columns = map.get_width()
	for y: int in range(map.get_height()):
		for x: int in range(map.get_width()):
			var tile: ColorRect = ColorRect.new()
			tile.custom_minimum_size = Vector2(34, 30)
			var tile_code: String = map.get_tile_char(Vector2i(x, y))
			match tile_code:
				"#": tile.color = Color("#494955")
				"~": tile.color = Color("#345269")
				"B": tile.color = Color("#8e754f")
				_: tile.color = Color("#323842")
			_arena_tiles.add_child(tile)


func _win_echo() -> bool:
	if not ChapterProgress.can_ascend(profile) or not _gate_blocker(true).is_empty():
		return false
	var source: int = profile.realm
	var required: Dictionary = _gate_items()
	var choice: String = profile.next_gate_choice
	var paths: Array[String] = _path_options()
	if not ChapterProgress.mark_ascended(profile):
		return false
	for id: String in required:
		profile.add_item(id, -int(required[id]))
	var next: int = source + 1
	if not choice.is_empty():
		profile.realm_choices[str(next)] = choice
		if next in [1, 4]:
			profile.path_bonus += [0.03, 0.06, 0.10][paths.find(choice)]
		if next == 3:
			profile.core_qi_bonus = paths.find(choice)
	profile.next_gate_choice = ""
	profile.campaign["story_flags"]["echo_%d" % next] = true
	profile.realm = next
	profile.stage = 0
	profile.xp = 0
	profile.bottleneck = false
	profile.breakthrough_fail_count = 0
	profile.hp = profile.get_max_hp()
	_complete_campaign_deck()
	_section = "Quests"
	_message = "Chapter %d resolved. You have reached %s Early." % [source + 1, _realms[next].display_name]
	_checkpoint_story()
	_render()
	return true


func _complete_campaign_deck() -> void:
	var needed: int = Config.deck_size(profile.realm)
	if profile.deck.size() >= needed:
		return
	var training_deck: Array[String] = RealmPreview.make_deck(profile.main_school, mini(profile.realm, 3))
	var candidate: Array[String] = profile.deck.duplicate()
	for id: String in training_deck + profile.collection.keys():
		if candidate.size() == needed:
			break
		if not _card_unlocked(id):
			continue
		var copies: int = mini(int(profile.collection.get(id, 0)), Config.MAX_COPIES_PER_CARD)
		while candidate.size() < needed and candidate.count(id) < copies:
			candidate.append(id)
	# This pair is the school's reserve at the first 12-card realm.
	if profile.realm >= 3:
		for slot: String in ["s1", "s2"]:
			var id: String = profile.main_school + "_" + slot
			if candidate.size() < needed and id not in candidate:
				candidate.append(id)
	var cards: Dictionary = CardDatabase.get_all_cards()
	if not DeckRules.validate(candidate, profile.realm, cards)["ok"]:
		candidate = training_deck
	for id: String in candidate:
		var owned: int = int(profile.collection.get(id, 0))
		if owned < candidate.count(id):
			profile.collection[id] = candidate.count(id)
		if not _card_unlocked(id):
			profile.campaign["unlock_cards"][id] = true
	profile.deck.assign(candidate)


func _at_throne() -> bool:
	return profile.campaign.get("walk_map", "") == StoryFinalMaps.THRONE and StoryFinalMaps.can_enter(profile, StoryFinalMaps.THRONE)


func _start_final(from_world: bool = false) -> void:
	if from_world and not _at_throne():
		return
	if not ChapterProgress.final_prerequisites(profile) or not str(profile.campaign["result"]).is_empty() or not _encounter.is_empty():
		return
	if not pending_story_scene().is_empty():
		resume_story_scene()
		return
	if ChapterProgress.completed_quests(profile) == 4:
		if not from_world:
			_request_story_resolution()
		return
	if ChapterProgress.completed_quests(profile) != 3:
		return
	if not ChapterProgress.identity_revealed(profile):
		_request_story_scene("c09_revelation", "revelation", from_world)
		return
	if not bool(ChapterProgress.chapter_state(profile).get("choice_scene_done", false)):
		_request_story_scene("c09_choice", "choice", from_world)
		return
	var path: String = ChapterProgress.final_choice(profile)
	if path.is_empty():
		_section = "Quests"
		_render()
		return
	var enemy: EnemyGenome = TianxuWorld.final_enemy(path)
	var token: Dictionary = ChapterProgress.begin_attempt(profile, "final", enemy.id)
	if token.is_empty():
		return
	_encounter = {"kind": "final", "enemy": enemy, "phase": 1, "story_attempt": token, "from_world": from_world}
	if not _checkpoint_story():
		_encounter.clear()
		ChapterProgress.clear_interrupted_attempt(profile)
		return
	_begin_battle()


func _win_final() -> bool:
	if profile.realm != 8 or not ChapterProgress.chapter_completed(profile, 8) or not ChapterProgress.identity_revealed(profile):
		return false
	var result: String = ChapterProgress.final_choice(profile)
	if result.is_empty() or not str(profile.campaign["result"]).is_empty():
		return false
	if result == "defy":
		profile.campaign["sovereign"] = true
		profile.stage = 0
		profile.hp = profile.get_max_hp()
	_end_story(result, str(ChapterStory.ending(result)["text"]))
	_checkpoint_story()
	return true


func _end_story(result: String, narrative: String) -> void:
	var id: String = ChapterProgress.ending_id(result)
	if id.is_empty() or not str(profile.campaign.get("result", "")).is_empty():
		return
	if id in ChapterProgress.FINAL_PATHS:
		if not ChapterProgress.chapter_completed(profile, 8) or not ChapterProgress.identity_revealed(profile):
			return
		SaveService.record_boss_unlock(id)
	profile.ending = id
	profile.campaign["result"] = id
	profile.campaign["ending_text"] = narrative
	ChapterProgress.state(profile)["pending_scene"] = {}
	ChapterProgress.clear_interrupted_attempt(profile)
	_scene_in_flight = false
	_section = "Settlement"
	panel_required.emit()
	show()
	_message = ChapterProgress.ending_title(id) + "\n" + narrative
	_render()


func _card_unlocked(id: String) -> bool:
	if id == "universal_qi_shield":
		return true
	var card: CardDef = CardDatabase.get_card(id)
	if card == null or card.required_realm > profile.realm + 1:
		return false
	if card.required_realm == 1:
		return card.school_id == profile.main_school or bool(profile.campaign["unlock_cards"].get("visitor_" + card.school_id, false))
	return bool(profile.campaign["unlock_cards"].get(id, false))


func _deck() -> void:
	var layout := HBoxContainer.new()
	layout.add_theme_constant_override("separation", 20)
	_list.add_child(layout)
	var equipped: VBoxContainer = _content_panel(layout, "Equipped · %d/%d" % [profile.deck.size(), Config.deck_size(profile.realm)])
	var collection: VBoxContainer = _content_panel(layout, "Collection")
	if profile.deck.is_empty():
		StoryUi.caption(equipped, "Equip cards from your collection.")
	for index: int in range(profile.deck.size()):
		var id: String = profile.deck[index]
		var card: CardDef = CardDatabase.get_card(id)
		if card != null:
			var row: HBoxContainer = _deck_row(equipped, card, "%d Qi" % card.qi_cost)
			var remove: Button = _button("Remove", func() -> void:
				profile.deck.remove_at(index)
				_render()
			, true, row)
			remove.size_flags_horizontal = Control.SIZE_SHRINK_END
			remove.theme_type_variation = &"TianxuQuiet"
	for id: String in profile.collection:
		var card: CardDef = CardDatabase.get_card(id)
		if card == null:
			continue
		var owned: int = int(profile.collection[id])
		var unlocked: bool = _card_unlocked(id)
		var detail: String = "×%d · %d Qi" % [owned, card.qi_cost] if unlocked else "×%d · Locked" % owned
		var row: HBoxContainer = _deck_row(collection, card, detail)
		if not unlocked:
			continue
		var equip: Button = _button("Equip", func() -> void:
			if card.school_id != "universal" and card.school_id not in profile.schools:
				var limit: int = 3 if profile.realm >= 5 else (2 if profile.realm >= 1 else 1)
				if profile.schools.size() >= limit:
					_message = "All school slots are filled."
					_render()
					return
				profile.schools.append(card.school_id)
			profile.deck.append(id)
			_render()
		, profile.deck.size() < Config.deck_size(profile.realm) and profile.deck.count(id) < mini(owned, Config.MAX_COPIES_PER_CARD), row)
		equip.size_flags_horizontal = Control.SIZE_SHRINK_END
		var level: int = int(profile.upgrades.get(id, 0))
		var cost: int = (level + 1) * Config.UPGRADE_STONE_PER_LEVEL
		if owned >= Config.MAX_OWNED_COPIES and level < Config.MAX_UPGRADE_LEVEL:
			var upgrade: Button = _button("Upgrade · %d" % cost, func() -> void:
				profile.upgrade_card(id)
				_render()
			, profile.stones >= cost, row)
			upgrade.size_flags_horizontal = Control.SIZE_SHRINK_END
			upgrade.tooltip_text = "%d Spirit Stones" % cost


func _content_panel(parent: Container, title: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	StoryUi.framed(panel, 16, StoryUi.BRASS.darkened(0.20))
	parent.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	panel.add_child(content)
	StoryUi.heading(content, title, 29)
	content.add_child(HSeparator.new())
	return content


func _deck_row(parent: VBoxContainer, card: CardDef, detail: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.tooltip_text = card.effect_text
	parent.add_child(row)
	var icon: TextureRect = StoryUi.artwork(row, AssetRegistry.get_card_texture(card))
	icon.custom_minimum_size = Vector2(58, 52)
	var labels := VBoxContainer.new()
	labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	labels.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(labels)
	StoryUi.heading(labels, card.display_name, 25)
	StoryUi.caption(labels, detail)
	return row


func _visitor_reward(school: String) -> void:
	profile.campaign["unlock_cards"]["visitor_" + school] = true
	for slot: String in ["a1", "a2", "a3", "m"]:
		var id: String = school + "_" + slot
		profile.collection[id] = maxi(2, int(profile.collection.get(id, 0)))
	_message = "Visitor Trial complete. %s starter cards unlocked." % school.capitalize()


func _instructor(school: String) -> void:
	var instructor := TianxuCast.instructor_name(school)
	if school == profile.main_school or not _settlements[profile.map_id]["city"]:
		_line("School Registrar · Techniques taught by " + instructor)
	else:
		_line("Instructor · " + instructor)
	var reputation: int = int(profile.campaign["reputation"].get(school, 0))
	if school != profile.main_school and not bool(profile.campaign["unlock_cards"].get("visitor_" + school, false)):
		_button("Visitor Trial · Requires Realm 2 and Reputation 1", func() -> void: _school_duel("visitor"), profile.realm >= 1 and reputation >= 1)
	for id: String in TianxuQuests.OBJECTIVES:
		if not id.begins_with(school + "_"):
			continue
		var card: CardDef = CardDatabase.get_card(id)
		var data: Array = TianxuQuests.OBJECTIVES[id]
		var required_rep: int = TianxuQuests.reputation(card.slot_code)
		var progress: int = int(profile.campaign["quests"].get(id, -1))
		_line(card.display_name + " · " + str(data[0]))
		if _card_unlocked(id):
			_line("Unlocked")
		elif profile.realm + 1 < card.required_realm or (school != profile.main_school and reputation < required_rep):
			_line("Requires Realm %d%s" % [card.required_realm, "" if school == profile.main_school else " and Reputation %d" % required_rep])
		elif progress < 0:
			_button("Accept " + card.display_name, func() -> void: profile.campaign["quests"][id] = 0; _render())
		elif progress >= int(data[1]):
			if id in TianxuQuests.DELIVERY_TOWNS and profile.map_id != TianxuQuests.DELIVERY_TOWNS[id]:
				_line("Deliver to the School Hall in %s." % _settlements[TianxuQuests.DELIVERY_TOWNS[id]]["name"])
				continue
			_button("Claim " + card.display_name, func() -> void:
				profile.campaign["unlock_cards"][id] = true
				profile.collection[id] = maxi(1, int(profile.collection.get(id, 0)))
				_render()
			)
		else:
			if id == "fist_d1":
				_line("Waves cleared %d/%d" % [int(profile.campaign["quests"].get("titan_waves", 0)), TianxuQuests.TITAN_WAVES])
			else:
				_line("Progress %d/%d" % [progress, int(data[1])])
			if str(data[2]) == "duel":
				if id in TianxuQuests.TRIAL_TOWNS and profile.map_id != TianxuQuests.TRIAL_TOWNS[id]:
					_line("Visit the School Hall in %s for this trial." % _settlements[TianxuQuests.TRIAL_TOWNS[id]]["name"])
					continue
				if id == "palm_d1" and not TianxuQuests.trial_ready(profile, id):
					_button("Lotus Pond · Meditate for %d days" % TianxuQuests.LOTUS_DAYS, _lotus_meditation)
					continue
				_button("Challenge " + str(TianxuQuests.TRIAL_NAMES[id]), _school_duel.bind("manual", id))


func _record_card_quests(state: BattleState, events: Array[BattleEvent]) -> void:
	var quests: Dictionary = profile.campaign["quests"]
	for id: String in TianxuQuests.OBJECTIVES:
		if quests.has(id) and int(quests[id]) < int(TianxuQuests.OBJECTIVES[id][1]) and not bool(profile.campaign["unlock_cards"].get(id, false)):
			var gain: int = TianxuQuests.progress(id, profile, state, events, _encounter)
			if id == "thunder_d1" and _encounter.get("manual") == id and gain == 0:
				quests[id] = 0
				_message += " Healing broke the Judge Peak streak."
			quests[id] = mini(int(TianxuQuests.OBJECTIVES[id][1]), int(quests[id]) + gain)
