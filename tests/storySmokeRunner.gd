extends Node

const DeckEditor = preload("res://views/exhibitionDeckEditor.gd")
const FRAME_LIMIT: int = 720

var _failed: bool = false


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var game: GameController = GameController.new()
	add_child(game)
	game._title_screen.boss_duels_requested.emit()
	var duels: BossDuelsScreen = game._ui_layer.get_child(game._ui_layer.get_child_count() - 1)
	duels._show_roster(true)
	var boss_count: int = duels._list.get_child_count() - 1
	var all_available: bool = true
	for child: Node in duels._list.get_children():
		if child is Button and child.disabled:
			all_available = false
	var first_boss: Button = duels._list.get_child(1)
	first_boss.pressed.emit()
	_check("Boss Trial offers higher realm cards and accepts a mixed deck for the selected boss", _check_trial_deck(duels))
	duels._start.pressed.emit()
	_check("boss trial opens every boss and starts a fixed duel", boss_count == 19 and all_available
		and duels._battle._state.combatants[1]["name"] == TianxuWorld.ECHOES[0]
		and "fire_a1" in duels._battle._profile.deck)
	var altar_backdrop: Texture2D = duels._battle._screen._backdrop.texture
	_check("the Echo trial uses its altar backdrop",
		altar_backdrop != null and altar_backdrop.resource_path.contains("BB04-02"))
	var stage: BattleStage = duels._battle._screen.battle_stage
	_check("the boss trial binds both combatants to the new sprite sheets",
		stage._fighters[0].sprite_frames.has_animation(&"attack")
		and stage._fighters[1].sprite_frames.has_animation(&"cast"))
	await get_tree().process_frame
	_check("fighters are enlarged and stand on the altar foreground above the action buttons",
		_check_fighter_layout(duels._battle._screen))
	_check("bridge, ice, volcanic and fallback backgrounds reposition fighters on the floor",
		_check_backdrop_standing_areas(duels._battle._screen))
	var all_art_effects: bool = true
	var classified_art: bool = true
	for card: CardDef in CardDatabase.get_all_cards().values():
		if SchoolCards.NAMES.has(card.school_id):
			var effect_id: String = "sprite_art_" + card.id
			var entry: Dictionary = AssetRegistry._sheets.get(effect_id, {})
			var path: String = entry.get("path", "")
			all_art_effects = all_art_effects and path.get_file().begins_with(card.id.replace("_", "-") + "-")
			var declared: String = entry.get("effectMotion", "")
			classified_art = classified_art and declared == AssetRegistry.get_effect_motion(effect_id)
	_check("every school card binds to its own named effect sheet", all_art_effects)
	_check("every school effect declares its motion and unclassified effects stay in place",
		classified_art and AssetRegistry.get_effect_motion("unregistered_effect") == "target")
	_check("stronger card tiers give the charge and impact more time",
		BattleStage.skill_timing(CardDatabase.get_card("sword_a3")).is_equal_approx(Vector3(0.5, 0.7, 0.3))
		and BattleStage.skill_timing(CardDatabase.get_card("fire_d2")).x
			> BattleStage.skill_timing(CardDatabase.get_card("fire_d1")).x
		and BattleStage.skill_timing(CardDatabase.get_card("fire_d2")).z
			> BattleStage.skill_timing(CardDatabase.get_card("fire_d1")).z)
	_check("Sun Scorching Pillar rises at the enemy's feet", await _check_vertical_skill(stage, "fire_d2", 1, false))
	_check("Intent Release erupts at the defender's feet from either side",
		await _check_vertical_skill(stage, "sword_s2", 0, false)
		and await _check_vertical_skill(stage, "sword_s2", 1, false))
	_check("Nine Heavens Bolt falls directly onto the opposite fighter",
		await _check_vertical_skill(stage, "thunder_d2", 0, true))
	_check("Nine Springs Torrent erupts on the target axis", await _check_vertical_skill(stage, "water_d1", 1, false))
	_check("Heaven Sundering Array opens at the defender and Ember Dart crosses the arena",
		await _check_release_motion(stage, "sword_d2", true)
		and await _check_release_motion(stage, "fire_a1", false))
	_check("Avalanche and Tidal Surge follow the ground between fighters",
		await _check_release_motion(stage, "earth_s2", false, true)
		and await _check_release_motion(stage, "water_s2", false, true))
	_check("Stone Stance rises around the caster even though the card hits the opponent",
		await _check_vertical_skill(stage, "fist_a2", 1, false, true))
	_check("Furnace Roar, Verdant Burst and Bone Cracking Blow travel",
		await _check_release_motion(stage, "fire_s2", false)
		and await _check_release_motion(stage, "wood_s2", false)
		and await _check_release_motion(stage, "fist_s1", false))
	_check("Hundred Demon Blade and Meteor Fists descend diagonally from the caster's side",
		await _check_diagonal_release(stage, "blade_d2", 0, true)
		and await _check_diagonal_release(stage, "fist_s4", 1, true))
	_check("Rending Edge rises diagonally from either caster",
		await _check_diagonal_release(stage, "blade_a2", 0, false)
		and await _check_diagonal_release(stage, "blade_a2", 1, false))
	_check("Poised Stance lowers its sword onto the caster", await _check_vertical_skill(stage, "sword_a2", 1, true, true))
	_check("Triple Arc turns its left-facing flight frames toward the target and retains its impact direction",
		await _check_release_motion(stage, "thunder_a3", false, false, true))
	var impale: Array[Texture2D] = AssetRegistry.get_sheet_frames("sprite_art_spear_s1")
	var impale_release: Dictionary = AssetRegistry.get_effect_release("sprite_art_spear_s1", impale)
	_check("Armor Shatter Impale keeps the shield at contact and Bone Cracking Blow keeps the debris there",
		impale_release["impact_start"] == 1 and impale_release["frames"].size() == 1
		and impale_release["frames"][0] == impale[0]
		and AssetRegistry.get_effect_release("sprite_art_fist_s1", AssetRegistry.get_sheet_frames("sprite_art_fist_s1"))["impact_start"] == 2)
	_check("every school effect follows its release path and impact frames from both sides",
		await _check_school_release_paths(stage))
	_check("enemy attacks and directional movement effects reach the player while self-only shields stay on the caster",
		await _check_enemy_card_contacts(duels._battle))
	_check("all 28 status medallions render with live stacks", _check_status_icons(duels._battle._screen))
	_check("enemy-turn hand can be inspected and tucked without playing a card",
		await _check_enemy_hand(duels._battle._state.clone()))
	duels._leave_duel()
	_check("campaign rematch can edit a copy of its saved deck", _check_rematch_deck(duels))
	duels._leave_duel()
	duels.closed.emit()
	game._title_screen._new_story_button.pressed.emit()
	game._title_screen._story_name.text = "Aster"
	game._title_screen._world_seed.text = "740234"
	game._title_screen._appearance_choice.select(1)
	game._title_screen._begin_button.pressed.emit()
	var campaign: TianxuCampaign = game._ui_layer.get_child(game._ui_layer.get_child_count() - 1)
	var profile: PlayerProfile = campaign.profile
	var mentor: NpcActor = game._prologue_mentor
	var dialogue: DialogueBox = game._dialogue_box
	dialogue.advance()
	dialogue.advance()
	_check("opening conversation shows Bai Qinglan beside the hero and both portraits face inward",
		is_instance_valid(mentor) and mentor in game._npcs
		and mentor.tile_pos - game._player_actor.tile_pos == game._player_actor.facing_dir
		and mentor.facing_dir == -game._player_actor.facing_dir
		and dialogue._right_name.text == TianxuCast.mentor_name("sword") and dialogue._left_name.text == "Aster"
		and dialogue._right_portrait.visible and dialogue._left_portrait.visible
		and dialogue._right_portrait.flip_h and not dialogue._left_portrait.flip_h)
	var saw_aftermath: bool = false
	for advance: int in range(2 * (ChapterStory.scene("prologue").size() + ChapterStory.scene("prologue_aftermath").size()) + 4):
		if game._state != GameController.GameState.DIALOGUE:
			break
		if dialogue._line_index == game._prologue_narration_index:
			saw_aftermath = game._prologue_mentor == null and mentor not in game._npcs and not dialogue._right_portrait.visible
		dialogue.advance()
	_check("the mentor leaves before the prologue aftermath and walking resumes at the original start",
		saw_aftermath and game._state == GameController.GameState.OVERWORLD
		and game._player_actor.tile_pos == game._current_map.spawns["start"] and profile.time_slot == 0)
	_check("new story and clock", profile.is_campaign() and profile.given_name == "Aster"
		and profile.map_id == "sword_city" and campaign._days_left() == TianxuWorld.HARVEST_DAYS
		and profile.get_stage_max_xp() == 1200 and profile.get_max_hp() == 824)
	_check("world and card quest data", campaign._settlements.size() == 48 and TianxuWorld.MAW_NAMES.size() == 9
		and TianxuQuests.OBJECTIVES.size() == 96 and TianxuWorld.ascension_map(7).npcs.is_empty()
		and TianxuWorld.trip_cost(campaign._settlements["wind_city"], campaign._settlements["fire_city"], false) == 5)
	_check("campaign starts in a 64 × 64 walkable city", game._state == GameController.GameState.OVERWORLD
		and game._current_map.id == "sword_city" and game._current_map.get_width() == 64 and game._current_map.get_height() == 64)
	var ground: TileMapLayer = game._map_view.ground_layer
	var cell_size: Vector2 = Vector2(ground.tile_set.tile_size) * ground.scale
	var player_sprite: AnimatedSprite2D = game._player_actor.sprite
	var player_frame: Texture2D = player_sprite.sprite_frames.get_frame_texture(&"idle_down", 0)
	_check("high-resolution terrain and characters fit the movement grid",
		cell_size.is_equal_approx(Vector2.ONE * Config.TILE_SIZE)
		and game._map_view._miasma_layer.scale == ground.scale
		and is_equal_approx(player_frame.get_height() * player_sprite.scale.y, Config.TILE_SIZE * 2.0))
	_check_pixel_pack(game._map_view)
	var new_character_art: bool = AssetRegistry.sprite_preview("su_lanqing") != null
	for id: String in AssetRegistry.TOWN_RESIDENTS:
		new_character_art = new_character_art and AssetRegistry.sprite_preview(id) != null
	_check("townsfolk and Ruan Qinghe have loaded portraits", new_character_art)
	_check("the selected hero supplies the portrait and directional walk frames",
		profile.appearance == 1 and game._player_actor.asset_id == "hero_female"
		and game._player_actor.portrait == AssetRegistry.sprite_preview("hero_female")
		and player_sprite.sprite_frames.get_frame_count(&"walk_side") == 4)
	await _check_portrait_layout(game)
	_check_dialogue_facing(game)
	_check("overworld shows a separate Main Quest and Side Quests tracker", game._quest_tracker.visible
		and "Chapter 1" in game._quest_tracker._main.text and "The Empty Place" in game._quest_tracker._main.text
		and game._quest_tracker._side.text == "No active side quests.")
	_check_world_area(game._world_generator)
	_check_fixed_tile_art(game)
	_check_walkable_grove(game)
	_check_fixed_map_save_recovery(game)
	await _check_building_door(game)
	_check_overworld_art(game)
	await _check_overworld_fixture(game, campaign)
	_check_campaign_service_placement(game, campaign)
	await get_tree().process_frame
	var gate: Vector2i = (game._current_map.spawns["rift"] as Vector2i) + Vector2i.UP
	_click_world_tile(game, gate, MOUSE_BUTTON_LEFT)
	for frame: int in range(FRAME_LIMIT):
		if game._state == GameController.GameState.CAMPAIGN_PANEL:
			break
		await get_tree().process_frame
	_check("left click walks to the Rift Gate before opening its panel", game._state == GameController.GameState.CAMPAIGN_PANEL
		and campaign._at_rift_gate and game._player_actor.tile_pos.distance_squared_to(gate) == 1)
	_click_world_tile(game, gate, MOUSE_BUTTON_RIGHT)
	_check("right click closes the panel", game._state == GameController.GameState.OVERWORLD)
	var city: MapDef = game._campaign_map("sword_city")
	game._load_campaign_map("sword_city", city.spawns["south"] + Vector2i.DOWN)
	await _walk_one(game, Vector2i.DOWN, &"move_down", TianxuMaps.WORLD_ID)
	_check("leaving a city on foot is free", game._current_map.id == TianxuMaps.WORLD_ID and profile.time_slot == 0)
	var pass_id: String = "pass_sword_fist"
	game._load_world_at(game._exterior.outside(pass_id, "a"))
	await _walk_one(game, Vector2i.RIGHT, &"move_right", pass_id)
	_check("entering a Border Pass spends one slot", game._current_map.id == pass_id and profile.time_slot == 1)
	var pass_exit: Vector2i = game._current_map.spawns["arrival_b"]
	var exit_direction: Vector2i = game._exterior.mouths[pass_id]["b"]["outward"]
	game._load_campaign_map(pass_id, pass_exit + exit_direction * 3)
	await _walk_one(game, exit_direction, &"move_right", TianxuMaps.WORLD_ID)
	_check("the far pass exit is free and reaches the neighboring dominion", profile.time_slot == 1
		and TianxuMaps.dominion_at(game._saved_world_tile()) == "fist")
	var village: MapDef = game._campaign_map("fist_village1")
	var west_edge: Vector2i = village.spawns["west"] + Vector2i.LEFT
	game._load_world_at(game._exterior.outside(village.id, "west"))
	await _walk_one(game, Vector2i.RIGHT, &"move_right", "fist_village1")
	_check("the new village charges a second slot", game._current_map.id == "fist_village1"
		and profile.map_id == "fist_village1" and profile.time_slot == 2)
	_check("arrival follows the approach road", profile.tile_pos == west_edge)
	await _walk_one(game, Vector2i.LEFT, &"move_left", TianxuMaps.WORLD_ID)
	_check("leaving the west road returns to the same approach for free",
		game._saved_world_tile() == game._exterior.outside(village.id, "west") and profile.time_slot == 2)
	await _walk_one(game, Vector2i.RIGHT, &"move_right", "fist_village1")
	_check("turning around at the edge returns to the same side without another charge",
		game._current_map.id == "fist_village1" and profile.tile_pos == west_edge and profile.time_slot == 2)
	await _walk_one(game, Vector2i.LEFT, &"move_left", TianxuMaps.WORLD_ID)
	var approach: Vector2i = village.world_origin + west_edge
	_click_world_tile(game, approach - game._current_map.world_origin, MOUSE_BUTTON_LEFT)
	for frame: int in range(FRAME_LIMIT):
		if game._current_map.id == "fist_village1":
			break
		await get_tree().process_frame
	_check("clicking the paved road enters through the matching side",
		game._current_map.id == "fist_village1" and profile.tile_pos == west_edge and profile.time_slot == 2)
	if game._current_map.id != "fist_village1":
		game._enter_mapped_settlement("fist_village1", "west")
	var west_lane := Vector2i(0, -2)
	var west_arrival: Vector2i = west_edge
	game._load_campaign_map("fist_village1", west_arrival + west_lane)
	await _walk_one(game, Vector2i.LEFT, &"move_left", TianxuMaps.WORLD_ID)
	var lane_return: Vector2i = game._exterior.outside(village.id, "west", 2)
	_check("a side lane reaches the corresponding mainland road tile", game._saved_world_tile() == lane_return)
	await _walk_one(game, Vector2i.RIGHT, &"move_right", "fist_village1")
	_check("the outside lane returns to the same village lane without charging twice",
		game._current_map.id == "fist_village1" and profile.tile_pos == west_arrival + west_lane and profile.time_slot == 2)
	game._walk_into_maw(1, 1)
	game._walk_into_maw(0, 2)
	_check("higher Maw zones and uncleared depths stay locked", game._current_map.id == "fist_village1")
	var village_gate: Vector2i = game._current_map.spawns["rift"]
	game._load_campaign_map("fist_village1", village_gate)
	game._player_actor.face_direction(Vector2i.UP, false)
	game._try_interact()
	var regions: GridContainer = campaign._list.find_child("MawRegions", true, false)
	var first: Button = regions.find_child("MawRegion0", false, false) if regions != null else null
	var second: Button = regions.find_child("MawRegion1", false, false) if regions != null else null
	var finale: Button = regions.find_child("MawRegion8", false, false) if regions != null else null
	var depths: OptionButton = campaign._list.find_child("MawDepth", true, false)
	_check("Rift Gate shows nine map previews and locks unavailable regions", regions != null
		and regions.get_child_count() == 9 and regions.columns in [3, 4] and first.button_pressed
		and not first.disabled and second.disabled and finale.disabled and first.get_child(0).get_child(0).texture != null)
	_check("the depth picker preserves clear requirements", depths != null
		and not depths.is_item_disabled(0) and depths.is_item_disabled(1))
	profile.realm = 1
	profile.campaign["clears"]["1:1"] = 3
	campaign.present("Rift Gate", true, 0)
	var marsh: Button = campaign._list.find_child("MawRegion1", true, false)
	if marsh != null and not marsh.disabled:
		marsh.pressed.emit()
	depths = campaign._list.find_child("MawDepth", true, false)
	_check("selecting a region reads that region's depth unlocks", campaign._zone == 1
		and depths != null and not depths.is_item_disabled(1) and depths.is_item_disabled(2))
	profile.realm = 0
	profile.campaign["clears"].erase("1:1")
	campaign.present("Rift Gate", true, 0)
	var enter_depth: Button = campaign._list.find_child("EnterMaw", true, false)
	if enter_depth != null and not enter_depth.disabled:
		enter_depth.pressed.emit()
	_check("Rift Gates open separate 45 × 45 depths for free", game._current_map.id == "maw_0_1"
		and game._current_map.get_width() == 45 and game._current_map.get_height() == 45 and profile.time_slot == 2)
	game._visit_campaign_settlement("fist_village1")

	var reward_before: int = profile.stones
	campaign.offer_village_dispatch()
	game._enter_overworld()
	_check("village dispatch appears in the tracker", "Dispatch from" in game._quest_tracker._side.text)
	var origin: String = profile.map_id
	profile.map_id = "fist_city"
	var delivered: int = campaign.deliver_village_dispatches()
	_check("capital turn-in pays once", delivered == 1 and campaign.deliver_village_dispatches() == 0
		and profile.stones == reward_before + Config.VILLAGE_DISPATCH_REWARD)
	profile.map_id = origin

	var enemy: EnemyGenome = TianxuWorld.hunt_enemy(0, 1, 0)
	enemy.starting_hp_fraction = 0.01
	campaign._encounter = {"kind": "hunt", "enemy": enemy, "zone": 0, "depth": 1}
	campaign._begin_battle()
	for frame: int in range(FRAME_LIMIT):
		if not campaign._battle._busy:
			break
		await get_tree().process_frame
	_check("Rift Gate starts a card battle", campaign._screen.visible and campaign._battle._state != null)
	var maw_backdrop: Texture2D = campaign._screen._backdrop.texture
	_check("the Hollow Maw hunt uses its zone backdrop",
		maw_backdrop != null and maw_backdrop.resource_path.contains(
			BattleBackdrops.for_maw(int(campaign._encounter["zone"]))
		))
	# This fixture verifies post-battle flow with a single finishing strike.
	campaign._battle._state.combatants[1]["shield"] = 0
	campaign._screen.basic_strike_requested.emit()
	for frame: int in range(FRAME_LIMIT):
		if not campaign._screen.visible:
			break
		await get_tree().process_frame
	_check("hunt rewards and time", int(profile.campaign["clears"].get("0:1", 0)) == 1 and profile.time_slot == 0 and profile.total_days == 2 and profile.xp == 21)

	var before: int = campaign._days_left()
	campaign._seclude(30)
	_check("seclusion uses days and earns XP", campaign._days_left() == before - 30 and profile.xp == 525)
	profile.stage = 2
	profile.bottleneck = true
	profile.next_gate_choice = "Mortal"
	profile.add_item("foundation_pill", 1)
	_check("realm altar requires the chapter main quests", not campaign._gate_blocker(false).is_empty())
	_fixture_chapter_preparations(profile)
	_check("realm altar requires final seclusion", not campaign._gate_blocker(true).is_empty())
	profile.campaign["quests"]["seclusion_0"] = true
	_check("completed preparations enable the chapter antagonist", campaign._gate_blocker(true).is_empty()
		and TianxuWorld.echo(profile).display_name == ChapterStory.boss_name(0))
	_fixture_boss_resolution(profile)
	campaign._win_echo()
	_check("completed boss resolution consumes gate items", profile.realm == 1 and profile.stage == 0
		and profile.get_item_count("foundation_pill") == 0 and profile.campaign["story_flags"].has("echo_1"))

	var restored: PlayerProfile = PlayerProfile.new()
	restored.from_dict(JSON.parse_string(JSON.stringify(profile.to_dict())))
	_check("campaign save round trip", restored.is_campaign() and restored.given_name == "Aster"
		and restored.map_id == profile.map_id and restored.campaign["world_seed"] == "740234"
		and restored.campaign["clears"].get("0:1", 0) == 1)
	await _check_route_duel_return(game, campaign)
	profile.stones += 100
	profile.add_item("stage_pill", 1)
	profile.bottleneck = true
	profile.breakthrough_fail_count = 3
	var start_day: int = profile.total_days
	campaign._stage_breakthrough()
	_check("three-day stage breakthrough and pity", profile.total_days == start_day + 3 and profile.stage == 1)
	profile.total_days += TianxuWorld.HARVEST_DAYS
	campaign._after_action(1)
	_check("Great Breach ending", profile.ending == "breach" and campaign._game_menu.is_item_disabled(0)
		and campaign._close_button.disabled)
	TianxuCampaign.begin_profile(profile, "sword", "Balanced", "Aster", 0)
	profile.realm = 8
	profile.stage = 2
	profile.campaign["prologue_done"] = true
	profile.campaign["harvest_start"] = 1
	profile.total_days = TianxuWorld.HARVEST_DAYS + 1
	_fixture_chapter_preparations(profile)
	campaign.hide()
	campaign._after_action(1)
	_check("the deadline opens the final revelation before a path choice", game._story_scene_id == "c09_revelation"
		and not ChapterProgress.identity_revealed(profile) and ChapterProgress.final_choice(profile).is_empty())
	_finish_story_dialogue(game)
	profile.total_days -= 1
	profile.time_slot = 2
	campaign.choose_final_path("Bind")
	for frame: int in range(FRAME_LIMIT):
		if not campaign._battle._busy:
			break
		await get_tree().process_frame
	var final_battle: BattleState = campaign._battle._state
	final_battle.combatants[0]["hp"] = 0
	final_battle.winner_side = 1
	final_battle.battle_over = true
	campaign._battle._finish_battle()
	_check("final defeat on the deadline ends the story", profile.ending == "breach" and campaign._encounter.is_empty())
	for path: String in ["Bind", "Obey", "Defy"]:
		TianxuCampaign.begin_profile(profile, "sword", "Balanced", "Aster", 0)
		profile.realm = 8
		profile.stage = 2
		_fixture_chapter_preparations(profile)
		_fixture_boss_resolution(profile, path)
		campaign._win_final()
		_check(path + " ending uses its stable saved ID", profile.ending == path.to_lower())
	_check("Sovereign is stage index 28", profile.get_stage_index() == 28)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 42
	var cards: Dictionary = CardDatabase.get_all_cards()
	var board: BattleState = BattleEngine.create_initial_state(profile, TianxuWorld.hunt_enemy(8, 10, 0), cards, rng)
	var hand: Array = board.combatants[0]["hand"]
	hand.append("blade_s3")
	var applied: Array[BattleEvent] = BattleEngine.play_card(board, 0, 0, cards, rng, true)
	_check("Pillar Assist uses no Qi or deck slot", not applied.is_empty()
		and board.combatants[0]["qi"] == 0 and board.cards_played_this_turn == 0
		and not (board.combatants[0]["discard_pile"] as Array).has("blade_s3"))
	get_tree().quit(1 if _failed else 0)


