class_name Character extends BattleActor
## Runtime instance of a player character. Has state, progression, equipment.

# Reference to the class data
var character_data: CharacterResource

# Progression
var level: int = 1
var experience: int = 0
var experience_to_next_level: int = 100

# Unique character data
var profession_name: String = "Adventurer"

func create_instance(level: int = 1) -> Character:
    return Character.from_resource(self, level)

## Factory: Create character from class resource
static func from_resource(resource: CharacterResource, start_level: int = 1) -> Character:
	var character = Character.new()
	
	# Identity
	character.name = resource.name
	character.profession_name = resource.profession_name
	
	# Store class reference
	character.character_data = resource
	character.level = start_level
	
	# Calculate stats for level (matching BattleActor names)
	character.max_hp = resource.base_hp + int(resource.hp_per_level * (start_level - 1))
	character.current_hp = character.max_hp
	character.max_resource = resource.base_resource + int(resource.resource_per_level * (start_level - 1))
	character.current_resource = character.max_resource
	character.power = resource.base_power + int(resource.power_per_level * (start_level - 1))
	character.defense = resource.base_defense + int(resource.defense_per_level * (start_level - 1))
	character.initiative = randi_range(resource.base_initiative_min, resource.base_initiative_max)
	
	# References
	character.battle_sprite_scene = resource.battle_sprite_scene.resource_path if resource.battle_sprite_scene else ""
	character.skills = resource.starting_skills.duplicate()
	
	# Mark as player
	character.is_enemy = false
	
	return character

func gain_experience(amount: int) -> bool:
	experience += amount
	if experience >= experience_to_next_level:
		return true
	return false

func level_up() -> void:
	level += 1
	experience = 0
	experience_to_next_level = int(100 * pow(1.5, level - 1))
	
	if character_data:
		# Recalculate stats (matching BattleActor names)
		max_hp = character_data.base_hp + int(character_data.hp_per_level * (level - 1))
		max_resource = character_data.base_resource + int(character_data.resource_per_level * (level - 1))
		power = character_data.base_power + int(character_data.power_per_level * (level - 1))
		defense = character_data.base_defense + int(character_data.defense_per_level * (level - 1))
		
		# Restore
		current_hp = max_hp
		current_resource = max_resource
		
		print("%s leveled up to %d!" % [display_name, level])
