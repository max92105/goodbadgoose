class_name Skill
extends Resource

@export var name: String = "Unnamed"
@export var target_type: TargetingSystem.TargetTypes = TargetingSystem.TargetTypes.ENEMY
@export var resource_cost: int = 10

@export var effects : Array[Effect] = []
