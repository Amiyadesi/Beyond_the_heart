extends Area2D

func _ready() -> void:
	body_entered.connect(queue_free.unbind(1))
