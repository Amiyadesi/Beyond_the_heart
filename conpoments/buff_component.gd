extends Node
class_name BuffComponent

## Buff组件 - 管理角色的所有临时效果
## 
## 支持的Buff类型：
## - 速度修改（加速/减速）
## - 能量恢复修改（加速/减速）
## - 时间控制（时停/时删）
## - 伤害修改（增伤/减伤）
## - 其他自定义效果

signal buff_added(buff_type: String, buff_data: Dictionary)
signal buff_removed(buff_type: String)
signal buff_refreshed(buff_type: String, new_duration: float)

# Buff类型枚举
enum BuffType {
	SPEED_BOOST,        # 加速
	SPEED_SLOW,         # 减速
	ENERGY_BOOST,       # 能量恢复加速
	ENERGY_SLOW,        # 能量恢复减速
	TIME_STOP,          # 时停
	TIME_ERASE,         # 时删
	DAMAGE_BOOST,       # 伤害增加
	DAMAGE_REDUCTION,   # 伤害减少
	INVINCIBLE,         # 无敌
	STUN,               # 眩晕
	SILENCE,            # 沉默（禁止使用卡牌）
	ROOT,               # 定身（禁止移动）
	EPITAPH,            # 墓志铭（预知+自动闪避）
	SUPPRESSION,        # 压制（减速+减伤）
	CUSTOM              # 自定义
}

# 角色引用
var character: Character

# 活跃的Buff列表 {buff_id: BuffData}
var active_buffs: Dictionary = {}

# Buff ID计数器
var next_buff_id: int = 0

# Buff数据结构
class BuffData:
	var id: int
	var type: BuffType
	var type_name: String
	var duration: float
	var remaining_time: float
	var stacks: int = 1
	var max_stacks: int = 1
	var is_stackable: bool = false
	var refresh_on_reapply: bool = true
	var source: Node = null
	var custom_data: Dictionary = {}
	var timer: Timer = null
	
	# 效果值
	var value: float = 0.0  # 通用数值（如速度倍数、伤害倍数等）
	var original_value: float = 0.0  # 原始值（用于恢复）
	
	func _init(buff_type: BuffType, buff_duration: float, buff_value: float = 0.0):
		type = buff_type
		duration = buff_duration
		remaining_time = buff_duration
		value = buff_value

func _ready() -> void:
	# 获取角色引用
	character = get_parent() as Character
	if not character:
		push_error("[BuffComponent] 必须作为Character的子节点")
		return
	
	print("[BuffComponent] 初始化完成: %s" % character.name)

func _process(delta: float) -> void:
	# 如果角色被暂停，暂停所有Buff的Timer
	if character and character.is_pause:
		_pause_all_timers()
		return
	else:
		_resume_all_timers()
	
	## 墓志铭自动闪避检测
	#if has_buff(BuffType.EPITAPH):
		#try_epitaph_dodge()
	
	# 更新所有Buff的剩余时间（备用，主要使用Timer）
	for buff_id in active_buffs.keys():
		var buff = active_buffs[buff_id] as BuffData
		if buff:
			buff.remaining_time -= delta

# ========== 公共API ==========

func add_buff(type: BuffType, duration: float, value: float = 0.0, source: Node = null, custom_data: Dictionary = {}) -> int:
	"""
	添加Buff
	@param type: Buff类型
	@param duration: 持续时间（秒）
	@param value: 效果值（如速度倍数1.5，伤害倍数1.2等）
	@param source: Buff来源（可选）
	@param custom_data: 自定义数据（可选）
	@return: Buff ID
	"""
	if not character:
		return -1
	
	# 检查是否已存在相同类型的Buff
	var existing_buff = _find_buff_by_type(type)
	if existing_buff:
		return _handle_existing_buff(existing_buff, duration, value)
	
	# 创建新Buff
	var buff = BuffData.new(type, duration, value)
	buff.id = next_buff_id
	buff.type_name = _get_buff_type_name(type)
	buff.source = source
	buff.custom_data = custom_data
	next_buff_id += 1
	
	# 应用Buff效果
	_apply_buff_effect(buff)
	
	# 创建计时器
	var timer = Timer.new()
	timer.wait_time = duration
	timer.one_shot = true
	timer.timeout.connect(_on_buff_timeout.bind(buff.id))
	add_child(timer)
	buff.timer = timer
	timer.start()
	
	# 添加到活跃列表
	active_buffs[buff.id] = buff
	
	# 发射信号
	buff_added.emit(buff.type_name, _buff_to_dict(buff))
	
	print("[BuffComponent] 添加Buff: %s (ID:%d, 持续%.1fs, 值:%.2f)" % [buff.type_name, buff.id, duration, value])
	
	return buff.id

