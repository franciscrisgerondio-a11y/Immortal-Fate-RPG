class_name TianxuCampaign
extends Control

signal closed()
signal reload_requested()
signal walk_requested()
signal maw_requested(zone: int, depth: int)
signal settlement_reached(id: String)
signal panel_required()
signal world_duel_finished(summary: String)

var profile: PlayerProfile
var world: TianxuMaps
var world_position: Vector2i
var _cultivation: CultivationController
var _battle: BattleController
var _screen: BattleScreen
var _settlements: Dictionary = TianxuWorld.settlements()
var _realms: Array[RealmDef] = WorldCatalog.build_realms()
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _hub: MarginContainer
var _header: Label
var _save_button: Button
var _news: Label
var _list: VBoxContainer
var _section: String = "Settlement"
var _at_settlement: bool = true
var _at_rift_gate: bool = false
var _at_lantern: bool = false
var _message: String = ""
var _travel_school: String
var _zone: int = 0
var _encounter: Dictionary = {}
var _arena_intro: AcceptDialog
var _intro_text: Label
var _arena_tiles: GridContainer
var _breakthrough_prompt: ConfirmationDialog


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rng.seed = Config.DEFAULT_GAME_SEED + profile.total_days
	var background: ColorRect = ColorRect.new()
	background.color = Color(0.10, 0.12, 0.16)
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
	_arena_intro.close_requested.connect(func() -> void: _encounter.clear())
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

	if not bool(profile.campaign.get("prologue_done", false)):
		var beats: Array[String] = TianxuWorld.prologue(profile)
		_message = "\n\n".join(beats)
		profile.campaign["prologue_done"] = true
		profile.campaign["harvest_start"] = profile.total_days
		profile.campaign["story_flags"] = {"prologue_done": true}
	if _days_left() == 0:
		_after_action(0)
	else:
		_render()


static func begin_profile(player: PlayerProfile, school: String, preset: String, name_text: String, appearance_id: int) -> void:
	player.create_default()
	player.given_name = name_text.strip_edges().left(24)
	if player.given_name.is_empty():
		player.given_name = "Lantern"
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


func _build_hub() -> void:
	_hub = MarginContainer.new()
	_hub.theme = StoryUi.menu_theme()
	for side: String in ["top", "bottom", "left", "right"]:
		_hub.add_theme_constant_override("margin_" + side, 28)
	add_child(_hub)
	_hub.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layout: VBoxContainer = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	_hub.add_child(layout)
	var banner: HBoxContainer = HBoxContainer.new()
	layout.add_child(banner)
	banner.add_theme_constant_override("separation", 18)
	var portrait: TextureRect = TextureRect.new()
	portrait.texture = AssetRegistry.sprite_preview(AssetRegistry.hero_sprite(profile.appearance))
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(108, 108)
	banner.add_child(portrait)
	_header = Label.new()
	_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	banner.add_child(_header)
	var nav: HBoxContainer = HBoxContainer.new()
	layout.add_child(nav)
	nav.add_theme_constant_override("separation", 10)
	for caption: String in ["Settlement", "Travel", "Rift Gate", "Quests", "Side Quests", "Deck", "Bag", "Journal"]:
		_button(caption, func() -> void: _section = caption; _render(), true, nav)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	_list.add_theme_constant_override("separation", 9)
	_news = Label.new()
	_news.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_news.max_lines_visible = 2
	_news.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	layout.add_child(_news)
	var footer: HBoxContainer = HBoxContainer.new()
	layout.add_child(footer)
	footer.add_theme_constant_override("separation", 12)
	_save_button = Button.new()
	_save_button.text = "Save Story"
	_save_button.pressed.connect(_save)
	footer.add_child(_save_button)
	_button("Back to Walk", func() -> void: walk_requested.emit(), true, footer)
	_button("Title Screen", func() -> void: closed.emit(), true, footer)


