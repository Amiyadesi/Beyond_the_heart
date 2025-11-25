extends BaseBridge
class_name BounceBridge

@onready var bounce_conpment: Area2D = $BounceConpment

func _ready() -> void:
	super._ready()
	bounce_conpment.body_entered.connect(on_bounce_entered)


func on_bounce_entered(body:Player) -> void:
	body.velocity = Vector2.UP.rotated(rotation) * body.dash_speed
	body.set_dash(true)
