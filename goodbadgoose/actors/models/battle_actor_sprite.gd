class_name BattleActorSprite
extends Node2D
## Container for battle actor - coordinates between components
## This is where animation + movement combine

signal clicked(battle_actor: BattleActor)

@onready var sprite: Sprite2D = $Sprite2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var animator: ActorAnimator = $ActorAnimator
@onready var mover: ActorMover = $ActorMover
@onready var targetable: Targetable = $Targetable

var _battle_actor: BattleActor

func _ready():
	if targetable and _battle_actor:
		targetable.set_battle_actor(_battle_actor)
		targetable.target_clicked.connect(_on_target_clicked)
	elif targetable:
		targetable.target_clicked.connect(_on_target_clicked)

func set_battle_actor(actor: BattleActor) -> void:
	_battle_actor = actor
	
	if is_node_ready() and targetable:
		targetable.set_battle_actor(actor)

func get_battle_actor() -> BattleActor:
	return _battle_actor

## Animation only
func play_animation(anim: StringName) -> void:
	if animator:
		animator.play(anim)

func play_animation_and_wait(anim: StringName) -> void:
	if animator:
		await animator.play_and_wait(anim)

## Movement with animation coordination (HIGH-LEVEL)
func move_by_animated(delta: Vector2, duration: float, health_percent: float = 1.0) -> void:
	if animator:
		animator.play(&"move")
	
	await mover.move_by(delta, duration)
	
	if animator:
		animator.play_idle(health_percent)

func return_home_animated(duration: float, health_percent: float = 1.0) -> void:
	if animator:
		animator.play(&"move")
	
	await mover.return_home(duration)
	
	if animator:
		animator.play_idle(health_percent)

## Raw movement (no animation)
func move_by(delta: Vector2, duration: float) -> void:
	await mover.move_by(delta, duration)

func return_home(duration: float) -> void:
	await mover.return_home(duration)

func set_targetable(enabled: bool) -> void:
	if targetable:
		targetable.set_targetable(enabled)

func _on_target_clicked(actor: BattleActor) -> void:
	clicked.emit(actor)
