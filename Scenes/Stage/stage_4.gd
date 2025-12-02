extends BaseStage

@export var before_boss_dialogue_count:int

func on_dialogue_end() -> void:
	super.on_dialogue_end()
	Global.camera.top_level = false
	Global.camera.offset = Vector2.ZERO
	if current_count == before_boss_dialogue_count:
		current_npc.red_temp()
		Global.player.is_dead = false

func delete_dialogue_area(count: int) -> void:
	super.delete_dialogue_area(count)
	current_npc.change_animate("cower_change_idle")
	current_npc.red_temp()
	await get_tree().create_timer(.6).timeout
	Global.camera.top_level = false
	Global.camera.offset = Vector2.ZERO
	


func _on_check_point_2_body_entered(body: Player) -> void:
	body.max_energy += 1
	current_npc.change_emotion(Npc.Emotion.MANIA)
	body.current_energy += 1
	current_npc.start_index = 3
		


func _on_check_point_4_body_entered(body: Player) -> void:
	body.max_energy -= 1
	body.current_energy = body.max_energy
	current_npc.change_emotion(Npc.Emotion.DEPRESSED)
	current_npc.start_index = 12


func _on_check_point_3_body_entered(body: Node2D) -> void:
	current_npc.start_index = 6
