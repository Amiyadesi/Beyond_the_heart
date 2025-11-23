extends ColorRect
class_name DividerLine

enum Type{HALF, SEVEN}

signal position_change(change_pos:Vector2)

const HalfPosition := Vector2(630.0,0.0)
const SevenPosition := Vector2(886.0,0.0)

@onready var direct: TextureRect = $Direct

var fake_pos: Vector2:
	set(v):
		global_position = v
		position_change.emit(v+Vector2(20,0))

var npc:Npc

func _ready() -> void:
	npc = get_tree().get_first_node_in_group("npc")
	direct.pivot_offset = direct.size/2
	npc.npc_in_screen.connect(on_npc_in_screen)

func change_position(sec: float = 0.3,type:Type = Type.HALF) -> void:
		var tween = create_tween()
		if type == Type.HALF:
			tween.tween_property(self, "fake_pos", HalfPosition, sec).from(SevenPosition).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
		else:
			tween.tween_property(self, "fake_pos", SevenPosition, sec).from(HalfPosition).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)


func _process(delta: float) -> void:
	direct.rotation = Global.player.global_position.direction_to(npc.global_position).angle()
	
func on_npc_in_screen() -> void:
	set_process(false)
	var tween = create_tween()
	tween.set_parallel()
	tween.tween_property(self.material,"shader_parameter/progress",4,0.3).from(-1.1).set_ease(Tween.EASE_IN_OUT)\
	.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(direct,"modulate:a",0,0.3).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.chain()
	tween.tween_callback(hide)
	
