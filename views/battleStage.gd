class_name BattleStage
extends Control

const FIGHTER_HEIGHT: float = 286.0
const SIDE_MARGIN: float = 8.0
const SKILL_EFFECT_SCALE: float = 2.5
const FULL_EFFECT_STAGE := Vector2(1600.0, 900.0)
const MELEE_EFFECT: String = "sprite_fx_universal_basic_strike"
const SHIELD_EFFECT: String = "sprite_fx_universal_qi_shield"
const DAMAGE_RED := Color("#ff515d")
const DAMAGE_SLASH: Array[Vector2] = [
	Vector2(-86, 60), Vector2(-46, 12), Vector2(27, -42),
	Vector2(88, -64), Vector2(49, -23), Vector2(-24, 34),
]
const SKILL_TIMINGS: Array[Vector3] = [
	Vector3(0.50, 0.70, 0.30), Vector3(0.60, 0.70, 0.35), Vector3(0.75, 0.75, 0.40),
]
const SCHOOL_LIGHT: Dictionary = {
	"blade": Color("#ff747a"), "spear": Color("#f6ba73"), "sword": Color("#a2dafa"),
	"fist": Color("#ffc28a"), "palm": Color("#7cf3d7"), "finger": Color("#c5a7f8"),
	"fire": Color("#ff9e57"), "water": Color("#7fd6ff"), "thunder": Color("#eadaff"),
	"wind": Color("#9bf0db"), "earth": Color("#ffcc7c"), "wood": Color("#afef87"),
}
enum SkillPhase { NONE, CHARGE, TRAVEL, MOVE, MANIFEST, IMPACT }
const CONTACT_SHADOW: Array[Vector2] = [
	Vector2(-1.0, -0.35), Vector2(-0.66, -1.0), Vector2(0.66, -1.0),
	Vector2(1.0, -0.35), Vector2(1.0, 0.35), Vector2(0.66, 1.0),
	Vector2(-0.66, 1.0), Vector2(-1.0, 0.35),
]

var _fighters: Array[AnimatedSprite2D] = []
var _idle_bounds: Array[Rect2] = [Rect2(), Rect2()]
var _foot_positions: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var _standing_height: float
var _effect: Sprite2D
var _effect_tween: Tween
var _energy: Node2D
var _damage_anchors: Array[Node2D] = []
var _phase: SkillPhase
var _phase_progress: float
var _skill_tier: int
var _skill_color: Color
var _skill_hits: int
var _extra_contact_side: int = -1
var _grounded_skill: bool
var _skill_ground: Vector2
var _trail_end: Vector2
var _frame_anchor_offsets: Dictionary[String, PackedVector2Array] = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for side: int in range(2):
		var sprite: AnimatedSprite2D = AnimatedSprite2D.new()
		add_child(sprite)
		sprite.animation_finished.connect(func() -> void:
			if sprite.animation != &"ko":
				sprite.play(&"idle")
		)
		_fighters.append(sprite)
	_energy = Node2D.new()
	_energy.draw.connect(_draw_skill_energy)
	add_child(_energy)
	_effect = Sprite2D.new()
	_effect.hide()
	add_child(_effect)
	for side: int in range(2):
		var anchor := Node2D.new()
		add_child(anchor)
		_damage_anchors.append(anchor)
	resized.connect(_place_fighters)


func configure(player: String, enemy: String) -> void:
	_clear_effect()
	for anchor: Node2D in _damage_anchors:
		for feedback: Node2D in anchor.get_children():
			feedback.hide()
			feedback.queue_free()
	var ids: Array[String] = [player, enemy]
	for side: int in range(2):
		var sprite: AnimatedSprite2D = _fighters[side]
		sprite.sprite_frames = AssetRegistry.get_combat_frames(ids[side])
		sprite.flip_h = AssetRegistry.faces_left(ids[side]) != (side == 1)
		_idle_bounds[side] = Rect2()
		if sprite.sprite_frames == null:
			continue
		sprite.modulate = Color.WHITE
		sprite.offset = Vector2.ZERO
		sprite.play(&"idle")
		var frame: Texture2D = sprite.sprite_frames.get_frame_texture(&"idle", 0)
		var image: Image = frame.get_image()
		var visible_rect: Rect2 = Rect2(image.get_used_rect()) if image != null else Rect2()
		if not visible_rect.has_area():
			visible_rect.size = frame.get_size()
		_idle_bounds[side] = Rect2(visible_rect.position - frame.get_size() * 0.5, visible_rect.size)
	_place_fighters()