func remove_buff(buff_id: int) -> bool:
	"""移除指定Buff"""
	if not active_buffs.has(buff_id):
		return false
	
	var buff = active_buffs[buff_id] as BuffData
	if not buff:
		return false
	
	# 移除效果
	_remove_buff_effect(buff)
	
	# 清理计时器
	if buff.timer and is_instance_valid(buff.timer):
		buff.timer.stop()
		buff.timer.queue_free()
	
	# 从列表移除
	active_buffs.erase(buff_id)
	
	# 发射信号
	buff_removed.emit(buff.type_name)
	
	print("[BuffComponent] 移除Buff: %s (ID:%d)" % [buff.type_name, buff_id])
	
	return true

func remove_buff_by_type(type: BuffType) -> bool:
	"""移除指定类型的所有Buff"""
	var removed = false
	var buffs_to_remove = []
	
	for buff_id in active_buffs.keys():
		var buff = active_buffs[buff_id] as BuffData
		if buff and buff.type == type:
			buffs_to_remove.append(buff_id)
	
	for buff_id in buffs_to_remove:
		if remove_buff(buff_id):
			removed = true
	
	return removed

func has_buff(type: BuffType) -> bool:
	"""检查是否有指定类型的Buff"""
	return _find_buff_by_type(type) != null

func get_buff_data(type: BuffType) -> Dictionary:
	"""获取指定类型Buff的数据"""
	var buff = _find_buff_by_type(type)
	if buff:
		return _buff_to_dict(buff)
	return {}

func get_all_buffs() -> Array[Dictionary]:
	"""获取所有活跃Buff的数据"""
	var result: Array[Dictionary] = []
	for buff_id in active_buffs.keys():
		var buff = active_buffs[buff_id] as BuffData
		if buff:
			result.append(_buff_to_dict(buff))
	return result

func clear_all_buffs() -> void:
	"""清除所有Buff"""
	var buff_ids = active_buffs.keys()
	for buff_id in buff_ids:
		remove_buff(buff_id)

func get_speed_multiplier() -> float:
	"""获取当前速度倍数（所有速度Buff的累积）"""
	var multiplier = 1.0
	
	for buff_id in active_buffs.keys():
		var buff = active_buffs[buff_id] as BuffData
		if not buff:
			continue
		
		match buff.type:
			BuffType.SPEED_BOOST:
				multiplier *= buff.value
			BuffType.SPEED_SLOW:
				multiplier *= buff.value
	
	return multiplier

func get_energy_recovery_multiplier() -> float:
	"""获取当前能量恢复倍数"""
	var multiplier = 1.0
	
	for buff_id in active_buffs.keys():
		var buff = active_buffs[buff_id] as BuffData
		if not buff:
			continue
		
		match buff.type:
			BuffType.ENERGY_BOOST:
				multiplier *= buff.value
			BuffType.ENERGY_SLOW:
				multiplier *= buff.value
	
	return multiplier

func get_damage_multiplier() -> float:
	"""获取当前伤害倍数"""
	var multiplier = 1.0
	
	for buff_id in active_buffs.keys():
		var buff = active_buffs[buff_id] as BuffData
		if not buff:
			continue
		
		match buff.type:
			BuffType.DAMAGE_BOOST:
				multiplier *= buff.value
			BuffType.DAMAGE_REDUCTION:
				multiplier *= buff.value
	
	return multiplier

func is_controlled() -> bool:
	"""检查是否被控制（眩晕、定身等）"""
	return has_buff(BuffType.STUN) or has_buff(BuffType.ROOT)

func is_silenced() -> bool:
	"""检查是否被沉默"""
	return has_buff(BuffType.SILENCE)

func is_invincible() -> bool:
	"""检查是否无敌"""
	return has_buff(BuffType.INVINCIBLE)

# ========== 内部方法 ==========

func _find_buff_by_type(type: BuffType) -> BuffData:
	"""查找指定类型的Buff"""
	for buff_id in active_buffs.keys():
		var buff = active_buffs[buff_id] as BuffData
		if buff and buff.type == type:
			return buff
	return null

