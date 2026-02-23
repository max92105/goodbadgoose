extends Command

class_name NewGameCommand

func _init() -> void:
	commandName = "NewGame"

func execute():
	Globals.game_manager.start_game();
	COMMAND_PROCESSED.emit(commandName)
