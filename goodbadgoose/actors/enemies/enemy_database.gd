class_name EnemyDatabase extends Node

const ENEMY_PATH = "res://actors/enemies/"

static var _enemies: Dictionary = {}
static var _loaded: bool = false

## Ensure resources are loaded
static func _ensure_loaded() -> void:
	if _loaded:
		return
	_load_all_enemies()
	_loaded = true

## Scan folder and load all .tres files from subdirectories
static func _load_all_enemies() -> void:
	_enemies.clear()
	
	var dir = DirAccess.open(ENEMY_PATH)
	if not dir:
		push_error("[EnemyDatabase] Cannot open: " + ENEMY_PATH)
		return
	
	dir.list_dir_begin()
	var folder_name = dir.get_next()
	
	while folder_name != "":
		if dir.current_is_dir() and not folder_name.begins_with("."):
			var data_path = ENEMY_PATH + folder_name + "/data/"
			var tres_path = data_path + folder_name + ".tres"
			
			if FileAccess.file_exists(tres_path):
				var resource = load(tres_path)
				
				if resource is EnemyResource:
					_enemies[resource.enemy_id] = resource
					print("[EnemyDatabase] ✓ %s" % resource.enemy_id)
				else:
					push_warning("[EnemyDatabase] File is not EnemyResource: " + tres_path)
			else:
				push_warning("[EnemyDatabase] Expected file not found: " + tres_path)
		
		folder_name = dir.get_next()
	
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
