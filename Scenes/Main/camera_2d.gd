extends Camera2D

@export var target:Node2D

func _process(delta: float) -> void:
	if !top_level:
		global_position = global_position.lerp(target.global_position, 8*delta)
