@tool
extends Area2D

const TEXTURE_BY_TYPE = {
	"right" = Color.YELLOW,
	"worse" = Color.CRIMSON
}

const TEXTURE := [preload("res://assets/organ/siwei1.png"),
preload("res://assets/organ/siwei2.png"),
preload("res://assets/organ/siwei3.png"),
preload("res://assets/organ/siwei4.png"),
]

enum TYPE{
	RIGHT,
	WORSE,
}

@export_multiline var text:String
@export var type: TYPE
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var label: Label = $Label

func _ready() -> void:
	if not Engine.is_editor_hint():
		var randtexture = randi_range(0,3)
		sprite_2d.texture = TEXTURE[randtexture]
		var tween = create_tween()
		tween.set_loops()
		tween.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(self,"global_position",global_position+Vector2(0,10),.5)
		tween.tween_property(self,"global_position",global_position+Vector2(0,-10),.5)
		label.text = text
		label.modulate.a = 0 
		if type == TYPE.WORSE:
			sprite_2d.modulate = TEXTURE_BY_TYPE.get("worse")
		else:
			sprite_2d.modulate = TEXTURE_BY_TYPE.get("right")


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		label.text = text


func on_body_entered(body: Character) -> void:
	if type == TYPE.WORSE:
		body.die()
	queue_free()


func _on_mouse_entered() -> void:
	var tween = create_tween()
	tween.set_parallel()
	tween.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(label,"position",position.y-20,.5)
	tween.tween_property(label,"modulate",.8,.5)


func _on_mouse_exited() -> void:
	var tween = create_tween()
	tween.set_parallel()
	tween.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(label,"position",position.y+20,.5)
	tween.tween_property(label,"modulate",0,.5)
