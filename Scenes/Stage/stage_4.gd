extends BaseStage

@export var before_boss_dialogue_count:int
@export var push_speed:float = 600

@onready var spike_43: Area2D = $BossRoomSpike/Spike43
@onready var spike_44: Area2D = $BossRoomSpike/Spike44
@onready var boss_room_spike: Node2D = $BossRoomSpike
@onready var fake_brick_2: StaticBody2D = $FakeBrick2
@onready var fake_brick: StaticBody2D = $FakeBrick
@onready var buff_5: Area2D = $Node2D/Buff5
@onready var buff_6: Area2D = $Node2D/Buff6
@onready var buff_7: Area2D = $Node2D/Buff7
@onready var buff_8: Area2D = $Node2D/Buff8

func on_dialogue_end() -> void:
	super.on_dialogue_end()
	Global.camera.top_level = false
	Global.camera.offset = Vector2.ZERO
	if current_count == before_boss_dialogue_count:
		current_npc.red_temp()
		Global.player.is_dead = false

func delete_dialogue_area(count: int) -> void:
	super.delete_dialogue_area(count)
	current_npc.change_animate("cower_change_idle")
	current_npc.red_temp()
	await get_tree().create_timer(.6).timeout
	Global.camera.top_level = false
	Global.camera.offset = Vector2.ZERO
	


func _on_check_point_2_body_entered(body: Player) -> void:
	body.max_energy = 2
	current_npc.change_emotion(Npc.Emotion.MANIA)
	body.current_energy = body.max_energy
	current_npc.start_index = 3
		


func _on_check_point_4_body_entered(body: Player) -> void:
	body.max_energy = 1
	body.current_energy = body.max_energy
	current_npc.change_emotion(Npc.Emotion.DEPRESSED)
	current_npc.start_index = 12
	Global.player.velocity = Vector2.RIGHT * push_speed
	await get_tree().create_timer(.3).timeout
	fake_brick.visible = true
	fake_brick_2.visible = true
	fake_brick.process_mode = Node.PROCESS_MODE_INHERIT
	fake_brick_2.process_mode = Node.PROCESS_MODE_INHERIT
	


func _on_check_point_3_body_entered(body: Node2D) -> void:
	current_npc.change_emotion(Npc.Emotion.MANIA)
	current_npc.start_index = 6


func _on_black_player_half_hp() -> void:
	spike_43.visible = true
	spike_44.visible = true
	spike_43.monitoring = true
	spike_44.monitoring = true
	for i:Node2D in boss_room_spike.get_children():
		var tween = create_tween()
		tween.tween_property(i,"global_position", global_position+Vector2.UP.rotated(i.rotation)*60,.3)
	


func _on_buff_body_entered(body: Node2D) -> void:
	current_npc.hurt()
