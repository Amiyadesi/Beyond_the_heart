extends StaticBody2D
class_name BaseBridge

const BRIDGE_SIZE := Vector2(60,10)

const DissolveShader = preload("res://tres/card_dissolve.tres")
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@export var texture:Texture2D


func _ready() -> void:
	var timer:Timer = Timer.new()
	timer.wait_time = 10
	timer.autostart = true
	timer.one_shot = true
	timer.timeout.connect(exit)
	add_child(timer)
	$Sprite2D.material = DissolveShader.duplicate()
	var shape = RectangleShape2D.new()
	shape.size = BRIDGE_SIZE
	collision_shape_2d.shape = shape
	collision_shape_2d.position = BRIDGE_SIZE/2

func get_texture() -> Texture2D:
	return texture

func exit() -> void:
	var tween = create_tween()
	tween.tween_property($Sprite2D.material,"shader_parameter/progress", 1.9,0.3).from(-1.3)\
	.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(queue_free)