func set_standing_area(player_feet: Vector2, enemy_feet: Vector2, available_height: float) -> void:
	_foot_positions[0] = player_feet
	_foot_positions[1] = enemy_feet
	_standing_height = clampf(available_height, 1.0, FIGHTER_HEIGHT)
	_place_fighters()


func _place_fighters() -> void:
	for side: int in range(_fighters.size()):
		var bounds: Rect2 = _idle_bounds[side]
		if not bounds.has_area():
			continue
		var sprite: AnimatedSprite2D = _fighters[side]
		var feet: Vector2 = _foot_positions[side]
		var half_width: float = maxf(1.0, minf(feet.x, size.x - feet.x) - SIDE_MARGIN)
		var zoom: float = minf(_standing_height / bounds.size.y, 2.0 * half_width / bounds.size.x)
		var center_x: float = bounds.get_center().x * (-1.0 if sprite.flip_h else 1.0)
		sprite.scale = Vector2.ONE * zoom
		sprite.position = feet - Vector2(center_x, bounds.end.y) * zoom
	for side: int in range(_damage_anchors.size()):
		_damage_anchors[side].position = _effect_point(side)
	queue_redraw()


func _draw() -> void:
	if _phase != SkillPhase.NONE and _skill_tier > 0:
		var shade: float = _phase_progress if _phase == SkillPhase.CHARGE else 1.0
		if _phase == SkillPhase.IMPACT:
			shade = 1.0 - _phase_progress
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.05, 0.12, shade * _skill_tier * 0.14))
	for side: int in range(_fighters.size()):
		var bounds: Rect2 = _idle_bounds[side]
		if not bounds.has_area():
			continue
		var visible_size: Vector2 = bounds.size * _fighters[side].scale
		var radius: Vector2 = Vector2(minf(visible_size.x * 0.36, 54.0), minf(visible_size.y * 0.033, 9.0))
		draw_set_transform(_foot_positions[side].round(), 0.0, radius)
		draw_colored_polygon(PackedVector2Array(CONTACT_SHADOW), Color(0.035, 0.045, 0.055, 0.44))


func _effect_point(side: int) -> Vector2:
	var height: float = _idle_bounds[side].size.y * _fighters[side].scale.y
	return _foot_positions[side] - Vector2(0.0, (height if height > 0.0 else _standing_height) * 0.58)


static func skill_timing(card: CardDef) -> Vector3:
	return SKILL_TIMINGS[_tier_index(card)]


static func _tier_index(card: CardDef) -> int:
	return 2 if card.required_realm >= 7 else int(card.required_realm >= 4)


