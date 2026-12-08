extends Node

class CampaignHarness:
	extends TianxuCampaign
	var launched: Array[String] = []

	func _init(player: PlayerProfile) -> void:
		profile = player
		_cultivation = CultivationController.new()
		_cultivation.bind_profile(profile)
		add_child(_cultivation)
		_battle = BattleController.new()
		add_child(_battle)
		_screen = BattleScreen.new()
		_screen.hide()
		add_child(_screen)
		_hub = MarginContainer.new()
		add_child(_hub)

	func _render() -> void:
		pass

	func _checkpoint_story() -> bool:
		return true

	func _request_story_scene(scene_id: String, purpose: String, _from_world: bool = false) -> bool:
		return ChapterProgress.request_scene(profile, scene_id, purpose)

	func resume_story_scene() -> bool:
		return not pending_story_scene().is_empty()

	func _begin_battle() -> void:
		if not _encounter.is_empty():
			launched.append((_encounter["enemy"] as EnemyGenome).id)


var _failed: int = 0
var _checks: int = 0


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	_test_all_realm_gates()
	_test_wrong_and_repeated_events()
	_test_optional_quests_and_stage_advancement()
	_test_migration_and_pending_scenes()
	_test_save_service_checkpoint()
	_test_final_paths()
	_test_deadline_paths()
	_test_story_catalog_and_visibility()
	print("%s: chapter progression (%d checks, %d failures)" % ["PASS" if _failed == 0 else "FAIL", _checks, _failed])
	get_tree().quit(0 if _failed == 0 else 1)


