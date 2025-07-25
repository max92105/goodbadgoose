extends Resource
class_name BattleActor

var name: String = "Unnamed"
var max_hp: int = 10
var current_hp: int = 10
var initiative: int = 10

func take_damage(amount: int):
	current_hp = max(0, current_hp - amount)

func is_dead() -> bool:
	return current_hp <= 0