func _fixture_chapter_preparations(profile: PlayerProfile) -> void:
	var prefix: String = ChapterProgress.chapter_id(profile.realm)
	for purpose: String in ["briefing", "expedition"]:
		ChapterProgress.request_scene(profile, prefix + "_" + purpose, purpose)
		ChapterProgress.finish_scene(profile, prefix + "_" + purpose)
	var enemy_id: String = "story_mission_" + prefix
	var attempt: Dictionary = ChapterProgress.begin_attempt(profile, "story_mission", enemy_id)
	ChapterProgress.finish_attempt(profile, attempt, enemy_id, true)
	ChapterProgress.request_scene(profile, prefix + "_testimony", "testimony")
	ChapterProgress.finish_scene(profile, prefix + "_testimony")


func _fixture_boss_resolution(profile: PlayerProfile, path: String = "") -> void:
	var prefix: String = ChapterProgress.chapter_id(profile.realm)
	var enemy_id: String = "tribulation_%d" % (profile.realm + 1)
	var kind: String = "echo"
	var resolution: String = prefix + "_resolution"
	if profile.realm < 8:
		ChapterProgress.request_scene(profile, prefix + "_challenge", "challenge")
		ChapterProgress.finish_scene(profile, prefix + "_challenge")
	else:
		for purpose: String in ["revelation", "choice"]:
			ChapterProgress.request_scene(profile, "c09_" + purpose, purpose)
			ChapterProgress.finish_scene(profile, "c09_" + purpose)
		ChapterProgress.choose_final(profile, path)
		enemy_id = "final_ravak_" + path.to_lower()
		kind = "final"
		resolution = str(ChapterStory.ending(path.to_lower())["scene"])
	var attempt: Dictionary = ChapterProgress.begin_attempt(profile, kind, enemy_id)
	if path == "Defy":
		attempt = ChapterProgress.advance_final_phase(profile, attempt)
		enemy_id = "final_ravak_defy_phase_2"
	ChapterProgress.finish_attempt(profile, attempt, enemy_id, true)
	ChapterProgress.request_scene(profile, resolution, "resolution")
	ChapterProgress.finish_scene(profile, resolution)


