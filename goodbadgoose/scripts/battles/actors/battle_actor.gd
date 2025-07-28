extends Resource
class_name BattleActor

@export var name: String = "Unnamed"
@export var max_hp: int = 10
@export var current_hp: int = 10
@export var initiative: int = 10
@export var skills: Array[Skill] = []

func take_damage(amount: int):
	current_hp = max(0, current_hp - amount)

func is_dead() -> bool:
	return current_hp <= 0
