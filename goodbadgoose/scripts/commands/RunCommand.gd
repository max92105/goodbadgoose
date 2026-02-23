extends Command

class_name RunCommand

func _init() -> void:
	commandName = "Run"

func execute():
	if Globals.battle_manager.battle_scene:
		Globals.battle_manager.battle_scene._close_command_menu()
		Globals.battle_manager.end_battle()
	
	COMMAND_PROCESSED.emit(commandName)
