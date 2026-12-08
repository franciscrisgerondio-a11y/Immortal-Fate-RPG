class_name MenuScreen
extends Control

signal tab_selected(tab_name: String)
signal meditate_requested()
signal stage_breakthrough_requested()
signal deck_add_requested(card_id: String)
signal deck_remove_requested(index: int)
signal card_upgrade_requested(card_id: String)
signal ending_requested(ending: String)
signal path_requested(choice: String)
signal school_requested(slot: int, school: String)
signal respec_requested(preset: String)
signal cooldown_requested(card_id: String)
signal save_requested()
signal close_requested()

var _body_box: VBoxContainer = null
var _feedback_label: Label = null
var _active_tab: String = "Status"
var _tabs: Dictionary[String, Button] = {}
var _profile_name: Label
var _profile_detail: Label
var _profile_portrait: TextureRect


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	theme = StoryUi.menu_theme()

	var dimmer: ColorRect = ColorRect.new()
	dimmer.color = StoryUi.SHADE
	add_child(dimmer)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel: PanelContainer = PanelContainer.new()
	var panel_art: StyleBoxTexture = StoryUi.asset_box("panel_inventory", Vector4(36, 40, 36, 32), 16)
	if panel_art != null:
		panel.add_theme_stylebox_override("panel", panel_art)
	add_child(panel)
	panel.anchor_left = 0.08
	panel.anchor_right = 0.92
	panel.anchor_top = 0.08
	panel.anchor_bottom = 0.92
	panel.offset_left = 0
	panel.offset_top = 0
	panel.offset_right = 0
	panel.offset_bottom = 0

	var margins: MarginContainer = MarginContainer.new()
	for side: String in ["top", "bottom", "left", "right"]:
		margins.add_theme_constant_override("margin_" + side, 28)
	panel.add_child(margins)

	var root_vbox: VBoxContainer = VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 16)
	margins.add_child(root_vbox)
	var banner := HBoxContainer.new()
	banner.add_theme_constant_override("separation", 16)
	root_vbox.add_child(banner)
	_profile_portrait = StoryUi.artwork(banner, null)
	_profile_portrait.custom_minimum_size = Vector2(84, 84)
	var identity := VBoxContainer.new()
	identity.alignment = BoxContainer.ALIGNMENT_CENTER
	banner.add_child(identity)
	_profile_name = StoryUi.heading(identity, "Character", 42)
	_profile_detail = StoryUi.caption(identity, "")

	var nav: HBoxContainer = HBoxContainer.new()
	nav.add_theme_constant_override("separation", 12)
	root_vbox.add_child(nav)

	for tab_name: String in ["Status", "Deck", "Cultivation", "Bag"]:
		var btn: Button = Button.new()
		btn.text = tab_name
		btn.theme_type_variation = &"TianxuTab"
		btn.toggle_mode = true
		btn.pressed.connect(func() -> void:
			_active_tab = tab_name
			tab_selected.emit(tab_name)
		)
		nav.add_child(btn)
		_tabs[tab_name] = btn

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav.add_child(spacer)

	var save_btn: Button = Button.new()
	save_btn.text = "Save"
	save_btn.theme_type_variation = &"TianxuPrimary"
	save_btn.pressed.connect(func() -> void: save_requested.emit())
	nav.add_child(save_btn)

	var close_btn: Button = Button.new()
	close_btn.text = "Close"
	close_btn.theme_type_variation = &"TianxuQuiet"
	close_btn.pressed.connect(func() -> void: close_requested.emit())
	nav.add_child(close_btn)
	root_vbox.add_child(HSeparator.new())

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	root_vbox.add_child(scroll)

	_body_box = VBoxContainer.new()
	_body_box.add_theme_constant_override("separation", 8)
	_body_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_body_box)

	_feedback_label = StoryUi.caption(root_vbox, "")
	_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func set_feedback(msg: String) -> void:
	if _feedback_label != null:
		_feedback_label.text = msg


func get_active_tab() -> String:
	return _active_tab


