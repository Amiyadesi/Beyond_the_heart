extends BaseBridge

@export var is_special:bool

const DissloveShader := preload("res://resources/tres/card_dissolve.tres")

func _ready() -> void:
	if !is_special:
		var timer = Timer.new()
		timer.wait_time = .5
		timer.autostart = true
		timer.one_shot = true
		add_child(timer)
		timer.timeout.connect(on_time_out)
	else:
		DialogHandler.dialogue_end.connect(exit.unbind(1))
	$Sprite2D.material = DissolveShader.duplicate()
	var shape = RectangleShape2D.new()
	shape.size = BRIDGE_SIZE
	collision_shape_2d.shape = shape
	


func on_time_out() -> void:
	Global.player.current_energy += 1
	exit()

func die() -> void:
	exit()

func exit() -> void:
	var tween = create_tween()
	tween.tween_property($Sprite2D.material,"shader_parameter/progress", 1.35,.5).from(.4)
	tween.tween_callback(queue_free)
