extends Control

@export var transition_packed:PackedScene
@export var main_scene:String

@onready var start: Button = $Start
@onready var challenge: Button = $Challenge
@onready var return_button: Button = $Return


func _ready() -> void:
	start.pressed.connect(on_start_pressed)
	challenge.pressed.connect(on_challenge_pressed)
	return_button.pressed.connect(GuiTransitions.go_to.bind("Menu"))

func on_start_pressed() -> void:
	var transition :Transition= transition_packed.instantiate()
	transition.is_show_prograss = true
	transition.next_scene_path = main_scene
	Global.current_stage_name = ""
	add_child(transition)


func on_challenge_pressed() -> void:
	Global.current_stage_name = "stage5"
	var transition :Transition= transition_packed.instantiate()
	transition.is_show_prograss = true
	transition.next_scene_path = main_scene
	add_child(transition)
