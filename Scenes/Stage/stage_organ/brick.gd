extends RigidBody2D
class_name Brick

@onready var area_2d: Area2D = $Area2D

func _ready() -> void:
	area_2d.body_entered.connect(on_body_entered)


func on_body_entered(body: Player) -> void:
	body.die()
