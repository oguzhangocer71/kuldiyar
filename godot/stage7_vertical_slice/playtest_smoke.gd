extends SceneTree

func _initialize() -> void:
	var scene := load("res://godot/stage7_vertical_slice/stage7_world.tscn")
	if scene == null:
		push_error("SMOKE FAIL: stage7_world.tscn could not be loaded")
		quit(1)
		return
	var root: Node = scene.instantiate()
	if root == null:
		push_error("SMOKE FAIL: instantiate returned null")
		quit(1)
		return
	var required_scripts := [
		"res://godot/stage7_vertical_slice/stages_09_20/stage_09_enemy_ai_health.gd",
		"res://godot/stage7_vertical_slice/stages_09_20/stage_10_hitstop_feedback.gd",
		"res://godot/stage7_vertical_slice/stages_09_20/stage_11_lock_on_camera.gd",
		"res://godot/stage7_vertical_slice/stages_09_20/stage_12_inventory_relics.gd",
		"res://godot/stage7_vertical_slice/stages_09_20/stage_13_dialogue_lore_codex.gd",
		"res://godot/stage7_vertical_slice/stages_09_20/stage_14_quest_tracker.gd",
		"res://godot/stage7_vertical_slice/stages_09_20/stage_15_world_streaming_zone.gd",
		"res://godot/stage7_vertical_slice/stages_09_20/stage_16_save_load_system.gd",
		"res://godot/stage7_vertical_slice/stages_09_20/stage_17_audio_sfx_bus.gd",
		"res://godot/stage7_vertical_slice/stages_09_20/stage_18_vfx_shader_hooks.gd",
		"res://godot/stage7_vertical_slice/stages_09_20/stage_19_combat_balancing.gd",
		"res://godot/stage7_vertical_slice/stages_09_20/stage_20_release_packager.gd"
	]
	for p in required_scripts:
		if load(p) == null:
			push_error("SMOKE FAIL: missing script " + p)
			quit(1)
			return
	root.free()
	print("SMOKE OK: stage7_world.tscn + stages_09_20 verified")
	quit(0)