func _finish_story_dialogue(game: GameController) -> void:
	for line: int in range(500):
		if game._story_scene_id.is_empty():
			return
		game._dialogue_box.advance()


func _click_world_tile(game: GameController, tile: Vector2i, button: MouseButton) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button
	event.position = (game._world_root.get_global_transform_with_canvas() * ((Vector2(tile) + Vector2(0.5, 0.5)) * Config.TILE_SIZE)) * Config.WORLD_RENDER_SCALE
	event.pressed = true
	get_viewport().push_input(event, true)
	var release: InputEventMouseButton = event.duplicate()
	release.pressed = false
	get_viewport().push_input(release, true)


func _walk_one(game: GameController, direction: Vector2i, action: StringName, expected_map: String) -> void:
	game._player_actor.face_direction(direction, false)
	Input.action_press(action)
	for frame: int in range(FRAME_LIMIT):
		if game._current_map.id == expected_map:
			break
		await get_tree().process_frame
	Input.action_release(action)


func _check_route_duel_return(game: GameController, campaign: TianxuCampaign) -> void:
	var profile: PlayerProfile = campaign.profile
	var settlement: String = profile.map_id
	var road_tile: Vector2i = game._exterior.outside("sword_city", "south") + Vector2i.DOWN
	game._load_world_at(road_tile)
	var duelist: NpcActor
	for npc: NpcActor in game._npcs:
		if npc.role == "world_duelist":
			duelist = npc
			break
	_check("mainland route has a Traveling Disciple for the duel", duelist != null)
	if duelist == null:
		game._visit_campaign_settlement(settlement)
		return
	var starting_slot: int = profile.time_slot
	var starting_xp: int = profile.xp
	var starting_stones: int = profile.stones
	var local_tile: Vector2i = game._player_actor.tile_pos
	game._start_world_duel(duelist)
	for frame: int in range(FRAME_LIMIT):
		if not campaign._battle._busy:
			break
		await get_tree().process_frame
	campaign._battle._state.combatants[1]["hp"] = 1
	campaign._battle._state.combatants[1]["shield"] = 0
	campaign._screen.basic_strike_requested.emit()
	for frame: int in range(FRAME_LIMIT):
		if not campaign._screen.visible:
			break
		await get_tree().process_frame
	_check("route victory shows the result over the same world tile", not campaign.visible
		and game._state == GameController.GameState.DIALOGUE and game._dialogue_box.visible
		and "Victory over Traveling Disciple" in game._dialogue_box._label.text
		and "Gained %d XP and %d Spirit Stones" % [profile.xp - starting_xp, profile.stones - starting_stones] in game._dialogue_box._label.text
		and game._current_map.id == TianxuMaps.WORLD_ID and game._player_actor.tile_pos == local_tile
		and game._saved_world_tile() == road_tile and profile.time_slot == starting_slot + 1
		and profile.xp > starting_xp and profile.stones > starting_stones and not game._can_attack_npc(duelist))
	game._dialogue_box.cancel()
	_check("closing the duel result resumes route movement", game._state == GameController.GameState.OVERWORLD
		and game._current_map.id == TianxuMaps.WORLD_ID)

	game._load_campaign_map("pass_sword_fist", Vector2i(8, 19))
	for npc: NpcActor in game._npcs:
		if npc.role != "world_duelist":
			continue
		game._start_world_duel(npc)
		for frame: int in range(FRAME_LIMIT):
			if not campaign._battle._busy:
				break
			await get_tree().process_frame
		campaign._battle._state.winner_side = 1
		campaign._battle._finish_battle()
		break
	_check("a pass defeat shows its result after recovering at the last settlement", not campaign.visible
		and game._state == GameController.GameState.DIALOGUE and game._dialogue_box.visible
		and "Defeat against Pass Duelist" in game._dialogue_box._label.text
		and game._current_map.id == settlement and game._player_actor.tile_pos == game._current_map.spawns["arrival"]
		and profile.hp == profile.get_max_hp())
	game._dialogue_box.cancel()


