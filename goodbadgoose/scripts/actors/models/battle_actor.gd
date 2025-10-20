class_name BattleActor
extends Resource

@export var name: String = "Unnamed"
@export var max_hp: int = 10
@export var current_hp: int = 10
@export var max_resource: int = 10
@export var current_resource: int = 10
@export var initiative: int = 10
@export var power: int = 10
@export var skills: Array[Skill] = []

@export var battle_sprite_scene: String

func take_damage(amount: int):
	current_hp = max(0, current_hp - amount)
	
func deal_damage() -> int:
	return power;
	
func heal(amount: int):
	if not is_dead():
		current_hp = min(current_hp + amount, max_hp)

func use_resource(amount: int):
	current_resource = current_resource - amount

func is_dead() -> bool:
	return current_hp <= 0
