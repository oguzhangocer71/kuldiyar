extends CharacterBody3D

const SPEED := 6.0

func _physics_process(delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	velocity = Vector3(dir.x, 0.0, dir.y) * SPEED
	move_and_slide()
