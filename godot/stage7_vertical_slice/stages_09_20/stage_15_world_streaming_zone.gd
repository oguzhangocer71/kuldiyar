extends Area3D
signal zone_transition_requested(next_scene_path: String, zone_id: String)
@export var zone_id := "LOC_001"
@export var next_scene_path := "res://godot/stage7_vertical_slice/stage7_world.tscn"
@export var streaming_enabled := true
func _ready() -> void:
	body_entered.connect(_on_body_entered)
func _on_body_entered(body: Node) -> void:
	if streaming_enabled and body is CharacterBody3D:
		zone_transition_requested.emit(next_scene_path, zone_id)
