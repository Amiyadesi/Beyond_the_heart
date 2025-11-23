extends Node2D

var current_npc:Npc

const BRIDGE_SIZE :int= 80

@onready var camera_2d: Camera2D = $Player/Camera2D
@onready var divider_line: DividerLine = $CanvasLayer/DividerLine
@onready var sub_viewport: SubViewport = $CanvasLayer/SubViewportContainer/SubViewport
@onready var camera_2d_2: Camera2D = $CanvasLayer/SubViewportContainer/SubViewport/Camera2D
@onready var subviewport_texture: TextureRect = $CanvasLayer/TextureRect
@onready var fack_bridge: TextureRect = $FackBridge
@onready var ui: UI = $UI


var start_build:bool
var input_index:int = -1
var is_emit:bool
var is_seven:bool
var cam_pos:Vector2
var mouse_cell_pos:Vector2
var start_positon:Vector2

func _ready() -> void:
	start_positon = Global.player.global_position
	GameEvent.player_in_build.connect(func(): 
		start_build = true
		fack_bridge.visible = true
		start_positon = Global.player.global_position
		)
	GameEvent.player_out_build.connect(func(): 
		start_build = false
		fack_bridge.visible = false
		)
	current_npc = get_tree().get_first_node_in_group("npc")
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
		if !is_seven:
			mouse_cell_pos = Vector2(Vector2i(get_global_mouse_position()/BRIDGE_SIZE))
			fack_bridge.global_position = (BRIDGE_SIZE * mouse_cell_pos) + Global.player.global_position -\
			Vector2(int(round(Global.player.global_position.x/80)),Global.player.global_position.y/80) * 80
		else:
			mouse_cell_pos = Vector2(Vector2i((get_global_mouse_position()+ Vector2(36,0))/BRIDGE_SIZE))
			fack_bridge.global_position = (BRIDGE_SIZE * mouse_cell_pos) + Global.player.global_position -\
			Vector2(int(round(Global.player.global_position.x/80)),Global.player.global_position.y/80) * 80\
			- Vector2(41,0)
		fack_bridge.texture = ui.get_select_bridge().get_texture()
		

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("1"):
		divider_seven()
	elif event.is_action_pressed("2"):
		divider_half()
	if start_build:
		if event is InputEventMouseButton:
			if event.pressed && Global.player.current_energy > 0:
				Global.player.current_energy -= 1
				var mouse_pos = event.position
				mouse_cell_pos = Vector2i(mouse_pos / BRIDGE_SIZE)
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
