extends Control

@onready var background_texture: TextureRect = $TextureRect

func _ready() -> void:
	randomize()
	_load_random_background()

func _load_random_background() -> void:
	var background_images: Array[String] = []
	var index := 1
	
	while true:
		var path := "res://assets/TitleScreen_Background%d.png" % index
		if ResourceLoader.exists(path):
			background_images.append(path)
			print("Found background: ", path)
			index += 1
		else:
			break
	
	print("Total backgrounds found: ", background_images.size())
	
	if background_images.size() > 0:
		var random_index := randi() % background_images.size()
		print("Selected index: ", random_index, " - ", background_images[random_index])
		var texture := load(background_images[random_index]) as Texture2D
		if texture:
			background_texture.texture = texture
		else:
			print("Failed to load texture!")
	else:
		print("No background images found!")