func _expect(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failed += 1
		push_error("FAIL: " + label)


func _player(realm: int = 0) -> PlayerProfile:
	var player: PlayerProfile = PlayerProfile.new()
	TianxuCampaign.begin_profile(player, "sword", "Balanced", "Aster 雨", 1)
	player.realm = realm
	player.campaign["harvest_start"] = player.total_days
	player.campaign["prologue_done"] = true
	player.campaign["world_seed"] = "740234"
	return player


func _scene(player: PlayerProfile, suffix: String, purpose: String) -> void:
	var id: String = ChapterProgress.chapter_id(player.realm) + "_" + suffix
	_expect(ChapterProgress.request_scene(player, id, purpose), "request " + id)
	_expect(ChapterProgress.finish_scene(player, id) == purpose, "complete " + id)


func _first_three(player: PlayerProfile) -> void:
	_scene(player, "briefing", "briefing")
	_scene(player, "expedition", "expedition")
	var enemy_id: String = "story_mission_" + ChapterProgress.chapter_id(player.realm)
	var token: Dictionary = ChapterProgress.begin_attempt(player, "story_mission", enemy_id)
	_expect(not token.is_empty(), "dedicated mission starts")
	_expect(ChapterProgress.finish_attempt(player, token, enemy_id, true), "dedicated mission victory")
	_scene(player, "testimony", "testimony")


func _prepare_gate(campaign: CampaignHarness) -> void:
	var player: PlayerProfile = campaign.profile
	player.stage = 2
	player.xp = player.get_stage_max_xp()
	player.bottleneck = true
	var options: Array[String] = campaign._path_options()
	player.next_gate_choice = options[0] if not options.is_empty() else ""
	player.campaign["quests"]["seclusion_%d" % player.realm] = true
	player.campaign["quests"]["audience_%d" % player.realm] = true
	player.campaign["quests"]["scribe"] = true
	for item: String in campaign._gate_items():
		player.add_item(item, int(campaign._gate_items()[item]))


func _round_trip(player: PlayerProfile) -> PlayerProfile:
	var restored: PlayerProfile = PlayerProfile.new()
	restored.from_dict(JSON.parse_string(JSON.stringify(player.to_dict())))
	return restored


func _test_all_realm_gates() -> void:
	for realm: int in range(8):
		var player: PlayerProfile = _player(realm)
		var campaign: CampaignHarness = CampaignHarness.new(player)
		_prepare_gate(campaign)
		var initial_bag: Dictionary = player.bag.duplicate(true)
		_expect(not campaign._win_echo() and player.realm == realm and player.bag == initial_bag,
			"realm %d cannot ascend before main quests" % realm)
		_first_three(player)
		_expect(campaign._gate_blocker(true).is_empty(), "current chapter prerequisites unlock its boss")
		var enemy: EnemyGenome = TianxuWorld.echo(player)
		_expect(enemy.id == "tribulation_%d" % (realm + 1) and enemy.realm == realm + 1,
			"boss target stat realm does not change current chapter ownership")
		_scene(player, "challenge", "challenge")
		var token: Dictionary = ChapterProgress.begin_attempt(player, "echo", enemy.id)
		_expect(not token.is_empty(), "chapter boss starts before whole chapter completion")
		_expect(ChapterProgress.finish_attempt(player, token, enemy.id, false), "chapter boss loss is recorded")
		_expect(ChapterProgress.completed_quests(player) == 3 and player.bag == initial_bag, "loss keeps materials and leaves boss quest incomplete")
		token = ChapterProgress.begin_attempt(player, "echo", enemy.id)
		_expect(ChapterProgress.finish_attempt(player, token, enemy.id, true), "matching boss victory completes quest four")
		_expect(not ChapterProgress.finish_attempt(player, token, enemy.id, true), "duplicate boss callback is rejected")
		_expect(not campaign._win_echo() and player.realm == realm and player.bag == initial_bag,
			"victory still requires chapter resolution before resource spend")
		var resolution: String = ChapterProgress.chapter_id(realm) + "_resolution"
		_expect(ChapterProgress.request_scene(player, resolution, "resolution"), "resolution follows boss victory")
		var restored: PlayerProfile = _round_trip(player)
		_expect(ChapterProgress.pending_scene(restored) == resolution and ChapterProgress.completed_quests(restored) == 4,
			"save/load resumes resolution without refighting boss")
		campaign.free()
		campaign = CampaignHarness.new(restored)
		var ordering: Dictionary = {"ok": true}
		var observe_order: Callable = func() -> void:
			if restored.realm > realm and not ChapterProgress.chapter_completed(restored, realm):
				ordering["ok"] = false
		restored.stats_changed.connect(observe_order)
		campaign.complete_story_scene(resolution)
		_expect(restored.realm == realm + 1 and restored.stage == 0 and ChapterProgress.chapter_completed(restored, realm),
			"resolution completes current chapter before exactly one realm ascent")
		_expect(bool(ordering["ok"]), "realm-change observers see completed source chapter")
		restored.stats_changed.disconnect(observe_order)
		_expect(ChapterProgress.completed_quests(restored) == 0 and not ChapterProgress.identity_revealed(restored),
			"destination chapter starts uncompleted and unrevealed")
		_expect(bool(restored.campaign["story_flags"].get("echo_%d" % (realm + 1), false)), "legacy rematch flag retained")
		for item: String in initial_bag:
			if item != "stage_pill":
				_expect(restored.get_item_count(item) == 0, "gate resource consumed once: " + item)
		var after: Dictionary = restored.to_dict()
		campaign.complete_story_scene(resolution)
		_expect(not campaign._win_echo() and restored.to_dict() == after, "duplicate resolution/ascent is side-effect free")
		campaign.free()


func _test_wrong_and_repeated_events() -> void:
	var player: PlayerProfile = _player()
	_expect(ChapterProgress.finish_scene(player, "c01_briefing").is_empty(), "unsolicited scene callback rejected")
	_expect(not ChapterProgress.request_scene(player, "c02_briefing", "briefing"), "future chapter scene rejected")
	_expect(not ChapterProgress.request_scene(player, "c01_resolution", "resolution"), "resolution cannot be skipped to")
	_scene(player, "briefing", "briefing")
	_scene(player, "expedition", "expedition")
	_expect(ChapterProgress.begin_attempt(player, "hunt", "story_mission_c01").is_empty(), "ordinary hunt cannot masquerade as story mission")
	_expect(ChapterProgress.begin_attempt(player, "story_mission", "maw_1_4_sword").is_empty(), "wrong mission enemy cannot award a quest")
	var token: Dictionary = ChapterProgress.begin_attempt(player, "story_mission", "story_mission_c01")
	var forged: Dictionary = token.duplicate(true)
	forged["serial"] = int(token["serial"]) + 1
	_expect(not ChapterProgress.finish_attempt(player, forged, "story_mission_c01", true), "wrong transaction rejected")
	_expect(not ChapterProgress.finish_attempt(player, token, "story_mission_c02", true), "wrong chapter enemy rejected")
	_expect(ChapterProgress.completed_quests(player) == 1, "wrong callbacks award no mission progress")
	var restored: PlayerProfile = _round_trip(player)
	ChapterProgress.clear_interrupted_attempt(restored)
	var retry: Dictionary = ChapterProgress.begin_attempt(restored, "story_mission", "story_mission_c01")
	_expect(int(retry.get("serial", 0)) > int(token["serial"]), "load retry receives a fresh transaction")
	_expect(not ChapterProgress.finish_attempt(restored, token, "story_mission_c01", true), "stale pre-load victory rejected")
	_expect(ChapterProgress.finish_attempt(restored, retry, "story_mission_c01", true), "new attempt remains finishable")
	_expect(ChapterProgress.completed_quests(restored) == 2, "dedicated victory unlocks testimony only")


func _test_optional_quests_and_stage_advancement() -> void:
	var player: PlayerProfile = _player()
	var campaign: CampaignHarness = CampaignHarness.new(player)
	_prepare_gate(campaign)
	for id: String in TianxuQuests.OBJECTIVES:
		player.campaign["quests"][id] = 999
		player.campaign["unlock_cards"][id] = true
	player.campaign["story_flags"]["echo_1"] = true
	player.campaign["quests"]["seclusion_0"] = false
	_expect(not campaign._gate_blocker(true).is_empty(), "art, old boss flags, and preparation cannot substitute for main quests")
	_first_three(player)
	_expect(not campaign._gate_blocker(true).is_empty(), "false-valued seclusion does not complete preparation")
	player.campaign["quests"]["seclusion_0"] = true
	player.next_gate_choice = "Unknown path"
	_expect(not campaign._gate_blocker(true).is_empty(), "invalid path cannot index a free bonus")
	player.stage = 0
	player.bottleneck = true
	player.stones = 100000
	player.add_item("stage_pill", 5)
	player.breakthrough_fail_count = 3
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 17
	campaign._cultivation.attempt_stage_breakthrough(rng)
	_expect(player.stage == 1 and player.realm == 0, "ordinary stage advancement stays available inside an incomplete chapter")
	var before: Dictionary = player.to_dict()
	campaign._cultivation.complete_realm_breakthrough(WorldCatalog.build_realms())
	_expect(player.to_dict() == before, "generic cultivation route cannot bypass campaign chapter gate")
	campaign.free()


func _test_migration_and_pending_scenes() -> void:
	for realm: int in range(9):
		var old: Dictionary = _player(realm).to_dict()
		old["campaign"].erase("chapter_state")
		old["campaign"]["quests"] = {"sword_s3": 2, "seclusion_%d" % realm: true}
		old["campaign"]["story_flags"] = {"second_truth": true}
		old["campaign"]["path"] = "Defy"
		old["total_days"] = 81
		var restored: PlayerProfile = PlayerProfile.new()
		restored.from_dict(old)
		for earlier: int in range(realm):
			_expect(ChapterProgress.chapter_completed(restored, earlier), "legacy save acknowledges earlier realms")
		_expect(ChapterProgress.completed_quests(restored) == 0 and not ChapterProgress.identity_revealed(restored),
			"legacy current realm/second truth fabricate no current quest or reveal")
		_expect(restored.campaign["quests"]["sword_s3"] == 2 and restored.given_name == "Aster 雨" and restored.appearance == 1,
			"migration preserves art counters and chosen identity")
		_expect(restored.total_days == 81 and restored.campaign["harvest_start"] == 1 and restored.campaign["path"] == "",
			"migration preserves clock and requires a newly informed final choice")
	var completed: Dictionary = _player(8).to_dict()
	completed["campaign"].erase("chapter_state")
	completed["campaign"]["result"] = "The Sovereign"
	completed["ending"] = "The Sovereign"
	completed["campaign"]["sovereign"] = true
	var survivor: PlayerProfile = PlayerProfile.new()
	survivor.from_dict(completed)
	_expect(survivor.ending == "defy" and survivor.get_stage_index() == 28, "completed legacy ending/free roam is preserved")
	_expect(ChapterProgress.completed_quests(survivor, 8) == 0 and not ChapterProgress.identity_revealed(survivor)
		and not ChapterProgress.scene_seen(survivor, "c09_revelation"), "legacy ending does not invent viewing the rewritten final quest")
	var damaged: PlayerProfile = _player()
	ChapterProgress.state(damaged)["scenes"]["missing_scene"] = true
	ChapterProgress.state(damaged)["pending_scene"] = {"id": "missing_scene", "realm": 0, "purpose": "replay"}
	ChapterProgress.normalize(damaged)
	_expect(ChapterProgress.pending_scene(damaged).is_empty(), "unknown pending scene cannot strand a loaded game")
	ChapterProgress.state(damaged)["pending_scene"] = {"id": "c09_revelation", "realm": 0, "purpose": "revelation"}
	ChapterProgress.normalize(damaged)
	_expect(ChapterProgress.pending_scene(damaged).is_empty(), "wrong-realm revelation cannot survive load")
	_expect(ChapterProgress.ending_id("The Last Lantern") == "bind" and ChapterProgress.ending_id("The Beast Throne") == "obey",
		"legacy ending unlock IDs remain recognized")


func _test_save_service_checkpoint() -> void:
	var player: PlayerProfile = _player()
	_first_three(player)
	_expect(ChapterProgress.request_scene(player, "c01_challenge", "challenge"), "save fixture has pending chapter scene")
	_expect(SaveService.save_game(player), "first complete checkpoint writes")
	var loaded: PlayerProfile = PlayerProfile.new()
	_expect(SaveService.load_game(loaded) and ChapterProgress.pending_scene(loaded) == "c01_challenge"
		and ChapterProgress.completed_quests(loaded) == 3, "real save service restores pending scene and quest state")
	player.stones += 17
	_expect(SaveService.save_game(player), "replacement checkpoint overwrites previous save")
	_expect(SaveService.load_game(loaded) and loaded.stones == player.stones, "replacement checkpoint remains readable")
	var payload: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Config.SAVE_PATH))
	_expect(int(payload["version"]) == 2 and not FileAccess.file_exists(Config.SAVE_PATH + ".tmp"),
		"save envelope stays version two and replacement finishes cleanly")