func play_skill(card: CardDef, actor: int, target: int, hits: int, blocked: bool, playback: float,
	on_land: Callable) -> void:
	_clear_effect()
	_skill_tier = _tier_index(card)
	_skill_hits = hits
	_skill_color = SCHOOL_LIGHT.get(card.school_id, Color("#b4d6ff"))
	var timing: Vector3 = skill_timing(card) * playback
	var effect_id: String = "sprite_art_" + card.id
	var frames: Array[Texture2D] = AssetRegistry.get_sheet_frames(effect_id)
	if frames.is_empty():
		effect_id = _fallback_skill_effect(card)
		frames = AssetRegistry.get_sheet_frames(effect_id)
	var release: Dictionary = AssetRegistry.get_effect_release(effect_id, frames)
	var release_frames: Array[Texture2D] = release["frames"]
	var impact_start: int = release["impact_start"]
	var motion: String = AssetRegistry.get_effect_motion(effect_id)
	var projectile: bool = motion == "projectile"
	var moving: bool = motion == "movement"
	var attacks_defender: bool = card.power > 0.0 or card.bleed_apply > 0 or hits > 0
	var missed_projectile: bool = projectile and attacks_defender and hits == 0
	var caster_pose_effect: bool = motion != "target" and AssetRegistry.effect_anchors_to_caster(effect_id)
	var on_caster: bool = not projectile and (moving or not attacks_defender or caster_pose_effect)
	var anchor_side: int = actor if on_caster else target
	var impact_alpha: float = 1.0 if hits > 0 or on_caster or (projectile and not missed_projectile) else 0.55
	_extra_contact_side = target if on_caster and hits > 0 else -1
	_grounded_skill = motion in ["eruption", "descent"]
	var ground_travel: bool = projectile and release["track"] == "ground"
	var rising: bool = projectile and release["track"] == "rising"
	var manifests: bool = not projectile and not moving
	var pose: String = _skill_pose(card, actor)
	var caster: AnimatedSprite2D = _fighters[actor]
	var holds_cast: bool = manifests and pose.begins_with("cast") and caster.sprite_frames != null \
		and caster.sprite_frames.has_animation(pose)
	var direction: float = 1.0 if actor == 0 else -1.0
	var drop_offset := Vector2.ZERO
	if motion == "descent":
		var height: float = 270.0 + _skill_tier * 70.0
		drop_offset = Vector2(-direction * height * float(release["drop_slope"]), -height)
	var angled_drop: bool = not is_zero_approx(drop_offset.x)
	var lead_bias: float = 0.0
	if angled_drop or rising:
		lead_bias = -0.35 if release["faces_left"] else 0.35
	var frame_offsets: PackedVector2Array = _effect_frame_offsets(effect_id, frames, _grounded_skill or ground_travel,
		impact_start, lead_bias)
	var launch_offset := Vector2(direction * 58.0, 0.0) if projectile else Vector2.ZERO
	var impact_flip: bool = actor == 1 and (not manifests or angled_drop or effect_id == MELEE_EFFECT)
	_effect.flip_h = (actor == 1) != bool(release["faces_left"]) if projectile or angled_drop else impact_flip
	var aim := func(side: int, launch: bool) -> Vector2:
		if ground_travel:
			return _foot_positions[side]
		var point: Vector2 = _effect_point(side)
		if rising:
			var chest_height: float = _foot_positions[side].y - point.y
			point.y += chest_height * (0.73 if launch else -0.48)
		return point
	var projectile_destination := func() -> Vector2:
		var point: Vector2 = aim.call(target, false)
		if missed_projectile:
			point.x -= direction * 84.0
		return point
	_effect.show()
	_play_pose(actor, pose, timing.y + timing.z)
	caster.pause()

	var update_charge: Callable = func(progress: float) -> void:
		var charge_origin: Vector2 = aim.call(actor, true)
		var point: Vector2 = charge_origin + launch_offset * progress
		if _grounded_skill:
			_skill_ground = _foot_positions[anchor_side]
		var alpha: float = 0.0 if manifests else 0.45 + progress * 0.55
		_set_skill_frame(frames, 0, point, lerpf(48.0, 126.0 + 56.0 * _skill_tier, progress), alpha,
			frame_offsets[0] if not frame_offsets.is_empty() else Vector2.ZERO)
		_set_skill_phase(SkillPhase.CHARGE, progress)
	update_charge.call(0.0)
	_effect_tween = create_tween()
	_effect_tween.tween_method(update_charge, 0.0, 1.0, timing.x)
	_effect_tween.tween_callback(func() -> void:
		if holds_cast:
			# The cast sheets show a separate shot after the wind-up frame.
			caster.set_frame_and_progress(mini(1, caster.sprite_frames.get_frame_count(pose) - 1), 0.0)
		else:
			_play_pose(actor, pose, timing.y + timing.z)
	)
	_effect_tween.tween_method(func(progress: float) -> void:
		if manifests:
			_update_manifest_strike(progress, anchor_side, drop_offset, release_frames, frame_offsets)
			return
		var point: Vector2
		if moving:
			point = _effect_point(actor) + Vector2.UP * sin(progress * PI) * 40.0
		else:
			var start: Vector2 = aim.call(actor, true) + launch_offset
			point = start.lerp(projectile_destination.call(), smoothstep(0.0, 1.0, progress))
			_trail_end = point.lerp(start, 0.24)
		var index: int = mini(floori(progress * release_frames.size()), release_frames.size() - 1)
		var extent: float = lerpf(126.0, 211.0, progress) + _skill_tier * lerpf(56.0, 94.0, progress)
		_set_skill_frame(release_frames, index, point, extent, 1.0,
			frame_offsets[index] if not frame_offsets.is_empty() else Vector2.ZERO)
		_set_skill_phase(SkillPhase.MOVE if moving else SkillPhase.TRAVEL, progress)
	, 0.0, 1.0, timing.y)
	_effect_tween.tween_callback(func() -> void:
		_effect.flip_h = impact_flip
		on_land.call()
		if holds_cast:
			caster.play(&"idle")
		if hits > 0:
			_play_pose(target, "guard" if blocked else "hurt", timing.z)
	)
	_effect_tween.tween_method(func(progress: float) -> void:
		# The art plays once while the procedural hit flashes repeat around it.
		var count: int = frames.size() - impact_start
		var index: int = impact_start + mini(floori(progress * count), count - 1)
		var extent: float = (240.0 + 130.0 * _skill_tier) * lerpf(0.84, 1.22, progress)
		var fade: float = 1.0 - smoothstep(0.68, 1.0, progress)
		_skill_ground = _foot_positions[anchor_side]
		var end: Vector2 = _skill_ground if _grounded_skill else aim.call(anchor_side, false)
		if projectile:
			end = projectile_destination.call()
		var offset: Vector2 = frame_offsets[index] if not frame_offsets.is_empty() else Vector2.ZERO
		_set_skill_frame(frames, index, end, extent, fade * impact_alpha, offset)
		_set_skill_phase(SkillPhase.IMPACT, progress)
	, 0.0, 1.0, timing.z)
	await _effect_tween.finished
	_clear_effect()


