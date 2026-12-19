extends Node
signal codex_unlocked(entry_id: String)
var unlocked_entries: Dictionary = {}
func unlock(entry_id: String) -> void:
	if not unlocked_entries.has(entry_id):
		unlocked_entries[entry_id] = true
		codex_unlocked.emit(entry_id)
