extends Node2D
class_name Main

const BRIDGE_SIZE :int= 60

@onready var camera_2d: Camera2D = $Entities/Player/Camera2D
@onready var divider_line: DividerLine = $SubLayer/DividerLine
@onready var sub_viewport: SubViewport = $SubLayer/SubViewportContainer/SubViewport
@onready var camera_2d_2: Camera2D = $SubLayer/SubViewportContainer/SubViewport/Camera2D
@onready var subviewport_texture: TextureRect = $SubLayer/TextureRect
@onready var fack_bridge: TextureRect = $FackBridge
@onready var transition_parent: Control = %TransitionParent
@onready var kill_zone: Area2D = $KillZone
@onready var ui: UI = $UI

var current_npc:Npc
var start_build:bool
var input_index:int = -1
var is_emit:bool
var is_seven:bool
var cam_pos:Vector2
var mouse_cell_pos:Vector2
var start_positon:Vector2

func _ready() -> void:
	Global.main = self
	start_positon = Global.player.global_position
	GameEvents.player_in_build.connect(func(): 
		start_build = true
		fack_bridge.visible = true
		start_positon = Global.player.global_position
		)
	GameEvents.player_out_build.connect(func(): 
		start_build = false
		fack_bridge.visible = false
		)
	GameEvents.stage_enter.connect(func():
		current_npc = get_tree().get_first_node_in_group("npc")
		current_npc.npc_emotion_changed.connect(on_npc_emotion_changed)
	)
	kill_zone.body_entered.connect(func(body:Node2D): GameEvents.player_died.emit())
	sub_viewport.world_2d = get_viewport().world_2d


func _process(delta: float) -> void:
	if camera_2d.top_level:
		camera_2d.global_position.y = Global.player.global_position.y
	if camera_2d_2.global_position.x - Global.player.global_position.x < 640 && !is_emit && !is_seven:
		is_emit = true
		current_npc.npc_in_screen.emit()
		subviewport_texture.visible = false
	elif camera_2d_2.global_position.x - Global.player.global_position.x < 640 && !is_emit && is_seven:
		is_emit = true
		current_npc.npc_in_screen.emit()
		subviewport_texture.visible = false
	if start_build:
		mouse_cell_pos = Vector2i(get_global_mouse_position()/BRIDGE_SIZE)
		fack_bridge.global_position = mouse_cell_pos*BRIDGE_SIZE+Vector2(0,50)
		fack_bridge.texture = ui.get_select_bridge().get_texture()
		

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("1"):
		divider_seven()
	elif event.is_action_pressed("2"):
		divider_half()
	if start_build:
		if event.is_action_pressed("build"):
			if Global.player.current_energy > 0:
				Global.player.current_energy -= 1
				var bridge = ui.get_select_bridge().duplicate(DUPLICATE_SCRIPTS)
				bridge.global_position = fack_bridge.global_position
				add_child(bridge)

func divider_half() -> void:
	divider_line.change_position()
	var tween := create_tween()
	tween.tween_property(camera_2d,"offset:x", 320,0.3).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	is_seven = false

func divider_seven() -> void:
	divider_line.change_position(0.3,DividerLine.Type.SEVEN)
	var tween := create_tween()
	tween.tween_property(camera_2d,"offset:x", 197,0.3).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	is_seven = true

func _on_divider_line_hidden() -> void:
	cam_pos = camera_2d.global_position
	camera_2d.top_level = true
	camera_2d.global_position = cam_pos

func on_npc_emotion_changed(emo: Npc.Emotion) -> void:
	ui.change_with_emotion(emo)
