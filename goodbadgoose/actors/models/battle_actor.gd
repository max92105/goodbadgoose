class_name BattleActor extends Node
## Base class for all battle participants

# Identity
var actor_id: String = ""  # For save/load
var display_name: String = ""
var is_enemy: bool = false

# Core Stats
var max_hp: int = 10
var current_hp: int = 10
var max_resource: int = 10 
var current_resource: int = 10

var power: int = 5
var defense: int = 3  
var initiative: int = 10

# Battle State
var is_active: bool = true
var status_effects: Array[StatusEffect] = []
var battle_sprite_scene: String = ""

# Abilities
var skills: Array[Skill] = []

## Status checks
func is_dead() -> bool:
	return current_hp <= 0

func is_alive() -> bool:
	return current_hp > 0

func can_act() -> bool:
	return is_alive() and is_active

## Combat actions
func take_damage(amount: int) -> int:
	var actual_damage = max(1, amount - defense)
	current_hp = max(0, current_hp - actual_damage)
	
	if is_dead():
		_on_death()
	
	return actual_damage

func heal(amount: int) -> int:
	var actual_heal = min(amount, max_hp - current_hp)
	current_hp = min(max_hp, current_hp + amount)
	return actual_heal

func use_resource(amount: int) -> bool:
	if current_resource >= amount:
		current_resource -= amount
		return true
	return false

func restore_resource(amount: int) -> int:
	var actual_restore = min(amount, max_resource - current_resource)
	current_resource = min(max_resource, current_resource + amount)
	return actual_restore

func can_use_skill(skill: Skill) -> bool:
	return current_resource >= skill.resource_cost and is_alive()

func deal_damage() -> int:
	return power + randi_range(-2, 2)

func get_health_percent() -> float:
	if max_hp <= 0:
		return 1.0
	return float(current_hp) / float(max_hp)

func _on_death() -> void:
	is_active = false
	Globals.event_bus.actor_died.emit(self)
