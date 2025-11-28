extends State
class_name PlayerStateDash

# 重构后的玩家冲刺状态 - 简化逻辑，使用Timer节点

const MAX_CHARGE_TIME: float = 0.1  # 最大蓄力时间
const DASH_DURATION: float = 0.1    # 冲刺持续时间
const EASE_FACTOR: float = 2.0      # 缓动因子

var charge_timer: Timer
var dash_timer: Timer
var dash_direction: Vector2 = Vector2.ZERO
var is_charging: bool = true
var is_dashing: bool = false
var input_handler: InputHandler
var current_data:Dictionary

func enter(_data: Dictionary = {}) -> void:
	# 消耗能量
	#character.current_energy -= character.dash_cost
	character.velocity = Vector2.ZERO
	if _data.is_empty():
		character.low_gravity = true
	else:
		character.no_gravity = true
	character.can_dash = false
	# 创建计时器
	_setup_timers()
	
	# 获取输入处理器
	input_handler = character.get_node("InputHandler") as InputHandler
	if input_handler:
		if _data.is_empty():
			input_handler.movement_input.connect(_on_movement_input)
		input_handler.dash_released.connect(_on_dash_released)
	
	# 开始蓄力阶段
	is_charging = true
	is_dashing = false
	dash_direction = Vector2.ZERO if _data.is_empty() else _data.get("dash_direction", character.heading)
	if _data.is_empty():
		charge_timer.start()
		animation.play("dash_charge")
	else:
		_execute_dash()
	current_data = _data

func exit() -> void:
	# 清理状态
	if character.low_gravity:
		character.low_gravity = false
	elif character.no_gravity:
		character.no_gravity = false
	character.is_dash = false
	
	
	# 清理计时器
	if charge_timer:
		charge_timer.queue_free()
	if dash_timer:
		dash_timer.queue_free()
	
	# 断开信号
	if input_handler:
		if input_handler.movement_input.is_connected(_on_movement_input):
			input_handler.movement_input.disconnect(_on_movement_input)
		if input_handler.dash_released.is_connected(_on_dash_released):
			input_handler.dash_released.disconnect(_on_dash_released)

func update(_delta: float) -> void:
	# 状态更新逻辑
	pass

func physics_update(_delta: float) -> void:
	# 物理更新由冲刺逻辑处理
	pass

# 设置计时器
func _setup_timers() -> void:
	# 蓄力计时器
	charge_timer = Timer.new()
	charge_timer.wait_time = MAX_CHARGE_TIME
	charge_timer.one_shot = true
	charge_timer.timeout.connect(_on_charge_timeout)
	add_child(charge_timer)
	
	# 冲刺计时器
	dash_timer = Timer.new()
	dash_timer.wait_time = DASH_DURATION
	dash_timer.one_shot = true
	dash_timer.timeout.connect(_on_dash_timeout)
	add_child(dash_timer)

# 处理移动输入（蓄力方向）
func _on_movement_input(direction: Vector2) -> void:
	if is_charging:
		dash_direction += direction * get_process_delta_time()

# 处理冲刺释放
func _on_dash_released() -> void:
	if is_charging:
		_execute_dash()

# 蓄力超时
func _on_charge_timeout() -> void:
	if is_charging:
		_execute_dash()

# 执行冲刺
func _execute_dash() -> void:
	if not is_charging:
		return
	
	is_charging = false
	is_dashing = true
	if current_data.get("not_emit",true):
		GameEvents.player_dash.emit()

	var dash_speed = character.dash_speed
	
	# 确定冲刺方向
	if dash_direction.length() > 0.1:
		dash_direction = dash_direction.normalized()
	else:
		dash_direction = character.heading
	
	# 应用冲刺速度
	character.velocity = dash_direction * dash_speed
	character.is_dash = true
	
	# 开始冲刺计时器
	dash_timer.start()
	
	if dash_direction.y < 0:
		animation.play("dash_up")
	elif dash_direction.y > 0:
		animation.play("dash_down")
	else:
		animation.play("dash_front")

# 冲刺结束
func _on_dash_timeout() -> void:
	if character.velocity.y != 0:
		if character.velocity.y < 0:
			character.velocity.y *= 0.6
		change_state("fall")
		return
	change_state("move")

# 检查转换条件
func can_transition_to(target_state: String) -> bool:
	# 冲刺过程中不允许其他转换
	return true

# 获取状态数据
func get_state_data() -> Dictionary:
	return {
		"is_charging": is_charging,
		"is_dashing": is_dashing,
		"dash_direction": dash_direction,
		"charge_time_left": charge_timer.time_left if charge_timer else 0.0,
		"dash_time_left": dash_timer.time_left if dash_timer else 0.0
	}

## 调试信息
#func get_debug_info() -> String:
	#var phase = "charging" if is_charging else ("dashing" if is_dashing else "ending")
	#return "Dash State - Phase: %s, Direction: %s, Velocity: %s" % [
		#phase,
		#dash_direction,
		#character.velocity
	#]
