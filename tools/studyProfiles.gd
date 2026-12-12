extends RefCounted

const Profiles = preload("res://ai/profiles.gd")


static func original(subject: String, realm: int) -> EnemyGenome:
	if subject in SchoolCards.NAMES:
		return Profiles.baseline(subject, realm - 1)
	if subject.begins_with("echo_"):
		var hero := PlayerProfile.new()
		hero.realm = realm - 2
		hero.main_school = "sword"
		return TianxuWorld.echo(hero)
	if subject.begins_with("lord_"):
		return TianxuWorld.hunt_enemy(realm - 1, 10, 0)
	if subject in ["ravak_1", "ravak_2"]:
		return TianxuWorld.final_enemy("defy", int(subject.right(1)))
	return null


static func inputs(fighter: EnemyGenome) -> Dictionary:
	return {"school": fighter.main_school, "realm": fighter.realm + 1, "stage": fighter.stage,
		"deck": fighter.deck, "weights": fighter.tactics, "combo": fighter.combo_priority,
		"width": fighter.beam_width, "shares": [fighter.share_a, fighter.share_b, fighter.share_c, fighter.share_d]}


static func restore(subject: String, realm: int, data: Dictionary, cards: Dictionary) -> EnemyGenome:
	var fighter := original(subject, realm)
	if fighter == null or fighter.main_school != data.school or data.realm != realm or data.stage != fighter.stage:
		return null
	if fighter.is_boss and (data.deck != fighter.deck or data.shares != inputs(fighter).shares):
		return null
	fighter.deck.assign(data.deck)
	fighter.tactics.assign(data.weights)
	fighter.combo_priority = data.combo
	fighter.beam_width = data.width
	fighter.share_a = data.shares[0]
	fighter.share_b = data.shares[1]
	fighter.share_c = data.shares[2]
	fighter.share_d = data.shares[3]
	return fighter if Profiles.valid(fighter, cards) else null
