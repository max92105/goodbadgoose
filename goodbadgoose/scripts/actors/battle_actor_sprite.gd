# BattleActorSprite.gd — size preserved, glow aligned to collider center
class_name BattleActorSprite
extends Node2D

signal clicked(battle_actor)

@onready var sprite: Sprite2D = $Sprite2D
@onready var as2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var glow: ColorRect = $Glow
@onready var area: Area2D = $Area2D
@onready var colshape: CollisionShape2D = $Area2D/CollisionShape2D

var _battle_actor: BattleActor = null
var _targetable: bool = false

func set_battle_actor(battle_actor: BattleActor) -> void:
	_battle_actor = battle_actor

func get_battle_actor() -> BattleActor:
	return _battle_actor

func _ready() -> void:
	_init_glow_box_from_collision()
	_autoplay_default_if_possible()

	# Targeting: wire Area2D signals in code (no editor dependency)
	if area:
		area.input_pickable = true
		if not area.is_connected("input_event", Callable(self, "_on_input_event")):
			area.connect("input_event", Callable(self, "_on_input_event"))
		if not area.is_connected("mouse_entered", Callable(self, "_on_mouse_entered")):
			area.connect("mouse_entered", Callable(self, "_on_mouse_entered"))
		if not area.is_connected("mouse_exited", Callable(self, "_on_mouse_exited")):
			area.connect("mouse_exited", Callable(self, "_on_mouse_exited"))

	# Ensure overlay doesn’t swallow clicks
	if glow and glow is Control:
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glow.visible = false  # start hidden; hover shows it

func _init_glow_box_from_collision() -> void:
	# Read collider → size + position the glow; do NOT change the collider.
	if glow is Control:
		var c := glow as Control
		c.anchor_left = 0.0
		c.anchor_top = 0.0
		c.anchor_right = 0.0
		c.anchor_bottom = 0.0

	var shape: Shape2D = colshape.shape
	var box_size := Vector2.ZERO

	if shape is RectangleShape2D:
		box_size = (shape as RectangleShape2D).size
	elif shape is CapsuleShape2D:
		var cap := shape as CapsuleShape2D
		box_size = Vector2(cap.radius * 2.0, cap.height + cap.radius * 2.0)
	elif shape is CircleShape2D:
		var r := (shape as CircleShape2D).radius
		box_size = Vector2(r * 2.0, r * 2.0)

	if glow is Control:
		var c := glow as Control
		c.size = box_size
		# ALIGNMENT FIX: Control uses top-left; collider is centered at colshape.position
		# So place glow so its top-left = collider center - half size
		c.position = colshape.position - (box_size * 0.5)

func _autoplay_default_if_possible() -> void:
	if as2d == null or as2d.sprite_frames == null:
		return
	var frames := as2d.sprite_frames
	var names: PackedStringArray = frames.get_animation_names()
	if names.is_empty():
		return
	var anim: StringName = &"idle"
	if not frames.has_animation(anim):
		anim = names[0]
	as2d.play(anim)

#
# FACING / FLIP
#
func face_left() -> void:
	if as2d:
		as2d.flip_h = true
	if sprite:
		sprite.flip_h = true

func face_right() -> void:
	if as2d:
		as2d.flip_h = false
	if sprite:
		sprite.flip_h = false

#
# ANIMATION HELPERS
#
func _has_anim(anim: StringName) -> bool:
	return as2d != null and as2d.sprite_frames != null and as2d.sprite_frames.has_animation(anim)

func _duration_of(anim: StringName) -> float:
	if !_has_anim(anim):
		return 0.0
	var frames := as2d.sprite_frames
	var count: int = frames.get_frame_count(anim)
	var fps_val: float = max(1.0, frames.get_animation_speed(anim))
	return float(count) / fps_val

func play_idle() -> void:
	if _has_anim(&"idle"):
		as2d.play(&"idle")

func play_and_wait(anim: StringName) -> void:
	if !_has_anim(anim):
		return
	as2d.play(anim)
	var dur := _duration_of(anim)
	if dur > 0.0 and get_tree() != null:
		var t := get_tree().create_timer(dur)
		if t:
			await t.timeout
	# Return to idle if available
	play_idle()

func play_one_shot(anim: StringName) -> void:
	if !_has_anim(anim):
		return
	as2d.play(anim)
	# fire-and-forget

func die_and_wait() -> void:
	if _has_anim(&"die"):
		await play_and_wait(&"die")
	hide()

# --- Movement helpers (add to BattleActorSprite.gd) ---

var _home_pos: Vector2

func remember_home() -> void:
	# Call once before moving; stores the global starting position.
	_home_pos = global_position

func tween_to_global(target: Vector2, duration: float = 0.25) -> void:
	var tw := create_tween()
	tw.tween_property(self, "global_position", target, duration)
	await tw.finished

func go_home(duration: float = 0.25) -> void:
	if _home_pos == Vector2.ZERO and global_position != Vector2.ZERO:
		_home_pos = global_position
	await tween_to_global(_home_pos, duration)
	
	# --- Parallel movement + animation helpers ---

func start_anim(anim: StringName) -> void:
	if _has_anim(anim):
		as2d.play(anim)

func move_with_anim(delta: Vector2, duration: float, anim: StringName = &"move", return_to_idle: bool = true) -> void:
	# Start the animation (non-blocking) and the tween concurrently
	if _has_anim(anim):
		as2d.play(anim)
	var tw := create_tween()
	tw.tween_property(self, "global_position", global_position + delta, duration)
	await tw.finished
	# If the animation is longer than the tween, wait the remainder (optional)
	if _has_anim(anim):
		var anim_dur := _duration_of(anim)
		var leftover: float = max(0.0, anim_dur - duration)
		if leftover > 0.0:
			var t := get_tree().create_timer(leftover)
			if t:
				await t.timeout
		if return_to_idle:
			play_idle()

func go_home_with_anim(duration: float, anim: StringName = &"move", return_to_idle: bool = true) -> void:
	if _home_pos == Vector2.ZERO and global_position != Vector2.ZERO:
		_home_pos = global_position
	var delta := _home_pos - global_position
	await move_with_anim(delta, duration, anim, return_to_idle)
#
# TARGETING UI hooks
#
func set_targetable(enabled: bool) -> void:
	_targetable = enabled
	if area:
		area.input_pickable = enabled
	if glow and not enabled:
		glow.visible = false

func _on_input_event(viewport, event, shape_idx):
	if not _targetable:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		clicked.emit(_battle_actor)

func show_glow() -> void:
	if glow:
		glow.visible = true

func hide_glow() -> void:
	if glow:
		glow.visible = false

func _on_mouse_entered() -> void:
	if _targetable:
		show_glow()

func _on_mouse_exited() -> void:
	if _targetable:
		hide_glow()
