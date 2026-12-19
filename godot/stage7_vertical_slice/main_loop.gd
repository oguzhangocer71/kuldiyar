extends Node3D

@onready var player := get_node_or_null("PlayerRig")
@onready var enemy := get_node_or_null("EnemyDummy")
@onready var zone := get_node_or_null("StreamingZone")
@onready var hud := get_node_or_null("HudOverlay")

var save_sys = preload("res://godot/stage7_vertical_slice/stages_09_20/stage_16_save_load_system.gd").new()
var hitstop_sys = preload("res://godot/stage7_vertical_slice/stages_09_20/stage_10_hitstop_feedback.gd").new()
var vfx_sys = preload("res://godot/stage7_vertical_slice/stages_09_20/stage_18_vfx_shader_hooks.gd").new()

func _ready() -> void:
	add_child(save_sys)
	add_child(hitstop_sys)
	add_child(vfx_sys)
	var saved: Dictionary = save_sys.load_checkpoint()
	if not saved.is_empty() and player:
		player.global_position = Vector3(float(saved.get("x", 0.0)), float(saved.get("y", 0.0)), float(saved.get("z", 0.0)))
	if enemy and enemy.has_signal("damaged"):
		enemy.damaged.connect(_on_enemy_damaged)
	if enemy and enemy.has_signal("died"):
		enemy.died.connect(_on_enemy_died)
	if zone and zone.has_signal("zone_transition_requested"):
		zone.zone_transition_requested.connect(_on_zone_transition)
	_update_hud("READY")

func _exit_tree() -> void:
	for sys in [save_sys, hitstop_sys, vfx_sys]:
		if is_instance_valid(sys):
			if sys.get_parent() != null:
				sys.get_parent().remove_child(sys)
			sys.free()
	save_sys = null
	hitstop_sys = null
	vfx_sys = null

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack") and enemy and enemy.has_method("apply_damage"):
		enemy.apply_damage(25.0)
	if event.is_action_pressed("dash") and player:
		save_checkpoint_now()

func save_checkpoint_now() -> void:
	if player == null or not is_instance_valid(save_sys):
		return
	save_sys.save_checkpoint({"x": player.global_position.x, "y": player.global_position.y, "z": player.global_position.z, "hp": enemy.hp if enemy and "hp" in enemy else 100.0})
	_update_hud("CHECKPOINT SAVED")

func _on_enemy_damaged(amount: float, remaining: float) -> void:
	if is_instance_valid(hitstop_sys):
		hitstop_sys.trigger_hitstop(0.05, 0.2)
	var mesh := get_node_or_null("EnemyDummy/HitFlashMesh") as MeshInstance3D
	if mesh and mesh.material_override is ShaderMaterial and is_instance_valid(vfx_sys):
		vfx_sys.set_hit_flash(mesh.material_override as ShaderMaterial, 1.0)
	_update_hud("HIT -%.0f | ENEMY HP: %.0f" % [amount, remaining])

func _on_enemy_died() -> void:
	save_checkpoint_now()
	_update_hud("TARGET DEFEATED | ZONE UNLOCKED")

func _on_zone_transition(next_scene_path: String, zone_id: String) -> void:
	save_checkpoint_now()
	_update_hud("STREAMING -> %s (%s)" % [zone_id, next_scene_path])

func _update_hud(detail: String) -> void:
	if hud and hud.has_method("set_status"):
		hud.set_status("KULDIYAR | %s" % detail)
