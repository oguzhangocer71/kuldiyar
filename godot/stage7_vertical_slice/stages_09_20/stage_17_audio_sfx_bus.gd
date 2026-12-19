extends Node
func play_bus_cue(bus_name: String, volume_db := 0.0) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		AudioServer.set_bus_mute(idx, false)
		AudioServer.set_bus_volume_db(idx, volume_db)
