class_name BattleVFX
extends Node

var vfx_parent: Node = null  # set to a VFX layer (or battle_scene as fallback)

func set_parent(layer: Node) -> void:
	vfx_parent = layer

func _resolve_parent(default_parent: Node) -> Node:
	if is_instance_valid(vfx_parent):
		return vfx_parent
	return default_parent

func show_floating_text(parent: Node, text: String, color: Color, offset := Vector2(0, -10)):
	var floating_text = load(SceneRegistry.FLOATING_TEXT_SCENE).instantiate()
	floating_text.text = text
	floating_text.position = offset
	
	# Apply color explicitly to the font, but preserve modulate for fade-out
	var ls := LabelSettings.new()
	ls.font_color = color
	floating_text.label_settings = ls
	
	# Optional: if you want the text to fade via alpha
	floating_text.modulate = Color(1, 1, 1, color.a)
	
	#Assure to be on top
	floating_text.z_index = 100
	
	parent.add_child(floating_text)
	
func fade_out_node(node: Node, duration: float = 0.5):
	var tween := node.create_tween()
	tween.tween_property(node, "modulate:a", 0.0, duration)
	tween.tween_callback(node.queue_free)

func play_one_shot(scene_path: String, anchor: Node, offset: Vector2 = Vector2.ZERO, z: int = 60) -> void:
	if scene_path == "" or not is_instance_valid(anchor):
		return

	var parent: Node = _resolve_parent(anchor.get_parent())
	var ps: PackedScene = load(scene_path)
	if ps == null:
		return

	var vfx_node: Node = ps.instantiate()
	parent.add_child(vfx_node)

	# Position near the anchor
	var anchor_pos: Vector2 = Vector2.ZERO
	if anchor is Node2D:
		anchor_pos = (anchor as Node2D).global_position
	elif anchor is Control:
		anchor_pos = (anchor as Control).global_position

	if vfx_node is Node2D:
		var vfx2d: Node2D = vfx_node
		vfx2d.global_position = anchor_pos + offset
		vfx2d.z_index = z
	elif vfx_node is Control:
		var vfx_ui: Control = vfx_node
		vfx_ui.global_position = anchor_pos + offset

	# ✅ CRUCIAL: ensure the VFX scene's _ready() has run (so it builds frames / starts tweens)
	await vfx_node.ready

	# Optional: if the VFX scene doesn’t auto-play, “poke” it safely
	var ap_node: Node = vfx_node.find_child("AnimationPlayer", true, false)
	if ap_node is AnimationPlayer:
		var ap: AnimationPlayer = ap_node
		if not ap.is_playing():
			var anims := ap.get_animation_list()
			var anim: StringName = ap.assigned_animation if ap.assigned_animation != "" else (anims[0] if anims.size() > 0 else StringName(""))
			if String(anim) != "":
				ap.play(anim)
	else:
		var as2d: AnimatedSprite2D = null
		if vfx_node is AnimatedSprite2D:
			as2d = vfx_node as AnimatedSprite2D
		else:
			var fb: Node = vfx_node.get_node_or_null("Flipbook")
			if fb is AnimatedSprite2D:
				as2d = fb as AnimatedSprite2D
		if as2d != null and as2d.sprite_frames != null and not as2d.is_playing():
			var names := as2d.sprite_frames.get_animation_names()
			var anim_name: StringName = (names[0] if names.size() > 0 else &"default")
			as2d.play(anim_name)

	# ✅ Let the VFX scene control its life; we just wait for it to free
	await vfx_node.tree_exited
	
func play_projectile(projectile_scene: String, from_node: Node, to_node: Node, speed_px_s: float = 900.0, impact_scene: String = "", impact_offset: Vector2 = Vector2.ZERO) -> void:
	if projectile_scene == "" or not is_instance_valid(from_node) or not is_instance_valid(to_node):
		return

	var parent: Node = _resolve_parent(from_node.get_parent())
	var ps: PackedScene = load(projectile_scene)
	if ps == null:
		return

	var proj_node: Node = ps.instantiate()
	parent.add_child(proj_node)

	# Spawn at 'from'
	var spawn_pos: Vector2 = Vector2.ZERO
	if from_node is Node2D:
		spawn_pos = (from_node as Node2D).global_position
	elif from_node is Control:
		spawn_pos = (from_node as Control).global_position

	if proj_node is Node2D:
		var proj2d: Node2D = proj_node
		proj2d.global_position = spawn_pos
		proj2d.z_index = 60
	elif proj_node is Control:
		var proj_ui: Control = proj_node
		proj_ui.global_position = spawn_pos
		# Control: no z_index

	# Compute finish
	var finish: Vector2 = Vector2.ZERO
	if to_node is Node2D:
		finish = (to_node as Node2D).global_position
	elif to_node is Control:
		finish = (to_node as Control).global_position

	# Face the target if 2D
	if proj_node is Node2D:
		(proj_node as Node2D).look_at(finish)

	# Move
	var start: Vector2 = spawn_pos
	var dist: float = start.distance_to(finish)
	var duration: float = max(0.05, dist / max(1.0, speed_px_s))
	var t: Tween = proj_node.create_tween()
	if proj_node is Node2D:
		t.tween_property(proj_node, "global_position", finish, duration)
	elif proj_node is Control:
		t.tween_property(proj_node, "global_position", finish, duration)
	await t.finished

	# Impact
	if impact_scene != "":
		await play_one_shot(impact_scene, to_node, impact_offset)

	proj_node.queue_free()

func play_for_skill(caster_node: Node, targets_nodes: Array, spec: VfxSpec) -> void:
	if spec == null:
		return

	# 1) cast on caster
	if spec.cast_scene != "":
		await play_one_shot(spec.cast_scene, caster_node, spec.caster_offset)

	# 2) projectile OR direct impact on each target
	if spec.projectile_scene != "":
		for i in targets_nodes.size():
			var tnode: Node = targets_nodes[i]
			await play_projectile(spec.projectile_scene, caster_node, tnode, spec.speed_px_s, spec.impact_scene, spec.target_offset)
	elif spec.impact_scene != "":
		for j in targets_nodes.size():
			var tnode2: Node = targets_nodes[j]
			await play_one_shot(spec.impact_scene, tnode2, spec.target_offset)
