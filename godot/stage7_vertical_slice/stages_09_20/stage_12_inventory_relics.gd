extends Node
signal relic_added(relic_id: String)
var relics: Array[String] = []
func add_relic(id: String) -> void:
	if not relics.has(id):
		relics.append(id)
		relic_added.emit(id)
