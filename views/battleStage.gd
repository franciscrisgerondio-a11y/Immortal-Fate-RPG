class_name BattleStage
extends Control

const FIGHTER_HEIGHT: float = 286.0
const SIDE_MARGIN: float = 8.0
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
	_effect = Sprite2D.new()
	_effect.hide()
	add_child(_effect)
	resized.connect(_place_fighters)


func configure(player: String, enemy: String) -> void:
	if _effect_tween != null:
		_effect_tween.kill()
	_effect.hide()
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
	queue_redraw()


func _draw() -> void:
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


func play_event(event: BattleEvent, card: CardDef, duration: float) -> void:
	var actor: int = event.actor_side
	var target: int = event.target_side
	var effect: String = "sprite_art_" + event.card_id
	match event.type:
		"card_played":
			if card == null:
				return
			var pose: String = "cast"
			match card.card_type:
				CardDef.CardType.ATTACK: pose = "attack"
				CardDef.CardType.DEFENSE: pose = "guard"
			_play_pose(actor, pose, duration)
			var self_cast: bool = card.power <= 0.0
			if event.card_id == "universal_qi_shield":
				effect = "sprite_fx_universal_qi_shield"
			_play_effect(effect, actor, actor if self_cast else target, duration, false)
		"damage":
			if event.card_id == "basic_strike":
				_play_pose(actor, "attack", duration)
				effect = "sprite_fx_universal_basic_strike"
			var blocked: bool = event.amount > 0 and int(event.details.get("blocked", 0)) >= event.amount
			_play_pose(target, "guard" if blocked else "hurt", duration)
			if not AssetRegistry.has_asset(effect):
				effect = "sprite_fx_impact_sparks"
			_play_effect(effect, target, target, duration, true, int(event.details.get("hits", 1)))
		"evaded":
			if event.card_id == "basic_strike":
				_play_pose(actor, "attack", duration)
		"status_tick", "bleed_tick", "wrath_tick":
			_play_pose(target, "hurt", duration)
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


func _play_effect(id: String, origin: int, target: int, duration: float, impact: bool, hits: int = 1) -> void:
	var frames: Array[Texture2D] = AssetRegistry.get_sheet_frames(id)
	if frames.is_empty():
		return
	if _effect_tween != null:
		_effect_tween.kill()
	var start: int = 5 if impact and frames.size() == 8 else 0
	var count: int = (5 if not impact and frames.size() == 8 else frames.size()) - start
	_effect.texture = frames[start]
	_effect.position = _effect_point(origin)
	_effect.show()
	_effect.flip_h = origin == 1
	_effect.scale = Vector2.ONE * (156.0 / frames[0].get_height())
	_effect_tween = create_tween()
	_effect_tween.tween_method(func(progress: float) -> void:
		_effect.position = _effect_point(origin).lerp(_effect_point(target), progress)
		var cycle: float = fposmod(progress * maxi(1, hits), 1.0) if progress < 1.0 else 1.0
		_effect.texture = frames[start + mini(floori(cycle * count), count - 1)]
	, 0.0, 1.0, duration)
	_effect_tween.tween_callback(_effect.hide)
