extends ColorRect

func _ready() -> void:
	visible = true
	GameEvents.stage_entered.connect(queue_free)
