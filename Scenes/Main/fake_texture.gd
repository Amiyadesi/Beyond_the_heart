extends TextureRect

func _ready() -> void:
	var tween = create_tween()
	tween.set_loops()
	tween.set_ignore_time_scale()
	tween.tween_property(self,"modulate:a",randf_range(0.2,0.4),0.5).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self,"modulate:a",randf_range(0.8,1),0.5).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