func _check_world_area(generator: TianxuMaps) -> void:
	var valid: bool = TianxuMaps.WORLD_SIZE == Vector2i(1280, 960)
	valid = valid and generator.anchors.size() == 48 and generator.passes.size() == 17
	for zone: int in range(TianxuMaps.DEPTH_SIDES.size()):
		var map: MapDef = generator.depth_map(zone, 1)
		valid = valid and map.get_width() == TianxuMaps.DEPTH_SIDES[zone] and map.get_height() == map.get_width()
	for id: String in generator.anchors:
		var town: MapDef = generator.settlement(id)
		var expected_size: int = 64 if id.ends_with("_city") else 32
		valid = valid and town.get_width() == expected_size and town.get_height() == expected_size and not town.locations.is_empty()
	var city: Vector2i = generator.anchors["sword_city"]
	var window: MapDef = generator.walk_window(city)
	var regenerated: TianxuMaps = TianxuMaps.new(generator.seed_value + 1, generator.places)
	var replay: MapDef = regenerated.walk_window(city)
	valid = valid and window.get_width() == 96 and window.get_height() == 96 and window.rows == replay.rows
	valid = valid and generator.anchors == regenerated.anchors and generator.passes == regenerated.passes
	for id: String in generator.anchors:
		var first: MapDef = generator.settlement(id)
		var second: MapDef = regenerated.settlement(id)
		valid = valid and first.rows == second.rows and first.locations == second.locations and first.npcs == second.npcs
	for zone: int in range(TianxuMaps.DEPTH_SIDES.size()):
		valid = valid and generator.depth_map(zone, 1).rows == regenerated.depth_map(zone, 1).rows
	_check("different encounter seeds share the same mainland, settlements, passes and Maw layouts", valid)


func _check_fixed_tile_art(game: GameController) -> void:
	var center: Vector2i = Vector2i(840, 125)
	var first: MapDef = game._world_generator.walk_window(center)
	var second: MapDef = game._world_generator.walk_window(center + Vector2i(TianxuMaps.CHUNK_SIZE, 0))
	var painted: Dictionary[Vector2i, Array] = {}
	game._map_view.render_map(first)
	var layer: TileMapLayer = game._map_view.ground_layer
	for y: int in range(center.y - 7, center.y + 8):
		for x: int in range(center.x - 13, center.x + 14):
			var world_tile: Vector2i = Vector2i(x, y)
			var local: Vector2i = world_tile - first.world_origin
			if not second.is_in_bounds(world_tile - second.world_origin):
				continue
			var code: String = first.get_tile_char(local)
			if code not in [".", "~", "s"]:
				continue
			var atlas: Vector2i = layer.get_cell_atlas_coords(local)
			var alternate: int = layer.get_cell_alternative_tile(local)
			painted[world_tile] = [layer.get_cell_source_id(local), atlas, alternate]
	game._map_view.render_map(second)
	var matches_window: bool = first.world_origin != second.world_origin and not painted.is_empty()
	for world_tile: Vector2i in painted:
		var local: Vector2i = world_tile - second.world_origin
		var atlas: Vector2i = layer.get_cell_atlas_coords(local)
		matches_window = matches_window and painted[world_tile] == [
			layer.get_cell_source_id(local), atlas, layer.get_cell_alternative_tile(local),
		]
	_check("overlapping windows preserve the placement of terrain art", matches_window)
	var river_mouth: Vector2i = game._world_generator.passes["pass_spear_sword"]["b"]
	var crossing: MapDef = game._world_generator.walk_window(river_mouth)
	game._map_view.render_map(crossing)
	var center_deck: Vector2i = river_mouth - crossing.world_origin
	var continuous_liquid: bool = false
	var water: int = game._map_view._liquid_sources["water"]
	for x: int in range(-18, 19):
		var south: Vector2i = center_deck + Vector2i(x, 0)
		var north: Vector2i = south + Vector2i.UP
		if crossing.get_tile_char(north) == "~" and crossing.get_tile_char(south) == "~":
			continuous_liquid = layer.get_cell_source_id(north) == water and layer.get_cell_source_id(south) == water
			break
	_check("a river uses the same animated surface across the two dominions", continuous_liquid)
	_check("bridge planks continue across the crossing with rails confined to the edges",
		layer.get_cell_atlas_coords(center_deck) == game._map_view._atlas_cell(MapView.Tile.WOOD_FLOOR)
		and center_deck in game._map_view._bridge_cells)
	var country_tile := Vector2i(214, 546)
	var forest_road: MapDef = game._world_generator.walk_window(country_tile)
	game._map_view.render_map(forest_road)
	var country_local: Vector2i = country_tile - forest_road.world_origin
	var surface: bool = forest_road.get_tile_char(country_local) == ":" \
		and layer.get_cell_source_id(country_local) == game._map_view._terrain_sources["wood"] \
		and layer.get_cell_atlas_coords(country_local) == Vector2i(1, 0)
	var city_pin: Vector2i = game._world_generator.anchors["wood_city"]
	var city_road: MapDef = game._world_generator.walk_window(city_pin)
	game._map_view.render_map(city_road)
	var city_local: Vector2i = city_pin - city_road.world_origin
	_check("packed earth gives way to stone where the same road reaches town", surface \
		and city_road.get_tile_char(city_local) == ":" and layer.get_cell_source_id(city_local) == 0 \
		and layer.get_cell_atlas_coords(city_local) == game._map_view._atlas_cell(MapView.Tile.PLAZA))
	game._map_view.render_map(game._current_map)


func _check_trial_deck(duels: BossDuelsScreen) -> bool:
	duels._trial_realm.select(8)
	duels._open_deck_editor()
	var editor: DeckEditor = duels._deck_editor
	var late_deck: bool = editor._realm == 7 and editor._equipped.item_count == Config.deck_size(7) \
		and editor._library.item_count == 145
	editor.hide()
	duels._trial_realm.select(0)
	duels._open_deck_editor()
	editor._equipped.select(0)
	editor._equipped.item_selected.emit(0)
	editor._remove.pressed.emit()
	var incomplete_deck: bool = editor.get_ok_button().disabled
	editor._reset_deck()
	return late_deck and incomplete_deck and _equip_boss_card(editor)


