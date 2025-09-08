class_name Player
extends CharacterBody2D

@export var speed := 400

signal stepped_to_tile(tile_position: Vector2)

var last_tile := Vector2.ZERO

func _physics_process(delta):
	if Globals.get_gamemanager().game_state.current_mode == GameState.Mode.BATTLE:
		return
		
	var direction = Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)
	velocity = direction.normalized() * speed
	move_and_slide()

	var current_tile = global_position.floor()
	if current_tile != last_tile:
		last_tile = current_tile
		emit_signal("stepped_to_tile", current_tile)
		
func disable_camera():
	$Camera2D.enabled = false

func enable_camera():
	$Camera2D.enabled = true
