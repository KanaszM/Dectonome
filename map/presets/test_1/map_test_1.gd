@tool
extends MapPreset

func _local_init() -> void:
	var func_: Callable = func() -> void:
		var box := $Box3 as STPolygon
		var pivot: Node3D = box.get_pivot()
		var pivot_pos: Vector3 = pivot.global_position
		var tween: Tween = create_tween()
		
		tween.set_loops()
		tween.tween_property(pivot, ^"global_position:x", pivot_pos.x + 2.0, 2.0)
		tween.tween_property(box.get_pivot(), ^"global_position:x", pivot_pos.x, 2.0)
	
	build_completed.connect(func_, CONNECT_ONE_SHOT)
	_local_init_completed.emit()
