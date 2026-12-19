extends Node
var active_quests: Array[Dictionary] = []
func register_quest(id: String, stage_num: int) -> void:
	active_quests.append({"id": id, "stage": stage_num, "done": false})
func complete_quest(id: String) -> void:
	for q in active_quests:
		if q.get("id", "") == id:
			q["done"] = true
