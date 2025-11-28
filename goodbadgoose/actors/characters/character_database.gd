class_name CharacterDatabase extends Node

const CHARACTER_PATH = "res://actors/characters/"

static var _characters: Dictionary = {}
static var _loaded: bool = false

## Ensure resources are loaded
static func _ensure_loaded() -> void:
	if _loaded:
		return
	_load_all_characters()
	_loaded = true

## Scan folder and load all .tres files from subdirectories
static func _load_all_characters() -> void:
	_characters.clear()

	var dir = DirAccess.open(CHARACTER_PATH)
	if not dir:
		push_error("[CharacterDatabase] Cannot open: " + CHARACTER_PATH)
		return
	
	dir.list_dir_begin()
	var folder_name = dir.get_next()
	
	while folder_name != "":
		if dir.current_is_dir() and not folder_name.begins_with("."):
			var data_path = CHARACTER_PATH + folder_name + "/data/"
			var tres_path = data_path + folder_name + ".tres"
			
			if FileAccess.file_exists(tres_path):
				var resource = load(tres_path)
				
				if resource is CharacterResource:
					_characters[resource.character_id] = resource
					print("[CharacterDatabase] ✓ %s" % resource.character_id)
				else:
					push_warning("[CharacterDatabase] File is not CharacterResource: " + tres_path)
			else:
				push_warning("[CharacterDatabase] Expected file not found: " + tres_path)

		folder_name = dir.get_next()
	
	dir.list_dir_end()
	print("[CharacterDatabase] Loaded %d characters" % _characters.size())

## Get resource by ID
static func get_resource(character_id: String) -> CharacterResource:
	_ensure_loaded()

	if not _characters.has(character_id):
		push_error("[CharacterDatabase] Character not found: " + character_id)
		return null

	return _characters[character_id]

## Create runtime instance
static func create(character_id: String) -> Character:
	var resource = get_resource(character_id)
	if not resource:
		return null

	return Character.from_resource(resource)

## Get all IDs
static func get_all_ids() -> Array[String]:
	_ensure_loaded()
	var ids: Array[String] = []
	ids.assign(_characters.keys())
	return ids
