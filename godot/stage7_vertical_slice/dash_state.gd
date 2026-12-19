extends Node

signal dash_started

func trigger_dash() -> void:
	dash_started.emit()
