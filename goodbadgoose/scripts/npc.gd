class_name NPC
extends CharacterBody2D

@export var npc_name: String = "NPC"
@export var dialogue_text: String = "Hello, traveler!"
@export var can_move: bool = false
@export var speed: float = 100.0
@export var wander: bool = false
@export var wander_range: float = 100.0
@export var flee_from_player: bool = false
@export var flee_speed: float = 150.0
@export var flee_distance: float = 80.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interaction_area: Area2D = $InteractionArea

var is_player_nearby: bool = false
var player_ref: Player = null
var current_direction := "down"
var move_timer: float = 0.0
var move_duration: float = 2.0
var wait_timer: float = 0.0
var wait_duration: float = 3.0
var is_waiting: bool = true
var start_position: Vector2

const DIRECTIONS := [
	"right", "down_right", "down", "down_left",
	"left", "up_left", "up", "up_right"
]

func direction_to_animation(direction: Vector2) -> String:
	if direction == Vector2.ZERO:
		return current_direction
	
	var angle := direction.angle()
	var index := int(round(angle / (PI / 4.0))) % 8
	if index < 0:
		index += 8
	
	return DIRECTIONS[index]

func _ready() -> void:
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)
	start_position = global_position
	
	if animated_sprite:
		animated_sprite.play("idle_" + current_direction)

func _physics_process(delta: float) -> void:
	# Priorité: fuir le joueur si activé et proche
	if flee_from_player and player_ref and is_player_nearby:
		_handle_fleeing()
	elif can_move and wander:
		_handle_wandering(delta)
	elif animated_sprite:
		animated_sprite.play("idle_" + current_direction)

func _handle_fleeing() -> void:
	var direction_from_player := (global_position - player_ref.global_position).normalized()
	velocity = direction_from_player * flee_speed
	current_direction = direction_to_animation(velocity)
	animated_sprite.play("run_" + current_direction)
	move_and_slide()

func _handle_wandering(delta: float) -> void:
	if is_waiting:
		wait_timer += delta
		if wait_timer >= wait_duration:
			wait_timer = 0.0
			is_waiting = false
			move_timer = 0.0
		animated_sprite.play("idle_" + current_direction)
	else:
		move_timer += delta
		if move_timer >= move_duration:
			move_timer = 0.0
			is_waiting = true
			wait_timer = 0.0
			velocity = Vector2.ZERO
		else:
			if move_timer < delta * 2:
				var random_direction := Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
				velocity = random_direction * speed
				current_direction = direction_to_animation(velocity)
						
			if global_position.distance_to(start_position) > wander_range:
				var direction_to_start := (start_position - global_position).normalized()
				velocity = direction_to_start * speed
				current_direction = direction_to_animation(velocity)
			
			animated_sprite.play("run_" + current_direction)
			move_and_slide()

func _process(_delta: float) -> void:
	if is_player_nearby and Input.is_action_just_pressed("ui_accept"):
		interact()

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		is_player_nearby = true
		player_ref = body

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		is_player_nearby = false
		player_ref = null

func interact() -> void:
	print(npc_name + ": " + dialogue_text)
