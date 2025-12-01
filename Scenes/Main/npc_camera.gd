extends Camera2D


func _ready() -> void:
	GameEvents.stage_entered.connect(on_stage_entered)

func on_stage_entered() -> void:
	global_position = DialogHandler.current_stage.current_npc.global_position
