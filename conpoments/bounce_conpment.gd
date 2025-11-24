extends Area2D

func _ready() -> void:
	body_entered.connect(on_body_entered)


func on_body_entered(body: Node2D) -> void:
	owner.velocity.y = -owner.dash_speed
	if owner is Player:
		if owner.state_machine.current_state_name == "dash":
			owner.state_machine.change_state("fall")
		owner.set_dash(true)
	body.count +=1
