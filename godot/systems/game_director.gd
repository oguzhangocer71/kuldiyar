extends Node

const SETTINGS_PATH := "res://data/gameplay/settings.json"
const SAVE_DIR := "user://kuldiyar_slots"

var active_slot: int = 1
var fps_cap: int = 60
var vsync_enabled: bool = true
var language: String = "tr"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	apply_settings()

func slot_path(slot: int) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, clampi(slot, 1, 3)]

func save_slot(slot: int, payload: Dictionary) -> bool:
	active_slot = clampi(slot, 1, 3)
	var f := FileAccess.open(slot_path(active_slot), FileAccess.WRITE)
	if f == null:
		return false
	payload["slot"] = active_slot
	payload["saved_unix"] = Time.get_unix_time_from_system()
	f.store_string(JSON.stringify(payload, "\t"))
	return true

func load_slot(slot: int) -> Dictionary:
	var p := slot_path(slot)
	if not FileAccess.file_exists(p):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(p))
	return parsed if parsed is Dictionary else {}

func apply_settings() -> void:
	if FileAccess.file_exists(SETTINGS_PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(SETTINGS_PATH))
		if parsed is Dictionary:
			fps_cap = int(parsed.get("fps_cap", 60))
			vsync_enabled = bool(parsed.get("vsync", true))
			language = str(parsed.get("language", "tr"))
	Engine.max_fps = fps_cap
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync_enabled else DisplayServer.VSYNC_DISABLED)
