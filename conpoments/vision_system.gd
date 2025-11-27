extends Node2D
class_name VisionSystem

## 基于Vision Cone 2D插件的视野系统组件
## 提供精确的视野检测，支持墙壁遮挡和角度限制

signal target_spotted(target: Character)
signal target_lost(target: Character, last_position: Vector2)
signal vision_updated(visible_targets: Array)

@export_group("Vision Parameters")
@export_range(0, 360) var vision_angle: float = 120.0  # 视野角度
@export var vision_range: float = 400.0  # 视野距离
@export var ray_count: int = 50  # 射线数量
@export var update_frequency: float = 0.1  # 更新频率（秒）

@export_group("Vision Tracking")
@export var enable_target_tracking: bool = true  # 是否启用目标追踪
@export var tracking_smoothness: float = 5.0  # 追踪平滑度（越大越快）
@export var tracking_max_angle: float = 45.0  # 追踪最大角度偏移（度）

@export_group("Debug")
@export var show_debug_vision: bool = false  # 是否显示调试视野

# Vision Cone组件引用
var vision_cone: VisionCone2D
var vision_area: Area2D
var collision_polygon: CollisionPolygon2D

# 视野状态
var owner_character: Character
var visible_targets: Array[Character] = []
var last_seen_positions: Dictionary = {}  # Character -> Vector2
var update_timer: float = 0.0

# 视野追踪
var current_vision_rotation: float = 0.0  # 当前视野旋转角度
var target_vision_rotation: float = 0.0  # 目标视野旋转角度
var locked_target: Character = null  # 锁定的目标

# 性能优化
var targets_in_area: Array[Character] = []  # Area2D检测到的目标
var last_owner_rotation: float = 0.0

func _ready():
	# 获取所有者角色
	owner_character = owner
	# 初始化视野旋转角度
	if owner_character:
		current_vision_rotation = owner_character.heading.angle()
		target_vision_rotation = current_vision_rotation
		last_owner_rotation = owner_character.global_rotation
	
	# 创建Vision Cone节点
	vision_cone = VisionCone2D.new()
	vision_cone.angle_deg = int(vision_angle)
	vision_cone.max_distance = vision_range
	vision_cone.ray_count = ray_count
	vision_cone.collision_layer_mask = 1  # 检测墙壁层
	vision_cone.debug_shape = show_debug_vision  # 使用debug_shape而不是visible
	vision_cone.debug_lines = show_debug_vision  # 同时启用debug_lines
	vision_cone.recalculate_if_static = false  # 禁用自动更新，我们手动控制旋转
	vision_cone.rotation = current_vision_rotation  # 设置初始旋转
	add_child(vision_cone)
	
	# 创建Area2D用于碰撞检测
	vision_area = Area2D.new()
	vision_area.collision_layer = 0
	vision_area.collision_mask = 2 + 16  # 检测玩家(2)和敌人(16)
	vision_cone.add_child(vision_area)
	
	# 创建CollisionPolygon2D
	collision_polygon = CollisionPolygon2D.new()
	vision_area.add_child(collision_polygon)
	
	# 设置Vision Cone写入碰撞多边形
	vision_cone.write_collision_polygon = collision_polygon
	
	# 连接Area2D信号
	vision_area.body_entered.connect(_on_body_entered)
	vision_area.body_exited.connect(_on_body_exited)
	
	print("[VisionSystem] 初始化完成 - 角度:%.0f° 距离:%.0f 调试:%s 追踪:%s" % [vision_angle, vision_range, show_debug_vision, enable_target_tracking])

func _process(delta: float):
	update_timer += delta
	
	if not owner_character or not is_instance_valid(owner_character):
		return
	
	# 计算目标视野旋转角度
	_calculate_target_vision_rotation()
	
	# 平滑插值视野旋转
	var old_rotation = current_vision_rotation
	if enable_target_tracking:
		current_vision_rotation = lerp_angle(
			current_vision_rotation,
			target_vision_rotation,
			delta * tracking_smoothness
		)
	else:
		current_vision_rotation = target_vision_rotation
	
	# 更新视野锥体旋转
	if vision_cone:
		vision_cone.global_rotation = current_vision_rotation
		
		# 如果旋转发生变化，强制重新计算视野形状
		if abs(old_rotation - current_vision_rotation) > 0.01:
			vision_cone.recalculate_vision(true)
	
	# 检查是否需要更新视野检测
	var needs_update = false
	
	# 定时更新
	if update_timer >= update_frequency:
		update_timer = 0.0
		needs_update = true
	
	# 旋转变化更新
	var current_rotation = owner_character.global_rotation
	if abs(current_rotation - last_owner_rotation) > 0.1:  # 约6度
		last_owner_rotation = current_rotation
		needs_update = true
	
	if needs_update:
		_update_vision()

