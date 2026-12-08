extends SceneTree


func _init() -> void:
	var cards: Dictionary = preload("res://services/cardDatabase.gd").build_default_cards()
	var profile: PlayerProfile = PlayerProfile.new()
	profile.create_default()
	var starting: Array[String] = profile.deck
	var passed: bool = _check("starting deck", starting, cards, true)
	passed = _check("third copy", _replace(starting, "sword_m", "sword_a1"), cards, false) and passed
	var nine_cards: Array[String] = starting.duplicate()
	nine_cards.append("sword_m")
	passed = _check("nine cards", nine_cards, cards, false) and passed
	var no_shield: Array[String] = ["c1", "c2", "c3", "c4", "c5", "c6", "c7", "sword_a3"]
	for i: int in range(1, no_shield.size()):
		cards["c%d" % i] = cards["sword_a1"]
	passed = _check("no shield card", no_shield, cards, false) and passed
	var stub: CardDef = (cards["sword_a1"] as CardDef).duplicate() as CardDef
	stub.is_stub = true
	cards["stub_fixture"] = stub
	passed = _check("stub card", _replace(starting, "sword_m", "stub_fixture"), cards, false) and passed
	passed = _check("beast card", _replace(starting, "sword_m", "beast_claw"), cards, false) and passed
	var mixed: Array[String] = _replace(starting, "sword_a1", "fire_a1")
	passed = _check("mixed school deck", mixed, cards, true) and passed
	passed = _check("Divine card at Qi Gathering", _replace(starting, "sword_a1", "fire_d2"), cards, false) and passed
	for realm: int in range(Config.REALM_COUNT):
		for school: String in SchoolCards.NAMES:
			var preset: Array[String] = RealmPreview.make_deck(school, realm)
			var result: Dictionary = DeckRules.validate(preset, realm, cards)
			if not result["ok"]:
				print("FAIL: %s preset at realm %d: %s" % [school, realm + 1, result["errors"]])
				passed = false
	print("%s: deck validation" % ("PASS" if passed else "FAIL"))
	quit(0 if passed else 1)


func _replace(deck: Array[String], previous: String, replacement: String) -> Array[String]:
	var updated: Array[String] = deck.duplicate()
	updated[updated.find(previous)] = replacement
	return updated


func _check(label: String, deck: Array[String], cards: Dictionary, expected: bool) -> bool:
	var result: Dictionary = DeckRules.validate(deck, 0, cards)
	var passed: bool = result["ok"] == expected and result["errors"].is_empty() == expected
	if not passed:
		print("FAIL: ", label, " ", result["errors"])
	return passed
