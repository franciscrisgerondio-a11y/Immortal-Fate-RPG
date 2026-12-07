class_name BattleStage
extends Control

const FIGHTER_SIZE: float = 196.0

var _fighters: Array[AnimatedSprite2D] = []
var _effect: Sprite2D
var _effect_tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.y = 200.0
	size_flags_vertical = Control.SIZE_EXPAND_FILL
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
		if sprite.sprite_frames == null:
			continue
		sprite.modulate = Color.WHITE
		sprite.offset = Vector2.ZERO
		sprite.play(&"idle")
		var extent: Vector2 = sprite.sprite_frames.get_frame_texture(&"idle", 0).get_size()
		sprite.scale = Vector2.ONE * FIGHTER_SIZE / extent.y
	_place_fighters()


func _place_fighters() -> void:
	for side: int in range(_fighters.size()):
		_fighters[side].position = _point(side, 0.52)


func _point(side: int, height: float) -> Vector2:
	return size * Vector2(0.28 if side == 0 else 0.72, height)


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
	_effect.position = _point(origin, 0.43)
	_effect.show()
	_effect.flip_h = origin == 1
	_effect.scale = Vector2.ONE * (156.0 / frames[0].get_height())
	_effect_tween = create_tween()
	_effect_tween.tween_method(func(progress: float) -> void:
		_effect.position = _point(origin, 0.43).lerp(_point(target, 0.43), progress)
		var cycle: float = fposmod(progress * maxi(1, hits), 1.0) if progress < 1.0 else 1.0
		_effect.texture = frames[start + mini(floori(cycle * count), count - 1)]
	, 0.0, 1.0, duration)
	_effect_tween.tween_callback(_effect.hide)
