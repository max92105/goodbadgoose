class_name GameState
extends Node

enum States 
{ 
	NONE,
	EXPLORATION, 
	BATTLE, 
	VICTORY, 
	DEFEAT, 
	MENU, 
	LOADING,
	MAP_CHANGED
}

var _current_state: States = States.NONE

func can_trigger_encounter() -> bool:
	return not _current_state == States.LOADING and not _current_state == States.BATTLE

func can_trigger_map_transition() -> bool:
	return not _current_state == States.LOADING and not _current_state == States.BATTLE

func _change_state(new_state : States) -> void:
	var old_state = _current_state
	_current_state = new_state
	Globals.event_bus.game_state_changed.emit(old_state, new_state)

func _can_set_exploration_state() -> bool:
	return ( _current_state == States.NONE 
	|| _current_state == States.VICTORY 
	|| _current_state == States.DEFEAT 
	|| _current_state == States.MENU 
	|| _current_state == States.LOADING
	|| _current_state == States.MAP_CHANGED)

func set_exploration_state() -> void:
	if _can_set_exploration_state():
		_change_state(States.EXPLORATION)

func _can_set_battle_state() -> bool:
	return (_current_state == States.EXPLORATION)

func set_battle_state() -> void:
	if _can_set_battle_state():
		_change_state(States.BATTLE)
	
func _can_set_victory_state() -> bool:
	return (_current_state == States.BATTLE)

func set_victory_state() -> void:
	if _can_set_victory_state():
		_change_state(States.VICTORY)
	
func _can_set_defeat_state() -> bool:
	return (_current_state == States.BATTLE)

func set_defeat_state() -> void:
	if _can_set_defeat_state():
		_change_state(States.DEFEAT)
	
func _can_set_menu_state() -> bool:
	return (_current_state == States.EXPLORATION)

func set_menu_state() :
	if _can_set_menu_state():
		_change_state(States.MENU)
	
func _can_set_loading_state() -> bool:
	return (_current_state == States.EXPLORATION)

func set_loading_state() -> void:
	if _can_set_menu_state():
		_change_state(States.LOADING)
