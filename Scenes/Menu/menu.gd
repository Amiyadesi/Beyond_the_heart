extends Control

@export var title:AudioStream


@export var main_scene:String
@export var transition_packed:PackedScene

@onready var start_button: Button = %StartButton
@onready var continue_button: Button = %ContinueButton
@onready var setting_button: Button = %SettingButton
@onready var quit_button: Button = %QuitButton
@onready var thanks_button: Button = %ThanksButton
@onready var setting_conpoment: Setting = $SettingConpoment
@onready var mode_button: Button = %ModeButton
@onready var bg_texture: TextureRect = $"../BgTexture"
@onready var challenge_button: Button = %ChallengeButton




func _ready() -> void:
	var tween = create_tween()
	tween.tween_property(bg_texture,"modulate:a",1.0,.5).from(0).set_ease(Tween.EASE_OUT)
	MusicPlayer.play_bgm(title)
	if DialogHandler.star >= 3:
		challenge_button.disabled = false
	challenge_button.pressed.connect(on_challenge_pressed)
	mode_button.pressed.connect(on_mode_pressed)
	setting_button.pressed.connect(on_setting_pressed)
	start_button.pressed.connect(on_start_pressed)
	continue_button.pressed.connect(on_continue_pressed)
	quit_button.pressed.connect(on_quit_pressed)
	thanks_button.pressed.connect(on_thanks_pressed)


func on_start_pressed() -> void:
	var transition :Transition= transition_packed.instantiate()
	transition.is_show_prograss = true
	transition.next_scene_path = main_scene
	Global.current_stage_name = ""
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

func on_mode_pressed() -> void:
	GuiTransitions.go_to("Difficult")

func on_quit_pressed() -> void:
	get_tree().quit()
	
func on_thanks_pressed() -> void:
	GuiTransitions.go_to("Thanks")

func on_challenge_pressed() -> void:
	Global.current_stage_name = "stage5"
	var transition :Transition= transition_packed.instantiate()
	transition.is_show_prograss = true
	transition.next_scene_path = main_scene
	add_child(transition)
