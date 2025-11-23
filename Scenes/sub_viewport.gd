extends SubViewport




func _on_divider_line_position_change(change_pos: Vector2) -> void:
	size.x = 1280 - change_pos.x
	