func _calculate_target_vision_rotation():
	"""计算目标视野旋转角度 - 直接用direction_to获取方向"""
	if not owner_character:
		return
	
	# 🔥 优先级1: 锁定目标 - 直接指向目标
	if locked_target and is_instance_valid(locked_target):
		target_vision_rotation = owner_character.global_position.direction_to(locked_target.global_position).angle()
		return
	
	# 如果启用目标追踪
	if enable_target_tracking:
		# 优先级2: 最后已知位置
		if not last_seen_positions.is_empty():
			var closest_last_pos: Vector2 = Vector2.ZERO
			var closest_distance: float = INF
			
			for target_key in last_seen_positions.keys():
				if not is_instance_valid(target_key):
					continue
				var last_pos = last_seen_positions[target_key]
				var distance = owner_character.global_position.distance_to(last_pos)
				if distance < closest_distance:
					closest_distance = distance
					closest_last_pos = last_pos
			
			if closest_last_pos != Vector2.ZERO:
				target_vision_rotation = owner_character.global_position.direction_to(closest_last_pos).angle()
				return
	
	# 优先级3: 角色朝向（仅在没有目标时使用）
	target_vision_rotation = owner_character.heading.angle()

func _update_vision():
	"""更新视野检测"""
	if not owner_character:
		return
	
	var new_visible_targets: Array[Character] = []
	
	# 首先，如果有锁定目标且仍然有效，确保它在可见列表中
	if locked_target and is_instance_valid(locked_target):
		var distance = owner_character.global_position.distance_to(locked_target.global_position)
		if distance < vision_range * 1.5:  # 锁定目标使用扩展范围
			new_visible_targets.append(locked_target)
			last_seen_positions[locked_target] = locked_target.global_position
	
	# 检查Area2D中的所有目标
	for target in targets_in_area:
		if not is_instance_valid(target) or target == owner_character:
			continue
		
		# 如果已经是锁定目标，跳过（已经添加）
		if target == locked_target:
			continue
		
		# 检查是否在视野锥体内
		if _is_target_in_vision_cone(target):
			new_visible_targets.append(target)
			last_seen_positions[target] = target.global_position
	

	
	# 检查新发现的目标
	for target in new_visible_targets:
		if target not in visible_targets:
			target_spotted.emit(target)
			print("[VisionSystem] 发现目标: %s" % target.name)
	
	# 检查失去的目标（但不包括锁定目标）
	for target in visible_targets:
		if target not in new_visible_targets:
			# 如果是锁定目标，不发送失去信号
			if target == locked_target:
				continue
			
			var last_pos = last_seen_positions.get(target, target.global_position)
			target_lost.emit(target, last_pos)
			print("[VisionSystem] 失去目标: %s" % target.name)
	
	visible_targets = new_visible_targets
	vision_updated.emit(visible_targets)





