extends Node3D

@export var target_path: NodePath
func get_target() -> Node3D:
	return get_node_or_null(target_path) as Node3D
