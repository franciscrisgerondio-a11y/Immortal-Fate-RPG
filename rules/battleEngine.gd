class_name BattleEngine
extends RefCounted

const Tactics = preload("res://ai/combatTactics.gd")


static func create_initial_state(
	profile: PlayerProfile,
	enemy: EnemyGenome,
	cards: Dictionary,
	rng: RandomNumberGenerator,
	opening_side: int = 0
) -> BattleState:
	var state: BattleState = BattleState.new()
	state.opening_side = opening_side
	state.active_side = opening_side
	var costs: Dictionary = {}
	for cid: Variant in cards.keys():
		var cdef: CardDef = cards[cid]
		costs[str(cid)] = cdef.qi_cost
	state.card_costs = costs

	var p_deck: Array[String] = profile.deck.duplicate()
	_shuffle_string_array(p_deck, rng)

	var e_deck: Array[String] = enemy.deck.duplicate()
	_shuffle_string_array(e_deck, rng)

	var p_hand: Array[String] = []
	var p_discard: Array[String] = []
	var p_stage_k: int = profile.get_stage_index()
	var p_b: float = DamagePipeline.compute_stage_b(p_stage_k)
	var p_combatant: Dictionary = {
		"name": "Disciple",
		"realm": profile.realm,
		"stage": profile.stage,
		"base_b": p_b,
		"max_hp": profile.get_max_hp(),
		"hp": clampi(profile.hp, 1, profile.get_max_hp()),
		"shield": 0,
		"qi": 0,
		"max_qi": profile.get_max_qi(),
		"qi_regen": profile.get_qi_regen(),
		"atk": profile.get_atk(),
		"def": profile.get_def(),
		"hand": p_hand,
		"draw_pile": p_deck,
		"discard_pile": p_discard,
		"cooldowns": {},
		"statuses": {},
		"exhausted": {},
		"play_limit": Config.MAX_CARDS_PER_TURN,
		"school_passive_used": false,
		"wind_cards": 0,
		"mulligan_used": false,
		"cooldown_card": "",
		"dao_used": false,
		"main_school": "",
		"affinity": "",
		"spirit": "",
	}

	var e_hand: Array[String] = []
	var e_discard: Array[String] = []
	var e_stage_k: int = enemy.realm * Config.STAGES_PER_REALM + enemy.stage + 1
	var e_b: float = DamagePipeline.compute_stage_b(e_stage_k)
	var e_max_hp: int = DamagePipeline.compute_hp(e_b, enemy.share_a)
	var e_combatant: Dictionary = {
		"name": enemy.display_name,
		"realm": enemy.realm,
		"stage": enemy.stage,
		"base_b": e_b,
		"max_hp": e_max_hp,
		"hp": maxi(1, roundi(e_max_hp * enemy.starting_hp_fraction)),
		"shield": roundi(e_max_hp * enemy.starting_shield_fraction),
		"qi": enemy.starting_qi,
		"max_qi": DamagePipeline.compute_max_qi(enemy.realm + 1),
		"qi_regen": DamagePipeline.compute_qi_regen(enemy.share_d),
		"atk": DamagePipeline.compute_atk(e_b, enemy.share_b),
		"def": DamagePipeline.compute_def(e_b, enemy.share_c),
		"hand": e_hand,
		"draw_pile": e_deck,
		"discard_pile": e_discard,
		"cooldowns": {},
		"statuses": {},
		"exhausted": {},
		"play_limit": Config.MAX_CARDS_PER_TURN,
		"school_passive_used": false,
		"wind_cards": 0,
		"mulligan_used": false,
		"cooldown_card": "",
		"dao_used": false,
		"main_school": "",
		"affinity": "",
		"spirit": "",
	}

	p_combatant["main_school"] = profile.main_school
	p_combatant["cooldown_card"] = profile.cooldown_card
	p_combatant["affinity"] = str(profile.realm_choices.get("2", "")).to_lower()
	p_combatant["spirit"] = str(profile.realm_choices.get("5", ""))
	e_combatant["main_school"] = enemy.main_school
	for fighter: Dictionary in [p_combatant, e_combatant]:
		var pile: Array = fighter["draw_pile"]
		var cooldowns: Dictionary = fighter["cooldowns"]
		for id: String in pile:
			var card: CardDef = cards.get(id)
			if card != null and card.school_effects and card.exhaust:
				cooldowns[id] = maxi(0, card.cooldown - int(id == fighter["cooldown_card"]))
	Tactics.initialize(p_combatant, false)
	Tactics.initialize(e_combatant, enemy.is_boss)
	state.combatants = [p_combatant, e_combatant]
	if enemy.armored:
		SchoolCombat.add(e_combatant, "stone_skin", 5, 5, 1)
	var defender: Dictionary = state.combatants[1 - opening_side]
	defender["shield"] += roundi(int(defender["max_hp"]) * Config.SECOND_PLAYER_OPENING_SHIELD)
	return state


