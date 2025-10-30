class_name BattlePresenter extends Node
## Handles visual presentation of battle actions.
## Takes action results and shows VFX/animations.

var battle_scene: Node
var battle_vfx: BattleVFX

func _init(scene: Node, vfx: BattleVFX):
	battle_scene = scene
	battle_vfx = vfx

## Present attack result
func present_attack(result: Dictionary) -> void:
	# Play attack SFX
	Globals.event_bus.sfx_play_requested.emit("res://assets/audio/sfx/attack_hit.wav", 0.0)
	
	# Show damage on each target
	for hit in result.hits:
		var target = hit.target
		var damage = hit.damage
		var sprite = battle_scene._find_sprite_for_actor(target)
		
		if sprite:
			battle_vfx.show_floating_text(sprite, str(damage), Color.RED)
			
			if hit.killed:
				battle_vfx.fade_out_node(sprite)
	
	await battle_scene.wait(0.5)

## Present skill result with full animation
func present_skill(result: Dictionary, skill: Skill) -> void:
	var user = result.user
	var targets = result.effects.map(func(e): return e.target)
	
	var caster_sprite = battle_scene._find_sprite_for_actor(user) as BattleActorSprite
	if not caster_sprite:
		push_warning("[BattlePresenter] No sprite found for caster")
		return
	
	# Remember starting position
	caster_sprite.remember_home()
	
	# Determine facing
	var facing_right = true
	if caster_sprite.as2d:
		facing_right = not caster_sprite.as2d.flip_h
	elif caster_sprite.sprite:
		facing_right = not caster_sprite.sprite.flip_h
	
	# Move forward
	var forward = Vector2(-128, 0) if facing_right else Vector2(128, 0)
	var move_time = 0.8
	
	await caster_sprite.move_with_anim(forward, move_time, &"move", false)
	
	# Cast animation
	if caster_sprite.has_method("play_and_wait"):
		await caster_sprite.play_and_wait(&"cast")
	
	# Play VFX with SFX
	var target_nodes = targets.map(func(t): return battle_scene._find_sprite_for_actor(t))
	target_nodes = target_nodes.filter(func(n): return n != null)
	
	if skill.vfx and target_nodes.size() > 0:
		# Cast VFX
		if skill.vfx.cast_scene != "":
			var cast_inst = battle_vfx.play_one_shot_with_sfx(
				skill.vfx.cast_scene,
				caster_sprite,
				skill.vfx.cast_sfx,
				skill.vfx.cast_sfx_volume
			)
			if cast_inst:
				await cast_inst.tree_exited
		elif skill.vfx.cast_sfx != "":
			Globals.event_bus.sfx_play_requested.emit(skill.vfx.cast_sfx, skill.vfx.cast_sfx_volume)
		
		# Impact VFX
		if skill.vfx.impact_scene != "":
			await battle_vfx.play_on_targets_with_sfx(
				skill.vfx.impact_scene,
				target_nodes,
				skill.vfx.impact_sfx,
				skill.vfx.impact_sfx_volume
			)
		elif skill.vfx.impact_sfx != "":
			Globals.event_bus.sfx_play_requested.emit(skill.vfx.impact_sfx, skill.vfx.impact_sfx_volume)
	
	# Show floating text for effects
	for effect in result.effects:
		var target_sprite = battle_scene._find_sprite_for_actor(effect.target)
		if target_sprite:
			var color = _get_effect_color(effect.effect_type)
			battle_vfx.show_floating_text(target_sprite, str(abs(effect.value)), color)
			
			if effect.get("killed", false):
				battle_vfx.fade_out_node(target_sprite)
	
	# Move back
	if facing_right:
		caster_sprite.face_left()
	else:
		caster_sprite.face_right()
	
	await caster_sprite.go_home_with_anim(move_time, &"move", true)
	
	# End state
	caster_sprite.face_right()
	caster_sprite.play_idle()
	
	await battle_scene.wait(0.5)

## Present item use result
func present_item(result: Dictionary) -> void:
	for effect in result.effects:
		var target_sprite = battle_scene._find_sprite_for_actor(effect.target)
		if target_sprite:
			var color = _get_effect_color(effect.effect_type)
			battle_vfx.show_floating_text(target_sprite, str(abs(effect.value)), color)
			
			if effect.get("killed", false):
				battle_vfx.fade_out_node(target_sprite)
	
	await battle_scene.wait(0.5)

## Get color for effect type
func _get_effect_color(effect_type: EffectTypes.Types) -> Color:
	match effect_type:
		EffectTypes.Types.DAMAGE:
			return Color.RED
		EffectTypes.Types.HEAL:
			return Color.GREEN
		EffectTypes.Types.RESSOURCE_RECOVERY:
			return Color(0.25, 0.6, 1.0)
		_:
			return Color.WHITE
