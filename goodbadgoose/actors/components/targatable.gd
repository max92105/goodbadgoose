class_name Targetable
extends Node

signal target_clicked(actor: BattleActor)

@export var area_2d: Area2D
@export var glow_rect: ColorRect

var _battle_actor: BattleActor
var _is_targetable: bool = false

func _ready():
	if not area_2d:
		area_2d = get_parent().find_child("Area2D", false, false)
	if not glow_rect:
		glow_rect = get_parent().find_child("Glow", false, false)
	
	_setup_signals()
	set_targetable(false)

func set_battle_actor(actor: BattleActor) -> void:
	_battle_actor = actor

func set_targetable(enabled: bool) -> void:
	_is_targetable = enabled
	
	if area_2d:
		area_2d.input_pickable = enabled
	
	if glow_rect and not enabled:
		glow_rect.visible = false

func _setup_signals() -> void:
	if area_2d:
		area_2d.input_event.connect(_on_input_event)
		area_2d.mouse_entered.connect(_on_mouse_entered)
		area_2d.mouse_exited.connect(_on_mouse_exited)

func _on_input_event(_viewport, event, _shape_idx):
	if not _is_targetable:
		return
	
	if event is InputEventMouseButton:
		var mouse_event = event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
			target_clicked.emit(_battle_actor)

func _on_mouse_entered():
	if _is_targetable and glow_rect:
		glow_rect.visible = true

func _on_mouse_exited():
	if glow_rect:
		glow_rect.visible = false