static func start_turn(state: BattleState, side: int, rng: RandomNumberGenerator) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	if state.battle_over:
		return events

	if side == state.opening_side:
		state.round_number += 1
	state.active_side = side
	state.cards_played_this_turn = 0
	state.basic_strike_used_this_turn = false

	var actor: Dictionary = state.combatants[side]
	var other: Dictionary = state.combatants[1 - side]
	if actor["surge"] == "charging":
		actor["surge"] = "releasing"

	events.append(BattleEvent.new(
		"turn_started",
		side,
		side,
		"",
		state.turn_number,
		"%s's turn %d begins." % [str(actor["name"]), state.turn_number],
		Config.EVENT_ANIM_SHORT_MS
	))

	if Config.WRATH_ENABLED and _apply_wrath(state, side, events):
		return events

	var cooldowns: Dictionary = actor["cooldowns"]
	var expired: Array[String] = []
	for key: Variant in cooldowns.keys():
		var cid: String = str(key)
		var remaining: int = int(cooldowns[cid]) - 1
		if remaining <= 0:
			expired.append(cid)
		else:
			cooldowns[cid] = remaining
	for cid: String in expired:
		cooldowns.erase(cid)

	actor["school_passive_used"] = false
	actor["dao_used"] = false
	actor["wind_cards"] = 0
	var old_shield: int = int(actor["shield"])
	var decay: float = 0.68 if actor["main_school"] == "earth" else Config.SHIELD_DECAY_RATIO
	var decayed_shield: int = floori(old_shield * decay)
	if state.round_number == 1 and actor["spirit"] == "Iron Spirit":
		decayed_shield += roundi(int(actor["max_hp"]) * 0.08)
	actor["shield"] = decayed_shield

	var old_qi: int = int(actor["qi"])
	var opening_qi_bonus: int = int(side != state.opening_side and state.round_number == 1)
	var new_qi: int = mini(int(actor["max_qi"]), old_qi + int(actor["qi_regen"]) + opening_qi_bonus)
	if state.round_number == 1 and actor["spirit"] == "Clear Spirit":
		new_qi = mini(int(actor["max_qi"]), new_qi + 1)
	actor["qi"] = new_qi
	var qi_gained: int = new_qi - old_qi
	if qi_gained > 0:
		events.append(BattleEvent.new(
			"qi_gained",
			side,
			side,
			"",
			qi_gained,
			"%s regains %d Qi." % [str(actor["name"]), qi_gained],
			Config.EVENT_ANIM_SHORT_MS
		))

	var hp_before_regen: int = actor["hp"]
	if actor["spirit"] == "Living Spirit":
		actor["hp"] = mini(int(actor["max_hp"]), int(actor["hp"]) + roundi(int(actor["max_hp"]) * 0.02))
	var seals := SchoolCombat.stacks(actor, "seal")
	actor["play_limit"] = SchoolCombat.start_turn(actor)
	events[0].details = {"drained": new_qi - int(actor["qi"]), "seal_spent": seals - SchoolCombat.stacks(actor, "seal"),
		"healed": int(actor["hp"]) - hp_before_regen}
	var dot_cap: int = floori(int(actor["max_hp"]) * 0.10)
	var bleed: int = SchoolCombat.stacks(actor, "bleed")
	if bleed > 0:
		var bleed_dmg: int = maxi(1, int(round(Config.BLEED_ATK_PCT_PER_STACK * float(other["atk"]) * float(bleed))))
		bleed_dmg = mini(dot_cap, bleed_dmg)
		dot_cap -= bleed_dmg
		var absorbed: int = mini(int(actor["shield"]), bleed_dmg)
		var hp_dmg: int = mini(int(actor["hp"]), bleed_dmg - absorbed)
		actor["shield"] = int(actor["shield"]) - absorbed
		actor["hp"] = maxi(0, int(actor["hp"]) - hp_dmg)
		SchoolCombat.spend(actor, "bleed", 1)
		events.append(BattleEvent.new(
			"bleed_tick",
			1 - side,
			side,
			"",
			bleed_dmg,
			"%s suffers %d Bleed damage (%d absorbed)." % [str(actor["name"]), bleed_dmg, absorbed],
			Config.EVENT_ANIM_MEDIUM_MS
		))
		events.back().details = {"hp_damage": hp_dmg, "blocked": absorbed}
		if int(actor["hp"]) <= 0:
			_mark_victory(state, 1 - side, events)
			return events

	var hp_before_dot: int = int(actor["hp"])
	var tick := {}
	var school_dot: int = SchoolCombat.tick_damage(actor, other, dot_cap, tick)
	if school_dot > 0 or tick.get("blocked", 0) > 0:
		events.append(BattleEvent.new("status_tick", 1 - side, side, "", school_dot, "%s takes %d status damage." % [actor["name"], school_dot]))
		tick["hp_damage"] = hp_before_dot - int(actor["hp"])
		events.back().details = tick
		if int(actor["hp"]) <= 0:
			_mark_victory(state, 1 - side, events)
			return events

	Tactics.update_phase(actor)
	var hand: Array = actor["hand"]
	var hand_size: int = Config.HAND_SIZE + (1 if int(actor["realm"]) >= 3 else 0) + (1 if int(actor["realm"]) >= 6 else 0)
	while hand.size() < hand_size:
		var drawn_id: String = _draw_one_card(actor, rng)
		if drawn_id.is_empty():
			break
		events.append(BattleEvent.new(
			"card_drawn",
			side,
			side,
			drawn_id,
			1,
			"%s draws a card." % str(actor["name"]),
			Config.EVENT_ANIM_SHORT_MS
		))

	actor["play_limit"] = mini(int(actor["play_limit"]), hand.size())
	return events


