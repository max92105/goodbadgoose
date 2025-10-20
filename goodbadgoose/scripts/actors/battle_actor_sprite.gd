class_name BattleActorSprite
extends Node2D

signal clicked(battle_actor)

@onready var sprite: Sprite2D = $Sprite2D
@onready var glow: ColorRect = $Glow
@onready var area: Area2D = $Area2D
@onready var colshape: CollisionShape2D = $Area2D/CollisionShape2D

var _battle_actor: BattleActor = null
var _targetable: bool = false

func set_battle_actor(battle_actor: BattleActor):
	_battle_actor = battle_actor

func _ready():
	if not area.input_event.is_connected(_on_input_event):
		area.input_event.connect(_on_input_event)
	if not area.mouse_entered.is_connected(_on_mouse_entered):
		area.mouse_entered.connect(_on_mouse_entered)
	if not area.mouse_exited.is_connected(_on_mouse_exited):
		area.mouse_exited.connect(_on_mouse_exited)

	_update_glow_size()

func _update_glow_size() -> void:
	if glow == null or colshape == null or colshape.shape == null:
		return

	# Force anchors so we control position/size explicitly
	if glow is Control:
		var c := glow as Control
		c.anchor_left = 0.0
		c.anchor_top = 0.0
		c.anchor_right = 0.0
		c.anchor_bottom = 0.0

	var shape: Shape2D = colshape.shape
	var box_size := Vector2.ZERO

	if shape is RectangleShape2D:
		var rect := shape as RectangleShape2D
		box_size = rect.size

	elif shape is CapsuleShape2D:
		var cap := shape as CapsuleShape2D
		var w: float = cap.radius * 2.0
		var h: float = cap.height + cap.radius * 2.0
		box_size = Vector2(w, h)

	elif shape is CircleShape2D:
		var cir := shape as CircleShape2D
		var r: float = cir.radius
		box_size = Vector2(r * 2.0, r * 2.0)

	# Apply size
	if glow is Control:
		(glow as Control).size = box_size
	else:
		# Fallback if ever swapped for a Node2D-based glow
		glow.scale = box_size  # (you'd draw in _draw for Node2D)

	# Position: center the rect on the CollisionShape2D's center, in this node's local space
	var center_local: Vector2 = to_local(colshape.global_position)
	if glow is Control:
		(glow as Control).position = center_local - box_size * 0.5
	else:
		glow.position = center_local - box_size * 0.5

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
