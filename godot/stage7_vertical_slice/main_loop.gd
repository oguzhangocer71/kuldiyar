extends Node3D

const QUESTS_PATH := "res://data/gameplay/quests.json"
const RELICS_PATH := "res://data/gameplay/relics.json"

@onready var player := get_node_or_null("PlayerRig")
@onready var enemy := get_node_or_null("EnemyDummy")
@onready var zone := get_node_or_null("StreamingZone")
@onready var hud := get_node_or_null("HudOverlay")

var save_sys = preload("res://godot/stage7_vertical_slice/stages_09_20/stage_16_save_load_system.gd").new()
var hitstop_sys = preload("res://godot/stage7_vertical_slice/stages_09_20/stage_10_hitstop_feedback.gd").new()
var vfx_sys = preload("res://godot/stage7_vertical_slice/stages_09_20/stage_18_vfx_shader_hooks.gd").new()
var director = preload("res://godot/systems/game_director.gd").new()

var player_hp: float = 125.0
var player_max_hp: float = 125.0
var stamina: float = 100.0
var enemy_hp: float = 100.0
var flask_charges: int = 3
var kills: int = 0
var zone_id: String = "zone_ash_gate"
var quest_title: String = "Kulun ilk kivilcimi"
var equipped_relic: String = "REL_ASH_SEAL"
var telegraph_timer: float = 0.0
var telegraphing: bool = false
var enemy_attack_cd: float = 1.6
var sfx_player := AudioStreamPlayer.new()

func _ready() -> void:
	add_child(save_sys)
	add_child(hitstop_sys)
	add_child(vfx_sys)
	add_child(director)
	sfx_player.bus = "Master"
	add_child(sfx_player)
	_load_gameplay_data()
	var saved: Dictionary = director.load_slot(director.active_slot)
	if saved.is_empty():
		saved = save_sys.load_checkpoint()
	if not saved.is_empty():
		player_hp = clampf(float(saved.get("player_hp", player_max_hp)), 1.0, player_max_hp)
		enemy_hp = float(saved.get("enemy_hp", enemy_hp))
		kills = int(saved.get("kills", kills))
		flask_charges = int(saved.get("flask_charges", flask_charges))
		zone_id = str(saved.get("zone_id", zone_id))
		if player:
			player.global_position = Vector3(float(saved.get("x", 0.0)), float(saved.get("y", 0.0)), float(saved.get("z", 0.0)))
	if enemy and enemy.has_signal("damaged"):
		enemy.damaged.connect(_on_enemy_damaged)
	if enemy and enemy.has_signal("died"):
		enemy.died.connect(_on_enemy_died)
	if zone and zone.has_signal("zone_transition_requested"):
		zone.zone_transition_requested.connect(_on_zone_transition)
	_refresh_hud("READY")

func _exit_tree() -> void:
	if is_instance_valid(sfx_player):
		sfx_player.stop()
		if sfx_player.get_parent() != null:
			sfx_player.get_parent().remove_child(sfx_player)
		sfx_player.free()
		sfx_player = null
	for sys in [save_sys, hitstop_sys, vfx_sys, director]:
		if is_instance_valid(sys):
			if sys.get_parent() != null:
				sys.get_parent().remove_child(sys)
			sys.free()
	save_sys = null; hitstop_sys = null; vfx_sys = null; director = null

func _process(delta: float) -> void:
	stamina = minf(100.0, stamina + delta * 22.0)
	if not player or not enemy or enemy_hp <= 0.0:
		return
	var dist: float = player.global_position.distance_to(enemy.global_position)
	if telegraphing:
		telegraph_timer -= delta
		if telegraph_timer <= 0.0:
			telegraphing = false
			if dist <= 3.0:
				player_hp = maxf(0.0, player_hp - 15.0)
				_play_sfx("res://assets/audio/hit_sfx.wav")
				_refresh_hud("ENEMY HIT -15")
				if player_hp <= 0.0:
					_respawn_player()
	elif dist > 2.4:
		var dir: Vector3 = (player.global_position - enemy.global_position).normalized()
		enemy.global_position += dir * minf(delta * 2.2, dist - 2.2)
	else:
		enemy_attack_cd -= delta
		if enemy_attack_cd <= 0.0:
			enemy_attack_cd = 1.8
			telegraphing = true
			telegraph_timer = 0.45
			_play_sfx("res://assets/audio/telegraph_sfx.wav")
			_refresh_hud("TELEGRAPH!")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack") and stamina >= 15.0:
		stamina -= 15.0
		_play_sfx("res://assets/audio/slash_sfx.wav")
		var dmg: float = 40.0 if equipped_relic == "REL_ASH_SEAL" else 25.0
		enemy_hp = maxf(0.0, enemy_hp - dmg)
		if enemy and enemy.has_method("apply_damage"):
			enemy.apply_damage(dmg)
		if enemy_hp <= 0.0:
			_on_enemy_died()
		else:
			_on_enemy_damaged(dmg, enemy_hp)
	if event.is_action_pressed("dash") and player and stamina >= 25.0:
		stamina -= 25.0
		save_checkpoint_now()
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_H:
		_use_flask()