static func _apply_wrath(state: BattleState, side: int, events: Array[BattleEvent]) -> bool:
	var first: Dictionary = state.combatants[0]
	var second: Dictionary = state.combatants[1]
	if side == state.opening_side and state.round_number == Config.WRATH_BACKSTOP_ROUND:
		if int(first["hp"]) > 0 and int(second["hp"]) > 0:
			var first_ratio: int = int(first["hp"]) * int(second["max_hp"])
			var second_ratio: int = int(second["hp"]) * int(first["max_hp"])
			var winner: int = 1 - state.opening_side
			if first_ratio != second_ratio:
				winner = int(second_ratio > first_ratio)
			_mark_victory(state, winner, events)
			return true
	if state.round_number < Config.WRATH_START_ROUND:
		return false

	var actor: Dictionary = state.combatants[side]
	var max_hp: int = int(actor["max_hp"])
	var rounds_active: int = state.round_number - Config.WRATH_START_ROUND + 1
	var damage: int = mini(
		roundi(max_hp * Config.WRATH_SLOPE * rounds_active),
		floori(max_hp * Config.PER_CARD_HP_CAP_RATIO)
	)
	var hp_before: int = int(actor["hp"])
	actor["hp"] = maxi(0, int(actor["hp"]) - damage)
	events.append(BattleEvent.new(
		"wrath_tick", side, side, "", damage,
		"%s suffers %d true damage from Heaven's Wrath." % [str(actor["name"]), damage],
		Config.EVENT_ANIM_SHORT_MS
	))
	events.back().details = {"hp_damage": hp_before - int(actor["hp"])}
	if int(actor["hp"]) == 0:
		_mark_victory(state, 1 - side, events)
	return state.battle_over


