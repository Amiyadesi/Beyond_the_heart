extends Node2D
class_name BaseStage

@export var dialogue_area:Array[Area2D]
@export var dialogue_count:int

@export var current_npc:Npc
@export var stage_bgm:AudioStream
@onready var spawn_point: Node2D = $SpawnPoint
@onready var base_stage: BaseStage = $"."
@onready var fake_bg: Node2D = $FakeBg

var current_count:int

func _ready() -> void:
	fake_bg.visible = true
	Global.player.global_position = spawn_point.global_position
	current_npc.change_emotion(Npc.Emotion.CALM)
	DialogHandler.dialogue_end.connect(on_dialogue_end.unbind(1))
	GameEvents.player_died.connect(on_player_died, CONNECT_ONE_SHOT)
	GameEvents.stage_entered.emit()


func on_player_died() -> void:
	get_parent().stage_end.emit()
	


#func _process(delta: float) -> void:
	#if Global.player != null && Global.player.global_position.distance_squared_to(current_npc.global_position) < pow(1280,2):
		#if fake_bg.visible:
			#fake_bg.visible = false

func delete_dialogue_area(count: int) -> void:
	current_count = count
	for i in range(0,current_count):
		dialogue_area[i].queue_free()
	current_npc.scale.x = -1




func on_dialogue_end() -> void:
	current_count += 1
	if current_count >= dialogue_count:
		get_parent().stage_end.emit()
