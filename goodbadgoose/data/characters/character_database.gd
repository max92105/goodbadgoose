class_name CharacterDatabase extends Node

const CHARACTER_PATH = "res://data/characters/"

static var _characters: Dictionary = {}
static var _loaded: bool = false

## Ensure resources are loaded
static func _ensure_loaded() -> void:
	if _loaded:
		return
	_load_all_characters()
	_loaded = true

## Scan folder and load all .tres files
static func _load_all_characters() -> void:
	_characters.clear()

	var dir = DirAccess.open(CHARACTER_PATH)
	if not dir:
		push_error("[CharacterDatabase] Cannot open: " + CHARACTER_PATH)
		return
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		if file_name.ends_with(".tres") and not file_name.begins_with("."):
			var full_path = CHARACTER_PATH + file_name
			var resource = load(full_path)

			if resource is CharacterResource:
				_characters[resource.character_id] = resource
				print("[CharacterDatabase] ✓ %s" % resource.character_id)

		file_name = dir.get_next()
	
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
