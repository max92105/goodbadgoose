extends Node

class_name TurnManager

var turn_queue: Array[TurnEntry] = []
var current_turn: TurnEntry = null

func setup_turn_order(actors: Array):
	turn_queue.clear()
	for actor in actors:
		var entry = TurnEntry.new()
		entry.actor = actor
		
		if "initiative" in actor:
			entry.initiative = actor.initiative
		else:
			entry.initiative = randi_range(1, 20)
			
		turn_queue.append(entry)

	# sort descending by initiative
	turn_queue.sort_custom(_sort_by_initiative)

func _sort_by_initiative(a: TurnEntry, b: TurnEntry) -> bool:
	return b.initiative < a.initiative

func get_next_turn() -> TurnEntry:
	var attempts = 0
	while attempts < turn_queue.size():
		var entry = turn_queue.pop_front()
		turn_queue.append(entry)

		if not entry.actor.is_dead():
			current_turn = entry
			return entry

		attempts += 1


	current_turn = null
	return current_turn

func peek_queue() -> Array[TurnEntry]:
	return turn_queue.duplicate()
