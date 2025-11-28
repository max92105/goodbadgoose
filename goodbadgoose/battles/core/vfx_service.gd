class_name VfxService
extends Node

var vfx_layer: Node2D

func set_layer(layer: Node2D) -> void:
	vfx_layer = layer

func spawn_at_position(vfx_path: String, world_pos: Vector2, parent: Node = null) -> Node:
	if vfx_path.is_empty():
		return null
	
	var scene = load(vfx_path) as PackedScene
	if not scene:
		push_error("[VfxService] Failed to load: " + vfx_path)
		return null
	
	var instance = scene.instantiate()
	var spawn_parent = parent if parent else vfx_layer if vfx_layer else get_tree().current_scene
	spawn_parent.add_child(instance)
	
	if instance is Node2D:
		instance.global_position = world_pos
	
	if not instance.is_in_group("persistent"):
		_auto_cleanup(instance)
	
	return instance

func spawn_on_node(vfx_path: String, target: Node2D, offset: Vector2 = Vector2.ZERO) -> Node:
	if not is_instance_valid(target):
		return null
	return spawn_at_position(vfx_path, target.global_position + offset)

func spawn_projectile(vfx_path: String, from_pos: Vector2, to_pos: Vector2, speed: float) -> Signal:
	var vfx = spawn_at_position(vfx_path, from_pos)
	if not vfx or not vfx is Node2D:
		return Signal()
	
	var node2d = vfx as Node2D
	node2d.look_at(to_pos)
	
	var distance = from_pos.distance_to(to_pos)
	var duration = distance / max(speed, 1.0)
	
	var tween = node2d.create_tween()
	tween.tween_property(node2d, "global_position", to_pos, duration)
	
	return tween.finished

func _auto_cleanup(vfx_node: Node) -> void:
	var anim_player = vfx_node.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim_player and not anim_player.get_animation_list().is_empty():
		var anim_name = anim_player.get_animation_list()[0]
		anim_player.play(anim_name)
		await anim_player.animation_finished
		vfx_node.queue_free()
		return
	
	await get_tree().create_timer(1.0).timeout
	if is_instance_valid(vfx_node):
		vfx_node.queue_free()