func _battle_result(campaign: CampaignHarness, won: bool) -> BattleState:
	var state: BattleState = BattleState.new()
	state.battle_over = true
	state.winner_side = 0 if won else 1
	state.round_number = 4
	state.combatants = [{"hp": campaign.profile.get_max_hp()}, {}]
	campaign._battle._state = state
	return state


func _test_final_paths() -> void:
	for path: String in ["Defy", "Bind", "Obey"]:
		var player: PlayerProfile = _player(8)
		player.stage = 2
		var campaign: CampaignHarness = CampaignHarness.new(player)
		campaign._start_final()
		_expect(campaign._encounter.is_empty() and ChapterProgress.pending_scene(player).is_empty(), "Half Step alone cannot bypass final chapter quests")
		_first_three(player)
		_expect(not ChapterProgress.choose_final(player, path), "ending choice is locked before revelation")
		campaign._start_final()
		_expect(ChapterProgress.pending_scene(player) == "c09_revelation" and not ChapterProgress.identity_revealed(player), "final quest begins without pre-awarding revelation")
		var restored: PlayerProfile = _round_trip(player)
		campaign.free()
		campaign = CampaignHarness.new(restored)
		_expect(ChapterProgress.pending_scene(restored) == "c09_revelation" and not ChapterProgress.identity_revealed(restored), "interrupted reveal resumes from saved scene")
		campaign.complete_story_scene("c09_revelation")
		_expect(ChapterProgress.identity_revealed(restored) and ChapterProgress.pending_scene(restored) == "c09_choice", "only completed final reveal unlocks witness discussion")
		_expect(not ChapterProgress.choose_final(restored, path), "choice is locked until witnesses finish")
		campaign.complete_story_scene("c09_revelation")
		_expect(ChapterProgress.pending_scene(restored) == "c09_choice", "duplicate reveal callback cannot skip choice scene")
		campaign.complete_story_scene("c09_choice")
		campaign.choose_final_path(path)
		var boss: EnemyGenome = campaign._encounter.get("enemy")
		_expect(boss != null and boss.id == "final_ravak_" + path.to_lower()
			and boss.display_name == "Ravak, the Myriad Beast God" and boss.asset_id == "ravak", path + " confronts Ravak")
		_expect(not ChapterProgress.choose_final(restored, "Bind" if path != "Bind" else "Defy"), "informed ending choice is stable during confrontation")
		var wrong: BattleState = BattleState.new()
		campaign._resolve_battle(true, wrong, [])
		_expect(ChapterProgress.completed_quests(restored) == 3, "unrelated battle callback cannot win the finale")
		campaign._resolve_battle(true, _battle_result(campaign, true), [])
		if path == "Defy":
			_expect(ChapterProgress.completed_quests(restored) == 3 and campaign._encounter.get("phase") == 2, "Defy phase one does not complete final boss quest")
			boss = campaign._encounter["enemy"]
			_expect(boss.id == "final_ravak_defy_phase_2" and boss.display_name == "Ravak, the Myriad Beast God", "Defy phase two preserves stable final identity")
			campaign._resolve_battle(true, _battle_result(campaign, true), [])
		_expect(ChapterProgress.completed_quests(restored) == 4 and restored.ending.is_empty(), "final victory awaits ending resolution")
		var resolution: String = ChapterProgress.pending_scene(restored)
		_expect(resolution == "c09_ending_" + path.to_lower(), "ending resolution follows chosen oath")
		campaign.complete_story_scene(resolution)
		_expect(restored.ending == path.to_lower() and ChapterProgress.chapter_completed(restored, 8) and restored.realm == 8,
			"final resolution completes chapter nine without a tenth realm")
		_expect(restored.get_stage_index() == (28 if path == "Defy" else 27), "ending retains appropriate Half Step or Sovereign state")
		var final_state: Dictionary = restored.to_dict()
		campaign.complete_story_scene(resolution)
		_expect(not campaign._win_final() and restored.to_dict() == final_state, "ending resolution cannot award twice")
		campaign.free()


