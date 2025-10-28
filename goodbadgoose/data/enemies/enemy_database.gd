class_name EnemyDatabase extends Node

const ENEMY_PATH = "res://data/enemies/"

static var _enemies: Dictionary = {}
static var _loaded: bool = false

## Ensure resources are loaded
static func _ensure_loaded() -> void:
	if _loaded:
		return
	_load_all_enemies()
	_loaded = true

## Scan folder and load all .tres files
static func _load_all_enemies() -> void:
	_enemies.clear()
	
	var dir = DirAccess.open(ENEMY_PATH)
	if not dir:
		push_error("[EnemyDatabase] Cannot open: " + ENEMY_PATH)
		return
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		if file_name.ends_with(".tres") and not file_name.begins_with("."):
			var full_path = ENEMY_PATH + file_name
			var resource = load(full_path)
			
			if resource is EnemyResource:
				_enemies[resource.enemy_id] = resource
				print("[EnemyDatabase] ✓ %s" % resource.enemy_id)
		
		file_name = dir.get_next()
	
	dir.list_dir_end()
	print("[EnemyDatabase] Loaded %d enemies" % _enemies.size())

## Get resource by ID
static func get_resource(enemy_id: String) -> EnemyResource:
	_ensure_loaded()
	
	if not _enemies.has(enemy_id):
		push_error("[EnemyDatabase] Enemy not found: " + enemy_id)
		return null
	
	return _enemies[enemy_id]

## Create runtime instance
static func create(enemy_id: String) -> Enemy:
	var resource = get_resource(enemy_id)
	if not resource:
		return null
	
	return Enemy.from_resource(resource)

## Get all IDs
static func get_all_ids() -> Array[String]:
	_ensure_loaded()
	var ids: Array[String] = []
	ids.assign(_enemies.keys())
	return ids
