@tool
class_name MapPropTerminal extends STContainer

#region Exports
@export_tool_button("Animate On") var tool_button_animate_on: Callable = animate.bind(true)
@export_tool_button("Animate Off") var tool_button_animate_off: Callable = animate.bind(false)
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
func animate(state: bool) -> void:
	if is_instance_valid(_tween):
		_tween.kill()
	
	_tween = create_tween().set_parallel()
	
	#region Monitor
	var mon_pos_target_y: float = 0.0 if state else -0.18
	var mon_pos_speed: float = 1.0 if state else 0.75
	var mon_pos_trans: Tween.TransitionType = Tween.TRANS_EXPO if state else Tween.TRANS_BACK
	var mon_pos_ease: Tween.EaseType = Tween.EASE_OUT
	
	var mon_rot_target_x: float = deg_to_rad(0.0 if state else 9.5)
	
	_tween.tween_property(
		monitor_tween_pivot, ^"position:y", mon_pos_target_y, mon_pos_speed
		).set_trans(mon_pos_trans).set_ease(mon_pos_ease)
	_tween.tween_property(
		monitor_tween_pivot, ^"rotation:x", mon_rot_target_x, 0.25
		)
	slope_monitor_block.visible = not state
	#endregion
	
	#region Keyboard
	var kb_pos_target_z: float = 0.0 if state else -0.3
	var kb_pos_speed: float = 1.5 if state else 0.75
	var kb_pos_trans: Tween.TransitionType = Tween.TRANS_ELASTIC if state else Tween.TRANS_BACK
	var kb_pos_ease: Tween.EaseType = Tween.EASE_OUT if state else Tween.EASE_IN
	
	var kb_rot_target_x: float = deg_to_rad(0.0 if state else -10.0)
	var kb_rot_speed: float = 0.5 if state else 0.75
	
	_tween.tween_property(
		keyboard_tween_pivot, ^"position:z", kb_pos_target_z, kb_pos_speed
		).set_trans(kb_pos_trans).set_ease(kb_pos_ease)
	_tween.tween_property(
		keyboard_tween_pivot, ^"rotation:x", kb_rot_target_x, kb_rot_speed
		)
	#endregion
#endregion

#region Private Methods
func _ready() -> void:
	super._ready()
	
	if not _is_editor:
		$EditorSprite.queue_free()
		animate(false)
#endregion
