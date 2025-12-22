class_name BattleSequencer
extends Node

const MOVE_DURATION = 0.8
const CAST_DURATION = 0.6

var battle_scene: Node

func _init(scene: Node):
	battle_scene = scene

func sequence_attack(result: Dictionary) -> void:
	var attacker = _find_sprite(result.attacker)
	if not attacker:
		return
	
	# 1. MOVEMENT PHASE
	await _move_forward(attacker)
	
	# 2. ATTACK ANIMATION
	if attacker.animator:
		await attacker.play_animation_and_wait(&"attack")
	
	# Attack SFX
	Globals.audio_manager.play_sfx("res://assets/audio/sfx/attack_hit.wav")
	
	# 3. APPLY EFFECTS
	for hit in result.hits:
		var target_sprite = _find_sprite(hit.target)
		if target_sprite:
			_spawn_damage_text(target_sprite, str(hit.damage), Color.RED)
			
			if target_sprite.animator:
				var health_pct = hit.target.get_health_percent()
				target_sprite.animator.play_idle(health_pct)
			
			if hit.killed and hit.target.is_enemy:
				_fade_out_sprite(target_sprite)
	
	# 4. RETURN PHASE
	await _move_back(attacker, result.attacker)
	
	await _wait(0.3)

func sequence_skill(result: Dictionary, skill: Skill) -> void:
	var caster = _find_sprite(result.user)
	if not caster:
		return
	
	# 1. MOVEMENT PHASE
	await _move_forward(caster)
	
	# 2. CAST PHASE
	if caster.animator:
		await caster.play_animation_and_wait(&"cast")
	
	# 3. PROCESS EACH EFFECT RESULT
	for effect_result in result.effect_results:
		await _sequence_effect(caster, effect_result)
	
	# 4. RETURN PHASE
	await _move_back(caster, result.user)
	
	await _wait(0.3)

## Sequence a single effect with its VFX/SFX
func _sequence_effect(caster: BattleActorSprite, effect_result: Dictionary) -> void:
	var effect = effect_result.get("effect") as Effect
	if not effect:
		# Fallback for status effects or other types
		_apply_effect_visuals(effect_result)
		return
	
	# Get targets for projectiles
	var target_sprites = _get_target_sprites_from_effect_result(effect_result)
	
	# Process each component's VFX/SFX
	for component_data in effect_result.target_results:
		var target = component_data.target
		var target_sprite = _find_sprite(target)
		
		for comp_info in component_data.get("components", []):
			var component = comp_info.component as EffectComponent
			if not component:
				continue
			
			# Cast VFX
			if component.vfx and component.vfx.cast_scene:
				Globals.vfx_service.spawn_on_node(component.vfx.cast_scene, caster, component.vfx.caster_offset)
			
			# Cast SFX
			if component.sfx and component.sfx.cast_sound:
				Globals.audio_manager.play_sfx(component.sfx.cast_sound, component.sfx.cast_volume)
			
			# Projectile phase
			if component.vfx and component.vfx.projectile_scene and target_sprite:
				var projectile_signal = Globals.vfx_service.spawn_projectile(
					component.vfx.projectile_scene,
					caster.global_position,
					target_sprite.global_position,
					component.vfx.speed_px_s
				)
				await projectile_signal
			
			# Impact VFX/SFX
			if target_sprite:
				if component.vfx and component.vfx.impact_scene:
					Globals.vfx_service.spawn_on_node(component.vfx.impact_scene, target_sprite, component.vfx.target_offset)
				if component.sfx and component.sfx.impact_sound:
					Globals.audio_manager.play_sfx(component.sfx.impact_sound, component.sfx.impact_volume)
	
	# Apply visual feedback (damage numbers, etc.)
	_apply_effect_visuals(effect_result)

