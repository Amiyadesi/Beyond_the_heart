extends Character
class_name Player

enum State {
	MOVE,
	JUMP,
	FALL,
	DASH,
}

@export var bridge_bag:Array[PackedScene]
@export var state_machine:StateMachine
@export var build_time_scale:float
@export var push_strength:float = 20

@onready var sprite_2d: Sprite2D = $Body/Sprite2D
@onready var input_handler: InputHandler = %InputHandler
@onready var interact_area: Area2D = $Body/InterActArea


var last_input_position:Vector2
var in_build:bool:
	set(v):
		in_build = v
		if v:
			GameEvents.player_in_build.emit()
		else:
			GameEvents.player_out_build.emit()

var can_interact:bool
var can_pre_build: bool = true
var current_npc:Npc

func _ready() -> void:
	Global.player = self
	platform_on_leave = CharacterBody2D.PLATFORM_ON_LEAVE_DO_NOTHING
	input_handler.interact_pressed.connect(on_interact_pressed)
	input_handler.pre_build_pressed.connect(on_pre_build_pressed)
	
	
	
	DialogHandler.dialog_start.connect(set_paused.bind(true).unbind(1))
	DialogHandler.dialog_end.connect(set_paused.bind(false).unbind(1))
	DialogHandler.dialog_start.connect(func(): can_pre_build = false)
	DialogHandler.dialog_end.connect(func(): can_pre_build = true)
	GameEvents.stage_enter.connect(func(): can_pre_build)
	
	interact_area.body_entered.connect(func(_body): 
		can_interact = true
		current_npc = _body
		)
	interact_area.body_exited.connect(func(_body): 
		can_interact = false
		current_npc = null
		)
	
	current_energy = max_energy

	
	state_machine.add_state("move", PlayerStateMove.new())
	state_machine.add_state("jump", PlayerStateJump.new())
	state_machine.add_state("fall", PlayerStateFall.new())
	state_machine.add_state("dash", PlayerStateDash.new())

	state_machine.start("move")
	
	await get_parent().ready
	energy_change.emit(current_energy/max_energy)



func _process(delta: float) -> void:
	super._process(delta)
	if Engine.get_process_frames() % 2 == 0:
		create_canying()
	if is_on_floor():
		can_dash = true

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	
	#push_blocks()

func push_blocks():
	var collision:KinematicCollision2D = get_last_slide_collision()
	if collision:
		
		var collider_node = collision.get_collider()
		
		if collider_node.is_in_group("pushable"):
			collider_node.apply_central_force(heading* push_strength * (velocity.length()/speed))
			


func set_attack(bo: bool):
	input_handler.set_ability("attack",bo)

func set_dash(bo: bool):
	can_dash = bo
	input_handler.set_ability("dash",bo)

func set_move(bo: bool):
	input_handler.set_ability("move",bo)

func set_jump(bo: bool):
	input_handler.set_ability("jump",bo)

func set_recover(bo: bool):
	input_handler.set_ability("recover",bo)

func on_interact_pressed() -> void:
	if can_interact:
		current_npc.action()

func on_pre_build_pressed() -> void:
	if can_pre_build:
		if in_build:
			Engine.time_scale = 1
			set_paused(false)
			in_build = false
		else:
			Engine.time_scale = build_time_scale
			set_paused(true)
			in_build = true
		


func set_paused(bo: bool):
	super.set_paused(bo)
	can_interact = false
	$AnimationPlayer.process_mode = Node.PROCESS_MODE_DISABLED if bo else Node.PROCESS_MODE_INHERIT

func create_canying() -> void:
	if is_dash:
		var c = Canying.instantiate()
		c.global_position = global_position - Vector2(0, 60)
		var properties := [
			"texture",
			"hframes",
			"vframes",
			"frame",
			"scale",
		]
		
		for i in properties:
			c.set(i, sprite_2d.get(i))
		if heading == Vector2.LEFT:
			c.scale.x *= -1  
		
		get_parent().add_child(c)

func on_save_game(save_data:SavedData) -> void:
	save_data.position = global_position
	save_data.current_energy = current_energy

func die() -> void:
	if in_build:
		on_pre_build_pressed()
	can_pre_build = false
	GameEvents.player_died.emit()
	
	
	