func _check_rematch_deck(duels: BossDuelsScreen) -> bool:
	duels._saved.create_default()
	duels._saved.campaign = {"clears": {"0:10": 1}}
	duels._has_campaign = true
	duels._saved_deck_valid = true
	var saved_deck: Array[String] = duels._saved.deck.duplicate()
	duels._show_roster(false)
	if duels._selected_boss == null or not duels._loadout.text.begins_with("Saved Deck"):
		return false
	duels._open_deck_editor()
	if duels._deck_editor._deck != saved_deck or not _equip_boss_card(duels._deck_editor):
		return false
	duels._start.pressed.emit()
	return duels._saved.deck == saved_deck and "fire_a1" in duels._battle._profile.deck


func _equip_boss_card(editor: DeckEditor) -> bool:
	editor._search.text = "Ember Dart"
	editor._search.text_changed.emit(editor._search.text)
	if editor._library.item_count != 1 or editor._library.get_item_metadata(0) != "fire_a1":
		return false
	editor._equipped.select(0)
	editor._library.select(0)
	editor._library.item_selected.emit(0)
	editor._replace.pressed.emit()
	if editor.get_ok_button().disabled or editor._deck[0] != "fire_a1":
		return false
	editor.confirmed.emit()
	editor.hide()
	return true


func _check_vertical_skill(stage: BattleStage, id: String, target: int, descends: bool, on_caster: bool = false) -> bool:
	var card: CardDef = CardDatabase.get_card(id)
	var timing: Vector3 = BattleStage.skill_timing(card)
	var landed: Array[bool] = [false]
	stage.play_skill(card, 1 - target, target, 1, false, 1.0, func() -> void: landed[0] = true)
	await get_tree().create_timer(timing.x + timing.y * 0.63).timeout
	var feet: Vector2 = stage._foot_positions[1 - target if on_caster else target]
	var early: Vector2 = stage._effect.position
	var valid: bool = stage._phase == BattleStage.SkillPhase.MANIFEST and not landed[0] \
		and is_equal_approx(early.x, feet.x)
	await get_tree().create_timer(timing.y * 0.24).timeout
	var late: Vector2 = stage._effect.position
	valid = valid and not landed[0] and is_equal_approx(late.x, feet.x)
	if descends:
		valid = valid and early.y < late.y and late.y < feet.y
	else:
		valid = valid and early.is_equal_approx(feet) and late.is_equal_approx(feet)
	await get_tree().create_timer(timing.y * 0.24).timeout
	var effect: Sprite2D = stage._effect
	var image: Image = effect.texture.get_image()
	var bounds := Rect2(image.get_used_rect())
	var visible_bottom: float = bounds.end.y - image.get_height() * 0.5
	var visible_center: float = bounds.get_center().x - image.get_width() * 0.5
	if effect.flip_h:
		visible_center = -visible_center
	valid = valid and landed[0] and stage._phase == BattleStage.SkillPhase.IMPACT \
		and effect.position.is_equal_approx(feet) and is_zero_approx(visible_bottom + effect.offset.y) \
		and is_zero_approx(visible_center + effect.offset.x)
	var unscaled_extent: float = (240.0 + 130.0 * stage._skill_tier) * lerpf(0.84, 1.22, stage._phase_progress)
	valid = valid and is_equal_approx(effect.scale.y * effect.texture.get_height(), unscaled_extent * 2.5)
	await get_tree().create_timer(timing.z).timeout
	return valid


func _check_release_motion(stage: BattleStage, id: String, manifests: bool, follows_ground: bool = false,
	release_flipped: bool = false) -> bool:
	var card: CardDef = CardDatabase.get_card(id)
	var timing: Vector3 = BattleStage.skill_timing(card)
	stage.play_skill(card, 0, 1, 1, false, 1.0, func() -> void: pass)
	await get_tree().create_timer(timing.x + timing.y * 0.6).timeout
	var phase: BattleStage.SkillPhase = BattleStage.SkillPhase.MANIFEST if manifests else BattleStage.SkillPhase.TRAVEL
	var effect: Vector2 = stage._effect.position
	var valid: bool = stage._phase == phase and stage._effect.flip_h == release_flipped
	if manifests:
		valid = valid and effect.is_equal_approx(stage._effect_point(1))
	else:
		valid = valid and effect.x > stage._effect_point(0).x and effect.x < stage._effect_point(1).x
		if follows_ground:
			var start: Vector2 = stage._foot_positions[0] + Vector2(58.0, 0.0)
			var end: Vector2 = stage._foot_positions[1]
			valid = valid and is_equal_approx(effect.y, lerpf(start.y, end.y, inverse_lerp(start.x, end.x, effect.x)))
	await get_tree().create_timer(timing.y * 0.48).timeout
	valid = valid and stage._phase == BattleStage.SkillPhase.IMPACT and not stage._effect.flip_h
	await get_tree().create_timer(timing.z + 0.02).timeout
	return valid


func _check_school_release_paths(stage: BattleStage) -> bool:
	for card: CardDef in CardDatabase.get_all_cards().values():
		if not SchoolCards.NAMES.has(card.school_id):
			continue
		for actor: int in range(2):
			if not await _check_skill_path(stage, card, actor):
				print("Unexpected skill motion for %s from side %d." % [card.display_name, actor])
				return false
	return true


func _check_diagonal_release(stage: BattleStage, id: String, actor: int, falls: bool) -> bool:
	var card: CardDef = CardDatabase.get_card(id)
	var timing: Vector3 = BattleStage.skill_timing(card)
	var target: int = 1 - actor
	var direction: float = 1.0 if actor == 0 else -1.0
	var contact: Vector2 = stage._foot_positions[target] if falls else stage._effect_point(target)
	var phase: BattleStage.SkillPhase = BattleStage.SkillPhase.MANIFEST if falls else BattleStage.SkillPhase.TRAVEL
	stage.play_skill(card, actor, target, 1, false, 1.0, func() -> void: pass)
	await get_tree().create_timer(timing.x + timing.y * 0.3).timeout
	var early: Vector2 = stage._effect.position
	var valid: bool = stage._phase == phase and stage._effect.flip_h == (actor == 1)
	await get_tree().create_timer(timing.y * 0.44).timeout
	var late: Vector2 = stage._effect.position
	valid = valid and stage._phase == phase and (late.x - early.x) * direction > 60.0
	valid = valid and (late.y - early.y) * (1.0 if falls else -1.0) > 35.0
	valid = valid and (contact.x - late.x) * direction > 0.0
	var image: Image = stage._effect.texture.get_image()
	var center: float = Rect2(image.get_used_rect()).get_center().x - image.get_width() * 0.5
	valid = valid and stage._effect.offset.x * direction + center < -2.0
	await get_tree().create_timer(timing.y * 0.36).timeout
	valid = valid and stage._phase == BattleStage.SkillPhase.IMPACT and is_equal_approx(stage._effect.position.x, contact.x)
	await get_tree().create_timer(timing.z).timeout
	return valid