func _effect_frame_offsets(effect_id: String, frames: Array[Texture2D], grounded: bool,
	impact_start: int, lead_bias: float) -> PackedVector2Array:
	if _frame_anchor_offsets.has(effect_id):
		return _frame_anchor_offsets[effect_id]
	var offsets := PackedVector2Array()
	if frames.is_empty():
		return offsets
	var sheet: Image = (frames[0] as AtlasTexture).atlas.get_image()
	if sheet == null:
		return offsets
	for index: int in range(frames.size()):
		var frame: AtlasTexture = frames[index]
		var pixels: Image = sheet.get_region(Rect2i(frame.region))
		var bounds := Rect2(pixels.get_used_rect())
		if not bounds.has_area():
			offsets.append(Vector2.ZERO)
			continue
		var x: float = frame.get_width() * 0.5 - bounds.get_center().x
		if index < impact_start:
			# Track the front of an angled blade during flight, then center its impact burst.
			x -= bounds.size.x * lead_bias
		var y: float = frame.get_height() * 0.5 - bounds.end.y if grounded else 0.0
		offsets.append(Vector2(x, y))
	_frame_anchor_offsets[effect_id] = offsets
	return offsets


func _update_manifest_strike(progress: float, target: int, drop_offset: Vector2,
	frames: Array[Texture2D], offsets: PackedVector2Array) -> void:
	_skill_ground = _foot_positions[target]
	var point: Vector2 = _skill_ground if _grounded_skill else _effect_point(target)
	point += drop_offset * (1.0 - progress * progress)
	var index: int = mini(floori(progress * frames.size()), frames.size() - 1)
	var extent: float = lerpf(92.0, (240.0 + 130.0 * _skill_tier) * 0.84, smoothstep(0.0, 1.0, progress))
	_set_skill_frame(frames, index, point, extent, lerpf(0.35, 1.0, smoothstep(0.0, 0.28, progress)),
		offsets[index] if not offsets.is_empty() else Vector2.ZERO)
	_set_skill_phase(SkillPhase.MANIFEST, progress)


