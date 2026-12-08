extends Node

var _failed: bool = false


func _ready() -> void:
	_run.call_deferred()


func _check(label: String, condition: bool) -> void:
	print(("PASS: " if condition else "FAIL: ") + label)
	_failed = _failed or not condition


func _drain_story(game: GameController) -> void:
	for advance: int in range(500):
		if game._story_scene_id.is_empty() or not game._dialogue_box.visible:
			return
		game._dialogue_box.advance()
	_check("story scene finishes within its declared lines", false)


func _run() -> void:
	var game: GameController = GameController.new()
	add_child(game)
	game._title_screen._new_story_button.pressed.emit()
	game._title_screen._story_name.text = "Ravak"
	game._title_screen._appearance_choice.select(1)
	game._title_screen._begin_button.pressed.emit()
	var profile: PlayerProfile = game._profile
	var campaign: TianxuCampaign = game._campaign
	var dialogue: DialogueBox = game._dialogue_box
	_check("new story stages the selected mentor without completing the opening",
		game._state == GameController.GameState.DIALOGUE and is_instance_valid(game._prologue_mentor)
		and game._prologue_mentor.npc_name == TianxuCast.mentor_name("sword")
		and not bool(profile.campaign.get("prologue_done", false)))
	dialogue.cancel()
	_check("right-click cannot complete unread mandatory dialogue",
		dialogue.visible and game._story_scene_id == "prologue" and not bool(profile.campaign.get("prologue_done", false)))
	dialogue.advance()
	dialogue.advance()
	_check("the listener is dimmed when the mentor speaks",
		dialogue._right_name.text == TianxuCast.mentor_name("sword")
		and dialogue._right_portrait.visible and dialogue._left_name.text == "Ravak"
		and dialogue._left_portrait.visible and dialogue._left_portrait.modulate == DialogueBox.LISTENER_TINT
		and dialogue._right_portrait.modulate == Color.WHITE)
	var player_portrait: Texture2D = dialogue._left_portrait.texture
	var mentor_portrait: Texture2D = dialogue._right_portrait.texture
	var player_rect: Rect2 = dialogue._left_portrait.get_rect()
	var mentor_rect: Rect2 = dialogue._right_portrait.get_rect()
	dialogue.advance()
	dialogue.advance()
	_check("the portraits and names stay in place when the hero replies",
		dialogue._line_index == 2 and dialogue._left_name.text == "Ravak"
		and dialogue._right_name.text == TianxuCast.mentor_name("sword")
		and dialogue._left_portrait.texture == player_portrait and dialogue._right_portrait.texture == mentor_portrait
		and dialogue._left_portrait.get_rect() == player_rect and dialogue._right_portrait.get_rect() == mentor_rect
		and dialogue._left_portrait.modulate == Color.WHITE and dialogue._right_portrait.modulate == DialogueBox.LISTENER_TINT)
	dialogue.advance()
	dialogue.advance()
	_check("the mentor brightens again on the same side on the next turn",
		dialogue._line_index == 3 and dialogue._right_portrait.texture == mentor_portrait
		and dialogue._right_portrait.modulate == Color.WHITE and dialogue._left_portrait.modulate == DialogueBox.LISTENER_TINT)
	_check("opening is checkpointed before the first quest", SaveService.has_save())
	game._reload_campaign()
	profile = game._profile
	campaign = game._campaign
	dialogue = game._dialogue_box
	_check("loading mid-opening replays it without awarding completion",
		game._story_scene_id == "prologue" and dialogue._line_index == 0
		and not bool(profile.campaign.get("prologue_done", false)))
	_drain_story(game)
	_check("opening removes the mentor, completes once, and returns to walking",
		game._prologue_mentor == null and game._state == GameController.GameState.OVERWORLD
		and bool(profile.campaign["prologue_done"]) and profile.time_slot == 0
		and ChapterProgress.completed_quests(profile) == 0)
	var contact: Dictionary = game._world_generator.pillar_contact("sword")
	_check("the living instructor attends the deceased mentor's home hall",
		bool(contact["steward"]) and contact["name"] == TianxuCast.instructor_name("sword")
		and contact["asset"] == TianxuCast.instructor_asset("sword")
		and not bool(game._world_generator.pillar_contact("fire")["steward"]))
	_check("HUD begins with the actual first chapter and quest",
		"Chapter 1" in campaign.main_objective() and "The Empty Place" in campaign.main_objective())

	# A custom name may equal an NPC's name or contain a formatting token.
	var ravak_entry: Array[Dictionary] = [{"speaker": "Ravak", "portrait": "ravak", "text": "Stand before me, {player}."}]
	var resolved: Array[Dictionary] = game._resolve_story_entries(ravak_entry)
	_check("an NPC sharing the player's custom name retains their own portrait",
		resolved[0]["speaker_art"] == AssetRegistry.sprite_preview("ravak")
		and resolved[0]["listener_art"] == game._player_actor.portrait and not resolved[0]["speaker_on_left"])
	profile.given_name = "Narrator"
	var player_turn: Array[Dictionary] = [{"speaker": "{player}", "portrait": "player", "text": "I’m here."}]
	var player_scene: Array[Dictionary] = game._resolve_story_entries(player_turn)
	_check("a hero named Narrator stays a character on the left",
		player_scene[0]["speaker_on_left"] and player_scene[0]["speaker_art"] == game._player_actor.portrait)
	profile.given_name = "{mentor}"
	_check("custom names containing braces are inserted literally",
		game._story_text("Hello {player}; meet {mentor}.") == "Hello {mentor}; meet Bai Qinglan.")
	profile.given_name = "Ravak"
	var original_school: String = profile.main_school
	var all_schools: bool = true
	for school: String in TianxuWorld.GRID:
		profile.main_school = school
		var entry: Array[Dictionary] = [{"speaker": "{mentor}", "portrait": "mentor", "text": "{sect}: {instructor}."}]
		var school_scene: Array[Dictionary] = game._resolve_story_entries(entry)
		all_schools = all_schools and school_scene[0]["speaker"] == TianxuCast.mentor_name(school) \
			and school_scene[0]["speaker_art"] == AssetRegistry.sprite_preview(TianxuCast.mentor_asset(school)) \
			and school_scene[0]["speaker_art"] != null \
			and TianxuCast.instructor_name(school) in str(school_scene[0]["text"])
	profile.main_school = original_school
	_check("all twelve schools resolve the renamed mentor, instructor and existing artwork", all_schools)

	campaign._request_story_scene("c01_briefing", "briefing")
	_check("an actionable quest opens its multi-speaker scene",
		game._story_scene_id == "c01_briefing" and campaign.pending_story_scene() == "c01_briefing"
		and ChapterProgress.completed_quests(profile) == 0)
	dialogue.advance()
	game._reload_campaign()
	profile = game._profile
	campaign = game._campaign
	_check("a pending chapter scene resumes after loading",
		game._story_scene_id == "c01_briefing" and campaign.pending_story_scene() == "c01_briefing"
		and game._dialogue_box._line_index == 0)
	_drain_story(game)
	_check("finishing the briefing awards one quest and restores the quest panel",
		ChapterProgress.completed_quests(profile) == 1 and game._state == GameController.GameState.CAMPAIGN_PANEL
		and campaign.visible and campaign._section == "Quests")
	campaign.complete_story_scene("c01_briefing")
	_check("repeated dialogue completion cannot award the next quest", ChapterProgress.completed_quests(profile) == 1)

	# A late-save fixture exercises the real load -> reveal -> choice -> battle
	# presentation path. State-machine requirements are tested in testChapters.
	TianxuCampaign.begin_profile(profile, "water", "Balanced", "Ming", 0)
	profile.campaign["prologue_done"] = true
	profile.campaign["harvest_start"] = 1
	profile.total_days = TianxuWorld.BREACH_DAYS + 1
	profile.realm = 8
	profile.stage = 2
	var final: Dictionary = ChapterProgress.chapter_state(profile, 8)
	for number: int in range(1, 4):
		final["quests"][ChapterProgress.quest_id(8, number)] = true
	final["mission_won"] = true
	profile.deck = RealmPreview.make_deck("water", 8)
	profile.hp = profile.get_max_hp()
	SaveService.save_game(profile)
	game._reload_campaign()
	profile = game._profile
	campaign = game._campaign
	_check("an eligible expired save enters the final revelation after restoring its map",
		game._current_map.id == "water_city" and game._story_scene_id == "c09_revelation"
		and game._state == GameController.GameState.DIALOGUE and not ChapterProgress.identity_revealed(profile)
		and campaign._days_left() == 0)
	game._dialogue_box.cancel()
	_check("the final revelation cannot be dismissed into an unlocked ending choice",
		game._dialogue_box.visible and ChapterProgress.final_choice(profile).is_empty())
	_drain_story(game)
	_check("the revelation and witnesses finish before the choice becomes available",
		ChapterProgress.identity_revealed(profile)
		and bool(ChapterProgress.chapter_state(profile, 8)["choice_scene_done"])
		and ChapterProgress.final_choice(profile).is_empty()
		and game._state == GameController.GameState.CAMPAIGN_PANEL)
	campaign.choose_final_path("Bind")
	_check("the informed Bind choice confronts Ravak through the real battle UI",
		campaign._screen.visible and str(campaign._encounter.get("kind", "")) == "final"
		and campaign._battle._state != null and campaign._battle._enemy.id == "final_ravak_bind"
		and not ChapterProgress.chapter_completed(profile, 8))
	for frame: int in range(720):
		if not campaign._battle._busy:
			break
		await get_tree().process_frame
	# Resolve a legitimate current encounter without a lengthy balance simulation.
	var final_battle: BattleState = campaign._battle._state
	final_battle.combatants[1]["hp"] = 0
	final_battle.winner_side = 0
	final_battle.battle_over = true
	campaign._battle._finish_battle()
	_check("Ravak's victory callback opens the ending dialogue before awarding the ending",
		game._story_scene_id == "c09_ending_bind" and profile.ending.is_empty()
		and ChapterProgress.completed_quests(profile, 8) == 4)
	_drain_story(game)
	_check("the ending commits only after its last line and remains at the Half Step",
		profile.ending == "bind" and profile.realm == 8 and profile.stage == 2
		and ChapterProgress.chapter_completed(profile, 8) and game._story_scene_id.is_empty())
	get_tree().quit(1 if _failed else 0)