func _test_deadline_paths() -> void:
	var player: PlayerProfile = _player(8)
	player.stage = 2
	player.total_days = TianxuWorld.HARVEST_DAYS + 1
	var campaign: CampaignHarness = CampaignHarness.new(player)
	campaign.check_deadline_after_load()
	_expect(player.ending == "breach" and not ChapterProgress.identity_revealed(player), "deadline without chapter prerequisites ends safely without revealing origin")
	campaign.free()
	player = _player(8)
	player.stage = 2
	_first_three(player)
	player.total_days = TianxuWorld.HARVEST_DAYS + 1
	campaign = CampaignHarness.new(player)
	campaign.check_deadline_after_load()
	_expect(ChapterProgress.pending_scene(player) == "c09_revelation", "eligible deadline entry uses the same final revelation gate")
	campaign.complete_story_scene("c09_revelation")
	campaign.complete_story_scene("c09_choice")
	campaign.choose_final_path("Bind")
	campaign._resolve_battle(false, _battle_result(campaign, false), [])
	_expect(player.ending == "breach" and campaign._encounter.is_empty(), "final defeat at expiry cannot restart forever")
	campaign.free()
	player = _player(8)
	player.stage = 2
	_first_three(player)
	campaign = CampaignHarness.new(player)
	campaign._start_final()
	campaign.complete_story_scene("c09_revelation")
	campaign.complete_story_scene("c09_choice")
	campaign.choose_final_path("Bind")
	player.total_days = TianxuWorld.HARVEST_DAYS
	player.time_slot = 2
	campaign._resolve_battle(true, _battle_result(campaign, true), [])
	_expect(campaign._days_left() == 0 and ChapterProgress.pending_scene(player) == "c09_ending_bind" and player.ending.is_empty(),
		"final victory on last slot preserves resolution instead of expiring")
	campaign.complete_story_scene("c09_ending_bind")
	_expect(player.ending == "bind", "last-slot final victory receives selected ending")
	campaign.free()


