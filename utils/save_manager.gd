extends Node

var set_dic: Dictionary = {}

signal is_load_over

func _init() -> void :
	GameEvents.stage_enter.connect(save_game)
	GameEvents.set_end.connect(save_set)




func save_set() -> void :
	set_dic = Global.current_setting
	var file = FileAccess.open("user://saveset.data", FileAccess.WRITE)
	file.store_var(set_dic)
	file.close()

func save_game():
	#MusicPlayer.play_sfx("Save")
	var file_path = "user://savegame.tres"
	var dir = DirAccess.open("user://")
	if dir.file_exists(file_path):
		dir.remove(file_path)
		print("已删除")
	var saved_game: SaveGame = SaveGame.new()

	saved_game.current_stage = Global.current_stage

	var saved_data: Array[SavedData] = []
	get_tree().call_group("Can_Save", "on_save_game", saved_data)
	saved_game.saved_data = saved_data

	ResourceSaver.save(saved_game, "user://savegame.tres")
	print("已存档")



func load_set() -> void :
	var file = FileAccess.open("user://saveset.data", FileAccess.READ)
	if file != null:
		Global.current_setting = file.get_var()
	else:
		Global.current_setting = {
			"Master": 0.5, 
			"BGM": 0.5, 
			"SFX": 0.5, 
			"SIZE": Vector2(1280,720), 
		}




func load_game() -> void :
	var saved_game: SaveGame = load("user://savegame.tres")
	if saved_game != null:
		Global.load_time[Global.current_stage.to_int()] += 1
		Global.current_stage = saved_game.current_stage
		#Global.current_screen.transition_state(TheGame.ScreenType.IN_GAME)
		#await GameEvents.stage_changed
		get_tree().call_group("Can_Save", "on_before_load_game")

		for item in saved_game.saved_data:
			var scene = load(item.scene_path) as PackedScene
			var restored_node = scene.instantiate()
			Global.current_scene.add_child(restored_node)

			if restored_node.has_method("on_load_game"):
				restored_node.on_load_game(item)
	else:
		Global.current_screen.reload_current_stage()
