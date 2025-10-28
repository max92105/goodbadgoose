class_name GameState
extends Node

enum Mode { EXPLORATION, BATTLE, VICTORY, DEFEAT, MENU, TRANSITIONING }
var current_mode: Mode = Mode.EXPLORATION

func can_trigger_encounter() -> bool:
	return not current_mode == Mode.TRANSITIONING and not current_mode == Mode.BATTLE

func can_trigger_map_transition() -> bool:
	return not current_mode == Mode.TRANSITIONING and not current_mode == Mode.BATTLE
