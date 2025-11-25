extends Control

@onready var return_button: Button = %ReturnButton

func _ready() -> void:
	return_button.pressed.connect(on_return_pressed)


func on_return_pressed() -> void:
	GuiTransitions.go_to("Menu")