func present(section: String, at_settlement: bool, maw_zone: int = -1) -> void:
	_at_settlement = at_settlement
	_at_rift_gate = section == "Rift Gate"
	_at_lantern = section == "Lantern Network"
	_section = "Travel" if _at_lantern else section
	if maw_zone >= 0:
		_zone = maw_zone
	_render()
	show()


func _button(caption: String, action: Callable, enabled: bool = true, parent: Container = null) -> void:
	var button: Button = Button.new()
	button.text = caption
	button.disabled = not enabled
	if parent is HBoxContainer or parent is GridContainer:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(action)
	(_list if parent == null else parent).add_child(button)


func _line(value: String, parent: Container = null) -> void:
	var label: Label = Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(_list if parent == null else parent).add_child(label)


func _save() -> void:
	profile.campaign["harvest_days_left"] = _days_left()
	profile.campaign["highest_zone"] = profile.realm + 1
	_news.text = "Story saved." if SaveService.save_game(profile) else "The save could not be written."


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
			_message += "\nThe Harvest Bell sounds. %d year(s) remain." % floori(threshold / 365.0)
	_update_tide(previous_days)
	if _days_left() == 0:
		if not _half_step():
			_end_story("Harvested", "Harvest Day has come. Ravak claims the unripe Seed. Load your last save to try again.")
		elif str(profile.campaign["path"]).is_empty():
			_section = "Quests"
			_message = "The Harvest Bell is ringing. Choose your path now."
			_at_settlement = true
			panel_required.emit()
			show()
		else:
			_start_final()
			return
	_render()


