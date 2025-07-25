extends Node
class_name EncounterRegion

@export var background_path: String
@export var encounter_pool: Array = []
@export var min_steps: int = 10
@export var max_steps: int = 30

func _ready():
	encounter_pool = [
		[create_enemy({name = "Slime", size = Slot.Size.SMALL, max_hp = 12, current_hp = 12})],
		[create_enemy({name = "Bat", size = Slot.Size.SMALL, max_hp = 10, current_hp = 10}), create_enemy({name = "Bat", size = Slot.Size.SMALL, max_hp = 10, current_hp = 10})],
		[create_enemy({name = "Ogre", size = Slot.Size.MEDIUM, max_hp = 30, current_hp = 30})],
		[create_enemy({name = "Ogre", size = Slot.Size.MEDIUM, max_hp = 30, current_hp = 30}),
		 create_enemy({name = "Bat", size = Slot.Size.SMALL, max_hp = 10, current_hp = 10}),
		 create_enemy({name = "Bat", size = Slot.Size.SMALL, max_hp = 10, current_hp = 10})],
	]

func get_random_encounter() -> Dictionary:
	if encounter_pool.is_empty():
		return {}
	return { "enemies": encounter_pool.pick_random() }

func create_enemy(data: Dictionary) -> Enemy:
	var enemy := Enemy.new()
	var properties := enemy.get_property_list().map(func(p): return p.name)
	
	for key in data.keys():
		if key in properties:
			enemy.set(key, data[key])
	return enemy