static func can_play_card(
	state: BattleState, side: int, hand_index: int, cards: Dictionary, assist: bool = false
) -> bool:
	if state.battle_over or state.active_side != side:
		return false
	var actor: Dictionary = state.combatants[side]
	var hand: Array = actor["hand"]
	if hand_index < 0 or hand_index >= hand.size():
		return false
	var max_plays: int = mini(int(actor["play_limit"]), state.cards_played_this_turn + hand.size())
	if not assist and (state.cards_played_this_turn >= Config.MAX_CARDS_PER_TURN or state.cards_played_this_turn >= max_plays):
		return false
	var card_id: String = str(hand[hand_index])
	if not cards.has(card_id):
		return false
	var card_def: CardDef = cards[card_id]
	if card_def.is_stub:
		return false
	if assist:
		return true
	var cooldowns: Dictionary = actor["cooldowns"]
	if int(cooldowns.get(card_id, 0)) > 0:
		return false
	var exhausted: Dictionary = actor["exhausted"]
	if exhausted.has(card_id):
		return false
	if int(actor["qi"]) < SchoolCombat.card_cost(state, actor, card_def):
		return false
	return true


static func play_card(
	state: BattleState,
	side: int,
	hand_index: int,
	cards: Dictionary,
	rng: RandomNumberGenerator, assist: bool = false
) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	if not can_play_card(state, side, hand_index, cards, assist):
		return events

	var actor: Dictionary = state.combatants[side]
	var target_side: int = 1 - side
	var target: Dictionary = state.combatants[target_side]
	var hand: Array = actor["hand"]
	var card_id: String = str(hand[hand_index])
	var card_def: CardDef = cards[card_id]

	hand.remove_at(hand_index)
	var discard: Array = actor["discard_pile"]
	if not assist:
		if card_def.exhaust:
			var exhausted: Dictionary = actor["exhausted"]
			exhausted[card_id] = true
		else:
			discard.append(card_id)

	var paid_qi: int = 0 if assist else SchoolCombat.card_cost(state, actor, card_def)
	actor["qi"] = int(actor["qi"]) - paid_qi
	if not assist:
		state.cards_played_this_turn += 1
	var cooldown: int = maxi(0, card_def.cooldown - int(card_id == actor["cooldown_card"]))
	if cooldown > 0 and not assist:
		var cooldowns: Dictionary = actor["cooldowns"]
		cooldowns[card_id] = cooldown

	events.append(BattleEvent.new(
		"card_played",
		side,
		target_side,
		card_id,
		paid_qi,
		"%s plays %s!" % [str(actor["name"]), card_def.display_name],
		Config.EVENT_ANIM_MEDIUM_MS
	))

	var ready_combo := Tactics.primed(actor, target, card_def)
	var played: BattleEvent = events.back()
	played.details["surcharge"] = maxi(0, paid_qi - card_def.qi_cost)
	if paid_qi > card_def.qi_cost:
		SchoolCombat.spend(actor, "buffet", 1)
	var connected := false
	if card_def.school_effects:
		var details: Dictionary = {}
		var target_hp: int = int(target["hp"])
		var target_qi: int = target["qi"]
		var own_hp: int = actor["hp"]
		var dealt: int = SchoolCombat.damage_card(actor, target, card_def, details)
		var seals := SchoolCombat.stacks(target, "seal")
		var gained_marks: int = SchoolCombat.apply_card(actor, target, card_def, dealt > 0, details)
		if card_def.school_id == "finger":
			played.details["seal_spent"] = maxi(0, seals - SchoolCombat.stacks(target, "seal"))
		played.details["marks"] = gained_marks
		played.details["drained"] = target_qi - int(target["qi"])
		played.details["healed"] = int(actor["hp"]) - int(details.get("hp_after_cost", own_hp))
		for key: String in ["hp_after_cost", "cleansed", "card_heal"]:
			if details.has(key):
				played.details[key] = details[key]
				details.erase(key)
		if dealt > 0:
			connected = true
			var message: String = "%s takes %d damage before Shield." % [target["name"], dealt]
			var mark: String = SchoolCombat.enemy_status(card_def.school_id).capitalize()
			if details.has("detonated"):
				message += " Detonated %d %s." % [details["detonated"], mark]
			if gained_marks > 0:
				message += " Applied %d %s." % [gained_marks, mark]
			var damage_event: BattleEvent = BattleEvent.new("damage", side, target_side, card_id, dealt, message, Config.EVENT_ANIM_MEDIUM_MS)
			damage_event.details = details
			details["hp_damage"] = target_hp - int(target["hp"])
			events.append(damage_event)
	elif card_def.power > 0.0:
		var damage_left: int = floori(int(target["max_hp"]) * Config.PER_CARD_HP_CAP_RATIO)
		for hit: int in range(card_def.hit_count):
			if damage_left <= 0:
				break
			if SchoolCombat.evade_hit(target):
				continue
			var final_damage: int = mini(damage_left, SchoolCombat.hit_damage(actor, target, card_def.power))
			var absorbed: int = mini(final_damage, int(target["shield"]))
			var target_hp: int = int(target["hp"])
			damage_left -= final_damage
			target["shield"] = int(target["shield"]) - absorbed
			target["hp"] = maxi(0, int(target["hp"]) - (final_damage - absorbed))
			events.append(BattleEvent.new(
				"damage",
				side,
				target_side,
				card_id,
				final_damage,
				"%s takes %d damage (%d blocked)." % [
					str(target["name"]),
					final_damage,
					absorbed,
				],
				Config.EVENT_ANIM_MEDIUM_MS
			))
			events.back().details = {"hits": 1, "blocked": absorbed, "hp_damage": target_hp - int(target["hp"])}
			if absorbed > 0:
				events.back().details["shielded"] = absorbed + target_hp - int(target["hp"])
			if int(target["hp"]) <= 0:
				break

	if card_def.shield_power > 0.0:
		var gained_shield: int = maxi(1, int(round(card_def.shield_power * float(actor["atk"]))))
		actor["shield"] = int(actor["shield"]) + gained_shield
		events.append(BattleEvent.new(
			"shield_gained",
			side,
			side,
			card_id,
			gained_shield,
			"%s gains %d Shield." % [str(actor["name"]), gained_shield],
			Config.EVENT_ANIM_SHORT_MS
		))

	if card_def.bleed_apply > 0:
		var old_bleed: int = SchoolCombat.stacks(target, "bleed")
		SchoolCombat.add(target, "bleed", card_def.bleed_apply, Config.BLEED_MAX_STACKS)
		var new_bleed: int = SchoolCombat.stacks(target, "bleed")
		events.append(BattleEvent.new(
			"status_applied",
			side,
			target_side,
			card_id,
			new_bleed - old_bleed,
			"%s now has %d Bleed stacks." % [str(target["name"]), new_bleed],
			Config.EVENT_ANIM_SHORT_MS
		))

	if card_def.intent_gain > 0:
		var old_intent: int = SchoolCombat.stacks(actor, "intent")
		SchoolCombat.add(actor, "intent", card_def.intent_gain, Config.INTENT_MAX_STACKS)
		var new_intent: int = SchoolCombat.stacks(actor, "intent")
		events.append(BattleEvent.new(
			"status_applied",
			side,
			side,
			card_id,
			new_intent - old_intent,
			"%s gains Intent (%d stacks)." % [str(actor["name"]), new_intent],
			Config.EVENT_ANIM_SHORT_MS
		))

	Tactics.observe(actor, card_def, paid_qi, ready_combo and connected)
	Tactics.update_phase(target)
	Tactics.update_phase(actor)
	SchoolCombat.apply_dao(actor, card_def.school_id)
	if int(target["hp"]) <= 0:
		_mark_victory(state, side, events)
		return events
	var draw_count: int = card_def.draw_cards
	if card_def.school_id == "wind":
		actor["wind_cards"] = int(actor["wind_cards"]) + 1
		if int(actor["wind_cards"]) == 2:
			draw_count += 1
	for i: int in range(draw_count):
		var drawn_id: String = _draw_one_card(actor, rng)
		if not drawn_id.is_empty():
			events.append(BattleEvent.new(
				"card_drawn",
				side,
				side,
				drawn_id,
				1,
				"%s draws a card." % str(actor["name"]),
				Config.EVENT_ANIM_SHORT_MS
			))
			events.back().details["extra"] = true

	return events


