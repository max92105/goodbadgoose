class_name Player
extends CharacterBody2D

@export var speed := 400
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D

signal stepped_to_tile(tile_position: Vector2)

var last_tile := Vector2.ZERO
var last_animation_direction := "down"

const DIRECTIONS := [
	"right", "down_right", "down", "down_left", 
	"left", "up_left", "up", "up_right"
]

func direction_to_animation(direction: Vector2) -> String:
	if direction == Vector2.ZERO:
		return last_animation_direction
	
	var angle := direction.angle()
	var index := int(round(angle / (PI / 4.0))) % 8
	if index < 0:
		index += 8
	
	return DIRECTIONS[index]

func cartesian_to_isometric(cartesian_coords: Vector2) -> Vector2:
	var iso_x = (cartesian_coords.x - cartesian_coords.y)
	var iso_y = (cartesian_coords.x + cartesian_coords.y) / 2.0
	return Vector2(iso_x, iso_y)

func isometric_to_cartesian(iso_coords: Vector2) -> Vector2:
	var cart_x = (iso_coords.x + iso_coords.y * 2.0) / 2.0
	var cart_y = (iso_coords.y * 2.0 - iso_coords.x) / 2.0
	return Vector2(cart_x, cart_y)

func _ready() -> void:
	animated_sprite.play("idle_" + last_animation_direction)

func _physics_process(_delta: float) -> void:
	if Globals.game_manager._game_state._current_state == GameState.States.BATTLE:
		return
	
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	if direction != Vector2.ZERO:
		#velocity = cartesian_to_isometric(direction * speed)
		velocity = direction * speed
		last_animation_direction = direction_to_animation(direction)
		animated_sprite.play("run_" + last_animation_direction)
	else:
		velocity = Vector2.ZERO
		animated_sprite.play("idle_" + last_animation_direction)
	
	move_and_slide()
	
	var current_tile := global_position.floor()
	if current_tile != last_tile:
		last_tile = current_tile
		stepped_to_tile.emit(current_tile)

func disable_camera() -> void:
	camera.enabled = false

func enable_camera() -> void:
	camera.enabled = true