func _render() -> void:
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var place: Dictionary = _settlements[profile.map_id]
	var days: int = _days_left()
	var remainder: int = days % 365
	var clock: String = "%dy %dm %dd left" % [floori(days / 365.0), floori(remainder / 30.0), remainder % 30]
	var realm_name: String = _realms[profile.realm].display_name
	var stage_name: String = profile.get_stage_label()
	if bool(profile.campaign.get("sovereign", false)):
		realm_name = "Sovereign"
		stage_name = ""
		clock = "Free roam"
	_header.text = "%s · %s\n%s %s   |   XP %d/%d   |   %d Stones\nDay %d · %d/3 slots used   |   %s" % [
		profile.given_name, place["name"], realm_name, stage_name, profile.xp,
		profile.get_stage_max_xp(), profile.stones, profile.total_days, profile.time_slot, clock,
	]
	_news.text = "" if _section == "Settlement" else _message.get_slice("\n", 0)
	var ended: bool = profile.campaign["result"] != "" and not bool(profile.campaign.get("sovereign", false))
	_save_button.disabled = ended
	if ended:
		_line(str(profile.campaign["result"]))
		_line(str(profile.campaign.get("ending_text", "")))
		_button("Load Last Save", func() -> void:
			var saved: PlayerProfile = PlayerProfile.new()
			if SaveService.load_game(saved) and saved.is_campaign():
				reload_requested.emit()
			else:
				_news.text = "No story save is available."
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
			if _at_settlement:
				_quests(place)
			else:
				for quest: String in TianxuWorld.GATE_QUESTS[mini(profile.realm, TianxuWorld.GATE_QUESTS.size() - 1)].split("|"):
					_line(quest)
				_line("Visit a settlement to continue your quests.")
		"Side Quests":
			var entries: Array[String] = side_objectives()
			if entries.is_empty():
				_line("Talk to a village Task Giver or School Hall Instructor.")
			for entry: String in entries:
				_line(entry)
		"Instructor": _instructor(str(place["school"]))
		"Deck": _deck()
		"Bag":
			_line("%d spirit stones" % profile.stones)
			for item_id: String in profile.bag:
				_line("%s × %d" % [item_id.replace("_", " ").capitalize(), profile.get_item_count(item_id)])
		"Journal": _journal()


func _journal() -> void:
	_line("The Eighteenth Lantern")
	for paragraph: String in TianxuWorld.prologue(profile):
		_line(paragraph)
	for realm: int in range(1, 9):
		if profile.campaign["story_flags"].has("echo_%d" % realm):
			_line(TianxuWorld.realm_story(realm, profile))
	if profile.campaign["story_flags"].get("second_truth", false) and profile.realm < 7:
		_line(TianxuWorld.second_truth(profile))
	if not str(profile.campaign["result"]).is_empty():
		_line(str(profile.campaign.get("ending_text", "")))


func _settlement(place: Dictionary) -> void:
	var school: String = place["school"]
	_line(str(TianxuWorld.DOMINIONS[school][0]) + " · Reputation %d/5" % int(profile.campaign["reputation"].get(school, 0)))
	if not _message.is_empty():
		_line(_message)
	_button("Meditate", _meditate)
	if bool(place["city"]):
		for duration: int in TianxuWorld.SECLUSION_DAYS:
			_button("Seclusion · %d days" % duration, func() -> void: _seclude(duration))
		_button("School Hall", func() -> void: _section = "Deck"; _render())
		_button("Pillar Hall", _audience)
		_button("City Tournament", func() -> void: _school_duel("tournament"))
		_button("Breakthrough Altar", func() -> void: _section = "Quests"; _render())
	else:
		_button("Village Task", func() -> void: _school_duel("village"), not profile.campaign["tasks"].has(profile.map_id))
	_render_tide(place)
	_delivery_tasks(place)
	var price: int = Config.pill_price(profile.get_stage_index())
	var stock_day: int = int(profile.campaign.get("shop_recovery", {}).get(profile.map_id, 0))
	_button("Buy Stage Pill · %d Stones" % price, func() -> void: _buy("stage_pill", price), profile.stones >= price and profile.total_days >= stock_day)
	if bool(place["city"]) and profile.realm == 0:
		_button("Buy Foundation Pill · %d Stones" % price, func() -> void: _buy("foundation_pill", price), profile.stones >= price)
	if bool(place["city"]) and profile.realm == 1:
		_button("Brew Condensation Elixir", _brew_elixir, profile.get_item_count("maw_treasure") >= 4 and profile.get_item_count("condensation_elixir") == 0)
	if bool(place["city"]) and profile.realm == 3:
		_button("Buy Soul Elixir · %d Stones" % price, func() -> void: _buy("soul_elixir", price), profile.stones >= price)
	if not bool(profile.campaign.get("sovereign", false)):
		_button("Stage Breakthrough", _stage_breakthrough, profile.bottleneck and profile.stage < 2)
	if bool(place["city"]) and profile.realm > 0 and profile.last_respec_realm != profile.realm:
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
		_message += "\nThe Harvest Gate opens."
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
	_line("Gold ring  Your location     Square  Capital     Dot  Village     Bar  Border pass")


func _select_dominion(school: String) -> void:
	_travel_school = school
	_render()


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
	if _at_rift_gate:
		_zone = clampi(_zone, 0, _max_zone())
		var entry_zone: int = _zone
		_button("Enter %s, Depth 1" % TianxuWorld.MAW_NAMES[entry_zone],
			func() -> void: maw_requested.emit(entry_zone, 1))
		_line("Choose a different region or a deeper floor below.")
	_line("Hollow Maw · Gate entry is free")
	if not _at_rift_gate:
		_line("Approach a settlement Rift Gate to enter or start a Quick Hunt.")
	for zone: int in range(TianxuWorld.MAW_NAMES.size()):
		var caption: String = "%d · %s (%d area units)" % [zone + 1, TianxuWorld.MAW_NAMES[zone], TianxuWorld.MAW_SIZES[zone]]
		if zone == 8:
			caption += " · Final act"
		elif zone > _max_zone():
			caption += " · Requires Realm %d" % (zone + 1)
		_button(caption, func() -> void: _zone = zone; _render(), zone <= _max_zone())
	_line(TianxuWorld.MAW_NAMES[_zone] + " · Pick a depth")

	for depth: int in range(1, 11):
		var key: String = "%d:%d" % [_zone, depth]
		var clears: int = int(profile.campaign["clears"].get(key, 0))
		var previous: int = int(profile.campaign["clears"].get("%d:%d" % [_zone, depth - 1], 0))
		var open: bool = _zone <= _max_zone() and (depth == 1 or previous >= 3)
		var caption: String = "Enter depth %d · %d clears" % [depth, clears]
		if not open:
			caption = "Depth %d · Requires 3 clears of depth %d" % [depth, depth - 1]
		var row: HBoxContainer = HBoxContainer.new()
		_list.add_child(row)
		_button(caption, func() -> void: maw_requested.emit(_zone, depth), open and _at_rift_gate, row)
		if _at_rift_gate:
			_button("Quick Hunt", func() -> void: _hunt(_zone, depth, "hunt"), open, row)


func _hunt(zone: int, depth: int, kind: String, roll: int = -1, beast_name: String = "", beast_id: String = "") -> void:
	var enemy: EnemyGenome = TianxuWorld.hunt_enemy(zone, depth, _rng.randi_range(0, 2) if roll == -1 else roll)
	if not beast_name.is_empty():
		enemy.display_name = beast_name
		if "_beast_" in beast_id:
			enemy.asset_id = TianxuWorld.BEAST_ART[(zone * 3 + depth + roll) % TianxuWorld.BEAST_ART.size()]
	if depth < 10:
		var evolved: EnemyGenome = GeneticAlgorithm.new().campaign_genome(enemy.main_school, zone, _rng)
		evolved.stage = enemy.stage
		evolved.id = enemy.id
		evolved.display_name = enemy.display_name
		evolved.asset_id = enemy.asset_id
		enemy = evolved
	elif kind == "quest_hunt" and zone == 5:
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


func _delivery_tasks(_place: Dictionary) -> void:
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


func _school_duel(kind: String, manual: String = "") -> void:
	var school: String = _settlements[profile.map_id]["school"]
	var enemy: EnemyGenome = EnemyGenome.new()
	enemy.main_school = school
	enemy.display_name = school.capitalize() + " Challenger"
	enemy.realm = profile.realm
	enemy.stage = profile.stage
	enemy.deck = RealmPreview.make_deck(school, profile.realm)
	if not manual.is_empty():
		enemy.display_name = str(TianxuWorld.DOMINIONS[school][6]) + "\u0027s Echo"
	_encounter = {"kind": kind, "enemy": enemy, "school": school, "manual": manual}
	_begin_battle()


func _begin_battle() -> void:
	if _encounter.is_empty() or _screen.visible:
		return
	var enemy: EnemyGenome = _encounter["enemy"]
	panel_required.emit()
	show()
	_hub.hide()
	var kind: String = _encounter["kind"]
	var location: String = str(_settlements[profile.map_id]["name"])
	var backdrop: String = BattleBackdrops.TRAINING
	if kind == "echo":
		location = TianxuWorld.ALTARS[profile.realm]
		backdrop = BattleBackdrops.ALTARS[profile.realm]
	elif kind == "final":
		location = "Harvest Gate · " + str(profile.campaign["path"])
		backdrop = BattleBackdrops.HARVEST_GATE
	elif _encounter.has("zone"):
		location = "%s · Depth %d" % [TianxuWorld.MAW_NAMES[int(_encounter["zone"])], _encounter["depth"]]
		backdrop = BattleBackdrops.for_maw(int(_encounter["zone"]))
	elif kind == "tide":
		backdrop = "BB10-07"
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
	var before: int = _days_left()
	var enemy: EnemyGenome = _encounter["enemy"]
	var kind: String = _encounter["kind"]
	if kind == "final" and won and profile.campaign["path"] == "Defy" and int(_encounter["phase"]) == 1:
		_encounter["phase"] = 2
		_encounter["assist_used"] = _battle.campaign_assist_used
		_encounter["round_offset"] = state.round_number
		var transformed: EnemyGenome = TianxuWorld.hunt_enemy(8, 10, 2)
		transformed.display_name = "Ravak, Unbound"
		transformed.asset_id = "ravak"
		transformed.starting_hp_fraction = 0.60
		_encounter["enemy"] = transformed
		profile.hp = maxi(1, int(state.combatants[0]["hp"]))
		_begin_battle.call_deferred()
		return

	_cultivation.advance_time_slot()
	_message = ("Victory over " if won else "Defeat against ") + enemy.display_name + "."
	profile.hp = profile.get_max_hp()
	if won:
		if kind == "echo":
			_win_echo()
		elif kind == "final":
			_win_final()
		else:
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
	elif kind == "echo":
		profile.tribulation_cooldown_until_day = profile.total_days + 1
		_message += " Gate materials kept. Retry after one day."
	if not won and kind in ["world_duel", "hunt"] and profile.campaign.get("walk_map", "") != profile.map_id:
		settlement_reached.emit(profile.map_id)
		if kind == "world_duel":
			_message += " You recovered at %s." % _settlements[profile.map_id]["name"]
	if kind == "tide" and not won:
		profile.campaign.get("tide", {})["wave"] = 1
	if kind != "final" or won:
		_encounter.clear()
	else:
		_encounter.clear()
		if _days_left() == 0:
			_end_story("Harvested", "The Harvest Gate closes. Load your last save to try again.")
	_hub.show()
	if kind == "world_duel":
		hide()
	_after_action(before)
	# Harvest Day can open a required panel or start the final battle.
	if kind == "world_duel" and not visible:
		world_duel_finished.emit(_message)


func _hunt_rewards(enemy: EnemyGenome, zone: int, depth: int) -> void:
	var clears: Dictionary = profile.campaign["clears"]
	var key: String = "%d:%d" % [zone, depth]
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
		if zone == 5 and depth == 10:
			profile.add_item("spirit_trial", 1)
		if zone == 6:
			profile.add_item("dao_fragment", 1)
	if depth == 10:
		profile.add_item("depth_lord_core", 1)
	var eligible: Array[String] = []
	var cards: Dictionary = CardDatabase.get_all_cards()
	for id: String in enemy.deck:
		var card: CardDef = cards.get(id)
		if card != null and id not in eligible and card.required_realm <= profile.realm + 1 and (
			depth == 10 or _rng.randf() < Config.LOOT_CHANCE
		):
			eligible.append(id)
	if not eligible.is_empty():
		profile.learn_copy(eligible[_rng.randi_range(0, eligible.size() - 1)])


func main_objective() -> String:
	if not str(profile.campaign.get("result", "")).is_empty():
		return str(profile.campaign["result"])
	if profile.realm == 8:
		return "The Harvest\nEnter the Harvest Gate." if _half_step() else "The Harvest\nReach Ascension Late."
	var next_realm: String = _realms[profile.realm + 1].display_name
	if profile.stage < 2 or not profile.bottleneck:
		return "%s breakthrough\nReach Late stage and fill its XP bar." % next_realm
	return "%s breakthrough\nComplete the chain at %s." % [next_realm, TianxuWorld.ALTARS[profile.realm]]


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
			if progress >= target:
				objective = "Return to the School Hall Instructor to claim."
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
	elif profile.realm < 8:
		_realm_chain(place)
	else:
		_line("The Harvest")
		_line("Realm 9 Late is the Half Step. The Harvest Gate opens when you reach it.")
		var path: String = profile.campaign["path"]
		if path.is_empty():
			for option: String in ["Defy", "Bind", "Obey"]:
				_button(option, func() -> void:
					profile.campaign["path"] = option
					_after_action(_days_left())
				)
		else:
			_line("Chosen path · " + path)
			_button("Enter the Harvest Gate", _start_final, _half_step())



func _realm_chain(place: Dictionary) -> void:
	var realm: int = profile.realm
	_line("%s breakthrough · %s" % [_realms[realm + 1].display_name, TianxuWorld.ALTARS[realm]])
	for quest: String in TianxuWorld.GATE_QUESTS[realm].split("|"):
		_line(quest)
	if profile.stage < 2 or not profile.bottleneck:
		_line("Fill your Late-stage XP before preparing this breakthrough.")
		return

	var quest_flags: Dictionary = profile.campaign["quests"]
	if realm in [1, 2, 3, 4, 5]:
		var depth: int = 10 if realm == 4 else 4
		if realm != 4 or profile.get_item_count("spirit_trial") < 3:
			var zone: int = mini(realm + 1, 6)
			_button("Quest expedition · " + TianxuWorld.MAW_NAMES[zone], func() -> void: _hunt(zone, depth, "quest_hunt"))
	if realm == 2 or realm == 3:
		_button("Attend Pillar Hall", _audience, bool(place["city"]) and place["school"] == profile.main_school)
	if realm == 5 and not quest_flags.has("scribe"):
		_button("Read the Silent Scribe's record", func() -> void:
			quest_flags["scribe"] = true
			_message = TianxuWorld.realm_story(6, profile)
			_render()
		, profile.get_item_count("dao_fragment") >= 3)
	if realm == 6 and not quest_flags.has("relic"):
		_button("Open your mentor's Void Relic", func() -> void:
			quest_flags["relic"] = true
			profile.campaign["story_flags"]["second_truth"] = true
			profile.add_item("void_relic", 1)
			_message = TianxuWorld.second_truth(profile)
			_render()
		)
	var paths: Array[String] = _path_options()
	for option: String in paths:
		var chosen: bool = profile.next_gate_choice == option
		_button(("%s (selected)" if chosen else "%s") % option, func() -> void:
			profile.next_gate_choice = option
			_render()
		, _has_items(_choice_items(option)))
	var missing: String = _gate_blocker(false)
	if not missing.is_empty():
		_line(missing)
		return
	var prepared: String = "seclusion_%d" % realm
	if not quest_flags.has(prepared):
		var duration: int = 7 if realm == 0 else 30
		_button("Final Quest · Seclude %d days" % duration, func() -> void:
			quest_flags[prepared] = true
			_seclude(duration)
			if _gate_blocker(true).is_empty() and profile.campaign["result"] == "":
				_offer_breakthrough()
		, bool(place["city"]) and place["school"] == profile.main_school)
	else:
		_button("Open Breakthrough Prompt", _offer_breakthrough)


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


func _gate_blocker(require_prepared: bool) -> String:
	if profile.stage < 2 or not profile.bottleneck:
		return "Reach the Late-stage bottleneck."
	if profile.total_days < profile.tribulation_cooldown_until_day:
		return "Recover until day %d." % profile.tribulation_cooldown_until_day
	if not _path_options().is_empty() and profile.next_gate_choice.is_empty():
		return "Choose a breakthrough path."
	var quests: Dictionary = profile.campaign["quests"]
	if profile.realm in [2, 3] and not quests.has("audience_%d" % profile.realm):
		return "Attend the audience in your home Pillar Hall."
	if profile.realm == 5 and not quests.has("scribe"):
		return "Read the Silent Scribe's record."
	var required: Dictionary = _gate_items()
	var missing: PackedStringArray = []
	for id: String in required:
		var count: int = int(required[id]) - profile.get_item_count(id)
		if count > 0:
			missing.append("%d %s" % [count, id.replace("_", " ")])
	if not missing.is_empty():
		return "Still needed: " + ", ".join(missing)
	if require_prepared and not quests.has("seclusion_%d" % profile.realm):
		return "Complete the Final Quest seclusion."
	return ""


func _offer_breakthrough() -> void:
	if not _gate_blocker(true).is_empty():
		return
	_breakthrough_prompt.dialog_text = "Your cultivation has reached the threshold of %s. Begin your breakthrough now?" % _realms[profile.realm + 1].display_name
	_breakthrough_prompt.popup_centered(Vector2i(850, 0))


func _prepare_echo() -> void:
	if not _gate_blocker(true).is_empty():
		return
	var enemy: EnemyGenome = TianxuWorld.echo(profile)
	_encounter = {"kind": "echo", "enemy": enemy}
	var map: MapDef = TianxuWorld.ascension_map(profile.realm)
	_arena_intro.title = map.display_name
	_intro_text.text = "%s stands before you. Heaven remembers its strongest." % enemy.display_name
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


func _win_echo() -> void:
	var required: Dictionary = _gate_items()
	for id: String in required:
		profile.add_item(id, -int(required[id]))
	var next: int = profile.realm + 1
	var choice: String = profile.next_gate_choice
	var paths: Array[String] = _path_options()
	if not choice.is_empty():
		profile.realm_choices[str(next)] = choice
		if next in [1, 4]:
			profile.path_bonus += [0.03, 0.06, 0.10][paths.find(choice)]
		if next == 3:
			profile.core_qi_bonus = paths.find(choice)
	profile.next_gate_choice = ""
	profile.realm = next
	profile.stage = 0
	profile.xp = 0
	profile.bottleneck = false
	profile.breakthrough_fail_count = 0
	profile.hp = profile.get_max_hp()
	var starter: Array[String] = RealmPreview.make_deck(profile.main_school, mini(next, 2))
	for id: String in starter:
		if profile.deck.size() >= Config.deck_size(profile.realm):
			break
		var owned: int = int(profile.collection.get(id, 0))
		if profile.deck.count(id) < mini(owned, starter.count(id)):
			profile.deck.append(id)
	while profile.deck.size() < Config.deck_size(profile.realm):
		var filled: bool = false
		for id: String in profile.collection:
			if _card_unlocked(id) and profile.deck.count(id) < mini(int(profile.collection[id]), Config.MAX_COPIES_PER_CARD):
				profile.deck.append(id)
				filled = true
				break
		if not filled:
			break
	profile.campaign["story_flags"]["echo_%d" % next] = true
	if next == 3:
		profile.campaign["story_flags"]["acting_head"] = true
	if next == 8:
		profile.campaign["story_flags"]["twelfth_lantern"] = true
	_section = "Settlement"
	_message = TianxuWorld.realm_story(next, profile)


func _start_final() -> void:
	if not _half_step() or profile.campaign["path"] == "" or not _encounter.is_empty():
		return
	var enemy: EnemyGenome = TianxuWorld.hunt_enemy(8, 10, 0)
	enemy.asset_id = "ravak"
	match str(profile.campaign["path"]):
		"Defy": enemy.display_name = "Ravak, the Myriad Beast God"
		"Bind": enemy.display_name = "Ravak's Shade"
		"Obey":
			enemy.display_name = "Eleven Lantern Avatar"
			enemy.asset_id = "lantern_avatar"
			var schools: Array[String] = TianxuWorld.GRID.duplicate()
			schools.erase(profile.main_school)
			var chosen: Array[String] = []
			for index: int in range(3):
				var school: String = schools.pop_at(_rng.randi_range(0, schools.size() - 1))
				chosen.append(school)
			enemy.main_school = chosen[0]
			enemy.schools = chosen
			enemy.deck = RealmPreview.make_deck(chosen[0], 8, chosen[1])
			enemy.deck[0] = chosen[2] + "_a1"
			enemy.deck[2] = chosen[2] + "_a2"
	_encounter = {"kind": "final", "enemy": enemy, "phase": 1}
	_begin_battle()


func _win_final() -> void:
	match str(profile.campaign["path"]):
		"Defy":
			profile.campaign["sovereign"] = true
			profile.stage = 0
			profile.hp = profile.get_max_hp()
			_end_story("The Sovereign", "The eleven Pillars hold the Seal. Ravak falls and Tianxu enters a new age. Sovereign Mode is open.")
		"Bind":
			_end_story("The Last Lantern", "You take your mentor's place and bind Ravak again. The Twelve Lanterns hold.")
		"Obey":
			_end_story("The Beast Throne", "The Eleven Lantern Avatar falls. The Seal breaks and Ravak claims the throne.")


func _end_story(result: String, narrative: String) -> void:
	if result in BossDuelsScreen.FINAL_RESULTS:
		SaveService.record_boss_unlock(result)
	profile.ending = result
	profile.campaign["result"] = result
	profile.campaign["ending_text"] = narrative
	_section = "Settlement"
	panel_required.emit()
	show()
	_message = result + "\n" + narrative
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
	_line("Equipped · %d/%d" % [profile.deck.size(), Config.deck_size(profile.realm)])
	for index: int in range(profile.deck.size()):
		var id: String = profile.deck[index]
		var card: CardDef = CardDatabase.get_card(id)
		if card != null:
			_button("Remove " + card.display_name, func() -> void: profile.deck.remove_at(index); _render())
	_line("Collection")
	for id: String in profile.collection:
		var card: CardDef = CardDatabase.get_card(id)
		if card == null:
			continue
		var owned: int = int(profile.collection[id])
		if not _card_unlocked(id):
			_line("%s ×%d · Locked" % [card.display_name, owned])
			continue
		_button("Equip %s ×%d" % [card.display_name, owned], func() -> void:
			if card.school_id != "universal" and card.school_id not in profile.schools:
				var limit: int = 3 if profile.realm >= 5 else (2 if profile.realm >= 1 else 1)
				if profile.schools.size() >= limit:
					_message = "All school slots are filled."
					_render()
					return
				profile.schools.append(card.school_id)
			profile.deck.append(id)
			_render()
		, profile.deck.size() < Config.deck_size(profile.realm) and profile.deck.count(id) < mini(owned, Config.MAX_COPIES_PER_CARD))
		var level: int = int(profile.upgrades.get(id, 0))
		var cost: int = (level + 1) * Config.UPGRADE_STONE_PER_LEVEL
		if owned >= Config.MAX_OWNED_COPIES and level < Config.MAX_UPGRADE_LEVEL:
			_button("Upgrade %s · %d Stones" % [card.display_name, cost], func() -> void:
				profile.upgrade_card(id)
				_render()
			, profile.stones >= cost)


func _visitor_reward(school: String) -> void:
	profile.campaign["unlock_cards"]["visitor_" + school] = true
	for slot: String in ["a1", "a2", "a3", "m"]:
		var id: String = school + "_" + slot
		profile.collection[id] = maxi(2, int(profile.collection.get(id, 0)))
	_message = "Visitor Trial complete. %s starter cards unlocked." % school.capitalize()


func _instructor(school: String) -> void:
	_line("Instructor · " + str(TianxuWorld.DOMINIONS[school][6]))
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
			_button("Claim " + card.display_name, func() -> void:
				profile.campaign["unlock_cards"][id] = true
				profile.collection[id] = maxi(1, int(profile.collection.get(id, 0)))
				_render()
			)
		else:
			_line("Progress %d/%d" % [progress, int(data[1])])
			if str(data[2]) == "duel":
				_button("Challenge the Instructor", func() -> void: _school_duel("manual", id))


func _record_card_quests(state: BattleState, events: Array[BattleEvent]) -> void:
	var quests: Dictionary = profile.campaign["quests"]
	for id: String in TianxuQuests.OBJECTIVES:
		if quests.has(id) and not bool(profile.campaign["unlock_cards"].get(id, false)):
			var gain: int = TianxuQuests.progress(id, profile, state, events, _encounter)
			quests[id] = int(quests[id]) + gain
