extends Node2D
class_name BaseStage

@onready var spawn_point: Node2D = $SpawnPoint

func _ready() -> void:
	Global.player.global_position = spawn_point.global_position
