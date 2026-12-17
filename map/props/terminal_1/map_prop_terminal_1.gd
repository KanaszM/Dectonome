@tool
class_name MapPropTerminal1 extends STContainer

#region Exports
@export_tool_button("Animate On") var tool_button_animate_on: Callable = _animate.bind(true)
@export_tool_button("Animate Off") var tool_button_animate_off: Callable = _animate.bind(false)
#endregion

#region Public References
@onready var monitor_tween_pivot := %MonitorTweenPivot as Node3D
@onready var keyboard_tween_pivot := %KeyboardTweenPivot as Node3D
@onready var slope_monitor_block := %SlopeMonitorBlock as STSlope
@onready var trigger_interactable := %TriggerInteractable as MapTriggerInteractable
#endregion

#region Private Variables
var _tween: Tween
#endregion

#region Public Methods
func build() -> void:
	super.build()
	
	if _is_editor:
		return
	
	var area: Area3D = trigger_interactable.get_area()
	
	for signal_reference: Signal in [area.area_entered, area.area_exited] as Array[Signal]:
		if not signal_reference.is_connected(_on_area_detection):
			signal_reference.connect(
				_on_area_detection.bind(signal_reference == area.area_entered)
				)
#endregion

#region Private Methods
func _animate(state: bool) -> void:
	if is_instance_valid(_tween):
		_tween.kill()
	
	var mon_pos_target: float = 0.0 if state else -0.5
	var mon_pos_speed: float = 1.0 if state else 0.75
	var mon_pos_trans: Tween.TransitionType = Tween.TRANS_EXPO if state else Tween.TRANS_BACK
	var mon_pos_ease: Tween.EaseType = Tween.EASE_OUT
	
	var mon_rot_target: float = deg_to_rad(0.0 if state else 9.5)
	
	var kb_pos_target: float = 0.0 if state else -0.3
	var kb_pos_speed: float = 1.5 if state else 0.75
	var kb_pos_trans: Tween.TransitionType = Tween.TRANS_ELASTIC if state else Tween.TRANS_BACK
	var kb_pos_ease: Tween.EaseType = Tween.EASE_OUT if state else Tween.EASE_IN
	
	var kb_rot_target: float = deg_to_rad(0.0 if state else -10.0)
	var kb_rot_speed: float = 0.5 if state else 0.75
	
	_tween = create_tween().set_parallel()
	
	_tween.tween_property(
		monitor_tween_pivot, ^"position:y", mon_pos_target, mon_pos_speed
		).set_trans(mon_pos_trans).set_ease(mon_pos_ease)
	_tween.tween_property(
		monitor_tween_pivot, ^"rotation:x", mon_rot_target, 0.25
		)
	
	_tween.tween_property(
		keyboard_tween_pivot, ^"position:z", kb_pos_target, kb_pos_speed
		).set_trans(kb_pos_trans).set_ease(kb_pos_ease)
	_tween.tween_property(
		keyboard_tween_pivot, ^"rotation:x", kb_rot_target, kb_rot_speed
		)
	
	slope_monitor_block.visible = not state


func _on_area_detection(area: Area3D, entered: bool) -> void:
	print(entered, " = ", area)
#endregion
