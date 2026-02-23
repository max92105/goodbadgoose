extends Command

class_name ItemsCommand

func _init() -> void:
	commandName = "Items"

func execute():
	if Globals.battle_manager.battle_scene:
		Globals.battle_manager.battle_scene.command_menu.show_items()

	COMMAND_PROCESSED.emit(commandName)
