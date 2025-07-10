extends Node

class_name GameState

enum Mode { EXPLORATION, BATTLE, MENU, TRANSITIONING}
var current_mode: Mode = Mode.EXPLORATION

func can_trigger_encounter() -> bool:
	return not current_mode == Mode.TRANSITIONING and not current_mode == Mode.BATTLE

func can_trigger_map_transition() -> bool:
	return not current_mode == Mode.TRANSITIONING and not current_mode == Mode.BATTLE
