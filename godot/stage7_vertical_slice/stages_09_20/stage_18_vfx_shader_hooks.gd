extends Node
func set_hit_flash(mat: ShaderMaterial, amount: float) -> void:
	if mat:
		mat.set_shader_parameter("hit_flash", clampf(amount, 0.0, 1.0))
