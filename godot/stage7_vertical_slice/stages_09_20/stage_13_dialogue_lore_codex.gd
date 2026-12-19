extends Node

var unlocked_entries: Dictionary = {}
func unlock(entry_id: String) -> void:
	unlocked_entries[entry_id] = true