func render(profile: PlayerProfile, realms: Array[RealmDef], items: Dictionary, cultivation: CultivationController) -> void:
	for child: Node in _body_box.get_children():
		_body_box.remove_child(child)
		child.queue_free()

	var realm_name: String = realms[profile.realm].display_name
	_profile_name.text = profile.given_name if not profile.given_name.is_empty() else "Disciple"
	_profile_detail.text = "%s · %s %s" % [profile.main_school.capitalize(), realm_name, profile.get_stage_label()]
	_profile_portrait.texture = AssetRegistry.sprite_preview(AssetRegistry.hero_sprite(profile.appearance))
	for tab: String in _tabs:
		_tabs[tab].set_pressed_no_signal(tab == _active_tab)
	if _active_tab == "Status":
		_render_status(profile)
	elif _active_tab == "Deck":
		_add_line("Current Deck (%d / %d):" % [profile.deck.size(), Config.deck_size(profile.realm)])
		for i: int in range(profile.deck.size()):
			var cid: String = profile.deck[i]
			var card: CardDef = CardDatabase.get_card(cid)
			var card_name: String = card.display_name if card != null else cid
			var card_cost: int = card.qi_cost if card != null else 0
			var row: HBoxContainer = HBoxContainer.new()
			_body_box.add_child(row)
			_add_card_icon(row, card)
			var lbl: Label = Label.new()
			lbl.text = "%d. %s (Qi %d)" % [i + 1, card_name, card_cost]
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(lbl)
			var rm_btn: Button = Button.new()
			rm_btn.text = "Remove"
			var idx: int = i
			rm_btn.pressed.connect(func() -> void: deck_remove_requested.emit(idx))
			row.add_child(rm_btn)
			rm_btn.visible = Config.DECK_EDITING_ENABLED

		if not Config.DECK_EDITING_ENABLED:
			_add_line("Deck editing unlocks in a later version")
			return
		_add_line("Collection · %s" % ", ".join(profile.schools))
		_add_school_slots(profile)
		_add_cooldown_slot(profile)
		for card: CardDef in CardDatabase.get_usable_cards_for_realm(profile.realm + 1):
			var owned: int = int(profile.collection.get(card.id, 0))
			if owned <= 0 or (card.school_id != "universal" and card.school_id not in profile.schools):
				continue
			var row2: HBoxContainer = HBoxContainer.new()
			_body_box.add_child(row2)
			_add_card_icon(row2, card)
			var lbl2: Label = Label.new()
			lbl2.text = "[%s] %s +%d ×%d · %s" % [card.slot_code, card.display_name, int(profile.upgrades.get(card.id, 0)), owned, card.effect_text]
			lbl2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lbl2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row2.add_child(lbl2)
			var add_btn: Button = Button.new()
			add_btn.text = "Add"
			var add_id: String = card.id
			add_btn.pressed.connect(func() -> void: deck_add_requested.emit(add_id))
			row2.add_child(add_btn)
			var level: int = int(profile.upgrades.get(card.id, 0))
			if owned >= Config.MAX_OWNED_COPIES and level < Config.MAX_UPGRADE_LEVEL:
				var upgrade: Button = Button.new()
				var price: int = (level + 1) * Config.UPGRADE_STONE_PER_LEVEL
				upgrade.text = "Upgrade (%d)" % price
				upgrade.disabled = profile.stones < price
				upgrade.pressed.connect(func() -> void: card_upgrade_requested.emit(add_id))
				row2.add_child(upgrade)
	elif _active_tab == "Cultivation":
		_add_line("Realm: %s - %s" % [realm_name, profile.get_stage_label()])
		_add_respec(profile)
		_add_line("Stage XP: %d / %d" % [profile.xp, profile.get_stage_max_xp()])
		var med_btn: Button = Button.new()
		med_btn.text = "Meditate (+%d XP, uses 1 time slot)" % Config.meditate_xp(profile.get_stage_index())
		med_btn.pressed.connect(func() -> void: meditate_requested.emit())
		_body_box.add_child(med_btn)

		if profile.realm == Config.REALM_COUNT - 1:
			_add_endings(profile)
		elif profile.stage < Config.STAGES_PER_REALM - 1:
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
			if profile.realm < Config.REALM_COUNT - 1:
				var gate: RealmDef = realms[profile.realm]
				_add_line("Tribulation Hall · %s %d/%d" % [
					gate.gate_item_name, profile.get_item_count(gate.gate_item_id), RealmPreview.material_count(profile.realm),
				])
				for path: String in RealmPreview.path_options(profile):
					var option: Button = Button.new()
					option.text = path + (" · Selected" if path == profile.next_gate_choice else "")
					option.disabled = not RealmPreview.can_choose(profile, path)
					option.pressed.connect(func() -> void: path_requested.emit(path))
					_body_box.add_child(option)

	elif _active_tab == "Bag":
		_add_line("Spirit Stones: %d" % profile.stones)
		if profile.bag.is_empty():
			_add_line("Bag is empty.")
		else:
			for key: Variant in profile.bag.keys():
				var item_id: String = str(key)
				var cnt: int = int(profile.bag[item_id])
				var item_name: String = item_id.replace("_", " ").capitalize()
				if items.has(item_id):
					item_name = str(items[item_id]["name"])
				_add_line("%s x%d" % [item_name, cnt])


