extends Node2D

const BRICK := preload("res://Scenes/Stage/stage_organ/brick.tscn")

@export var generate_max_count: int

var generate_count: int = 0

func _on_button_pressed() -> void:
	if generate_count < generate_max_count:
		generate_count += 1
		var brick :Node2D= BRICK.instantiate()
		call_deferred("add_child", brick)
