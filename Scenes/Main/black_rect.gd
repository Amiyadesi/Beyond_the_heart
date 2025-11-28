extends ColorRect

func _ready() -> void:
	visible = true
	GameEvents.stage_entered.connect(func(): visible=false)
	GameEvents.stage_changed.connect(func(): visible=true)
