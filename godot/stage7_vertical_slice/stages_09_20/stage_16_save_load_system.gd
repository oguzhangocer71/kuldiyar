extends Node

const SAVE_PATH := "user://kuldiyar_save.cfg"

func save_checkpoint(data: Dictionary) -> void:
var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
if f:
f.store_string(JSON.stringify(data))

func load_checkpoint() -> Dictionary:
if not FileAccess.file_exists(SAVE_PATH):
return {}
var txt := FileAccess.get_file_as_string(SAVE_PATH)
var parsed = JSON.parse_string(txt)
return parsed if parsed is Dictionary else {}
