<<<<<<< HEAD
extends BaseStage

func on_dialogue_end() -> void:
	super.on_dialogue_end()
	if current_count == 1:
		current_npc.scale.x = -1
=======
extends Node2D
class_name BaseStage

@onready var spawn_point: Node2D = $SpawnPoint

func _ready() -> void:
	Global.player.global_position = spawn_point.global_position
	SaveManager.save_game()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("4"):
		SaveManager.save_game()
>>>>>>> b45af4bce3505efbc4114dc8fec3150f39ea547d
