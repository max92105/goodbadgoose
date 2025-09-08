#class_name EncounterRegion
#extends Node
#
#@export var background_path: String
#@export var slots_layout_path: String
#@export var encounter_pool: Array[Encounter] = []
#@export var min_steps: int = 10
#@export var max_steps: int = 30
#
#func get_random_encounter() -> Array[Enemy]:
	#if encounter_pool.is_empty():
		#return []
	#var encounter: Encounter = encounter_pool.pick_random()
	#return encounter.create_enemies()