func _handle_existing_buff(existing_buff: BuffData, new_duration: float, new_value: float) -> int:
	"""处理已存在的Buff"""
	if existing_buff.refresh_on_reapply:
		# 刷新持续时间
		existing_buff.remaining_time = new_duration
		if existing_buff.timer and is_instance_valid(existing_buff.timer):
			existing_buff.timer.start(new_duration)
		
		# 更新值（如果提供了新值）
		if new_value != 0.0:
			_remove_buff_effect(existing_buff)
			existing_buff.value = new_value
			_apply_buff_effect(existing_buff)
		
		buff_refreshed.emit(existing_buff.type_name, new_duration)
		print("[BuffComponent] 刷新Buff: %s (新持续时间:%.1fs)" % [existing_buff.type_name, new_duration])
		
		return existing_buff.id
	
	# 如果可堆叠
	if existing_buff.is_stackable and existing_buff.stacks < existing_buff.max_stacks:
		existing_buff.stacks += 1
		_apply_buff_effect(existing_buff)
		print("[BuffComponent] 堆叠Buff: %s (层数:%d)" % [existing_buff.type_name, existing_buff.stacks])
		return existing_buff.id
	
	return existing_buff.id

func _apply_buff_effect(buff: BuffData) -> void:
	"""应用Buff效果"""
	if not character:
		return
	
	match buff.type:
		BuffType.SPEED_BOOST, BuffType.SPEED_SLOW:
			_apply_speed_effect(buff)
		
		BuffType.ENERGY_BOOST, BuffType.ENERGY_SLOW:
			_apply_energy_effect(buff)
		
		BuffType.TIME_STOP:
			_apply_time_stop_effect(buff)
		
		BuffType.TIME_ERASE:
			_apply_time_erase_effect(buff)
		
		BuffType.DAMAGE_BOOST, BuffType.DAMAGE_REDUCTION:
			# 伤害倍数在造成伤害时计算，这里不需要特殊处理
			pass
		
		BuffType.INVINCIBLE:
			_apply_invincible_effect(buff)
		
		BuffType.STUN:
			_apply_stun_effect(buff)
		
		BuffType.SILENCE:
			_apply_silence_effect(buff)
		
		BuffType.ROOT:
			_apply_root_effect(buff)
		
		BuffType.EPITAPH:
			_apply_epitaph_effect(buff)
		
		BuffType.SUPPRESSION:
			_apply_suppression_effect(buff)

func _remove_buff_effect(buff: BuffData) -> void:
	"""移除Buff效果"""
	if not character:
		return
	
	match buff.type:
		BuffType.SPEED_BOOST, BuffType.SPEED_SLOW:
			_remove_speed_effect(buff)
		
		BuffType.ENERGY_BOOST, BuffType.ENERGY_SLOW:
			_remove_energy_effect(buff)
		
		BuffType.TIME_STOP:
			_remove_time_stop_effect(buff)
		
		BuffType.TIME_ERASE:
			_remove_time_erase_effect(buff)
		
		BuffType.INVINCIBLE:
			_remove_invincible_effect(buff)
		
		BuffType.STUN:
			_remove_stun_effect(buff)
		
		BuffType.SILENCE:
			_remove_silence_effect(buff)
		
		BuffType.ROOT:
			_remove_root_effect(buff)
		
		BuffType.EPITAPH:
			_remove_epitaph_effect(buff)
		
		BuffType.SUPPRESSION:
			_remove_suppression_effect(buff)

# ========== 具体效果实现 ==========

func _apply_speed_effect(buff: BuffData) -> void:
	"""应用速度效果"""
	if buff.original_value == 0.0:
		buff.original_value = character.speed
	character.speed = buff.original_value * buff.value
	print("[BuffComponent] 速度变化: %.0f -> %.0f (倍数:%.2f)" % [buff.original_value, character.speed, buff.value])
	
	# 添加视觉效果
	if buff.type == BuffType.SPEED_BOOST:
		_add_speed_boost_visual(buff)
	elif buff.type == BuffType.SPEED_SLOW:
		_add_speed_slow_visual(buff)

func _remove_speed_effect(buff: BuffData) -> void:
	"""移除速度效果"""
	if buff.original_value != 0.0:
		character.speed = buff.original_value
		print("[BuffComponent] 速度恢复: %.0f" % buff.original_value)
	
	# 移除视觉效果
	_remove_visual_effect(buff)

func _apply_energy_effect(buff: BuffData) -> void:
	"""应用能量恢复效果"""
	if buff.original_value == 0.0:
		buff.original_value = character.energy_recover_speed
	character.energy_recover_speed = buff.original_value * buff.value
	print("[BuffComponent] 能量恢复变化: %.1f -> %.1f (倍数:%.2f)" % [buff.original_value, character.energy_recover_speed, buff.value])