func _set_skill_frame(frames: Array[Texture2D], index: int, point: Vector2, extent: float, alpha: float,
	anchor_offset: Vector2 = Vector2.ZERO) -> void:
	_effect.position = point
	_effect.offset = Vector2(-anchor_offset.x if _effect.flip_h else anchor_offset.x, anchor_offset.y)
	_effect.texture = null if frames.is_empty() else frames[index]
	if _effect.texture != null:
		_effect.scale = Vector2.ONE * (extent * _effect_visual_scale() / _effect.texture.get_height())
	_effect.modulate.a = alpha


func _effect_visual_scale() -> float:
	var fit: Vector2 = size / FULL_EFFECT_STAGE
	return SKILL_EFFECT_SCALE * clampf(minf(fit.x, fit.y), 0.1, 1.0)


func _set_skill_phase(phase: SkillPhase, progress: float) -> void:
	_phase = phase
	_phase_progress = progress
	queue_redraw()
	_energy.queue_redraw()


func _clear_effect() -> void:
	if _effect_tween != null:
		_effect_tween.kill()
		_effect_tween = null
	_effect.hide()
	_effect.offset = Vector2.ZERO
	_effect.modulate = Color.WHITE
	_set_skill_phase(SkillPhase.NONE, 0.0)


func _burst_progress(progress: float) -> float:
	var bursts: int = clampi(_skill_hits, 1, 4)
	return fposmod(progress * bursts, 1.0) if progress < 1.0 else 1.0


func _draw_skill_energy() -> void:
	if _phase == SkillPhase.NONE:
		return
	var point: Vector2 = _effect.position
	var progress: float = _phase_progress
	var glow: Color = _skill_color
	var effect_scale: float = _effect_visual_scale()
	var stroke: float = sqrt(effect_scale)
	match _phase:
		SkillPhase.CHARGE:
			var radius: float = lerpf(12.0, 39.0 + _skill_tier * 27.0, progress) * effect_scale
			if _grounded_skill:
				_draw_ground_ring(54.0 * effect_scale, smoothstep(0.38, 1.0, progress) * 0.42, stroke)
			_energy.draw_circle(point, radius * 1.48, Color(glow, 0.08 + progress * 0.11))
			_energy.draw_circle(point, radius, Color(glow, 0.16 + progress * 0.21))
			_energy.draw_arc(point, radius * 1.2, 0.0, TAU, 48, Color(glow, progress * 0.72), 3.0 * stroke, true)
			_energy.draw_circle(point, radius * 0.30, Color(glow.lightened(0.65), progress * 0.54))
			if _skill_tier == 2:
				_energy.draw_arc(point, radius * 1.6, progress * TAU, progress * TAU + 1.5 * PI,
					42, Color(glow, progress * 0.64), 2.0 * stroke, true)
			var orbit_radius: float = radius * (1.6 if _grounded_skill else 3.0) + 35.0
			for mote: int in range(9 + _skill_tier * 6):
				var orbit: float = fposmod(progress * 1.22 + mote * 0.39, 1.0)
				var angle: float = mote * 2.4 + progress * (1.6 + _skill_tier * 0.6)
				var offset: Vector2 = Vector2.from_angle(angle) * lerpf(orbit_radius, radius * 0.5, orbit)
				var mote_size: float = (3.0 + mote % 3) * stroke
				_energy.draw_rect(Rect2((point + offset).round(), Vector2.ONE * mote_size),
					Color(glow, sin(orbit * PI) * progress * 0.92))
		SkillPhase.TRAVEL, SkillPhase.MOVE:
			var radius: float = (21.0 + _skill_tier * 16.0) * effect_scale
			var span: Vector2 = point - _trail_end
			if _phase == SkillPhase.TRAVEL and span.length_squared() > 1.0:
				var edge: Vector2 = span.normalized().orthogonal() * radius * 0.48
				_energy.draw_colored_polygon(PackedVector2Array([_trail_end, point + edge, point - edge]), Color(glow, 0.24))
				_energy.draw_line(_trail_end.lerp(point, 0.3), point, Color(glow.lightened(0.25), 0.36),
					radius * 0.12, true)
			_energy.draw_circle(point, radius, Color(glow, 0.26))
			_energy.draw_circle(point, radius * 0.55, Color(glow.lightened(0.45), 0.32))
		SkillPhase.MANIFEST:
			var radius: float = lerpf(33.0, 83.0 + _skill_tier * 18.0, progress) * effect_scale
			_draw_ground_ring(radius, smoothstep(0.0, 0.24, progress) * 0.72, stroke)
		SkillPhase.IMPACT:
			if _grounded_skill:
				var ground_radius: float = lerpf(82.0, 158.0 + _skill_tier * 26.0, progress) * effect_scale
				_draw_ground_ring(ground_radius, (1.0 - progress) * 0.78, stroke)
				point.y -= 42.0
			if _extra_contact_side >= 0:
				point = _effect_point(_extra_contact_side)
			if _skill_hits == 0:
				var radius: float = lerpf(27.0, 82.0 + _skill_tier * 28.0, progress) * effect_scale
				_energy.draw_arc(point, radius, 0.0, TAU, 48, Color(glow, (1.0 - progress) * 0.58), 3.0 * stroke, true)
				return
			var burst: float = _burst_progress(progress)
			var radius: float = lerpf(32.0, 134.0 + _skill_tier * 68.0, burst) * effect_scale
			_energy.draw_circle(point, radius * 0.63, Color(glow, (1.0 - burst) * 0.37))
			_energy.draw_arc(point, radius, 0.0, TAU, 56, Color(glow, (1.0 - burst) * 0.74), 5.0 * stroke, true)
			if _skill_tier > 0:
				_energy.draw_arc(point, radius * 1.31, 0.0, TAU, 56, Color(glow, (1.0 - burst) * 0.38), 3.0 * stroke, true)
			for ray: int in range(8 + _skill_tier * 4):
				var angle: float = TAU * ray / float(8 + _skill_tier * 4) + 0.3
				var outward: Vector2 = Vector2.from_angle(angle)
				_energy.draw_line(point + outward * radius * 0.75, point + outward * radius * 1.27,
					Color(glow.lightened(0.35), (1.0 - burst) * 0.75), 3.0 * stroke, true)


