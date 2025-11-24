extends BaseBridge
class_name BounceBridge

var count:int = 0:
	set(v):
		count = v
		if v >= 2:
			exit()









func exit() -> void:
	var tween = create_tween()
	tween.tween_property($Sprite2D.material,"shader_parameter/progress", 1.9,0.3).from(-1.3)\
	.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(queue_free)
