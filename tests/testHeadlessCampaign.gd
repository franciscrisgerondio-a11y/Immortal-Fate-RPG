extends "res://tests/earnedCampaign.gd"

# Use the normal New Story setup, then substitute rapid one-turn encounters
# for progression. No rewards, chapter completions or research results count.
const FIGHTS := 1500


class OpeningPilot:
	extends MinimaxAgent

	func chooseTurn(_state: BattleState, _rng: RandomNumberGenerator) -> Array[Dictionary]:
		return [{"type": "card", "index": 0}, {"type": "basic_strike"}]


func _cultivate() -> bool:
	var battle := campaign._battle
	if not battle is HeadlessBattle or not campaign._screen is HeadlessScreen:
		return _stop("Expected the fast campaign runner")
	battle.campaign_completed.disconnect(campaign._resolve_battle)
	campaign._encounter = {"kind": "stress"}
	pilot = OpeningPilot.new(CardDatabase.get_all_cards(), [], 1, true)
	var opponent := BattleController.Profiles.baseline("spear", 0)
	var previous_frame := -1
	for i: int in FIGHTS:
		await battle.start_battle(opponent, "", false)
		var board := battle._state
		board.combatants[1]["hp"] = 1
		board.combatants[0]["hand"].assign(["sword_a3"])
		var won := await _fight()
		if not won or board.round_number != 1:
			return _stop("Expected an opening turn knockout")
		if Engine.get_process_frames() == previous_frame:
			return _stop("No frame for pending operations")
		previous_frame = Engine.get_process_frames()
		if campaign._screen.get_child_count() != 1 or campaign._screen.battle_stage.get_child_count() != 0:
			return _stop("Unexpected battle graphics")
		if not battle._campaign_events.any(func(event: BattleEvent) -> bool: return event.type == "card_played"):
			return _stop("Missing card evidence")
	print("PASS fast campaign stress, %d one-turn encounters" % battles)
	get_tree().quit()
	return false