func _remove_energy_effect(buff: BuffData) -> void:
	"""移除能量恢复效果"""
	if buff.original_value != 0.0:
		character.energy_recover_speed = buff.original_value
		print("[BuffComponent] 能量恢复恢复: %.1f" % buff.original_value)

func _apply_time_stop_effect(_buff: BuffData) -> void:
	"""应用时停效果"""
	character.set_paused(true)
	print("[BuffComponent] 时停生效")

func _remove_time_stop_effect(_buff: BuffData) -> void:
	"""移除时停效果"""
	character.set_paused(false)
	print("[BuffComponent] 时停解除")

func _apply_time_erase_effect(_buff: BuffData) -> void:
	"""应用时删效果"""
	# 时删效果：进入轨迹跟随模式
	if character.has_method("set_trajectory_mode"):
		character.set_trajectory_mode(true, [])
	print("[BuffComponent] 时删生效")

func _remove_time_erase_effect(_buff: BuffData) -> void:
	"""移除时删效果"""
	if character.has_method("set_trajectory_mode"):
		character.set_trajectory_mode(false, [])
	print("[BuffComponent] 时删解除")

func _apply_invincible_effect(_buff: BuffData) -> void:
	"""应用无敌效果"""
	# 可以通过修改碰撞层或添加标记实现
	character.set_meta("invincible", true)
	print("[BuffComponent] 无敌生效")

func _remove_invincible_effect(_buff: BuffData) -> void:
	"""移除无敌效果"""
	character.remove_meta("invincible")
	print("[BuffComponent] 无敌解除")

func _apply_stun_effect(_buff: BuffData) -> void:
	"""应用眩晕效果"""
	# 眩晕不需要直接修改can_*属性，通过buff检测即可
	print("[BuffComponent] 眩晕生效")

func _remove_stun_effect(_buff: BuffData) -> void:
	"""移除眩晕效果"""
	print("[BuffComponent] 眩晕解除")

func _apply_silence_effect(_buff: BuffData) -> void:
	"""应用沉默效果"""
	# 沉默不需要直接修改can_*属性，通过buff检测即可
	print("[BuffComponent] 沉默生效")

func _remove_silence_effect(_buff: BuffData) -> void:
	"""移除沉默效果"""
	print("[BuffComponent] 沉默解除")

func _apply_root_effect(_buff: BuffData) -> void:
	"""应用定身效果"""
	# 定身不需要直接修改can_*属性，通过buff检测即可
	print("[BuffComponent] 定身生效")

func _remove_root_effect(_buff: BuffData) -> void:
	"""移除定身效果"""
	print("[BuffComponent] 定身解除")

func _apply_epitaph_effect(buff: BuffData) -> void:
	"""应用墓志铭效果（预知+自动闪避）"""
	# 速度提升
	if buff.original_value == 0.0:
		buff.original_value = character.speed
	character.speed = buff.original_value * buff.value
	
	# 标记墓志铭激活
	character.set_meta("epitaph_active", true)
	
	# 添加视觉效果
	_add_epitaph_visual(buff)
	
	print("[BuffComponent] 墓志铭生效 - 预知未来")

func _remove_epitaph_effect(buff: BuffData) -> void:
	"""移除墓志铭效果"""
	# 恢复速度
	if buff.original_value != 0.0:
		character.speed = buff.original_value
	
	# 移除标记
	character.remove_meta("epitaph_active")
	
	# 移除视觉效果
	_remove_visual_effect(buff)
	
	print("[BuffComponent] 墓志铭解除")

func _add_epitaph_visual(buff: BuffData) -> void:
	"""添加墓志铭视觉效果"""
	var particles = CPUParticles2D.new()
	particles.name = "EpitaphEffect_%d" % buff.id
	particles.emitting = true
	particles.amount = 15
	particles.lifetime = 0.8
	particles.explosiveness = 0.0
	particles.randomness = 0.2
	
	particles.direction = Vector2.UP
	particles.spread = 360
	particles.initial_velocity_min = 30
	particles.initial_velocity_max = 50
	particles.gravity = Vector2.ZERO
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 4.0
	
	# 金色光环
	var gradient = Gradient.new()
	gradient.add_point(0.0, Color.GOLD)
	gradient.add_point(1.0, Color(1, 0.84, 0, 0))
	particles.color_ramp = gradient
	
	character.add_child(particles)
	buff.custom_data["visual_effect"] = particles

