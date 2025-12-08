extends Node

signal LOADING_PROGRESS_UPDATED(percentage)
signal SCENE_LOADED(scene: Node)

@export var loadingScene = preload(SceneRegistry.LOADING).instantiate()

var scenePath

func loadScene(sender, path):
	scenePath = path
	
	get_tree().root.add_child(loadingScene)
	ResourceLoader.load_threaded_request(scenePath)
	
	if(sender != null):
		sender.queue_free()
	
func _process(delta: float) -> void:	
	if(scenePath != null):	
		var progressValue = []
		var loaderStatus = ResourceLoader.load_threaded_get_status(scenePath, progressValue)
		
		if(loaderStatus == ResourceLoader.THREAD_LOAD_LOADED):
			var loadedScene = ResourceLoader.load_threaded_get(scenePath).instantiate()
			
			get_tree().root.remove_child(loadingScene)
			get_tree().root.add_child(loadedScene)
			Globals.game_manager.current_main_scene = loadedScene
			SCENE_LOADED.emit(loadedScene)
			
			scenePath = null	
			
		elif(loaderStatus == ResourceLoader.THREAD_LOAD_IN_PROGRESS):
			LOADING_PROGRESS_UPDATED.emit(progressValue[0])