func _draw_ground_ring(radius: float, alpha: float, stroke: float) -> void:
	_energy.draw_set_transform(_skill_ground, 0.0, Vector2(1.0, 0.26))
	_energy.draw_circle(Vector2.ZERO, radius * 0.86, Color(_skill_color, alpha * 0.23))
	_energy.draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(_skill_color, alpha), 4.0 * stroke, true)
	_energy.draw_arc(Vector2.ZERO, radius * 0.76, 0.0, TAU, 48, Color(_skill_color, alpha * 0.47), 2.0 * stroke, true)
	_energy.draw_set_transform(Vector2.ZERO)


func _fallback_skill_effect(card: CardDef) -> String:
	if card.power > 0.0:
		return MELEE_EFFECT
	return SHIELD_EFFECT if card.shield_power > 0.0 else "sprite_fx_buff_aura"


func _skill_pose(card: CardDef, actor: int) -> String:
	var pose: String = "cast"
	match card.card_type:
		CardDef.CardType.ATTACK: pose = "attack"
		CardDef.CardType.DEFENSE: pose = "guard"
	var clips: SpriteFrames = _fighters[actor].sprite_frames
	if clips != null:
		var school_pose: String = pose + "_" + card.school_id
		if pose == "attack" and clips.has_animation("cast_" + card.school_id):
			return "cast_" + card.school_id
		if clips.has_animation(school_pose):
			return school_pose
	return pose


