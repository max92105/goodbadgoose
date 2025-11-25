class_name ActorAnimator
extends Node

@export var animated_sprite: AnimatedSprite2D

var _home_position: Vector2

func _ready():
	if not animated_sprite and get_parent() is Node2D:
		animated_sprite = get_parent().find_child("AnimatedSprite2D", false, false)
	
	if animated_sprite:
		_play_safe(&"idle")

func play_and_wait(anim: StringName) -> void:
	if not _has_animation(anim):
		return
	
	animated_sprite.play(anim)
	var duration = _get_duration(anim)
	
	if duration > 0:
		await get_tree().create_timer(duration).timeout
	
	_play_safe(&"idle")

func play(anim: StringName) -> void:
	_play_safe(anim)

func play_idle(health_percent: float = 1.0) -> void:
	if not animated_sprite:
		return
	
	# Fainted state (0% HP)
	if health_percent <= 0.0:
		if _has_animation(&"faint"):
			animated_sprite.play(&"faint")
			return
	
	# Hurt state (30% HP or less)
	if health_percent <= 0.3:
		if _has_animation(&"idle_hurt"):
			animated_sprite.play(&"idle_hurt")
			return
	
	# Default idle
	_play_safe(&"idle")

func set_flip_h(flipped: bool) -> void:
	if animated_sprite:
		animated_sprite.flip_h = flipped

func is_flipped() -> bool:
	return animated_sprite.flip_h if animated_sprite else false

func _has_animation(anim: StringName) -> bool:
	return (animated_sprite 
		and animated_sprite.sprite_frames 
		and animated_sprite.sprite_frames.has_animation(anim))

func _get_duration(anim: StringName) -> float:
	if not _has_animation(anim):
		return 0.0
	
	var frames = animated_sprite.sprite_frames
	var count = frames.get_frame_count(anim)
	var fps = max(1.0, frames.get_animation_speed(anim))
	return float(count) / fps

func _play_safe(anim: StringName) -> void:
	if _has_animation(anim):
		animated_sprite.play(anim)
	elif _has_animation(&"idle"):
		animated_sprite.play(&"idle")
