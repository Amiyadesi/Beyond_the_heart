extends Node2D

const Transiton := preload("res://Scenes/UI/TransitionScene.tscn")

const STAGE_PATH := "res://Scenes/Stage/"
const STAGE_NAME := "stage"

signal stage_end


var _stage_array: = []

var _stage_cache: = {}

var current_stage: Node2D = null
var current_stage_name: String = ""

var _is_transitioning: = false

func _ready() -> void :
	await get_parent().ready
	stage_end.connect(relode_current_stage)
	_preload_stages()
	if Global.current_stage_name != "":
		change_stage(Global.current_stage_name)
	else:
		change_stage("stage1")
	stage_end.connect(next_stage.bind())


func _preload_stages() -> void :
	var dir = DirAccess.open(STAGE_PATH)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tscn"):
				var stage_name = file_name.get_basename()
				var stage_path = STAGE_PATH + file_name
				_stage_array.append(stage_path)
				_stage_cache[stage_name] = _stage_array[-1]
			file_name = dir.get_next()
		dir.list_dir_end()



func change_stage(stage_name: String) -> void :
	if _is_transitioning:
		return

	_is_transitioning = true
	#MusicPlayer.play_sfx("ChangeScene")

<<<<<<< HEAD
	
	var old_stage_name = Global.current_stage_name
=======
	if current_stage:
		current_stage.queue_free()


>>>>>>> b45af4bce3505efbc4114dc8fec3150f39ea547d
	var stage_path = _stage_cache.get(stage_name)
	if not stage_path:
		push_error("Stage not found: " + stage_name)
		_is_transitioning = false
		return
	current_stage_name = stage_name
	var transition :Transition= Transiton.instantiate()
	transition.next_scene_path = stage_path
	transition.is_stage_transition = true
	transition.transition_end.connect(func(stage): current_stage = stage.instantiate())
	Global.main.transition_parent.add_child(transition)
	await transition.transition_end
	
<<<<<<< HEAD
	DialogHandler.current_stage = new_stage
	add_child(new_stage)
	current_stage = new_stage
	Global.current_stage_name = stage_name
	if old_stage_name != stage_name:
		GameEvents.stage_changed.emit()
		
		
	
	

=======
	DialogHandler.current_stage = current_stage
	add_child(current_stage)
	GameEvents.stage_entered.emit()
>>>>>>> b45af4bce3505efbc4114dc8fec3150f39ea547d


	Global.current_stage_name = stage_name


	
	_is_transitioning = false

func relode_current_stage() -> void:
	change_stage(current_stage_name)
	await GameEvents.stage_entered
	SaveManager.load_stage()
	

func next_stage() -> void :
	if not Global.current_stage_name:
		change_stage(STAGE_NAME + "1")
		return

	var current_number = int(Global.current_stage_name.trim_prefix(STAGE_NAME))
	var _next_stage = STAGE_NAME + str(current_number + 1)

	if _stage_cache.has(_next_stage):
		change_stage(_next_stage)
	else:
		printerr("Stage not Found", _next_stage)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("relode"):
		relode_current_stage()
