extends Node
class_name EncounterRegion

@export var background_path: String
@export var encounter_pool: Array[Encounter] = []
@export var min_steps: int = 10
@export var max_steps: int = 30

func get_random_encounter() -> Dictionary:
	if encounter_pool.is_empty():
		return {}
	var encounter: Encounter = encounter_pool.pick_random()
	return {
		"enemies": encounter.create_enemies()
	}
