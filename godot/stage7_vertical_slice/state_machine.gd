extends Node

@export var initial_state: NodePath
var current_state: Node = null

func _ready() -> void:
	if initial_state != NodePath():
		current_state = get_node_or_null(initial_state)
