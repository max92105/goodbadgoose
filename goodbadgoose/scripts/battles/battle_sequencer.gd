class_name BattleSequencer
extends Node
## High-level orchestrator for battle action sequences
## Uses VfxService for visuals, AudioManager for audio, components for animations

const MOVE_DURATION = 0.8
const CAST_DURATION = 0.6

var battle_scene: Node

func _init(scene: Node):
	battle_scene = scene

func sequence_attack(result: Dictionary) -> void:
	Globals.audio_manager.play_sfx("res://assets/audio/sfx/attack_hit.wav")
	
	for hit in result.hits:
		var sprite = _find_sprite(hit.target)
		if sprite:
			_spawn_damage_text(sprite, str(hit.damage), Color.RED)
			
			if hit.killed:
				_fade_out_sprite(sprite)
	
	await _wait(0.5)

func sequence_skill(result: Dictionary, skill: Skill) -> void:
	var caster = _find_sprite(result.user)
	if not caster:
		return
	
	# 1. MOVEMENT PHASE - Use animated movement
	caster.mover.set_home()
	var move_dir = Vector2(-128, 0) if not caster.animator.is_flipped() else Vector2(128, 0)
	await caster.move_by_animated(move_dir, MOVE_DURATION)
	
	# 2. CAST PHASE
	if caster.animator:
		await caster.play_animation_and_wait(&"cast")
	
	# Cast VFX
	if skill.vfx and skill.vfx.cast_scene:
		Globals.vfx_service.spawn_on_node(skill.vfx.cast_scene, caster, skill.vfx.caster_offset)
	
	# Cast SFX
	if skill.sfx and skill.sfx.cast_sound:
		Globals.audio_manager.play_sfx(skill.sfx.cast_sound, skill.sfx.cast_volume)
	
	# 3. PROJECTILE PHASE
	var targets = _get_target_sprites(result.effects)
	
	if skill.vfx and skill.vfx.projectile_scene and targets.size() > 0:
		for target in targets:
			var projectile_signal = Globals.vfx_service.spawn_projectile(
				skill.vfx.projectile_scene,
				caster.global_position,
				target.global_position,
				skill.vfx.speed_px_s
			)
			await projectile_signal
			
			if skill.vfx.impact_scene:
				Globals.vfx_service.spawn_on_node(skill.vfx.impact_scene, target, skill.vfx.target_offset)
			if skill.sfx and skill.sfx.impact_sound:
				Globals.audio_manager.play_sfx(skill.sfx.impact_sound, skill.sfx.impact_volume)
	
	elif skill.vfx and skill.vfx.impact_scene:
		for target in targets:
			Globals.vfx_service.spawn_on_node(skill.vfx.impact_scene, target, skill.vfx.target_offset)
		if skill.sfx and skill.sfx.impact_sound:
			Globals.audio_manager.play_sfx(skill.sfx.impact_sound, skill.sfx.impact_volume)
	
	# 4. SHOW EFFECTS
	for effect in result.effects:
		var target_sprite = _find_sprite(effect.target)
		if target_sprite:
			var color = _effect_color(effect.effect_type)
			_spawn_damage_text(target_sprite, str(abs(effect.value)), color)
			
			if effect.get("killed", false):
				_fade_out_sprite(target_sprite)
	
	# 5. RETURN PHASE - Use animated movement
	caster.animator.set_flip_h(not caster.animator.is_flipped())
	await caster.return_home_animated(MOVE_DURATION)
	caster.animator.set_flip_h(false)
	
	await _wait(0.3)

func sequence_item(result: Dictionary, item: Item) -> void:
	await _wait(0.5)

func sequence_defend(result: Dictionary) -> void:
	var defender = _find_sprite(result.user)
	if not defender:
		return
	
	if defender.animator:
		await defender.play_animation_and_wait(&"defend")
	
	_spawn_damage_text(defender, "Defending!", Color.CORNFLOWER_BLUE)
	
	await _wait(0.5)

func _find_sprite(actor: BattleActor) -> BattleActorSprite:
	return battle_scene._find_sprite_for_actor(actor)

func _get_target_sprites(effects: Array) -> Array[BattleActorSprite]:
	var sprites: Array[BattleActorSprite] = []
	for effect in effects:
		var sprite = _find_sprite(effect.target)
		if sprite:
			sprites.append(sprite)
	return sprites

func _spawn_damage_text(sprite: Node2D, text: String, color: Color) -> void:
	var floating_text = load(SceneRegistry.FLOATING_TEXT_SCENE).instantiate()
	floating_text.text = text
	floating_text.position = Vector2(0, -10)
	floating_text.z_index = 100
	
	var ls = LabelSettings.new()
	ls.font_color = color
	floating_text.label_settings = ls
	
	sprite.add_child(floating_text)

func _fade_out_sprite(sprite: Node) -> void:
	var tween = sprite.create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.5)
	tween.tween_callback(sprite.queue_free)

func _effect_color(type) -> Color:
	match type:
		EffectTypes.Types.DAMAGE: return Color.RED
		EffectTypes.Types.HEAL: return Color.GREEN
		_: return Color.WHITE

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