static func can_mulligan(state: BattleState, side: int) -> bool:
	if state.battle_over or state.active_side != side or state.round_number != 1:
		return false
	var actor: Dictionary = state.combatants[side]
	return not bool(actor["mulligan_used"]) and state.cards_played_this_turn == 0 and not state.basic_strike_used_this_turn


static func mulligan(state: BattleState, side: int, indices: Array[int], rng: RandomNumberGenerator) -> void:
	if not can_mulligan(state, side) or indices.is_empty() or indices.size() > 2:
		return
	var actor: Dictionary = state.combatants[side]
	var hand: Array = actor["hand"]
	var original_size: int = hand.size()
	var picked: Array[int] = []
	for index: int in indices:
		if index < 0 or index >= hand.size() or index in picked:
			return
		picked.append(index)
	picked.sort()
	picked.reverse()
	var returned: Array[String] = []
	for index: int in picked:
		returned.append(str(hand.pop_at(index)))
	for index: int in picked:
		_draw_one_card(actor, rng)
	var pile: Array = actor["draw_pile"]
	pile.append_array(returned)
	_shuffle_variant_array(pile, rng)
	while hand.size() < original_size:
		if _draw_one_card(actor, rng).is_empty():
			break
	actor["mulligan_used"] = true


static func can_basic_strike(state: BattleState, side: int) -> bool:
	return not state.battle_over and state.active_side == side and not state.basic_strike_used_this_turn


