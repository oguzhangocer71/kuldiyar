extends Node3D
@export var target_path: NodePath
@export var blend_speed := 10.0
func get_target() -> Node3D:
	return get_node_or_null(target_path) as Node3D
func update_lock_on(delta: float) -> void:
	var t := get_target()
	if t == null:
		return
	var desired := global_transform.looking_at(t.global_position, Vector3.UP)
	global_transform = global_transform.interpolate_with(desired, clampf(delta * blend_speed, 0.0, 1.0))
