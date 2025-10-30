class_name ActionExecutor extends Node
## Handles execution of battle actions (attack, skill, item).

signal action_completed(result: Dictionary)

## Execute a basic attack
func execute_attack(attacker: BattleActor, targets: Array) -> Dictionary:  # Changed
	var result = {
		"action_type": BattleActions.Actions.ATTACK,
		"attacker": attacker,
		"hits": []
	}
	
	for target in targets:
		if target is BattleActor:  # Add runtime check
			var damage = attacker.deal_damage()
			var actual_damage = target.take_damage(damage)
			
			result.hits.append({
				"target": target,
				"damage": actual_damage,
				"killed": target.is_dead()
			})
	
	emit_signal("action_completed", result)
	return result

## Execute a skill
func execute_skill(user: BattleActor, skill: Skill, targets: Array) -> Dictionary:  # Changed
	var result = {
		"action_type": BattleActions.Actions.SKILL,
		"user": user,
		"skill": skill,
		"effects": []
	}
	
	# Resource check
	if user.current_resource < skill.resource_cost:
		result.failed = true
		result.reason = "Not enough resources"
		emit_signal("action_completed", result)
		return result
	
	# Consume resources
	user.use_resource(skill.resource_cost)
	
	# Apply effects to each target
	for target in targets:
		if target is BattleActor:  # Add runtime check
			var effect = _apply_skill_effect(user, skill, target)
			result.effects.append(effect)
	
	emit_signal("action_completed", result)
	return result

## Execute item use
func execute_item(item: Item, targets: Array) -> Dictionary:  # Changed
	var result = {
		"action_type": BattleActions.Actions.ITEM,
		"item": item,
		"effects": []
	}
	
	# Apply item effects
	for target in targets:
		if target is BattleActor:  # Add runtime check
			var effect = _apply_item_effect(item, target)
			result.effects.append(effect)
	
	emit_signal("action_completed", result)
	return result

## Apply skill effect to a single target
func _apply_skill_effect(user: BattleActor, skill: Skill, target: BattleActor) -> Dictionary:
	var effect = {
		"target": target,
		"effect_type": skill.effect_type,
		"value": 0
	}
	
	match skill.effect_type:
		EffectTypes.Types.DAMAGE:
			var actual_damage = target.take_damage(skill.effect_value)
			effect.value = actual_damage
			effect.killed = target.is_dead()
			
		EffectTypes.Types.HEAL:
			var actual_heal = target.heal(skill.effect_value)
			effect.value = actual_heal
			
		EffectTypes.Types.RESSOURCE_RECOVERY:
			var actual_restore = target.restore_resource(skill.effect_value)
			effect.value = actual_restore
	
	return effect

## Apply item effect to a single target
func _apply_item_effect(item: Item, target: BattleActor) -> Dictionary:
	var effect = {
		"target": target,
		"effect_type": item.effect_type,
		"value": 0
	}
	
	match item.effect_type:
		EffectTypes.Types.DAMAGE:
			var actual_damage = target.take_damage(item.effect_value)
			effect.value = actual_damage
			effect.killed = target.is_dead()
			
		EffectTypes.Types.HEAL:
			var actual_heal = target.heal(item.effect_value)
			effect.value = actual_heal
			
		EffectTypes.Types.RESSOURCE_RECOVERY:
			var actual_restore = target.restore_resource(item.effect_value)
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
