extends BaseStage

@export var current_enemy:Enemy

var is_first_entered:bool = true

const HalfMusic := preload("res://assets/music/Stage3 4-5.mp3")

func _ready() -> void:
	super._ready()
	$CheckPoints/CheckPoint3.body_entered.connect(on_chackpoint_entered.unbind(1))
	$CheckPoints/CheckPoint4.body_entered.connect(func(_body): 
		current_enemy.set_ai_mode(1)
		current_enemy.die()
		Global.player.current_energy += 1
		Global.unlock_index = [1,2]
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
	Global.player.max_energy = 2
	Global.player.current_energy = Global.player.max_energy
	if is_first_entered:
		is_first_entered = false
		MusicPlayer.play_bgm(HalfMusic)

#func _on_check_point_body_entered(_body: Node2D) -> void:
	#current_enemy.set_ai_mode(0)