func _use_flask() -> void:
	if flask_charges <= 0 or player_hp >= player_max_hp:
		return
	flask_charges -= 1
	player_hp = minf(player_max_hp, player_hp + 40.0)
	_play_sfx("res://assets/audio/save_sfx.wav")
	_refresh_hud("HEAL +40")

func _respawn_player() -> void:
	_play_sfx("res://assets/audio/death_sfx.wav")
	player_hp = player_max_hp
	stamina = 100.0
	flask_charges = 3
	if player:
		player.global_position = Vector3.ZERO
	save_checkpoint_now()
	_refresh_hud("RESPAWNED")

func save_checkpoint_now() -> void:
	if player == null or not is_instance_valid(save_sys):
		return
	var payload := {"x": player.global_position.x, "y": player.global_position.y, "z": player.global_position.z, "player_hp": player_hp, "enemy_hp": enemy_hp, "flask_charges": flask_charges, "kills": kills, "zone_id": zone_id}
	save_sys.save_checkpoint(payload)
	if is_instance_valid(director):
		director.save_slot(director.active_slot, payload)
	_play_sfx("res://assets/audio/save_sfx.wav")
	_refresh_hud("SAVED S%d" % director.active_slot)

func _on_enemy_damaged(amount: float, remaining: float) -> void:
	if is_instance_valid(hitstop_sys):
		hitstop_sys.trigger_hitstop(0.05, 0.2)
	var mesh := get_node_or_null("EnemyDummy/HitFlashMesh") as MeshInstance3D
	if mesh and mesh.material_override is ShaderMaterial and is_instance_valid(vfx_sys):
		vfx_sys.set_hit_flash(mesh.material_override as ShaderMaterial, 1.0)
	_refresh_hud("HIT -%.0f | E:%.0f" % [amount, remaining])

func _on_enemy_died() -> void:
	kills += 1
	enemy_hp = 100.0
	zone_id = "zone_cinder_ruins"
	_play_sfx("res://assets/audio/quest_sfx.wav")
	save_checkpoint_now()
	_refresh_hud("ZONE UNLOCKED | KILLS %d" % kills)

func _on_zone_transition(next_scene_path: String, next_zone_id: String) -> void:
	zone_id = next_zone_id
	save_checkpoint_now()
	_refresh_hud("ZONE %s -> %s" % [zone_id, next_scene_path])

func _load_gameplay_data() -> void:
	if FileAccess.file_exists(QUESTS_PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(QUESTS_PATH))
		if parsed is Dictionary and parsed.has("quests") and parsed["quests"].size() > 0:
			quest_title = str(parsed["quests"][0].get("title", quest_title))
	if FileAccess.file_exists(RELICS_PATH):
		var rparsed = JSON.parse_string(FileAccess.get_file_as_string(RELICS_PATH))
		if rparsed is Dictionary:
			equipped_relic = str(rparsed.get("equipped", equipped_relic))
			flask_charges = int(rparsed.get("flask_charges", flask_charges))

func _play_sfx(path: String) -> void:
	if not is_instance_valid(sfx_player) or not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	wav.data = f.get_buffer(f.get_length())
	sfx_player.stream = wav
	sfx_player.play()

func _refresh_hud(detail: String) -> void:
	if hud and hud.has_method("set_status"):
		hud.set_status("KULDIYAR | %s | HP:%.0f SP:%.0f FL:%d | %s | %s" % [detail, player_hp, stamina, flask_charges, zone_id, equipped_relic])
