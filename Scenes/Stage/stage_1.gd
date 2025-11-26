extends Node2D
class_name BaseStage

@onready var spawn_point: Node2D = $SpawnPoint

func _ready() -> void:
	Global.player.global_position = spawn_point.global_position
	SaveManager.save_game()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("4"):
		SaveManager.save_game()
