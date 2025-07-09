extends Node

class_name EncounterRegion

@export var background_path: String
@export var encounter_pool: Array[Dictionary]
@export var min_steps: int = 10
@export var max_steps: int = 30

func _ready():
	encounter_pool = [
		{ "enemies": [ { "name": "Slime", "size": 1 } ] },
		{ "enemies": [ { "name": "Bat", "size": 1 }, { "name": "Bat", "size": 1 } ] },
		{ "enemies": [ { "name": "Ogre", "size": 2 } ] },
		{ "enemies": [ { "name": "Ogre", "size": 2 }, { "name": "Bat", "size": 1 }, { "name": "Bat", "size": 1 }] },
	]

func get_random_encounter() -> Dictionary:
	if encounter_pool.is_empty():
		return {}
	return encounter_pool.pick_random()