func show_damage(side: int, amount: int) -> void:
	if amount <= 0:
		return
	var anchor: Node2D = _damage_anchors[side]
	var label_offset: float = 48.0 * (anchor.get_child_count() % 3)
	var feedback := Node2D.new()
	anchor.add_child(feedback)

	var slash := Node2D.new()
	slash.draw.connect(func() -> void:
		slash.draw_colored_polygon(PackedVector2Array(DAMAGE_SLASH), Color("#430c1b"))
		slash.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * 0.88)
		slash.draw_colored_polygon(PackedVector2Array(DAMAGE_SLASH), Color("#f52445"))
		slash.draw_line(Vector2(-60, 42), Vector2(64, -47), Color("#ff9c9d"), 5.0, true)
	)
	slash.scale = Vector2.ONE * 0.70
	slash.rotation = 0.2 if side == 0 else -0.12
	feedback.add_child(slash)

	var number := Label.new()
	number.text = "-%d" % amount
	number.size = Vector2(218, 72)
	number.position = Vector2(-109.0, -116.0 - label_offset)
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number.add_theme_font_size_override("font_size", 58)
	number.add_theme_color_override("font_color", DAMAGE_RED)
	number.add_theme_color_override("font_outline_color", Color("#25070e"))
	number.add_theme_constant_override("outline_size", 13)
	feedback.add_child(number)

	var motion: Tween = feedback.create_tween().set_parallel()
	motion.tween_property(slash, "scale", Vector2.ONE * 1.12, 0.21).set_ease(Tween.EASE_OUT)
	motion.tween_property(slash, "modulate:a", 0.0, 0.22).set_delay(0.08)
	motion.tween_property(number, "position:y", number.position.y - 52.0, 0.70).set_ease(Tween.EASE_OUT)
	motion.tween_property(number, "modulate:a", 0.0, 0.27).set_delay(0.43)
	motion.chain().tween_callback(feedback.queue_free)


func play_event(event: BattleEvent, duration: float) -> void:
	var actor: int = event.actor_side
	var target: int = event.target_side
	match event.type:
		"damage":
			var effect: String = "sprite_fx_impact_sparks"
			var basic_strike: bool = event.card_id == "basic_strike"
			if basic_strike:
				_play_pose(actor, "attack", duration)
				effect = MELEE_EFFECT
			var blocked: bool = event.amount > 0 and int(event.details.get("blocked", 0)) >= event.amount
			_play_pose(target, "guard" if blocked else "hurt", duration)
			_play_effect(effect, target, duration, actor if basic_strike else target)
			show_damage(target, event.hp_damage())
		"evaded":
			if event.card_id == "basic_strike":
				_play_pose(actor, "attack", duration)
		"status_applied":
			var aura: String = "buff" if actor == target else "debuff"
			_play_effect("sprite_fx_" + aura + "_aura", target, duration)
		"status_tick", "bleed_tick", "wrath_tick":
			var lost_hp: int = event.hp_damage()
			_play_pose(target, "hurt" if lost_hp > 0 else "guard", duration)
			show_damage(target, lost_hp)
		"battle_ended":
			_play_pose(target, "ko", duration)


func _play_pose(side: int, pose: String, duration: float) -> void:
	var sprite: AnimatedSprite2D = _fighters[side]
	if sprite.sprite_frames == null:
		return
	if not sprite.sprite_frames.has_animation(pose):
		if pose == "ko":
			sprite.pause()
			sprite.modulate.a = 0.45
			return
		if pose == "hurt" or pose == "guard":
			var recoil: Tween = sprite.create_tween()
			sprite.offset.x = -22.0 if side == 0 else 22.0
			recoil.tween_property(sprite, "offset:x", 0.0, duration)
			return
		pose = "attack" if pose == "cast" and sprite.sprite_frames.has_animation(&"attack") else "idle"
	var count: int = sprite.sprite_frames.get_frame_count(pose)
	var fps: float = sprite.sprite_frames.get_animation_speed(pose)
	sprite.play(pose, 1.0 if pose == "idle" else count / (fps * duration))
	sprite.set_frame_and_progress(0, 0.0)


func _play_effect(id: String, side: int, duration: float, facing_side: int = -1) -> void:
	var frames: Array[Texture2D] = AssetRegistry.get_sheet_frames(id)
	if frames.is_empty():
		return
	_clear_effect()
	_effect.texture = frames[0]
	_effect.position = _effect_point(side)
	_effect.show()
	_effect.flip_h = (facing_side if facing_side >= 0 else side) == 1
	_effect.scale = Vector2.ONE * (156.0 / frames[0].get_height())
	_effect_tween = create_tween()
	_effect_tween.tween_method(func(progress: float) -> void:
		_effect.position = _effect_point(side)
		_effect.texture = frames[mini(floori(progress * frames.size()), frames.size() - 1)]
	, 0.0, 1.0, duration)
	_effect_tween.tween_callback(_effect.hide)
