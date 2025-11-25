class_name ActorMover
extends Node
## Component that handles actor movement via tweens
## ONLY movement - no animation logic

var _target_node: Node2D
var _home_position: Vector2

func _ready():
	_target_node = get_parent() as Node2D
	if _target_node:
		_home_position = _target_node.global_position

## Remember current position as home
func set_home() -> void:
	if _target_node:
		_home_position = _target_node.global_position

## Move by delta offset
func move_by(delta: Vector2, duration: float) -> void:
	if not _target_node:
		return
	
	var tween = _target_node.create_tween()
	tween.tween_property(_target_node, "global_position", _target_node.global_position + delta, duration)
	await tween.finished

## Move to specific position
func move_to(target_pos: Vector2, duration: float) -> void:
	if not _target_node:
		return
	
	var tween = _target_node.create_tween()
	tween.tween_property(_target_node, "global_position", target_pos, duration)
	await tween.finished

## Return to home position
func return_home(duration: float) -> void:
	await move_to(_home_position, duration)
