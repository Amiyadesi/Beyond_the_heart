extends Camera2D


func _ready() -> void:
	global_position = get_tree().get_first_node_in_group("npc").global_position
