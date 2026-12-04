class_name MenuScreen
extends Control

signal tab_selected(tab_name: String)
signal meditate_requested()
signal stage_breakthrough_requested()
signal deck_add_requested(card_id: String)
signal deck_remove_requested(index: int)
signal save_requested()
signal close_requested()

var _body_box: VBoxContainer = null
var _feedback_label: Label = null
var _active_tab: String = "Status"


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	var t: Theme = AssetRegistry.get_theme()
	if t != null:
		theme = t

	var dimmer: ColorRect = ColorRect.new()
	dimmer.color = Color(0.0, 0.0, 0.0, 0.65)
	dimmer.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dimmer)

	var panel: PanelContainer = PanelContainer.new()
	panel.anchor_left = 0.08
	panel.anchor_right = 0.92
	panel.anchor_top = 0.08
	panel.anchor_bottom = 0.92
	add_child(panel)

	var root_vbox: VBoxContainer = VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 8)
	panel.add_child(root_vbox)

	var nav: HBoxContainer = HBoxContainer.new()
	nav.add_theme_constant_override("separation", 6)
	root_vbox.add_child(nav)

	for tab_name: String in ["Status", "Deck", "Cultivation", "Bag"]:
		var btn: Button = Button.new()
		btn.text = tab_name
		btn.pressed.connect(func() -> void:
			_active_tab = tab_name
			tab_selected.emit(tab_name)
		)
		nav.add_child(btn)

	var save_btn: Button = Button.new()
	save_btn.text = "Save"
	save_btn.pressed.connect(func() -> void: save_requested.emit())
	nav.add_child(save_btn)

	var close_btn: Button = Button.new()
	close_btn.text = "Close"
	close_btn.pressed.connect(func() -> void: close_requested.emit())
	nav.add_child(close_btn)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(scroll)

	_body_box = VBoxContainer.new()
	_body_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_body_box)

	_feedback_label = Label.new()
	root_vbox.add_child(_feedback_label)


func set_feedback(msg: String) -> void:
	if _feedback_label != null:
		_feedback_label.text = msg


func get_active_tab() -> String:
	return _active_tab


func render(profile: PlayerProfile, realms: Array[RealmDef], items: Dictionary, cultivation: CultivationController) -> void:
	for child: Node in _body_box.get_children():
		child.queue_free()

	var realm_name: String = realms[profile.realm].display_name
	if _active_tab == "Status":
		_add_line("Realm: %s (%s)" % [realm_name, profile.get_stage_label()])
		_add_line("Stage Index (k): %d / 27" % profile.get_stage_index())
		_add_line("XP: %d / %d %s" % [
			profile.xp,
			profile.get_stage_max_xp(),
			"[BOTTLENECK]" if profile.bottleneck else "",
		])
		_add_line("HP: %d / %d | ATK: %d | DEF: %d" % [
			profile.hp,
			profile.get_max_hp(),
			profile.get_atk(),
			profile.get_def(),
		])
		_add_line("Max Qi: %d | Qi Regen: %d" % [profile.get_max_qi(), profile.get_qi_regen()])
		_add_line("Spirit Stones: %d" % profile.stones)
		_add_line("Time: Month %d, Day %d, Slot %d/%d" % [
			profile.month,
			profile.day,
			profile.time_slot + 1,
			Config.SLOTS_PER_DAY,
		])
		_add_line("Location: %s (%d, %d)" % [profile.map_id, profile.tile_pos.x, profile.tile_pos.y])
		_add_line("Respawn: %s (%d, %d)" % [profile.respawn_map_id, profile.respawn_tile_pos.x, profile.respawn_tile_pos.y])
	elif _active_tab == "Deck":
		_add_line("Current Deck (%d / %d):" % [profile.deck.size(), Config.DECK_SIZE_REALM_1])
		for i: int in range(profile.deck.size()):
			var cid: String = profile.deck[i]
			var card: CardDef = CardDatabase.get_card(cid)
			var card_name: String = card.display_name if card != null else cid
			var card_cost: int = card.qi_cost if card != null else 0
			var row: HBoxContainer = HBoxContainer.new()
			_body_box.add_child(row)
			var lbl: Label = Label.new()
			lbl.text = "%d. %s (Qi %d)" % [i + 1, card_name, card_cost]
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(lbl)
			var rm_btn: Button = Button.new()
			rm_btn.text = "Remove"
			var idx: int = i
			rm_btn.pressed.connect(func() -> void: deck_remove_requested.emit(idx))
			row.add_child(rm_btn)

		_add_line("Available Sword & Universal Cards:")
		for card: CardDef in CardDatabase.get_usable_cards_for_realm(profile.realm + 1):
			var row2: HBoxContainer = HBoxContainer.new()
			_body_box.add_child(row2)
			var lbl2: Label = Label.new()
			lbl2.text = "[%s] %s - %s" % [card.slot_code, card.display_name, card.effect_text]
			lbl2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row2.add_child(lbl2)
			var add_btn: Button = Button.new()
			add_btn.text = "Add"
			var add_id: String = card.id
			add_btn.pressed.connect(func() -> void: deck_add_requested.emit(add_id))
			row2.add_child(add_btn)
	elif _active_tab == "Cultivation":
		_add_line("Realm: %s - %s" % [realm_name, profile.get_stage_label()])
		_add_line("Stage XP: %d / %d" % [profile.xp, profile.get_stage_max_xp()])
		var med_btn: Button = Button.new()
		med_btn.text = "Meditate (+%d XP, uses 1 time slot)" % Config.MEDITATE_XP_GAIN
		med_btn.pressed.connect(func() -> void: meditate_requested.emit())
		_body_box.add_child(med_btn)

		if profile.stage < Config.STAGES_PER_REALM - 1:
			var chance_pct: int = int(round(cultivation.get_stage_breakthrough_chance() * 100.0))
			var stone_cost: int = cultivation.get_stage_breakthrough_stone_cost()
			_add_line("Stage Breakthrough: %d%% chance | Cost: %d Stones + %d Pill" % [
				chance_pct,
				stone_cost,
				Config.BREAKTHROUGH_PILL_COST,
			])
			var sb_btn: Button = Button.new()
			sb_btn.text = "Attempt Stage Breakthrough"
			sb_btn.disabled = not profile.bottleneck
			sb_btn.pressed.connect(func() -> void: stage_breakthrough_requested.emit())
			_body_box.add_child(sb_btn)
		else:
			_add_line("At Late Stage! Challenge the Tribulation Hall Guardian for Realm Breakthrough.")
	elif _active_tab == "Bag":
		_add_line("Spirit Stones: %d" % profile.stones)
		if profile.bag.is_empty():
			_add_line("Bag is empty.")
		else:
			for key: Variant in profile.bag.keys():
				var item_id: String = str(key)
				var cnt: int = int(profile.bag[item_id])
				var item_name: String = item_id
				if items.has(item_id):
					item_name = str(items[item_id]["name"])
				_add_line("%s x%d" % [item_name, cnt])


func _add_line(text: String) -> void:
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_box.add_child(lbl)
