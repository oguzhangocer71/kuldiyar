extends CharacterBody3D
signal died
signal damaged(amount: float, remaining: float)
@export var max_hp := 100.0
@export var patrol_radius := 8.0
var hp := 100.0
var anim_player: AnimationPlayer
func _ready() -> void:
	hp = max_hp
	anim_player = get_node_or_null("AnimationPlayer") as AnimationPlayer
func apply_damage(amount: float) -> void:
	hp = maxf(0.0, hp - amount)
	damaged.emit(amount, hp)
	if anim_player and anim_player.has_animation("hit_react"):
		anim_player.play("hit_react")
	if hp <= 0.0:
		died.emit()