## Apply visual feedback for an effect result
func _apply_effect_visuals(effect_result: Dictionary) -> void:
	var effect_type = effect_result.get("effect_type", EffectType.Types.NONE)
	
	for target_result in effect_result.get("target_results", []):
		var target = target_result.target
		var target_sprite = _find_sprite(target)
		if not target_sprite:
			continue
		
		var value = target_result.get("value", 0)
		var color = _effect_color(effect_type)
		
		if value > 0:
			_spawn_damage_text(target_sprite, str(abs(value)), color)
		
		# Refresh idle animation based on new health state
		if target_sprite.animator:
			var health_pct = target.get_health_percent()
			target_sprite.animator.play_idle(health_pct)
		
		if target_result.get("killed", false) and target.is_enemy:
			_fade_out_sprite(target_sprite)

func _get_target_sprites_from_effect_result(effect_result: Dictionary) -> Array[BattleActorSprite]:
	var sprites: Array[BattleActorSprite] = []
	for target_result in effect_result.get("target_results", []):
		var sprite = _find_sprite(target_result.target)
		if sprite:
			sprites.append(sprite)
	return sprites

func sequence_item(result: Dictionary, item: Item) -> void:
	_apply_effects(result.effects)
	await _wait(0.5)

func sequence_defend(result: Dictionary) -> void:
	var defender = _find_sprite(result.actor)
	if not defender:
		return
	
	if defender.animator:
		await defender.play_animation_and_wait(&"defend")
	
	_spawn_damage_text(defender, "Defending!", Color.CORNFLOWER_BLUE)
	
	await _wait(0.5)

## Move sprite forward based on their facing direction
func _move_forward(sprite: BattleActorSprite) -> void:
	sprite.mover.set_home()
	var move_dir = Vector2(-128, 0) if not sprite.animator.is_flipped() else Vector2(128, 0)
	await sprite.move_by_animated(move_dir, MOVE_DURATION)

## Move sprite back to home position
func _move_back(sprite: BattleActorSprite, user: BattleActor) -> void:
	sprite.animator.set_flip_h(not sprite.animator.is_flipped())
	await sprite.return_home_animated(MOVE_DURATION, user.get_health_percent())
	sprite.animator.set_flip_h(user.is_enemy)

## Apply visual effects (damage numbers, death animations) - for items/legacy
func _apply_effects(effects: Array) -> void:
	for effect in effects:
		var target_sprite = _find_sprite(effect.target)
		if target_sprite:
			var color = _effect_color(effect.effect_type)
			_spawn_damage_text(target_sprite, str(abs(effect.value)), color)
			
			if target_sprite.animator:
				var health_pct = effect.target.get_health_percent()
				target_sprite.animator.play_idle(health_pct)
			
			if effect.get("killed", false) and effect.target.is_enemy:
				_fade_out_sprite(target_sprite)

func _find_sprite(actor: BattleActor) -> BattleActorSprite:
	return battle_scene._find_sprite_for_actor(actor)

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
		EffectType.Types.DAMAGE: return Color.RED
		EffectType.Types.HEAL: return Color.GREEN
		EffectType.Types.RESSOURCE_RECOVERY: return Color.CYAN
		_: return Color.WHITE

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

## Sequence status effect triggers (for regen, poison, etc.)
func sequence_status_effects(effect_results: Array[Dictionary]) -> void:
	for effect_result in effect_results:
		var actor = effect_result.get("actor") as BattleActor
		var status = effect_result.get("status") as StatusEffect
		
		if not actor or not status:
			continue
		
		var target_sprite = _find_sprite(actor)
		if not target_sprite:
			continue
		
		# Play VFX/SFX from each component
		for target_result in effect_result.get("target_results", []):
			for comp_info in target_result.get("components", []):
				var component = comp_info.component as EffectComponent
				if not component:
					continue
				
				# Impact VFX on self (no projectile for status ticks)
				if component.vfx and component.vfx.impact_scene:
					Globals.vfx_service.spawn_on_node(
						component.vfx.impact_scene,
						target_sprite,
						component.vfx.target_offset
					)
				
				# Impact SFX
				if component.sfx and component.sfx.impact_sound:
					Globals.audio_manager.play_sfx(
						component.sfx.impact_sound,
						component.sfx.impact_volume
					)
		
		# Show damage/heal numbers
		_apply_effect_visuals(effect_result)
		
		await _wait(0.4)  # Small delay between each status effect
