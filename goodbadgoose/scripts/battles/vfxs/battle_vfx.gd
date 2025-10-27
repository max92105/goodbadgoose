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

func play_one_shot(scene_path: String, attach_to: Node, offset: Vector2 = Vector2.ZERO) -> Node:
	if scene_path == "" or not is_instance_valid(attach_to):
		return null

	var ps: PackedScene = load(scene_path)
	if ps == null:
		return null

	var inst: Node = ps.instantiate()

	# Choose parent
	var parent: Node = null
	if is_instance_valid(attach_to.get_parent()):
		parent = attach_to.get_parent()
	else:
		parent = get_tree().current_scene
	parent.add_child(inst)

	# Position for 2D / UI
	if inst is Node2D and attach_to is Node2D:
		var n2d: Node2D = inst
		var a2d: Node2D = attach_to
		n2d.global_position = a2d.global_position + offset
	elif inst is Control and attach_to is Control:
		var nc: Control = inst
		var ac: Control = attach_to
		nc.global_position = ac.global_position + offset

	# DO NOT touch AnimatedSprite2D at all.
	# If the scene has an AnimationPlayer, try to play something.
	var _used_animplayer: bool = false
	var ap: AnimationPlayer = inst.find_child("AnimationPlayer", true, false)
	if ap != null:
		var anim: StringName = ap.assigned_animation
		if String(anim) == "":
			var list: PackedStringArray = ap.get_animation_list()
			if list.size() > 0:
				anim = StringName(list[0])
		if String(anim) != "":
			ap.play(anim)
			_used_animplayer = true

	# Auto-despawn only if the VFX doesn't self-despawn
	if not inst.is_in_group("self_despawn") and inst.get_tree() != null:
		var secs: float = 0.8  # safe default since we don't measure duration
		var tmr: SceneTreeTimer = inst.get_tree().create_timer(secs)
		tmr.timeout.connect(func ():
			if is_instance_valid(inst) and not inst.is_queued_for_deletion():
				inst.queue_free()
		)

	return inst

func play_one_shot_with_sfx(scene_path: String, attach_to: Node, sfx_path: String = "", sfx_volume: float = 0.0, offset: Vector2 = Vector2.ZERO) -> Node:
	"""Play a one-shot VFX with optional sound effect"""
	# Play the sound effect if provided
	if sfx_path != "" and Globals.audio_manager:
		Globals.audio_manager.play_sfx(sfx_path, sfx_volume)
	
	# Play the visual effect
	return play_one_shot(scene_path, attach_to, offset)
	
func play_on_targets(scene_path: String, targets: Array, offset: Vector2 = Vector2.ZERO) -> void:
	# 1) Spawn all first → parallel
	var nodes: Array[Node] = []
	for t in targets:
		if is_instance_valid(t):
			var n: Node = play_one_shot(scene_path, t, offset)
			if n != null:
				nodes.append(n)

	# 2) Await exits (no serial awaits in the loop above)
	for n in nodes:
		if is_instance_valid(n):
			await n.tree_exited

func play_on_targets_with_sfx(scene_path: String, targets: Array, sfx_path: String = "", sfx_volume: float = 0.0, offset: Vector2 = Vector2.ZERO) -> void:
	"""Play VFX on multiple targets with optional sound effect"""
	# Play the sound effect once (not per target to avoid audio spam)
	if sfx_path != "" and Globals.audio_manager and targets.size() > 0:
		Globals.audio_manager.play_sfx(sfx_path, sfx_volume)
	
	# Play visual effects on all targets
	await play_on_targets(scene_path, targets, offset)
	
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
		play_one_shot(impact_scene, to_node, impact_offset)

	proj_node.queue_free()

func play_for_skill(caster_node: Node, targets_nodes: Array, spec: VfxSpec) -> void:
	if spec == null:
		return

	# 1) cast on caster with SFX
	if spec.cast_scene != "":
		play_one_shot_with_sfx(spec.cast_scene, caster_node, spec.cast_sfx, spec.cast_sfx_volume, spec.caster_offset)
	elif spec.cast_sfx != "":
		# Play cast SFX even if there's no visual effect
		if Globals.audio_manager:
			Globals.audio_manager.play_sfx(spec.cast_sfx, spec.cast_sfx_volume)

	# 2) projectile OR direct impact on each target
	if spec.projectile_scene != "":
		for i in targets_nodes.size():
			var tnode: Node = targets_nodes[i]
			await play_projectile(spec.projectile_scene, caster_node, tnode, spec.speed_px_s, spec.impact_scene, spec.target_offset)
			# Play impact SFX with projectile impact
			if spec.impact_sfx != "" and Globals.audio_manager:
				Globals.audio_manager.play_sfx(spec.impact_sfx, spec.impact_sfx_volume)
	elif spec.impact_scene != "":
		await play_on_targets_with_sfx(spec.impact_scene, targets_nodes, spec.impact_sfx, spec.impact_sfx_volume, spec.target_offset)
	elif spec.impact_sfx != "":
		# Play impact SFX even if there's no visual effect
		if Globals.audio_manager and targets_nodes.size() > 0:
			Globals.audio_manager.play_sfx(spec.impact_sfx, spec.impact_sfx_volume)
