extends BaseStage

@export var before_boss_dialogue_count:int

func on_dialogue_end() -> void:
	super.on_dialogue_end()
	Global.camera.top_level = false
	Global.camera.offset = Vector2.ZERO
	Global.camera.global_position = Global.player.global_position
	if current_count == before_boss_dialogue_count:
		current_npc.red_temp()
		SaveManager.save_game()
		Global.player.is_dead = false
