extends Camera2D


func _ready() -> void:
	GameEvents.stage_entered.connect(on_stage_entered)

func on_stage_entered() -> void:
	var current_npc = get_tree().get_first_node_in_group("npc")
	global_position = current_npc.global_position