static func play_basic_strike(state: BattleState, side: int) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	if not can_basic_strike(state, side):
		return events

	state.basic_strike_used_this_turn = true
	var actor: Dictionary = state.combatants[side]
	var target_side: int = 1 - side
	var target: Dictionary = state.combatants[target_side]
	Tactics.observe(actor, null, 0, false)
	if SchoolCombat.evade_hit(target):
		events.append(BattleEvent.new("evaded", side, target_side, "basic_strike", 0, "%s evades Basic Strike." % target["name"]))
		return events
	var target_hp: int = int(target["hp"])
	var cap: int = floori(int(target["max_hp"]) * Config.PER_CARD_HP_CAP_RATIO)
	var damage: int = mini(cap, SchoolCombat.hit_damage(actor, target, Config.BASIC_STRIKE_POWER))
	var blocked: int = mini(damage, int(target["shield"]))
	target["shield"] = int(target["shield"]) - blocked
	target["hp"] = maxi(0, target_hp - (damage - blocked))
	Tactics.update_phase(target)

	events.append(BattleEvent.new(
		"damage",
		side,
		target_side,
		"basic_strike",
		damage,
		"%s uses Basic Strike for %d damage (%d blocked)." % [
			str(actor["name"]),
			damage,
			blocked,
		],
		Config.EVENT_ANIM_MEDIUM_MS
	))
	events.back().details = {"blocked": blocked, "hp_damage": target_hp - int(target["hp"])}
	if blocked > 0:
		events.back().details["shielded"] = blocked + target_hp - int(target["hp"])

	if int(target["hp"]) <= 0:
		_mark_victory(state, side, events)

	return events


