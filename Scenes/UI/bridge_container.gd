extends HBoxContainer
class_name CardContainer

const CardCooldownShader := preload("uid://dr6rghucd20i3")
const CardSpecialBalatro := preload("uid://b564eq6e6t4uy")

@onready var bridge_image: TextureRect = $CardImage
@onready var cooldown_visual: ColorRect = $CardImage/CooldownVisual
@onready var color_special_visual: ColorRect = $CardImage/ColorSpecialVisual

var cooldown_time := 0.0
var cur_cooldown_duration := 0.0
var timer:Timer
var tween:Tween
var current_bridge: BaseBridge
var origin_position

func _ready() -> void:
	timer = Timer.new()
	timer.wait_time = 0.1
	timer.timeout.connect(on_time_out)
	add_child(timer)
	var visual_shader = CardCooldownShader.duplicate()
	cooldown_visual.material = visual_shader
	origin_position = position

func set_bridge(bridge:BaseBridge) -> void:
	current_bridge = bridge
	bridge_image.texture = bridge.get_texture()
	change_visual_by_type(bridge)


	
	

func shake() -> void:
	if tween != null && tween.is_running():
		tween.kill()
	tween = create_tween()
	tween.set_parallel()
	var randf_offset = Mathf.create_randf_offset(20)
	tween.tween_property(bridge_image,"position",origin_position +\
	 Vector2(0,3).rotated(randf_offset), 0.1)
	tween.tween_property(bridge_image,"scale", Vector2(1.2,1.2),0.1)
	tween.tween_property(bridge_image,"rotation", randf_offset,0.1)
	tween.chain()
	
	tween.tween_property(bridge_image,"position",origin_position, 0.1)
	tween.tween_property(bridge_image,"scale", Vector2.ONE,0.1)
	tween.tween_property(bridge_image,"rotation", 0,0.1)

func change_visual_by_type(bridge:BaseBridge) -> void:
	#if bridge.bridge_type == BaseBridge.CardType.SPECIAL:
		#var visual_shader = CardSpecialBalatro.duplicate()
		#visual_shader.set_shader_parameter("offset", Mathf.create_randf_vector2_offset(10))
		#cooldown_visual.color = Color.GOLD
		#cooldown_visual.material.set_shader_parameter("burnColor", Color.GOLD)
		#color_special_visual.material = visual_shader
		#color_special_visual.color.a = 1
		#return
	#elif bridge.bridge_type == BaseBridge.CardType.NORMAL:
		#var ranged_bridge = bridge as RangedCardResource
		#if !ranged_bridge.special_effects.is_empty():
			#pass
	
	cooldown_visual.color = Color.WHITE
	cooldown_visual.material.set_shader_parameter("burnColor", Color.WHITE)
	color_special_visual.color.a = 0

func set_cooldown(duration: float) -> void:
	cur_cooldown_duration = duration
	timer.start()
	var visual_shader = cooldown_visual.material
	visual_shader.set_shader_parameter("progress", remap(cur_cooldown_duration, 0, cooldown_time, 1.2, -1))  
	

func on_time_out() -> void:
	if cur_cooldown_duration > 0:
		cur_cooldown_duration -= 0.1
		var visual_shader = cooldown_visual.material
		visual_shader.set_shader_parameter("progress", remap(cur_cooldown_duration, 0, cooldown_time, 1.2, -1))  
	else:
		timer.stop()

func reset() -> void:
	bridge_image.texture = null
