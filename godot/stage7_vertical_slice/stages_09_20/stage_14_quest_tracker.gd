extends Node

var active_quests: Array[Dictionary] = []
func register_quest(id: String, stage_num: int) -> void:
	active_quests.append({"id": id, "stage": stage_num, "done": false})