func _test_story_catalog_and_visibility() -> void:
	_expect(ChapterStory.CHAPTERS.size() == 9, "nine cultivation chapters")
	for realm: int in range(9):
		var chapter: Dictionary = ChapterStory.chapter(realm)
		_expect(chapter["id"] == ChapterProgress.chapter_id(realm) and int(chapter["realm"]) == realm
			and chapter["quests"].size() == 5, "chapter metadata matches current realm")
		for quest: Dictionary in chapter["quests"]:
			_expect(not ChapterStory.scene(str(quest["scene"])).is_empty(), "quest scene exists: " + str(quest["scene"]))
		var player: PlayerProfile = _player(realm)
		_expect(not ChapterProgress.identity_revealed(player), "realm entry never reveals identity")
		if realm < 8:
			var enemy: EnemyGenome = TianxuWorld.echo(player)
			_expect(enemy.display_name == str(chapter["boss_name"]), "chapter antagonist is actual gate boss")
			_expect(not enemy.display_name.contains("Seed"), "prefinal boss display does not expose identity")
	var female: PlayerProfile = _player(7)
	_expect(TianxuWorld.echo(female).asset_id == "echo_of_the_seed", "tribunal construct no longer selects a player-shaped female counterpart")
	var ending: Dictionary = ChapterStory.ending("breach")
	_expect(not str(ending["text"]).contains("Mortal Heart") and not str(ending["text"]).contains("Seed"), "prefinal failure text does not disclose identity")