static func end_turn(
	state: BattleState, side: int, rng: RandomNumberGenerator, emit_events: bool = true
) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	if state.battle_over or state.active_side != side:
		return events

	var actor: Dictionary = state.combatants[side]
	var old_qi: int = int(actor["qi"])
	var new_qi: int = mini(int(actor["max_qi"]), old_qi + Config.END_TURN_QI_GAIN)
	if state.round_number == 1 and actor["spirit"] == "Clear Spirit":
		new_qi = mini(int(actor["max_qi"]), new_qi + 1)
	actor["qi"] = new_qi
	if emit_events:
		events.append(BattleEvent.new(
			"turn_recovery",
			side,
			side,
			"",
			new_qi - old_qi,
			"%s recovers %d Qi." % [str(actor["name"]), new_qi - old_qi],
			Config.EVENT_ANIM_MEDIUM_MS
		))

	for i: int in range(Config.END_TURN_DRAW_GAIN):
		var drawn_id: String = _draw_one_card(actor, rng)
		if emit_events and not drawn_id.is_empty():
			events.append(BattleEvent.new(
				"card_drawn",
				side,
				side,
				drawn_id,
				1,
				"%s draws a card before ending their turn." % str(actor["name"]),
				Config.EVENT_ANIM_SHORT_MS
			))

	if emit_events:
		events.append(BattleEvent.new(
			"turn_ended",
			side,
			side,
			"",
			state.turn_number,
			"%s ends their turn." % str(actor["name"]),
			Config.EVENT_ANIM_SHORT_MS
		))

	var recovery := Config.END_TURN_QI_GAIN + int(state.round_number == 1 and actor["spirit"] == "Clear Spirit")
	Tactics.end_turn(actor, old_qi, recovery)
	SchoolCombat.expire(actor)
	var next_side: int = 1 - side
	state.active_side = next_side
	if next_side == state.opening_side:
		state.turn_number += 1
	return events


static func apply_agent_action(
	state: BattleState, side: int, action: Dictionary, cards: Dictionary, rng: RandomNumberGenerator
) -> Array[BattleEvent]:
	match str(action["type"]):
		"card":
			return play_card(state, side, int(action["index"]), cards, rng)
		"basic_strike":
			return play_basic_strike(state, side)
		_:
			return end_turn(state, side, rng)


static func _draw_one_card(actor: Dictionary, rng: RandomNumberGenerator) -> String:
	var current_hand: Array = actor["hand"]
	if current_hand.size() >= 7:
		return ""
	var draw_pile: Array = actor["draw_pile"]
	var discard_pile: Array = actor["discard_pile"]
	if draw_pile.is_empty() and not discard_pile.is_empty():
		for cid: Variant in discard_pile:
			draw_pile.append(str(cid))
		discard_pile.clear()
		_shuffle_variant_array(draw_pile, rng)
	if draw_pile.is_empty():
		return ""
	var drawn: String = str(draw_pile.pop_back())
	var hand: Array = actor["hand"]
	hand.append(drawn)
	return drawn


static func _mark_victory(state: BattleState, winner_side: int, events: Array[BattleEvent]) -> void:
	state.battle_over = true
	state.winner_side = winner_side
	var winner: Dictionary = state.combatants[winner_side]
	events.append(BattleEvent.new(
		"battle_ended",
		winner_side,
		1 - winner_side,
		"",
		1,
		"%s is victorious!" % str(winner["name"]),
		Config.EVENT_ANIM_LONG_MS
	))


static func _shuffle_string_array(arr: Array[String], rng: RandomNumberGenerator) -> void:
	var i: int = arr.size() - 1
	while i > 0:
		var j: int = rng.randi_range(0, i)
		var tmp: String = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp
		i -= 1


static func _shuffle_variant_array(arr: Array, rng: RandomNumberGenerator) -> void:
	var i: int = arr.size() - 1
	while i > 0:
		var j: int = rng.randi_range(0, i)
		var tmp: Variant = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp
		i -= 1
