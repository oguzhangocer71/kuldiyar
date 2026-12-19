extends CanvasLayer

var status_label: Label

func _ready() -> void:
	status_label = Label.new()
	status_label.position = Vector2(20, 20)
	status_label.text = "KULDIYAR | RPG ACTIVE | SERIES: OFF"
	add_child(status_label)

func set_status(msg: String) -> void:
	if status_label:
		status_label.text = msg