func _check_skill_path(stage: BattleStage, card: CardDef, actor: int) -> bool:
	var effect_id: String = "sprite_art_" + card.id
	var motion: String = AssetRegistry.get_effect_motion(effect_id)
	var frames: Array[Texture2D] = AssetRegistry.get_sheet_frames(effect_id)
	var release: Dictionary = AssetRegistry.get_effect_release(effect_id, frames)
	var release_frames: Array[Texture2D] = release["frames"]
	var projectile: bool = motion == "projectile"
	var hits: int = 5 if card.power > 0.0 else 0
	var on_caster: bool = not projectile and (motion == "movement" or (hits == 0 and card.bleed_apply == 0)
		or (motion != "target" and AssetRegistry.effect_anchors_to_caster(effect_id)))
	var anchor: int = actor if on_caster else 1 - actor
	var grounded: bool = motion in ["eruption", "descent"]
	var ground_travel: bool = projectile and release["track"] == "ground"
	var rising: bool = projectile and release["track"] == "rising"
	var drop_slope: float = release["drop_slope"]
	var anchored: bool = motion not in ["projectile", "movement"]
	var release_phase: BattleStage.SkillPhase = {
		"projectile": BattleStage.SkillPhase.TRAVEL, "movement": BattleStage.SkillPhase.MOVE,
	}.get(motion, BattleStage.SkillPhase.MANIFEST)
	var origin: Vector2 = stage._foot_positions[anchor] if grounded or ground_travel else stage._effect_point(anchor)
	if rising:
		origin.y -= (stage._foot_positions[anchor].y - origin.y) * 0.48
	var direction: float = 1.0 if actor == 0 else -1.0
	var impact_flip: bool = (not anchored or drop_slope > 0.0) and actor == 1
	var release_flip: bool = (actor == 1) != bool(release["faces_left"]) if projectile or drop_slope > 0.0 else impact_flip
	var last_release_frame: int = -1
	var last_impact_frame: int = -1
	var distance_to_target: float = absf(stage._foot_positions[actor].x - origin.x)
	var saw_release: bool = false
	var saw_impact: bool = false
	var valid: bool = frames.size() == 8
	var sprite: AnimatedSprite2D = stage._fighters[actor]
	var pose: String = stage._skill_pose(card, actor)
	var anchored_cast: bool = anchored and pose.begins_with("cast") and sprite.sprite_frames.has_animation(pose)
	var landed: Array[bool] = [false]
	stage.play_skill(card, actor, 1 - actor, hits, false, 0.28, func() -> void: landed[0] = true)
	for frame_tick: int in range(45):
		if stage._phase == BattleStage.SkillPhase.NONE:
			break
		match stage._phase:
			BattleStage.SkillPhase.CHARGE:
				if grounded:
					valid = valid and stage._skill_ground.is_equal_approx(origin) and is_zero_approx(stage._effect.modulate.a)
			BattleStage.SkillPhase.TRAVEL, BattleStage.SkillPhase.MOVE, BattleStage.SkillPhase.MANIFEST:
				saw_release = true
				var frame: int = release_frames.find(stage._effect.texture)
				valid = valid and frame >= 0 and frame >= last_release_frame \
					and stage._phase == release_phase and stage._effect.flip_h == release_flip
				last_release_frame = frame
				if anchored:
					var offset: Vector2 = stage._effect.position - origin
					valid = valid and absf(offset.x - offset.y * direction * drop_slope) < 0.01
					if anchored_cast:
						valid = valid and sprite.animation == pose and sprite.frame <= 1 and not sprite.is_playing()
					if motion == "descent":
						valid = valid and stage._effect.position.y <= origin.y
					else:
						valid = valid and is_equal_approx(stage._effect.position.y, origin.y)
				elif motion == "movement":
					valid = valid and is_equal_approx(stage._effect.position.x, origin.x)
				else:
					var remaining: float = (origin.x - stage._effect.position.x) * direction
					valid = valid and remaining >= -0.01 and remaining <= distance_to_target + 0.01
					distance_to_target = remaining
			BattleStage.SkillPhase.IMPACT:
				saw_impact = true
				var frame: int = frames.find(stage._effect.texture)
				valid = valid and frame >= int(release["impact_start"]) and frame >= last_impact_frame \
					and stage._effect.position.is_equal_approx(origin) and stage._effect.flip_h == impact_flip
				last_impact_frame = frame
			_:
				valid = false
		await get_tree().process_frame
	return valid and saw_release and saw_impact and landed[0] and stage._phase == BattleStage.SkillPhase.NONE


func _check_enemy_card_contacts(battle: BattleController) -> bool:
	var original: BattleState = battle._state
	var screen: BattleScreen = battle._screen
	var stage: BattleStage = screen.battle_stage
	var valid: bool = true
	var strikes: Array[String] = ["beast_claw", "bandit_flurry", "sword_m", "blade_d2", "blade_a1"]
	var dodge_effects: Array[String] = ["thunder_m", "blade_m", "water_m"]
	var skills: Array[String] = strikes.duplicate()
	skills.append_array(dodge_effects)
	skills.append_array(["sword_a2", "sword_s2", "spear_a2", "palm_a2", "finger_s5",
		"water_a2", "thunder_a2", "earth_a2", "universal_qi_shield"])
	for id: String in skills:
		battle._state = original.clone()
		battle._state.active_side = 1
		battle._state.combatants[1]["hand"] = [id]
		battle._state.combatants[1]["qi"] = 10
		battle._state.combatants[0]["shield"] = 0
		var start_hp: int = battle._state.combatants[0]["hp"]
		var start_enemy_shield: int = battle._state.combatants[1]["shield"]
		screen.render_state(battle._state, false)
		screen._inspected_card = 0
		screen._update_hand_pose()
		var events: Array[BattleEvent] = BattleEngine.play_card(battle._state, 1, 0, battle._battle_cards, battle._rng)
		var card: CardDef = battle._battle_cards[id]
		var timing: Vector3 = BattleStage.skill_timing(card)
		battle._play_events(events)
		await get_tree().create_timer(timing.x + timing.y * 0.5).timeout
		valid = valid and screen._hand_lowered and stage._effect.texture != null and screen._player_hp_bar.value == start_hp
		if id in dodge_effects or id in ["sword_m", "blade_a1"]:
			var player_x: float = stage._foot_positions[0].x
			var enemy_x: float = stage._foot_positions[1].x
			var across: float = inverse_lerp(enemy_x, player_x, stage._effect.position.x)
			valid = valid and stage._phase == BattleStage.SkillPhase.TRAVEL and across > 0.30 and across < 0.70
		await get_tree().create_timer(timing.y * 0.57).timeout
		valid = valid and stage._phase == BattleStage.SkillPhase.IMPACT
		match id:
			"universal_qi_shield":
				valid = valid and screen._player_hp_bar.value == start_hp and screen._enemy_shield_bar.value > start_enemy_shield \
					and stage._effect.position.is_equal_approx(stage._effect_point(1))
			"sword_a2":
				valid = valid and screen._player_hp_bar.value < start_hp and stage._extra_contact_side == 0 \
					and stage._effect.position.is_equal_approx(stage._foot_positions[1])
			_:
				valid = valid and is_equal_approx(stage._effect.position.x, stage._foot_positions[0].x)
				if id in dodge_effects:
					valid = valid and screen._player_hp_bar.value == start_hp and stage._effect.flip_h \
						and SchoolCombat.stacks(battle._state.combatants[1], "evade") == 1
				else:
					valid = valid and screen._player_hp_bar.value < start_hp and stage._effect.flip_h == strikes.has(id)
		await get_tree().create_timer(timing.z + 0.3).timeout
	battle._state = original
	screen.render_state(original, true)
	stage.play_event(BattleEvent.new("damage", 1, 0, "basic_strike", 1), 0.12)
	valid = valid and stage._effect.flip_h and stage._effect.position.is_equal_approx(stage._effect_point(0))
	await get_tree().create_timer(0.15).timeout
	return valid


func _check_pixel_pack(map_view: MapView) -> void:
	var biome_art: bool = map_view._terrain_sources.size() == 21 and map_view._liquid_sources.size() == 21
	for index: int in map_view._liquid_sources.values():
		var liquid: TileSetAtlasSource = map_view.ground_layer.tile_set.get_source(index)
		biome_art = biome_art and liquid.get_tile_animation_frames_count(Vector2i.ZERO) == 4
		biome_art = biome_art and is_equal_approx(liquid.get_tile_animation_frame_duration(Vector2i.ZERO, 0), 0.5)
	_check("the terrain kits register their four-frame liquid strips", biome_art)
	var rooms: bool = map_view._interior_sources.size() == 6
	for materials: Vector2i in map_view._interior_sources.values():
		rooms = rooms and materials.x >= 0 and materials.y >= 0
	_check("all six interior themes load their floor and wall art", rooms)
	var hero: SpriteFrames = AssetRegistry.get_combat_frames("hero_male")
	var female_seed: PlayerProfile = PlayerProfile.new()
	female_seed.appearance = 1
	female_seed.realm = 7
	_check("school-specific hero poses and the Unwritten Judge use explicit replacement sheets",
		hero != null and hero.has_animation(&"attack_blade") and hero.has_animation(&"cast_fire")
		and hero.has_animation(&"guard_sword") and TianxuWorld.echo(female_seed).asset_id == "echo_of_the_seed"
		and TianxuWorld.echo(female_seed).display_name == ChapterStory.boss_name(7)
		and AssetRegistry.get_combat_frames("echo_of_the_seed") != null)


func _check_walkable_grove(game: GameController) -> void:
	var town: MapDef = game._current_map
	game._load_world_at(Vector2i(730, 389))
	var grove: MapDef = game._current_map
	var walkable: bool = false
	var solid_trunk: bool = false
	for prop: Dictionary in grove.props:
		var tile: Vector2i = prop["tile"]
		if not str(prop["asset"]).begins_with("tree_") or grove.get_tile_char(tile) != "O":
			continue
		for direction: Vector2i in TianxuMaps.CARDINAL:
			if grove.get_tile_char(tile + direction) == "F" and game._is_tile_walkable(tile + direction):
				walkable = true
				solid_trunk = not game._is_tile_walkable(tile)
		if walkable and solid_trunk:
			break
	_check("forest floor is walkable and visible tree trunks block their own tile", walkable and solid_trunk)
	game._load_campaign_map(town.id, town.spawns["start"])


func _check_fixed_map_save_recovery(game: GameController) -> void:
	var town: MapDef = game._current_map
	var saved_tile: Vector2i = game._player_actor.tile_pos
	game._restore_campaign_walk()
	_check("a safe saved town tile keeps its position", game._current_map.id == town.id and game._player_actor.tile_pos == saved_tile)
	game._profile.tile_pos = Vector2i.ZERO
	game._restore_campaign_walk()
	_check("a blocked old town tile recovers to the authored start", game._current_map.id == town.id and game._player_actor.tile_pos == town.spawns["start"])
	game._profile.campaign["walk_map"] = TianxuMaps.WORLD_ID
	game._profile.campaign["world_x"] = -1
	game._profile.campaign["world_y"] = -1
	game._restore_campaign_walk()
	_check("an invalid mainland save recovers to the town approach", game._current_map.id == TianxuMaps.WORLD_ID
		and game._can_restore_walk_tile(game._player_actor.tile_pos)
		and game._saved_world_tile() == game._exterior.outside(town.id, "south"))
	game._load_campaign_map(town.id, saved_tile)


