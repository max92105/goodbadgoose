class_name Enemy extends BattleActor
## Runtime instance of an enemy in battle. Has state and behavior.

# Reference to the data that defines this enemy
var enemy_data: EnemyResource

# AI behavior
var ai_pattern: EnemyResource.AIPattern = EnemyResource.AIPattern.RANDOM

var size: Slot.Size = Slot.Size.SMALL

var	xp_reward: int
var	gold_min: int
var	gold_max: int
var	loot_table: LootTable

## Factory: Create enemy from resource data
static func from_resource(resource: EnemyResource) -> Enemy:
	var enemy = Enemy.new()
	
	# Identity
	enemy.actor_id = resource.enemy_id
	enemy.display_name = resource.display_name
	enemy.name = resource.display_name  # Node name
	enemy.size = resource.size
	
	# Stats (matching BattleActor names)
	enemy.max_hp = resource.max_hp
	enemy.current_hp = resource.max_hp
	enemy.max_resource = resource.max_resource
	enemy.current_resource = resource.max_resource
	enemy.power = resource.power
	enemy.defense = resource.defense
	enemy.initiative = randi_range(resource.initiative_min, resource.initiative_max)
	
	# Rewards
	enemy.xp_reward = resource.xp_reward
	enemy.gold_min = resource.gold_min
	enemy.gold_max = resource.gold_max
	enemy.loot_table = resource.loot_table
	
	# References
	enemy.battle_sprite_scene = resource.battle_sprite_scene.resource_path if resource.battle_sprite_scene else ""
	enemy.skills = resource.skills.duplicate()
	enemy.ai_pattern = resource.ai_pattern
	enemy.enemy_data = resource
	
	# Mark as enemy
	enemy.is_enemy = true
	
	return enemy

# AI methods...
func choose_action() -> Dictionary:
	match ai_pattern:
		EnemyResource.AIPattern.AGGRESSIVE:
			return _choose_aggressive_action()
		EnemyResource.AIPattern.DEFENSIVE:
			return _choose_defensive_action()
		EnemyResource.AIPattern.HEALER:
			return _choose_healer_action()
		_:
			return _choose_random_action()

func _choose_random_action() -> Dictionary:
	if skills.is_empty():
		return {"type": "attack"}
	return {"type": "skill", "skill": skills.pick_random()}

func _choose_aggressive_action() -> Dictionary:
	var damage_skills = skills.filter(func(s): return s.effect_type == EffectTypes.Types.DAMAGE)
	if damage_skills.is_empty():
		return {"type": "attack"}
	return {"type": "skill", "skill": damage_skills.pick_random()}

func _choose_defensive_action() -> Dictionary:
	if current_hp < max_hp * 0.5:
		var heal_skills = skills.filter(func(s): return s.effect_type == EffectTypes.Types.HEAL)
		if not heal_skills.is_empty():
			return {"type": "skill", "skill": heal_skills.pick_random()}
	return _choose_random_action()

func _choose_healer_action() -> Dictionary:
	var heal_skills = skills.filter(func(s): return s.effect_type == EffectTypes.Types.HEAL)
	if not heal_skills.is_empty():
		return {"type": "skill", "skill": heal_skills.pick_random()}
	return _choose_random_action()
