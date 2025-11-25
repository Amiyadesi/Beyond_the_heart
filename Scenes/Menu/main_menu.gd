extends Control

@export var main_scene:String
@export var transition_packed:PackedScene

@onready var start_button: Button = %StartButton
@onready var continue_button: Button = %ContinueButton
@onready var quit_button: Button = %QuitButton
@onready var thanks_button: Button = %ThanksButton


func _ready() -> void:
	start_button.pressed.connect(on_start_pressed)
	continue_button.pressed.connect(on_continue_pressed)
	quit_button.pressed.connect(on_quit_pressed)
	thanks_button.pressed.connect(on_thanks_pressed)


func on_start_pressed() -> void:
	var transition :Transition= transition_packed.instantiate()
	transition.is_show_prograss = true
	transition.next_scene_path = main_scene
	add_child(transition)
	
func on_continue_pressed() -> void:
	pass
	
func on_quit_pressed() -> void:
	get_tree().quit()
	
func on_thanks_pressed() -> void:
	GuiTransitions.go_to("Thanks")
