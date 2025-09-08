class_name Encounter
extends Resource

@export var enemy_counts: Dictionary = {}  # { "bat": 2, "ogre": 1 }

func create_enemies() -> Array[Enemy]:
	var enemies: Array[Enemy] = []

	for id in enemy_counts.keys():
		var count = enemy_counts[id]
		for i in count:
			var enemy = EnemyDatabase.create_enemy(id)
			if enemy:
				enemies.append(enemy)

	return enemies
