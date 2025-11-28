extends Area2D
class_name OrganButton

signal pressed
signal released

var is_pressed:bool = false

func _ready() -> void:
	body_entered.connect(func(body:Node2D):
		if !is_pressed:
			is_pressed = true
			pressed.emit()
		)
	body_exited.connect(func(body:Node2D):
		if is_pressed:
			is_pressed = false
			released.emit()
		)
