extends BaseStage
@onready var fake_brick_2: StaticBody2D = $FakeBrick2
@onready var fake_brick: StaticBody2D = $FakeBrick
@onready var spike_43: Area2D = $BossRoomSpike/Spike43
@onready var spike_44: Area2D = $BossRoomSpike/Spike44
@onready var boss_room_spike: Node2D = $BossRoomSpike
@onready var phase_2: Node2D = $phase2


func _ready() -> void:
	super._ready()
	current_npc.red_temp()
	await get_tree().create_timer(.6).timeout
	Global.camera.top_level = false
	Global.camera.target = null
	Global.camera.objects = [Global.player,current_npc]
	Global.camera.offset = Vector2.ZERO

func on_tmpe_entered() -> void:
	fake_brick.visible = true
	fake_brick_2.visible = true
	fake_brick.process_mode = Node.PROCESS_MODE_INHERIT
	fake_brick_2.process_mode = Node.PROCESS_MODE_INHERIT


func on_buff_body_entered() -> void:
	current_npc.current_hp -= 1
	if current_npc.current_hp == 4:
		spike_43.visible = true
		spike_44.visible = true
		spike_43.monitoring = true
		spike_44.monitoring = true
		for i:Node2D in boss_room_spike.get_children():
			i.move_up()
		phase_2.visible = true
		for i:Area2D in phase_2.get_children():
			i.monitoring = true
