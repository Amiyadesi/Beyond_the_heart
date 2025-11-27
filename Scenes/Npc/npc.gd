extends CharacterBody2D
class_name Npc

signal npc_in_screen
signal npc_emotion_changed(current_emotion:Emotion)

const Balloon = preload("res://dialogue/balloon.tscn")
const DissolveShader = preload("uid://chwuwneagkr2n")

## 情绪
enum Emotion{
	CALM, ## 平静
	DEPRESSED, ## 抑郁
	MANIA, ## 躁狂
	HOPE, ## 希望
}

@export var npc_id: String
@export var dialogue_resource: DialogueResource
@export var dialogue_start: String = "start"
@export var sprite_frames: SpriteFrames
@export var custom_scale: Vector2
@export var current_emotion:Emotion
@export var max_talk: int
@export var is_once: bool


@onready var body: Node2D = $Body
@onready var sprite_2d: Sprite2D = $Body/Sprite2D

var current_count: int = 0



func _ready() -> void:
	sprite_2d.material = DissolveShader.duplicate()
	DialogHandler.dialogue_end.connect(on_dialogue_end)

func action() -> void :
	var balloon: Node = Balloon.instantiate()
	DialogHandler.current_npc = self
	if get_tree().current_scene != null:
		get_tree().current_scene.add_child(balloon)
		balloon.start(dialogue_resource, dialogue_start)


func _process(delta: float) -> void :
	set_heading()
	velocity += get_gravity() * delta
	if is_on_floor():
		velocity = Vector2.ZERO

func set_heading() -> void :
	if Global.player != null:
		var direction : = (Global.player.global_position - global_position).normalized()
		if direction.x > 0:
			body.scale.x = custom_scale.x
		elif direction.x < 0:
			body.scale.x = - custom_scale.x

func change_emotion(emo: Emotion) -> void:
	current_emotion = emo
	npc_emotion_changed.emit(emo)

func on_dialogue_end(cur_id: String) -> void:
	if cur_id == npc_id && is_once:
		exit()
	current_count += 1
	if current_count == max_talk:
		exit()

func _exit_tree() -> void:
	remove_from_group("npc")

func exit() -> void:
	var tween = create_tween()
	tween.tween_property(sprite_2d.material, "shader_parameter/progress", 1.4,0.3).from(-1.3)\
	.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(queue_free)
