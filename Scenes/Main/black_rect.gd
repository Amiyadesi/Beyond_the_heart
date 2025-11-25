extends ColorRect

func _ready() -> void:
	visible = true
	GameEvents.stage_enter.connect(queue_free)
