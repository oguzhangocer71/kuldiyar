extends Node

func trigger_hitstop(duration := 0.06, time_scale := 0.15) -> void:
	Engine.time_scale = time_scale
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0
