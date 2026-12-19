extends CharacterBody3D

signal died
@export var max_hp := 100.0
var hp := 100.0

func apply_damage(amount: float) -> void:
	hp = maxf(0.0, hp - amount)
	if hp == 0.0:
		died.emit()
