extends BaseStage

func on_dialogue_end() -> void:
	super.on_dialogue_end()
	if current_count == 1:
		current_npc.scale.x = -1
	if current_count == 3:
		Global.tip_book.enter()

func delete_dialogue_area(count: int) -> void:
	super.delete_dialogue_area(count)
	if name == "Stage1":
		current_npc.scale.x = -1