func _check_overworld_art(game: GameController) -> void:
	var valid: bool = not OverworldArt.PROFILES.is_empty()
	for id: String in OverworldArt.PROFILES:
		var profile: Array = OverworldArt.PROFILES[id]
		var crop: Rect2i = profile[0]
		var art: Texture2D = AssetRegistry.get_texture("sprite_" + id)
		if art == null or not Rect2i(Vector2i.ZERO, Vector2i(art.get_size())).encloses(crop):
			valid = false
		if not crop.grow(1).has_point(profile[1]) or int(profile[2]) < 1:
			valid = false
	_check("static overworld sprites have valid source crops and contact points", valid)
	var gate_crop: Rect2i = OverworldArt.PROFILES["paifang_frontal"][0]
	var frontal: Image = AssetRegistry.get_texture("sprite_paifang_frontal").get_image()
	_check("the frontal paifang profile matches the new sprite bounds", gate_crop == frontal.get_used_rect()
		and game._player_actor.position == (Vector2(game._player_actor.tile_pos) + OverworldArt.CELL_CONTACT) * Config.TILE_SIZE)
	var left: Rect2i = frontal.get_region(Rect2i(0, 50, 48, 23)).get_used_rect()
	var right: Rect2i = frontal.get_region(Rect2i(48, 50, 48, 23)).get_used_rect()
	_check("the village gate has an open center and two level stone feet",
		left.end.y == right.end.y and frontal.get_pixel(48, 62).a == 0.0)


func _check_overworld_fixture(game: GameController, campaign: TianxuCampaign) -> void:
	var town: MapDef = game._current_map
	var sign: Vector2i = town.spawns["directory"] - Vector2i.DOWN
	var slots: int = game._profile.time_slot
	game._load_campaign_map(town.id, sign + Vector2i.DOWN)
	game._player_actor.face_direction(Vector2i.UP, false)
	game._try_interact()
	_check("reading a sign through Interact opens dialogue without spending a slot",
		game._state == GameController.GameState.DIALOGUE and game._profile.time_slot == slots)
	game._dialogue_box.cancel()
	game._enter_overworld()
	game._show_campaign_panel("Travel")
	var layout: HBoxContainer = campaign._list.get_child(1)
	var atlas: TianxuAtlas = layout.get_child(0)
	await get_tree().process_frame
	_check("the travel atlas marks the current dominion and settlement",
		atlas.selected == "sword" and atlas.player_tile == game._world_generator.anchors[town.id])
	var press: InputEventMouseButton = InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = atlas._screen_point(Vector2(game._world_generator.anchors["water_city"]))
	atlas._gui_input(press)
	_check("choosing a dominion changes the map selection without traveling",
		campaign._travel_school == "water" and game._profile.map_id == town.id and game._profile.time_slot == slots)
	game._resume_campaign_walk()
	game._load_campaign_map(town.id, town.spawns["start"])


func _check_campaign_service_placement(game: GameController, campaign: TianxuCampaign) -> void:
	var town: MapDef = game._current_map
	var slots: int = game._profile.time_slot
	game._show_campaign_panel("Settlement")
	var directory: HBoxContainer = campaign._list.get_child(1) as HBoxContainer
	var atlas: TownDirectoryMap = directory.get_child(0) as TownDirectoryMap if directory != null else null
	_check("town directory offers map pins and campaign commands stay in the header",
		atlas != null and atlas._pins.size() >= 8
		and campaign._game_menu.get_item_text(0) == "Save Story"
		and campaign._game_menu.get_item_text(1) == "Title Screen"
		and campaign._close_button.text == "×")
	campaign._close_button.pressed.emit()
	_check("campaign close returns to the same map without spending a slot",
		game._state == GameController.GameState.OVERWORLD and game._current_map == town and game._profile.time_slot == slots)
	game._show_campaign_panel("Settlement")
	await get_tree().process_frame
	directory = campaign._list.get_child(1) as HBoxContainer
	atlas = directory.get_child(0) as TownDirectoryMap
	for tile: Vector2i in atlas._pins:
		if atlas._pins[tile] == "Meditation Hall":
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = true
			click.position = atlas._center_for(tile, atlas._map_rect())
			atlas._on_map_input(click)
			break
	_check("selecting a town destination returns to walking with its entrance marked",
		game._state == GameController.GameState.OVERWORLD and game._wayfinding.target_text == "Meditation Hall")
	campaign.town_waypoint_requested.emit("")
	var meditation_id: String = ""
	for id: String in town.locations:
		if town.locations[id]["name"] == "Meditation Hall":
			meditation_id = id
			break
	var room: MapDef = game._campaign_map(meditation_id)
	game._load_campaign_map(room.id, room.spawns["arrival"])
	game._open_npc_interaction(game._npcs[0])
	game._talk_to_npc()
	var meditate: Button = campaign._list.get_child(0) as Button
	_check("Meditation Hall offers cultivation locally",
		campaign._section == "Cultivation" and meditate != null and meditate.text == "Meditate")
	campaign._close_button.pressed.emit()
	game._load_campaign_map(town.id, town.spawns["start"])


func _check_building_door(game: GameController) -> void:
	var town: MapDef = game._current_map
	var interior_id: String = town.id + "@0"
	var entrance: Dictionary = town.locations[interior_id]
	var door: Vector2i = entrance["door"]
	var doorstep: Vector2i = entrance["outside"]
	var building: Dictionary = town.landmarks[0]
	game._load_campaign_map(town.id, doorstep)
	var foot: Vector2 = (Vector2(door) + OverworldArt.CELL_CONTACT) * Config.TILE_SIZE
	var sprite: Sprite2D
	for candidate: Sprite2D in game._map_view._props.get_children():
		if (candidate.position + game._map_view._props.position).is_equal_approx(foot):
			sprite = candidate
			break
	_check("the rendered façade is anchored at its service entrance", sprite != null)
	if sprite == null:
		return
	var painted_entrance: Vector2 = sprite.position + game._map_view._props.position + (sprite.offset + (building["threshold"] as Vector2)
		* sprite.texture.get_size() - sprite.texture.get_size() * 0.5) * sprite.scale
	var painted_tile: Vector2i = Vector2i((painted_entrance / Config.TILE_SIZE).floor())
	_check("painted door and warp share the same tile with a walkable doorstep",
		painted_tile == door and town.get_tile_char(door) == "D" and town.get_tile_char(doorstep) == ":"
		and town.warps[town.pos_key(door)]["target_map"] == interior_id)
	var door_layer: TileMapLayer = game._map_view.ground_layer
	var street: TileMapLayer = game._map_view._surface_layer
	var draw_offset: Vector2i = game._map_view._view_offset
	if street.get_cell_source_id(door - draw_offset) >= 0:
		door_layer = street
	_check("front-facing building rests on the same paving as the street",
		building["asset"] == "building_sword" and door_layer.get_cell_atlas_coords(door - draw_offset) == street.get_cell_atlas_coords(doorstep - draw_offset)
		and is_equal_approx(painted_entrance.y + 1.0, doorstep.y * Config.TILE_SIZE))
	game._load_campaign_map(town.id, doorstep + Vector2i.RIGHT)
	game._begin_approach(door + Vector2i.UP)
	for frame: int in range(FRAME_LIMIT):
		if game._current_map.id == interior_id and not game._input_locked:
			break
		await get_tree().process_frame
	_check("clicking the building front walks to the entrance and loads the interior", game._current_map.id == interior_id)
	if game._current_map.id == interior_id:
		await _walk_one(game, Vector2i.DOWN, &"move_down", town.id)
		for frame: int in range(FRAME_LIMIT):
			if not game._input_locked:
				break
			await get_tree().process_frame
		_check("walking out of the building returns to the same doorstep", game._player_actor.tile_pos == doorstep)
	else:
		game._cancel_approach()
	game._load_campaign_map(town.id, town.spawns["start"])