func get_closest_target_from_list(target_list: Array[Character]) -> Character:
	"""从列表中获取最近的目标"""
	if target_list.is_empty() or not owner_character:
		return null
	
	var closest: Character = null
	var closest_distance: float = INF
	
	for target in target_list:
		var distance = owner_character.global_position.distance_to(target.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest = target
	
	return closest

func _is_target_in_vision_cone(target: Character) -> bool:
	"""检查目标是否在视野锥体内"""
	if not owner_character or not target:
		return false
	
	# 如果目标是锁定目标，完全跳过角度和遮挡检测！
	var is_locked = (locked_target == target)
	
	# 距离检查
	var distance = owner_character.global_position.distance_to(target.global_position)
	var max_distance = vision_range * (2.0 if is_locked else 1.0)  # 锁定目标距离容差翻倍
	if distance > max_distance:
		if is_locked and show_debug_vision:
			print("[VisionSystem] ⚠️ 锁定目标超出距离: %.0f > %.0f" % [distance, max_distance])
		return false
	
	# 🔥 锁定目标：只要在距离内就可见，无视角度和遮挡！
	if is_locked:
		if show_debug_vision:
			print("[VisionSystem] ✅ 锁定目标始终可见: %s (距离:%.0f)" % [target.name, distance])
		return true
	
	# 非锁定目标：正常角度检查
	var to_target = (target.global_position - owner_character.global_position).normalized()
	var to_target_angle = to_target.angle()
	
	# 计算与当前视野方向的角度差
	var angle_diff = abs(angle_difference(to_target_angle, current_vision_rotation))
	
	if angle_diff > deg_to_rad(vision_angle / 2.0):
		return false
	
	# 射线检测（检查是否被墙壁遮挡）
	return _line_of_sight_check(owner_character.global_position, target.global_position)

func _line_of_sight_check(from: Vector2, to: Vector2) -> bool:
	"""射线检测视线是否被遮挡"""
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(from, to)
	query.exclude = [owner_character]  # 排除自己
	query.collision_mask = 1  # 只检测墙壁层
	
	var result = space_state.intersect_ray(query)
	return result.is_empty()  # 没有碰撞 = 视线通畅

func _on_body_entered(body: Node2D):
	"""有物体进入视野区域"""
	if body is Character and body != owner_character:
		if body not in targets_in_area:
			targets_in_area.append(body)

func _on_body_exited(body: Node2D):
	"""有物体离开视野区域"""
	if body is Character:
		targets_in_area.erase(body)

# ========== 公共接口 ==========

func get_visible_targets() -> Array[Character]:
	"""获取当前可见目标"""
	return visible_targets.duplicate()

func get_closest_visible_target() -> Character:
	"""获取最近的可见目标"""
	if visible_targets.is_empty() or not owner_character:
		return null
	
	var closest: Character = null
	var closest_distance: float = INF
	
	for target in visible_targets:
		var distance = owner_character.global_position.distance_to(target.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest = target
	
	return closest

func is_target_visible(target: Character) -> bool:
	"""检查特定目标是否可见"""
	return target in visible_targets

func get_last_seen_position(target: Character) -> Vector2:
	"""获取目标最后被看到的位置"""
	return last_seen_positions.get(target, Vector2.ZERO)

func set_vision_parameters(angle: float, vision_range_param: float):
	"""设置视野参数"""
	vision_angle = angle
	vision_range = vision_range_param
	
	if vision_cone:
		vision_cone.angle_deg = int(angle)
		vision_cone.max_distance = vision_range_param

func set_debug_visible(debug_visible: bool):
	"""设置调试可视化"""
	show_debug_vision = debug_visible
	if vision_cone:
		vision_cone.debug_shape = debug_visible
		vision_cone.debug_lines = debug_visible
		print("[VisionSystem] 调试可视化已%s" % ("开启" if debug_visible else "关闭"))

func get_vision_direction() -> Vector2:
	"""获取当前视野方向（视野中心线方向）"""
	return Vector2.RIGHT.rotated(current_vision_rotation)

func get_target_direction() -> Vector2:
	"""获取指向目标或最后位置的方向"""
	if locked_target and is_instance_valid(locked_target):
		return owner_character.global_position.direction_to(locked_target.global_position)
	
	# 如果没有锁定目标，返回最后已知位置方向
	if not last_seen_positions.is_empty():
		for target in last_seen_positions.keys():
			if is_instance_valid(target):
				var last_pos = last_seen_positions[target]
				return owner_character.global_position.direction_to(last_pos)
	
	# 都没有，返回视野方向
	return get_vision_direction()

func get_locked_target() -> Character:
	"""获取当前锁定的目标"""
	return locked_target

func set_target_tracking(enabled: bool):
	"""设置是否启用目标追踪"""
	enable_target_tracking = enabled

func angle_difference(angle1: float, angle2: float) -> float:
	"""计算两个角度之间的最小差值（考虑环绕）"""
	var diff = angle1 - angle2
	while diff > PI:
		diff -= TAU
	while diff < -PI:
		diff += TAU
	return diff

func force_lock_target(target: Character):
	"""强制锁定指定目标"""
	if target and is_instance_valid(target):
		locked_target = target
		print("[VisionSystem] 强制锁定目标: %s" % target.name)
		# 立即计算目标视野角度
		_calculate_target_vision_rotation()

func unlock_target():
	"""解除目标锁定"""
	if locked_target:
		print("[VisionSystem] 手动解除锁定: %s" % locked_target.name)
	locked_target = null
