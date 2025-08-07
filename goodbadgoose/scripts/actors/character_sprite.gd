extends Node2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var glow: ColorRect = $Glow
@onready var area: Area2D = $Area2D

var actor: Character

func set_actor(character: Character):
	actor = character

func _ready():
	area.input_event.connect(_on_input_event)
	area.mouse_entered.connect(_on_mouse_entered)
	area.mouse_exited.connect(_on_mouse_exited)

func _on_input_event(viewport, event, shape_idx):
	if BattleManager.targeting_system.is_targeting and event is InputEventMouseButton and event.pressed:
		BattleManager.battle_scene._on_ally_clicked(actor)

func _on_mouse_entered():
	if BattleManager.targeting_system.is_targeting:
		show_glow()

func _on_mouse_exited():
	if BattleManager.targeting_system.is_targeting:
		hide_glow()

func show_glow():
	glow.visible = true

func hide_glow():
	glow.visible = false
