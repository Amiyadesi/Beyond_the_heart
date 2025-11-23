extends BaseBridge
class_name BounceBridge

var count:int = 0

const DissolveShader = preload("res://tres/card_dissolve.tres")


func _ready() -> void:
	super._ready()
	$Sprite2D.material = DissolveShader.duplicate()
	$Area2D.body_entered.connect(_on_area_2d_body_entered)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if abs(body.velocity.y) > 1:
		body.velocity.y *= -1
		body.set_dash(true)
		count += 1
	if count >= 2:
		exit()


func exit() -> void:
	var tween = create_tween()
	tween.tween_property($Sprite2D.material,"shader_parameter/progress", 1.9,0.3).from(-1.3)\
	.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(queue_free)
