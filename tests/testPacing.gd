extends SceneTree


func _init() -> void:
	var estimate: int = Config.estimated_straight_play_seconds()
	var passed: bool = estimate >= Config.MIN_STRAIGHT_PLAY_SECONDS
	var profile: PlayerProfile = PlayerProfile.new()
	for realm: int in range(Config.REALM_COUNT):
		for stage: int in range(Config.STAGES_PER_REALM):
			profile.realm = realm
			profile.stage = stage
			var k: int = profile.get_stage_index()
			var target: int = Config.stage_xp(k)
			var budget: int = Config.battle_stones(k) * Config.BATTLES_PER_STAGE
			var cost: int = Config.stage_stone_cost(k) + Config.pill_price(k)
			var xp_difference: int = absi(Config.battle_xp(k) * Config.BATTLES_PER_STAGE - target)
			if target != profile.get_stage_max_xp() or budget < cost or (k >= 10 and xp_difference > target * 0.01):
				print("FAIL: pacing at stage ", k)
				passed = false
	print("%s: pacing estimate %d seconds" % ["PASS" if passed else "FAIL", estimate])
	quit(0 if passed else 1)
