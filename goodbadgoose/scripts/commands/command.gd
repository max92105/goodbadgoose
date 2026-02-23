class_name Command

signal COMMAND_PROCESSED(name)

var commandName

func execute():
	COMMAND_PROCESSED.emit(commandName)
	
func get_name():
	return commandName
