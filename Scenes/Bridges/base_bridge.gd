extends AnimatableBody2D
class_name BaseBridge

@export var texture:Texture2D

func _ready() -> void:
	var timer:Timer = Timer.new()
	timer.wait_time = 10
	timer.autostart = true
	timer.one_shot = true
	timer.timeout.connect(exit)
	add_child(timer)

func get_texture() -> Texture2D:
	return texture

func exit() -> void:
	pass
