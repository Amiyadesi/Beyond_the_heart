extends Control

@export var title:AudioStream
@export var baby_cry:AudioStream
@export var baby_laugh:AudioStream

@export var main_scene:String
@export var transition_packed:PackedScene

@onready var start_button: Button = %StartButton
@onready var continue_button: Button = %ContinueButton
@onready var setting_button: Button = %SettingButton
@onready var quit_button: Button = %QuitButton
@onready var thanks_button: Button = %ThanksButton
@onready var setting_conpoment: Setting = $SettingConpoment
@onready var mode_button: Button = %ModeButton
@onready var baby_stream: AudioStreamPlayer = $BabyStream
@onready var bg_texture: TextureRect = $"../BgTexture"



func _ready() -> void:
	var tween = create_tween()
	tween.tween_property(bg_texture,"modulate:a",1.0,.5).from(0).set_ease(Tween.EASE_OUT)
	MusicPlayer.play_bgm(title)
	mode_button.pressed.connect(on_mode_pressed)
	setting_button.pressed.connect(on_setting_pressed)
	start_button.pressed.connect(on_start_pressed)
	continue_button.pressed.connect(on_continue_pressed)
	quit_button.pressed.connect(on_quit_pressed)
	thanks_button.pressed.connect(on_thanks_pressed)
	if Global.current_setting.get("MODE", 1) == 1:
		mode_button.text_label.text = "地狱模式"
	else:
		mode_button.text_label.text = "宝宝模式"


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

func on_mode_pressed() -> void:
	if Global.current_setting["MODE"] == 1:
		mode_button.text_label.text = "宝宝模式"
		baby_stream.stream = baby_laugh
		baby_stream.play()
		Global.current_setting["MODE"] = 0
	else:
		mode_button.text_label.text = "地狱模式"
		baby_stream.stream = baby_cry
		baby_stream.play()
		Global.current_setting["MODE"] = 1
	SaveManager.save_set()

func on_quit_pressed() -> void:
	get_tree().quit()
	
func on_thanks_pressed() -> void:
	GuiTransitions.go_to("Thanks")
