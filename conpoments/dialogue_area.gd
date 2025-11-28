extends Area2D


func _ready() -> void:
	body_entered.connect(on_body_entered)


func on_body_entered(body: Player) -> void:
	DialogHandler.current_stage.current_npc.action()
	Global.player.is_dead = false
	queue_free()
