class_name Player
extends CharacterBody2D

@export var speed := 400
@onready var animated_sprite = $AnimatedSprite2D

signal stepped_to_tile(tile_position: Vector2)

var last_tile := Vector2.ZERO
var last_animation_direction = "down"

func direction_to_animation(direction) -> String:
	
	if direction == Vector2.ZERO:
		return "down"
		
	var angle = direction.angle()
	var deg = rad_to_deg(angle)

	if deg < 0:
		deg += 360

	if deg >= 337.5 or deg < 22.5:
		return "right"
	elif deg >= 22.5 and deg < 67.5:
		return "down_right"
	elif deg >= 67.5 and deg < 112.5:
		return "down"
	elif deg >= 112.5 and deg < 157.5:
		return "down_left"
	elif deg >= 157.5 and deg < 202.5:
		return "left"
	elif deg >= 202.5 and deg < 247.5:
		return "up_left"
	elif deg >= 247.5 and deg < 292.5:
		return "up"
	elif deg >= 292.5 and deg < 337.5:
		return "up_right"

	return "down"


func _ready() -> void:
	animated_sprite.play("idle_" + last_animation_direction)

func _physics_process(delta):
	if Globals.game_manager.game_state.current_mode == GameState.Mode.BATTLE:
		return
		
	var direction = Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)
	
	if direction != Vector2.ZERO:
		direction = direction.normalized()
		velocity = direction * speed
		last_animation_direction = direction_to_animation(direction)
		animated_sprite.play("run_" + last_animation_direction)
	else:
		velocity = Vector2.ZERO
		animated_sprite.play("idle_" + last_animation_direction)

		
	move_and_slide()

	var current_tile = global_position.floor()
	if current_tile != last_tile:
		last_tile = current_tile
		emit_signal("stepped_to_tile", current_tile)
		
func disable_camera():
	$Camera2D.enabled = false

func enable_camera():
	$Camera2D.enabled = true