### 墓志铭自动闪避系统
#func try_epitaph_dodge() -> bool:
	#"""尝试墓志铭自动闪避"""
	#if not character.has_meta("epitaph_active"):
		#return false
	#
	## 检测即将到来的攻击
	#var threat = _detect_nearest_threat()
	#if not threat:
		#return false
	#
	## 执行闪避
	#return await _perform_auto_dodge(threat)
#
#func _detect_nearest_threat() -> Dictionary:
	#"""检测最近的威胁"""
	#if not Global.main or not Global.main.card_layer:
		#return {}
	#
	#var nearest_threat = {}
	#var min_time = INF
	#
	#for card in Global.main.card_layer.get_children():
		#if not card is RangedCard:
			#continue
		#
		#var ranged_card = card as RangedCard
		#if ranged_card.creater == character:
			#continue
		#
		## 检查是否朝向自己
		#var to_self = character.global_position - ranged_card.global_position
		#var card_direction = ranged_card.linear_velocity.normalized()
		#
		#if to_self.normalized().dot(card_direction) > 0.7:
			#var distance = character.global_position.distance_to(ranged_card.global_position)
			#var speed = ranged_card.linear_velocity.length()
			#if speed > 0:
				#var time_to_hit = distance / speed
				#
				#if time_to_hit < min_time and time_to_hit < 0.5:  # 0.5秒内会命中
					#min_time = time_to_hit
					#nearest_threat = {
						#"card": ranged_card,
						#"time_to_hit": time_to_hit
					#}
	#
	#return nearest_threat
#
#func _perform_auto_dodge(threat: Dictionary) -> bool:
	#"""执行自动闪避"""
	#if not character.can_dash:
		#return false
	#
	#var card = threat.card as RangedCard
	#var attack_direction = card.linear_velocity.normalized()
	#
	## 计算闪避方向（垂直于攻击方向）
	#var dodge_direction = attack_direction.rotated(PI / 2)
	#if randf() < 0.5:
		#dodge_direction = -dodge_direction
	#
	## 执行冲刺闪避（不消耗能量，墓志铭的效果）
	#character.velocity = dodge_direction * character.dash_speed * 0.8
	#character.is_dash = true
	#
	#print("[墓志铭] 自动闪避！")
	#
	## 短暂后恢复
	#await character.get_tree().create_timer(0.2).timeout
	#if is_instance_valid(character):
		#character.is_dash = false
	#
	#return true
#
## ========== 工具方法 ==========

func _on_buff_timeout(buff_id: int) -> void:
	"""Buff超时回调"""
	remove_buff(buff_id)

func _pause_all_timers() -> void:
	"""暂停所有Buff的Timer"""
	for buff_id in active_buffs.keys():
		var buff = active_buffs[buff_id] as BuffData
		if buff and buff.timer and is_instance_valid(buff.timer):
			buff.timer.process_mode = Node.PROCESS_MODE_DISABLED

func _resume_all_timers() -> void:
	"""恢复所有Buff的Timer"""
	for buff_id in active_buffs.keys():
		var buff = active_buffs[buff_id] as BuffData
		if buff and buff.timer and is_instance_valid(buff.timer):
			buff.timer.process_mode = Node.PROCESS_MODE_INHERIT

func _get_buff_type_name(type: BuffType) -> String:
	"""获取Buff类型名称"""
	match type:
		BuffType.SPEED_BOOST:
			return "加速"
		BuffType.SPEED_SLOW:
			return "减速"
		BuffType.ENERGY_BOOST:
			return "能量恢复加速"
		BuffType.ENERGY_SLOW:
			return "能量恢复减速"
		BuffType.TIME_STOP:
			return "时停"
		BuffType.TIME_ERASE:
			return "时删"
		BuffType.DAMAGE_BOOST:
			return "伤害增加"
		BuffType.DAMAGE_REDUCTION:
			return "伤害减少"
		BuffType.INVINCIBLE:
			return "无敌"
		BuffType.STUN:
			return "眩晕"
		BuffType.SILENCE:
			return "沉默"
		BuffType.ROOT:
			return "定身"
		BuffType.EPITAPH:
			return "墓志铭"
		BuffType.SUPPRESSION:
			return "压制"
		BuffType.CUSTOM:
			return "自定义"
	return "未知"

