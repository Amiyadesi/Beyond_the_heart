extends Control

func enter() -> void:
	visible = true
	MusicPlayer.stop_all_sfx()
	get_tree().paused = true
	var tween = create_tween()
	tween.set_parallel()
	tween.set_ignore_time_scale()
	tween.tween_property(self,"modulate:a",1,0.5).from(0)\
	.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)


func exit() -> void:
	var tween = create_tween()
	tween.set_parallel()
	tween.set_ignore_time_scale()
	tween.tween_property(self,"modulate:a",0,0.5).from(1)\
	.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.chain().tween_callback(func(): 
		visible = false
		get_tree().paused = false
		)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("tip"):
		if visible == false:
			enter()
		else:
			exit()
	
