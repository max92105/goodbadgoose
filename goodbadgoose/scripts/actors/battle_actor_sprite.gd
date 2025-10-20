class_name BattleActorSprite
extends Node2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var glow: ColorRect = $Glow
@onready var area: Area2D = $Area2D

signal clicked(batlle_actor)

var _battle_actor: BattleActor = null
var _targetable: bool = false

func set_battle_actor(battle_actor: BattleActor):
	_battle_actor = battle_actor

func _ready():
	area.input_event.connect(_on_input_event)
	area.mouse_entered.connect(_on_mouse_entered)
	area.mouse_exited.connect(_on_mouse_exited)
#
func _on_input_event(viewport, event, shape_idx):
	if not _targetable:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		clicked.emit(_battle_actor)

func set_targetable(enabled: bool) -> void:
	_targetable = enabled
	if area:
		area.input_pickable = enabled
	if glow and not enabled:
		glow.visible = false

func _on_mouse_entered() -> void:
	if _targetable:
		show_glow()

func _on_mouse_exited() -> void:
	if _targetable:
		hide_glow()

func show_glow() -> void:
	if glow:
		glow.visible = true

func hide_glow() -> void:
	if glow:
		glow.visible = false