func _check_portrait_layout(game: GameController) -> void:
	var hero: Texture2D = AssetRegistry.sprite_preview("hero_male")
	var mentor: Texture2D = AssetRegistry.sprite_preview("mentor")
	_check("the male hero preview uses the clean neutral portrait", hero != null
		and hero.resource_path.ends_with("hero_male_portrait_neutral.png") and hero.get_size() == Vector2(256, 256))
	var interaction: NpcInteraction = game._npc_interaction
	interaction.show_npc("Traveling Disciple", false, mentor)
	await get_tree().process_frame
	_check("NPC interaction puts the caption below the portrait, beside the buttons",
		_portrait_has_caption_below_art(interaction._portrait, "Traveling Disciple")
		and interaction._talk.get_global_rect().end.x < interaction._portrait.get_global_rect().position.x
		and interaction._attack.disabled)
	interaction.hide()

	var dialogue: DialogueBox = game._dialogue_box
	dialogue.start_dialogue(["The roads are clear."], "Traveling Disciple", "Aster", mentor, hero)
	await get_tree().process_frame
	var listener: Rect2 = dialogue._left_portrait.get_global_rect()
	var speaker: Rect2 = dialogue._right_portrait.get_global_rect()
	var panel: Rect2 = dialogue._panel.get_global_rect()
	var viewport: Rect2 = dialogue.get_viewport_rect()
	_check("dialogue fills the bottom edge and docks both sprites directly above it",
		is_equal_approx(panel.position.x, viewport.position.x)
		and is_equal_approx(panel.end.x, viewport.end.x) and is_equal_approx(panel.end.y, viewport.end.y)
		and is_equal_approx(listener.end.y, panel.position.y + 2.0)
		and is_equal_approx(speaker.end.y, panel.position.y + 2.0)
		and dialogue._left_name.visible and dialogue._left_name.text == "Aster"
		and dialogue._right_name.visible and dialogue._right_name.text == "Traveling Disciple")
	_check("dialogue mirrors right-facing speakers and keeps left-facing speakers inward",
		not dialogue._left_portrait.flip_h and dialogue._right_portrait.flip_h)
	_check("ordinary NPC dialogue dims the listening hero",
		dialogue._left_portrait.modulate == DialogueBox.LISTENER_TINT and dialogue._right_portrait.modulate == Color.WHITE)
	dialogue.start_dialogue(["The roads are clear."], "Village Elder", "Aster",
		AssetRegistry.sprite_preview("village_elder"), hero)
	_check("the updated elder portrait faces inward", dialogue._right_portrait.flip_h)
	dialogue.start_dialogue(["The roads are clear."], "Traveling Disciple")
	_check("dialogue still names a speaker whose portrait is missing", dialogue._right_name.visible
		and dialogue._right_name.text == "Traveling Disciple" and not dialogue._right_portrait.visible)
	dialogue.cancel()


func _check_dialogue_facing(game: GameController) -> void:
	var player: PlayerActor = game._player_actor
	var npc: NpcActor = NpcActor.new()
	game._world_root.add_child(npc)
	npc.configure({"id": "facing_test", "name": "Gao LuoBai", "asset_id": "notice_board_clerk",
		"pos": player.tile_pos + Vector2i.UP, "dialogue": ["The roads are clear near Starcut."]})
	var facing: bool = true
	for direction: Vector2i in TianxuMaps.CARDINAL:
		npc.place_at_tile(player.tile_pos + direction)
		game._open_npc_interaction(npc)
		game._talk_to_npc()
		facing = facing and game._dialogue_box.visible and player.facing_dir == direction and npc.facing_dir == -direction
		facing = facing and player.sprite.frame == 0 and not player.sprite.is_playing()
		facing = facing and npc.sprite.frame == 0 and not npc.sprite.is_playing()
		game._dialogue_box.cancel()
		facing = facing and player.sprite.is_playing() and npc.sprite.is_playing()
	_check("map actors face each other and use stable idle frames during dialogue", facing)
	npc.queue_free()
	var frames: SpriteFrames = AssetRegistry.get_field_frames("hero_male")
	var walk_count: int = frames.get_frame_count(&"walk_up")
	var full_size: bool = walk_count == 4 and frames.get_frame_count(&"idle_up") > 1 and frames.get_animation_loop(&"idle_up")
	var height: int = frames.get_frame_texture(&"walk_up", 0).get_image().get_used_rect().size.y
	for index: int in range(walk_count):
		var bounds: Rect2i = frames.get_frame_texture(&"walk_up", index).get_image().get_used_rect()
		full_size = full_size and bounds.size.y > 180 and absi(bounds.size.y - height) < 35
	_check("upward movement and idle play correctly sized replacement frames", full_size)


func _portrait_has_caption_below_art(frame: PanelContainer, name_text: String) -> bool:
	var art: TextureRect = frame.get_node("Content/PortraitArt")
	var caption: Label = frame.get_node("Content/Caption")
	return frame.is_visible_in_tree() and art.texture != null and caption.text == name_text \
		and art.get_global_rect().end.y <= caption.get_global_rect().position.y


func _check(label: String, passed: bool) -> void:
	print("%s: %s" % ["PASS" if passed else "FAIL", label])
	_failed = _failed or not passed


func _check_fighter_layout(screen: BattleScreen) -> bool:
	var ground: Vector2 = BattleBackdrops.ground_placement(screen._backdrop_id)
	var painting: Rect2 = screen._backdrop.get_global_rect()
	var painted_floor: float = painting.position.y + painting.size.y * ground.y
	var buttons: Array[Button] = [screen._strike_btn, screen._end_turn_btn]
	for side: int in range(buttons.size()):
		var sprite: AnimatedSprite2D = screen.battle_stage._fighters[side]
		var frame: Texture2D = sprite.sprite_frames.get_frame_texture(&"idle", 0)
		var bounds: Rect2 = Rect2(frame.get_image().get_used_rect())
		bounds.position -= frame.get_size() * 0.5
		if sprite.flip_h:
			bounds.position.x = -bounds.end.x
		bounds.position = sprite.to_global(bounds.position)
		bounds.size *= sprite.scale
		if not screen.get_global_rect().encloses(bounds) or bounds.size.y < (240.0 if side == 0 else 180.0):
			return false
		var button: Rect2 = buttons[side].get_global_rect()
		var painted_edge: float = painting.position.x + painting.size.x * (ground.x if side == 0 else 1.0 - ground.x)
		var expected_x: float = maxf(button.get_center().x, painted_edge) if side == 0 else minf(button.get_center().x, painted_edge)
		if absf(bounds.get_center().x - expected_x) > 1.0:
			return false
		if absf(bounds.end.y - painted_floor) > 1.0 or bounds.end.y >= button.position.y:
			return false
	return true

func _check_backdrop_standing_areas(screen: BattleScreen) -> bool:
	var previous: String = screen._backdrop_id
	var valid: bool = true
	for id: String in ["BB02-06", "BB09-07", "BB06-02", "missing-battleback"]:
		screen.set_background(id)
		valid = _check_fighter_layout(screen) and valid
		if id == "BB02-06":
			var feet: Array[Vector2] = screen.battle_stage._foot_positions.duplicate()
			valid = valid and feet[0].x > screen._strike_btn.get_global_rect().get_center().x
			screen._apply_hand_pose(1.0)
			valid = valid and feet == screen.battle_stage._foot_positions
			screen._apply_hand_pose(0.0)
	valid = valid and screen._backdrop_id == BattleBackdrops.ARENA
	screen.set_background(previous)
	return valid


func _check_enemy_hand(state: BattleState) -> bool:
	var screen := BattleScreen.new()
	add_child(screen)
	screen.show()
	var played: Array[int] = []
	screen.card_play_requested.connect(func(index: int) -> void: played.append(index))
	state.active_side = 1
	screen.render_state(state, false)
	await screen._hand_tween.finished
	var card: CardView = screen._hand_box.get_child(0)
	var tucked: bool = is_zero_approx(card.rotation) and is_equal_approx(screen._hand_pose, 1.0)
	card._play_button.pressed.emit()
	await screen._hand_tween.finished
	var inspected: bool = is_zero_approx(screen._hand_pose) and not is_zero_approx(card.rotation)
	screen.render_state(state, false)
	card._play_button.pressed.emit()
	await screen._hand_tween.finished
	var retucked: bool = is_equal_approx(screen._hand_pose, 1.0)
	state.active_side = 0
	screen.render_state(state, true)
	await screen._hand_tween.finished
	var restored: bool = is_zero_approx(screen._hand_pose)
	screen.queue_free()
	return tucked and inspected and retucked and restored and played.is_empty()


func _check_status_icons(screen: BattleScreen) -> bool:
	var fighter: Dictionary = {"statuses": {}, "shield": 50}
	for school: String in SchoolCombat.RULES:
		SchoolCombat.add(fighter, SchoolCombat.enemy_status(school), 1, 8)
		SchoolCombat.add(fighter, SchoolCombat.self_status(school), 1, 8)
	SchoolCombat.add(fighter, "bleed", 2, Config.BLEED_MAX_STACKS)
	for key: String in ["evade", "freeze", "freeze_immunity"]:
		SchoolCombat.add(fighter, key, 1, 1)
	screen._render_statuses(screen._player_statuses, fighter, Config.WRATH_START_ROUND)
	var paths: Dictionary = {}
	var bleed_count: String = ""
	for child: Node in screen._player_statuses.get_children():
		var icon: TextureRect = child as TextureRect
		if icon == null or icon.texture == null:
			return false
		paths[icon.texture.resource_path] = true
		if not icon.tooltip_text.contains("\n"):
			return false
		if icon.texture.resource_path.ends_with("/bleed.png"):
			bleed_count = (icon.get_child(0) as Label).text
	screen._render_statuses(screen._enemy_statuses, {"statuses": {}, "shield": 0}, 1)
	return paths.size() == 28 and bleed_count == "3" and not screen._enemy_statuses.visible
