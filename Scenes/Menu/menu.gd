extends Control


@export var main_scene:String
@export var transition_packed:PackedScene

@onready var start_button: Button = %StartButton
@onready var continue_button: Button = %ContinueButton
@onready var setting_button: Button = %SettingButton
@onready var quit_button: Button = %QuitButton
@onready var thanks_button: Button = %ThanksButton
@onready var setting_conpoment: Setting = $SettingConpoment



func _ready() -> void:
	setting_button.pressed.connect(on_setting_pressed)
	start_button.pressed.connect(on_start_pressed)
	continue_button.pressed.connect(on_continue_pressed)
	quit_button.pressed.connect(on_quit_pressed)
	thanks_button.pressed.connect(on_thanks_pressed)


func on_start_pressed() -> void:
	var transition :Transition= transition_packed.instantiate()
	transition.is_show_prograss = true
	transition.next_scene_path = main_scene
	add_child(transition)

func on_setting_pressed() -> void:
	if setting_conpoment.visible:
		setting_conpoment.is_in_game = false
		setting_conpoment.exit()
	else:
		setting_conpoment.is_in_game = false
		setting_conpoment.enter()

func on_continue_pressed() -> void:
	var transition :Transition= transition_packed.instantiate()
	transition.is_show_prograss = true
	transition.next_scene_path = main_scene
	add_child(transition)
	SaveManager.load_game()
	
func on_quit_pressed() -> void:
	get_tree().quit()
	
func on_thanks_pressed() -> void:
	GuiTransitions.go_to("Thanks")
