class_name CultivationController
extends Node

var profile: PlayerProfile = null


func bind_profile(p_profile: PlayerProfile) -> void:
	profile = p_profile


func advance_time_slot() -> void:
	if profile == null:
		return
	var next_slot: int = profile.time_slot + 1
	if next_slot >= Config.SLOTS_PER_DAY:
		profile.time_slot = 0
		profile.meditations_today = 0
		profile.total_days += 1
		var next_day: int = profile.day + 1
		if next_day > Config.DAYS_PER_MONTH:
			profile.day = 1
			var ended_month: int = profile.month
			profile.month += 1
			Events.month_ended.emit(ended_month)
		else:
			profile.day = next_day
	else:
		profile.time_slot = next_slot
	Events.time_advanced.emit(profile.month, profile.day, profile.time_slot)


func advance_days(days: int) -> void:
	for slot: int in range(days * Config.SLOTS_PER_DAY):
		advance_time_slot()


func grant_xp(amount: int) -> void:
	if profile == null or amount <= 0:
		return
	if profile.bottleneck or bool(profile.campaign.get("sovereign", false)):
		return
	if profile.is_campaign():
		amount = roundi(amount * 1.05)
	var max_xp: int = profile.get_stage_max_xp()
	var updated: int = profile.xp + amount
	if updated >= max_xp:
		profile.xp = max_xp
		profile.bottleneck = true
	else:
		profile.xp = updated


func meditate() -> String:
	if profile == null:
		return ""
	var fatigued: bool = profile.meditations_today >= 2
	profile.meditations_today += 1
	advance_time_slot()
	if profile.bottleneck:
		return "Your dantian is at a bottleneck! Attempt a breakthrough."
	var gained_xp: int = meditation_xp()
	if fatigued:
		gained_xp = maxi(1, roundi(gained_xp * 0.50))
	grant_xp(gained_xp)
	if profile.bottleneck:
		return "Meditated (+%d XP). You reached a stage bottleneck!" % gained_xp
	return "Meditated (+%d XP)." % gained_xp


func meditation_xp() -> int:
	if profile.is_campaign():
		return roundi(8.0 * pow(1.22, profile.get_stage_index() - 1))
	return Config.meditate_xp(profile.get_stage_index())


func get_stage_breakthrough_chance() -> float:
	if profile == null:
		return Config.BREAKTHROUGH_BASE_CHANCE
	return minf(
		Config.BREAKTHROUGH_MAX_CHANCE,
		Config.BREAKTHROUGH_BASE_CHANCE + float(profile.breakthrough_fail_count) * Config.BREAKTHROUGH_FAIL_BONUS
	)


func get_stage_breakthrough_stone_cost() -> int:
	if profile == null:
		return Config.BREAKTHROUGH_STONE_COST_BASE
	return Config.stage_stone_cost(profile.get_stage_index())


func attempt_stage_breakthrough(rng: RandomNumberGenerator) -> String:
	if profile == null:
		return ""
	if profile.stage >= Config.STAGES_PER_REALM - 1:
		return "At Late stage; challenge the Tribulation Hall for a Realm Breakthrough."
	if not profile.bottleneck:
		return "Fill your stage XP bar to reach a bottleneck first."
	var stone_cost: int = get_stage_breakthrough_stone_cost()
	if profile.stones < stone_cost:
		return "Need %d Spirit Stones." % stone_cost
	if profile.get_item_count("stage_pill") < Config.BREAKTHROUGH_PILL_COST:
		return "Need %d Qi Condensation Pill." % Config.BREAKTHROUGH_PILL_COST

	if profile.is_campaign():
		advance_days(3)
	profile.stones -= stone_cost
	profile.add_item("stage_pill", -Config.BREAKTHROUGH_PILL_COST)
	var chance: float = get_stage_breakthrough_chance()
	if rng.randf() < chance:
		profile.stage += 1
		profile.xp = 0
		profile.bottleneck = false
		profile.breakthrough_fail_count = 0
		profile.hp = profile.get_max_hp()
		return "Breakthrough succeeded! Advanced to %s stage." % profile.get_stage_label()

	var penalty: int = int(round(float(profile.get_stage_max_xp()) * Config.BREAKTHROUGH_FAIL_XP_PENALTY))
	profile.breakthrough_fail_count += 1
	profile.xp = maxi(0, profile.xp - penalty)
	profile.bottleneck = false
	return "Breakthrough failed! Lost %d XP. Next chance: %d%%." % [
		penalty,
		int(round(get_stage_breakthrough_chance() * 100.0)),
	]


func check_tribulation_ready(realms: Array[RealmDef]) -> Dictionary:
	if profile == null:
		return {"ok": false, "reason": "No profile."}
	if profile.is_campaign():
		return {"ok": false, "reason": "Complete the current chapter at the Breakthrough Altar."}
	if profile.realm >= Config.REALM_COUNT - 1:
		return {"ok": false, "reason": "You have already reached the Ascension realm."}
	if profile.stage < Config.STAGES_PER_REALM - 1:
		return {"ok": false, "reason": "Reach Late stage before challenging the Tribulation."}
	if profile.total_days < profile.tribulation_cooldown_until_day:
		return {"ok": false, "reason": "Recover until Day %d before retrying the Tribulation." % profile.tribulation_cooldown_until_day}
	var gate_item: String = realms[profile.realm].gate_item_id
	if not gate_item.is_empty() and profile.get_item_count(gate_item) < RealmPreview.material_count(profile.realm):
		return {"ok": false, "reason": "Tribulation requires %d × %s. Seek them in battle." % [
			RealmPreview.material_count(profile.realm), realms[profile.realm].gate_item_name,
		]}
	return {"ok": true, "reason": ""}


func complete_realm_breakthrough(realms: Array[RealmDef]) -> String:
	if profile == null:
		return ""
	# Campaign advancement belongs to its chapter transaction. A legacy map,
	# preview duel or replayed combat callback must never bypass the main quest.
	if profile.is_campaign():
		return "Complete the current chapter at the Breakthrough Altar."
	var gate_item: String = realms[profile.realm].gate_item_id
	if not gate_item.is_empty():
		profile.add_item(gate_item, -RealmPreview.material_count(profile.realm))
	RealmPreview.commit_next_path(profile)
	profile.realm += 1
	RealmPreview.apply_unlocks(profile)
	profile.stage = 0
	profile.xp = 0
	profile.bottleneck = false
	profile.breakthrough_fail_count = 0
	profile.hp = profile.get_max_hp()
	return "Tribulation overcome! Ascended to %s Early!" % realms[profile.realm].display_name
