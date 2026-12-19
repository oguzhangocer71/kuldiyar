extends Control

const WORLD_SCENE := "res://godot/stage7_vertical_slice/stage7_world.tscn"
var director = preload("res://godot/systems/game_director.gd").new()
var status_label := Label.new()

func _ready() -> void:
	add_child(director)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	add_child(box)
	var title := Label.new()
	title.text = "KULDIYAR - AKSIYON RPG"
	box.add_child(title)
	for slot in [1, 2, 3]:
		var btn := Button.new()
		var info: Dictionary = director.load_slot(slot)
		btn.text = "Slot %d (%s)" % [slot, "Dolu" if not info.is_empty() else "Bos"]
		btn.pressed.connect(_start_slot.bind(slot))
		box.add_child(btn)
	var fps_btn := Button.new()
	fps_btn.text = "FPS Limiti Degistir (60/120)"
	fps_btn.pressed.connect(_toggle_fps)
	box.add_child(fps_btn)
	status_label.text = "Hazir | FPS: %d" % Engine.max_fps
	box.add_child(status_label)

func _start_slot(slot: int) -> void:
	director.active_slot = slot
	get_tree().change_scene_to_file(WORLD_SCENE)

func _toggle_fps() -> void:
	Engine.max_fps = 120 if Engine.max_fps == 60 else 60
	status_label.text = "FPS: %d" % Engine.max_fps

func _exit_tree() -> void:
	if is_instance_valid(director):
		director.free()
		director = null
