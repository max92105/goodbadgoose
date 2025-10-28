class_name EncounterResource extends Resource

@export var enemy_counts: Dictionary = {}  # key: enemy_id (String), value: count (int)

func create_enemies() -> Array[String]:
	var enemies: Array[String] = []

	for id in enemy_counts.keys():
		var count = enemy_counts[id]
		for i in count:
			var enemy = EnemyDatabase.create(id)
			if enemy:
				enemies.append(enemy)

	return enemies
