extends BaseBridge
class_name BounceBridge

@onready var bounce_conpment: Area2D = $BounceConpment

func _ready() -> void:
	super._ready()
	bounce_conpment.body_entered.connect(on_bounce_entered)


func on_bounce_entered(body:Player) -> void:
	body.change_dash(Vector2.UP.rotated(rotation)) 
	body.set_dash(true)
	body.set_jump(true)
