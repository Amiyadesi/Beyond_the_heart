extends BaseStage

@export var current_enemy:Enemy


const HalfMusic := preload("res://assets/music/Stage3 4-5.mp3")

func _ready() -> void:
	fake_bg.visible = true
	Global.player.global_position = spawn_point.global_position
	current_npc.change_emotion(start_emotion)
	DialogHandler.dialogue_end.connect(on_dialogue_end.unbind(1))
	GameEvents.stage_entered.emit()
	SaveManager.save_game()
	Global.player.is_dead = false
	if MusicPlayer.bgm_player.stream != HalfMusic:
		MusicPlayer.play_bgm(stage_bgm)
	$CheckPoints/CheckPoint3.body_entered.connect(on_chackpoint_entered.unbind(1))
	$CheckPoints/CheckPoint4.body_entered.connect(func(body): 
		current_enemy.set_ai_mode(1)
		current_enemy.die()
		if Global.current_setting.get("MODE",1)==1:
			body.max_energy = 2
		else:
			body.max_energy = 3
		Global.player.current_energy = Global.player.max_energy
		Global.unlock_index = [1,2]
		MusicPlayer.play_bgm(HalfMusic)
	)

func on_dialogue_end() -> void:
	super.on_dialogue_end()
	if current_count == 1:
		current_enemy.start()
		


func delete_dialogue_area(count: int) -> void:
	super.delete_dialogue_area(count)
	current_enemy.start()

func on_chackpoint_entered() -> void:
	Global.unlock_index = [1,2]
	if Global.current_setting.get("MODE",1)==1:
		Global.player.max_energy = 2
	else:
		Global.player.max_energy = 3
	Global.player.current_energy = Global.player.max_energy
	MusicPlayer.play_bgm(HalfMusic)

#func _on_check_point_body_entered(_body: Node2D) -> void:
	#current_enemy.set_ai_mode(0)