func _render_status(profile: PlayerProfile) -> void:
	var vital := HBoxContainer.new()
	vital.add_theme_constant_override("separation", 16)
	_body_box.add_child(vital)
	var health: VBoxContainer = _stat_tile(vital, "Vitality", "%d / %d HP" % [profile.hp, profile.get_max_hp()])
	_add_meter(health, profile.hp, profile.get_max_hp(), Color("#c2756c"))
	var stage_title: String = "Cultivation · Stage %d / 27" % profile.get_stage_index()
	if profile.bottleneck:
		stage_title += " · Bottleneck"
	var progress: VBoxContainer = _stat_tile(vital, stage_title, "%d / %d XP" % [profile.xp, profile.get_stage_max_xp()])
	_add_meter(progress, profile.xp, profile.get_stage_max_xp(), StoryUi.JADE)
	var combat := HBoxContainer.new()
	combat.add_theme_constant_override("separation", 12)
	_body_box.add_child(combat)
	_stat_tile(combat, "Attack", str(profile.get_atk()))
	_stat_tile(combat, "Defense", str(profile.get_def()))
	_stat_tile(combat, "Max Qi", str(profile.get_max_qi()))
	_stat_tile(combat, "Qi Recovery", str(profile.get_qi_regen()))
	_stat_tile(combat, "Spirit Stones", str(profile.stones))
	StoryUi.heading(_body_box, "Journey", 28)
	StoryUi.caption(_body_box, "Month %d · Day %d · Slot %d/%d" % [profile.month, profile.day, profile.time_slot + 1, Config.SLOTS_PER_DAY])
	StoryUi.caption(_body_box, "Location · %s (%d, %d)" % [profile.map_id.replace("_", " ").capitalize(), profile.tile_pos.x, profile.tile_pos.y])
	StoryUi.caption(_body_box, "Respawn · %s (%d, %d)" % [profile.respawn_map_id.replace("_", " ").capitalize(), profile.respawn_tile_pos.x, profile.respawn_tile_pos.y])


func _stat_tile(parent: HBoxContainer, title: String, value: String) -> VBoxContainer:
	var frame := PanelContainer.new()
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	StoryUi.framed(frame, 14, StoryUi.BRASS.darkened(0.20))
	parent.add_child(frame)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 5)
	frame.add_child(content)
	StoryUi.caption(content, title)
	StoryUi.heading(content, value, 30)
	return content


func _add_meter(parent: Container, value: int, maximum: int, tint: Color) -> void:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = maximum
	bar.value = value
	bar.custom_minimum_size.y = 12
	bar.add_theme_stylebox_override("background", StoryUi.box(StoryUi.INK, StoryUi.BRASS.darkened(0.35), 0))
	bar.add_theme_stylebox_override("fill", StoryUi.box(tint, tint, 0))
	parent.add_child(bar)


func _add_endings(profile: PlayerProfile) -> void:
	if not profile.ending.is_empty():
		_add_line(profile.ending)
		return
	for ending: String in ["Remain as the sect's guardian", "Wander the heavens", "Return as a mortal teacher"]:
		var choice: Button = Button.new()
		choice.text = ending
		choice.pressed.connect(func() -> void: ending_requested.emit(ending))
		_body_box.add_child(choice)


func _add_school_slots(profile: PlayerProfile) -> void:
	for slot: int in range(1, profile.schools.size()):
		var selector: OptionButton = OptionButton.new()
		for school: String in SchoolCards.NAMES:
			if school != profile.schools[slot] and school in profile.schools:
				continue
			selector.add_item(school.capitalize())
			selector.set_item_metadata(selector.item_count - 1, school)
			if school == profile.schools[slot]:
				selector.select(selector.item_count - 1)
		selector.item_selected.connect(func(index: int) -> void:
			school_requested.emit(slot, str(selector.get_item_metadata(index)))
		)
		_body_box.add_child(selector)


func _add_card_icon(row: HBoxContainer, card: CardDef) -> void:
	var texture: Texture2D = AssetRegistry.get_card_texture(card)
	if texture == null:
		return
	var icon: TextureRect = TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = Vector2(44, 44)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)


func _add_cooldown_slot(profile: PlayerProfile) -> void:
	if profile.realm < 2:
		return
	_add_line("Cooldown reduction slot")
	var selector: OptionButton = OptionButton.new()
	selector.add_item("None")
	selector.set_item_metadata(0, "")
	var seen: Dictionary = {}
	for id: String in profile.deck:
		var card: CardDef = CardDatabase.get_card(id)
		if card == null or card.cooldown <= 0 or seen.has(id):
			continue
		seen[id] = true
		selector.add_item(card.display_name)
		selector.set_item_metadata(selector.item_count - 1, id)
		if id == profile.cooldown_card:
			selector.select(selector.item_count - 1)
	selector.item_selected.connect(func(index: int) -> void:
		cooldown_requested.emit(str(selector.get_item_metadata(index)))
	)
	_body_box.add_child(selector)


func _add_respec(profile: PlayerProfile) -> void:
	if profile.realm == 0 or profile.last_respec_realm == profile.realm:
		return
	_add_line("Stat respec · once per realm")
	for preset: String in ["Balanced", "Vanguard", "Guardian", "Mystic"]:
		if preset == profile.stat_preset:
			continue
		var choice: Button = Button.new()
		choice.text = preset
		choice.pressed.connect(func() -> void: respec_requested.emit(preset))
		_body_box.add_child(choice)


func _add_line(text: String) -> void:
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_box.add_child(lbl)
