extends Node

var relics: Array[String] = []
func add_relic(id: String) -> void:
	if not relics.has(id):
		relics.append(id)
