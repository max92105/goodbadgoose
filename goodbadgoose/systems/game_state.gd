class_name GameState
extends Node

enum States 
{ 
	EXPLORATION, 
	BATTLE, 
	VICTORY, 
	DEFEAT, 
	MENU, 
	LOADING 
}

var _current_state: States = States.EXPLORATION

signal game_state_changed(new_game_state: States)
signal menu_state_setted()

func can_trigger_encounter() -> bool:
	return not _current_state == States.LOADING and not _current_state == States.BATTLE

func can_trigger_map_transition() -> bool:
	return not _current_state == States.LOADING and not _current_state == States.BATTLE

func _can_set_exploration_state() -> bool:
	return (_current_state == States.VICTORY 
	|| _current_state == States.DEFEAT 
	|| _current_state == States.MENU 
	|| _current_state == States.LOADING)

func set_exploration_state() -> bool:
	if _can_set_exploration_state():
		_current_state = States.EXPLORATION
		return true;
	return false

func _can_set_battle_state() -> bool:
	return (_current_state == States.EXPLORATION)

func set_battle_state() -> bool:
	if _can_set_battle_state():
		_current_state = States.BATTLE
		return true;
	return false
	
func _can_set_victory_state() -> bool:
	return (_current_state == States.BATTLE)

func set_victory_state() -> bool:
	if _can_set_victory_state():
		_current_state = States.VICTORY
		return true;
	return false
	
func _can_set_defeat_state() -> bool:
	return (_current_state == States.BATTLE)

func set_defeat_state() -> bool:
	if _can_set_defeat_state():
		_current_state = States.DEFEAT
		return true;
	return false
	
func _can_set_menu_state() -> bool:
	return (_current_state == States.EXPLORATION)

func set_menu_state() :
	if _can_set_menu_state():
		_current_state = States.MENU
		emit_signal("game_state_changed", _current_state)
		emit_signal("menu_state_setted")
	
func _can_set_loading_state() -> bool:
	return (_current_state == States.EXPLORATION)

func set_loading_state() -> bool:
	if _can_set_menu_state():
		_current_state = States.LOADING
		return true;
	return false
