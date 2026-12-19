extends Node

const SAVE_PATH := "user://kuldiyar_save.cfg"
func save_checkpoint(data: Dictionary) -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
