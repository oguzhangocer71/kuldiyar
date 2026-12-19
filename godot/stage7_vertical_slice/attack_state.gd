extends Node

signal attack_hit(amount: float)

func perform_attack(amount := 25.0) -> void:
	attack_hit.emit(amount)
