extends BaseStage

func on_dialogue_end() -> void:
	super.on_dialogue_end()
	if current_count == 1:
		current_npc.scale.x = -1
