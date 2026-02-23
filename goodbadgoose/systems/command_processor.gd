extends Timer

var resume_waiting_for_command:bool = true

func _ready():
	CommandDispatcher.PROCESS_COMMAND.connect(process_command)
	CommandDispatcher.WAIT_FOR_COMMAND.connect(wait_for_command)
	CommandDispatcher.PAUSE_PROCESSOR.connect(pause_processor)

func process_command(command:Command):
	if(is_stopped()):
		return
	
	stop()
	
	command.COMMAND_PROCESSED.connect(on_command_processed)	
	command.execute()
	
func wait_for_command():
	resume_waiting_for_command = true
	start()	
	
func pause_processor():
	stop()
	resume_waiting_for_command = false
		
func on_command_processed(result):	
	if(result != null):
		print(result)
	
	if(resume_waiting_for_command):
		wait_for_command()

func _on_timeout() -> void:
	pass
	process_command(RunCommand.new())