func _buff_to_dict(buff: BuffData) -> Dictionary:
	"""将Buff数据转换为字典"""
	return {
		"id": buff.id,
		"type": buff.type,
		"type_name": buff.type_name,
		"duration": buff.duration,
		"remaining_time": buff.remaining_time,
		"value": buff.value,
		"stacks": buff.stacks,
		"custom_data": buff.custom_data
	}

# ========== 视觉效果系统 ==========

func _add_speed_boost_visual(buff: BuffData) -> void:
	"""添加加速视觉效果"""
	var particles = CPUParticles2D.new()
	particles.name = "SpeedBoostEffect_%d" % buff.id
	particles.emitting = true
	particles.amount = 8
	particles.lifetime = 0.5
	particles.explosiveness = 0.0
	particles.randomness = 0.3
	
	# 粒子属性
	particles.direction = Vector2.DOWN
	particles.spread = 45
	particles.initial_velocity_min = 20
	particles.initial_velocity_max = 40
	particles.gravity = Vector2.ZERO
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 4.0
	
	# 颜色渐变
	var gradient = Gradient.new()
	gradient.add_point(0.0, Color.CYAN)
	gradient.add_point(1.0, Color(0, 1, 1, 0))
	particles.color_ramp = gradient
	
	character.add_child(particles)
	buff.custom_data["visual_effect"] = particles

func _add_speed_slow_visual(buff: BuffData) -> void:
	"""添加减速视觉效果"""
	var particles = CPUParticles2D.new()
	particles.name = "SpeedSlowEffect_%d" % buff.id
	particles.emitting = true
	particles.amount = 6
	particles.lifetime = 0.8
	particles.explosiveness = 0.0
	particles.randomness = 0.2
	
	# 粒子属性
	particles.direction = Vector2.UP
	particles.spread = 30
	particles.initial_velocity_min = 10
	particles.initial_velocity_max = 20
	particles.gravity = Vector2(0, -20)
	particles.scale_amount_min = 3.0
	particles.scale_amount_max = 5.0
	
	# 颜色渐变（蓝色冰冻效果）
	var gradient = Gradient.new()
	gradient.add_point(0.0, Color(0.5, 0.7, 1.0))
	gradient.add_point(1.0, Color(0.5, 0.7, 1.0, 0))
	particles.color_ramp = gradient
	
	character.add_child(particles)
	buff.custom_data["visual_effect"] = particles

func _remove_visual_effect(buff: BuffData) -> void:
	"""移除视觉效果"""
	if buff.custom_data.has("visual_effect"):
		var effect = buff.custom_data["visual_effect"]
		if is_instance_valid(effect):
			effect.queue_free()
		buff.custom_data.erase("visual_effect")

# ========== 压制效果 ==========

func _apply_suppression_effect(buff: BuffData) -> void:
	"""应用压制效果（减速+视觉效果）"""
	# 保存原始速度
	if buff.original_value == 0.0:
		buff.original_value = character.speed
	
	# 应用减速（buff.value是减速倍数，如0.5表示减速50%）
	character.speed = buff.original_value * buff.value
	
	# 添加压制视觉效果
	_add_suppression_visual(buff)
	
	print("[BuffComponent] 压制生效 - 速度降低到%.0f%%" % (buff.value * 100))

func _remove_suppression_effect(buff: BuffData) -> void:
	"""移除压制效果"""
	# 恢复速度
	if buff.original_value != 0.0:
		character.speed = buff.original_value
	
	# 移除视觉效果
	_remove_visual_effect(buff)
	
	print("[BuffComponent] 压制解除")

func _add_suppression_visual(buff: BuffData) -> void:
	"""添加压制视觉效果（紫色光环）"""
	var particles = CPUParticles2D.new()
	particles.name = "SuppressionEffect_%d" % buff.id
	particles.emitting = true
	particles.amount = 12
	particles.lifetime = 0.6
	particles.explosiveness = 0.0
	particles.randomness = 0.3
	
	# 粒子属性
	particles.direction = Vector2.UP
	particles.spread = 360
	particles.initial_velocity_min = 15
	particles.initial_velocity_max = 30
	particles.gravity = Vector2(0, -10)
	particles.scale_amount_min = 3.0
	particles.scale_amount_max = 5.0
	
	# 颜色渐变（紫色压制效果）
	var gradient = Gradient.new()
	gradient.add_point(0.0, Color(0.6, 0.2, 0.8, 1.0))  # 紫色
	gradient.add_point(1.0, Color(0.6, 0.2, 0.8, 0.0))
	particles.color_ramp = gradient
	
	character.add_child(particles)
	buff.custom_data["visual_effect"] = particles
