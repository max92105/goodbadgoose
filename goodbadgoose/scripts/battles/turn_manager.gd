class_name TurnManager
extends Node

var turn_queue: Array[TurnEntry] = []
var current_turn: TurnEntry = null

static func create(actors: Array) -> TurnManager:
	var turn_manager = TurnManager.new()
	
	turn_manager.setup_turn_order(actors)
	
	return turn_manager

func setup_turn_order(actors: Array):
	turn_queue.clear()
	for actor in actors:
		var entry = TurnEntry.new()
		entry.actor = actor
					
		turn_queue.append(entry)

	turn_queue.sort_custom(_sort_by_initiative)

func _sort_by_initiative(a: TurnEntry, b: TurnEntry) -> bool:
	return b.actor.initiative < a.actor.initiative

func advance_to_next_turn():
	var attempts = 0
	while attempts < turn_queue.size():
		var entry = turn_queue.pop_front()
		turn_queue.append(entry)

		if not entry.actor.is_dead():
			current_turn = entry
			return entry

		attempts += 1
