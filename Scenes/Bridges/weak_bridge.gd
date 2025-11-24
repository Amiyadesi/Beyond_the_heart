extends BaseBridge

func _ready() -> void:
	var timer = Timer.new()
	timer.wait_time = 2
	timer.autostart = true
	timer.one_shot = true
	add_child(timer)
	timer.timeout.connect(on_time_out)
	$Sprite2D.material = DissolveShader.duplicate()
	var shape = RectangleShape2D.new()
	shape.size = BRIDGE_SIZE
	collision_shape_2d.shape = shape
	collision_shape_2d.position = BRIDGE_SIZE/2


func on_time_out() -> void:
	exit()
