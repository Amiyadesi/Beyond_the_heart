extends StaticBody2D

@onready var area_2d: Area2D = $Area2D

func _ready() -> void:
	if Global.current_setting.get("MODE", 2) > 0:
		area_2d.body_entered.connect(func(body:Player): body.die())
