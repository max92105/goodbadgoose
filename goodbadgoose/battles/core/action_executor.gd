class_name ActionExecutor extends Node
## Handles execution of battle actions (attack, skill, item).

signal action_completed(result: Dictionary)

## Execute a basic attack
func execute_attack(attacker: BattleActor, targets: Array) -> Dictionary:
	var result = {
		"action_type": BattleActions.Actions.ATTACK,
		"attacker": attacker,
		"hits": []
	}
	
	for target in targets:
		if target is BattleActor:
			var damage = attacker.deal_damage()
			var actual_damage = target.take_damage(damage)
			
			result.hits.append({
				"target": target,
				"damage": actual_damage,
				"killed": target.is_dead()
			})
	
	emit_signal("action_completed", result)
	return result

## Execute a skill with the new Effect-based structure
func execute_skill(user: BattleActor, skill: Skill, targets: Array) -> Dictionary:
	var result = {
		"action_type": BattleActions.Actions.SKILL,
		"user": user,
		"skill": skill,
		"effect_results": []  # Array of effect application results
	}
	
	# Resource check
	if user.current_resource < skill.resource_cost:
		result.failed = true
		result.reason = "Not enough resources"
		emit_signal("action_completed", result)
		return result
	
	# Consume resources
	user.use_resource(skill.resource_cost)
	
	# Process each effect in the skill
	for effect in skill.effects:
		# Only process "ONCE" trigger effects immediately
		# START_OF_TURN and END_OF_TURN are handled by status effect system
		if effect.trigger_type == TriggerType.Types.ONCE:
			var effect_result = _apply_effect(user, effect, targets)
			result.effect_results.append(effect_result)
		elif effect is StatusEffect:
			# Apply status effect to targets
			var status_result = _apply_status_effect(effect, targets)
			result.effect_results.append(status_result)
	
	emit_signal("action_completed", result)
	return result

## Apply a single Effect to targets
func _apply_effect(user: BattleActor, effect: Effect, targets: Array) -> Dictionary:
	var effect_result = {
		"effect": effect,
		"effect_type": effect.effect_type,
		"target_results": []
	}
	
	for target in targets:
		if not target is BattleActor:
			continue
			
		var target_result = {
			"target": target,
			"value": 0,
			"killed": false,
			"components": []  # Track which components were applied (for VFX/SFX)
		}
		
		# Calculate total effect value from all components
		var total_value = 0
		for component in effect.effect_component:
			var component_value = _calculate_component_value(user, component)
			total_value += component_value
			target_result.components.append({
				"component": component,
				"value": component_value
			})
		
		# Apply the effect based on type
		match effect.effect_type:
			EffectType.Types.DAMAGE:
				var actual_damage = target.take_damage(total_value)
				target_result.value = actual_damage
				target_result.killed = target.is_dead()
				
			EffectType.Types.HEAL:
				var actual_heal = target.heal(total_value)
				target_result.value = actual_heal
				
			EffectType.Types.RESSOURCE_RECOVERY:
				var actual_restore = target.restore_resource(total_value)
				target_result.value = actual_restore
		
		effect_result.target_results.append(target_result)
	
	return effect_result

## Calculate the value of an effect component based on user stats
func _calculate_component_value(user: BattleActor, component: EffectComponent) -> int:
	var base_stat = 0
	match component.statistic:
		ActorStatistics.Stats.POWER:
			base_stat = user.power
		ActorStatistics.Stats.AGILITY:
			base_stat = user.initiative  # or add agility stat
		ActorStatistics.Stats.INTELLIGENCE:
			base_stat = user.power  # or add intelligence stat
	
	return base_stat * component.factor

## Apply status effect to targets
func _apply_status_effect(status: StatusEffect, targets: Array) -> Dictionary:
	var result = {
		"effect_type": EffectType.Types.APPLY_STATUS,
		"status": status,
		"target_results": []
	}
	
	for target in targets:
		if target is BattleActor:
			target.status_effects.append(status.duplicate())
			result.target_results.append({
				"target": target,
				"status_applied": status
			})
	
	return result

## Execute item use
func execute_item(item: Item, targets: Array) -> Dictionary:
	var result = {
		"action_type": BattleActions.Actions.ITEM,
		"item": item,
		"effects": []
	}
	
	# Check if item is a consumable with effects
	if item is Consumable:
		for target in targets:
			if target is BattleActor:
				var effect = _apply_consumable_effect(item as Consumable, target)
				result.effects.append(effect)
	
	emit_signal("action_completed", result)
	return result

## Apply consumable effect to a single target
func _apply_consumable_effect(consumable: Consumable, target: BattleActor) -> Dictionary:
	var effect = {
		"target": target,
		"effect_type": consumable.effect_type,
		"value": 0
	}
	
	match consumable.effect_type:
		EffectType.Types.DAMAGE:
			var actual_damage = target.take_damage(consumable.effect_value)
			effect.value = actual_damage
			effect.killed = target.is_dead()
			
		EffectType.Types.HEAL:
			var actual_heal = target.heal(consumable.effect_value)
			effect.value = actual_heal
			
		EffectType.Types.RESSOURCE_RECOVERY:
			var actual_restore = target.restore_resource(consumable.effect_value)
			effect.value = actual_restore
	
	return effect

## Execute defend action
func execute_defend(actor: BattleActor) -> Dictionary:
	var result = {
		"action_type": BattleActions.Actions.DEFEND,
		"actor": actor
	}
	
	emit_signal("action_completed", result)
	return result

## Process status effects for a trigger type on an actor
func process_status_effects(actor: BattleActor, trigger: TriggerType.Types) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	
	# Get matching status effects
	var matching_effects = actor.status_effects.filter(func(se: StatusEffect):
		return se.trigger_type == trigger
	)
	
	for status in matching_effects:
		var effect_result = _apply_effect(actor, status, [actor])
		effect_result["status"] = status
		effect_result["actor"] = actor
		results.append(effect_result)
	
	return results

## Tick down status effect durations and remove expired ones
func tick_status_effects(actor: BattleActor) -> Array[StatusEffect]:
	var expired: Array[StatusEffect] = []
	
	for i in range(actor.status_effects.size() - 1, -1, -1):
		var status = actor.status_effects[i]
		if status.is_permanent:
			continue
		
		status.duration_1t -= 1
		if status.duration_1t <= 0:
			expired.append(status)
			actor.status_effects.remove_at(i)
	
	return expired
