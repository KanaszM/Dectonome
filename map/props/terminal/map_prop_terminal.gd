@tool
class_name MapPropTerminal extends STContainer

#region Exports
@export_group("Tweens", "tween_")
@export_tool_button("Animate On") var tween_button_animate_on: Callable = animate.bind(true)
@export_tool_button("Animate Off") var tween_button_animate_off: Callable = animate.bind(false)

@export_subgroup("Monitor", "tween_mon_")
@export_subgroup("Monitor/Position Y", "tween_mon_pos_y_")
@export var tween_mon_pos_y_target_on: float
@export var tween_mon_pos_y_target_off: float
@export var tween_mon_pos_y_speed_on: float
@export var tween_mon_pos_y_speed_off: float
@export var tween_mon_pos_y_trans_on: Tween.TransitionType
@export var tween_mon_pos_y_trans_off: Tween.TransitionType
@export var tween_mon_pos_y_ease_on: Tween.EaseType
@export var tween_mon_pos_y_ease_off: Tween.EaseType

@export_subgroup("Monitor/Rotation X", "tween_mon_rot_x_")
@export var tween_mon_rot_x_target_on: float
@export var tween_mon_rot_x_target_off: float
@export var tween_mon_rot_x_speed_on: float
@export var tween_mon_rot_x_speed_off: float
@export var tween_mon_rot_x_trans_on: Tween.TransitionType
@export var tween_mon_rot_x_trans_off: Tween.TransitionType
@export var tween_mon_rot_x_ease_on: Tween.EaseType
@export var tween_mon_rot_x_ease_off: Tween.EaseType

@export_subgroup("Keboard", "tween_kb_")
@export_subgroup("Keboard/Position Y", "tween_kb_pos_z_")
@export var tween_kb_pos_z_target_on: float
@export var tween_kb_pos_z_target_off: float
@export var tween_kb_pos_z_speed_on: float
@export var tween_kb_pos_z_speed_off: float
@export var tween_kb_pos_z_trans_on: Tween.TransitionType
@export var tween_kb_pos_z_trans_off: Tween.TransitionType
@export var tween_kb_pos_z_ease_on: Tween.EaseType
@export var tween_kb_pos_z_ease_off: Tween.EaseType

@export_subgroup("Keboard/Rotation X", "tween_kb_rot_x_")
@export var tween_kb_rot_x_target_on: float
@export var tween_kb_rot_x_target_off: float
@export var tween_kb_rot_x_speed_on: float
@export var tween_kb_rot_x_speed_off: float
@export var tween_kb_rot_x_trans_on: Tween.TransitionType
@export var tween_kb_rot_x_trans_off: Tween.TransitionType
@export var tween_kb_rot_x_ease_on: Tween.EaseType
@export var tween_kb_rot_x_ease_off: Tween.EaseType
#endregion

#region Public References
@onready var base := %Base as STAnchor3D
@onready var monitor := %Monitor as STAnchor3D
@onready var keyboard := %Keyboard as STAnchor3D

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
	_tween.tween_property(
		monitor_tween_pivot,
		^"position:y",
		tween_mon_pos_y_target_on if state else tween_mon_pos_y_target_off,
		tween_mon_pos_y_speed_on if state else tween_mon_pos_y_speed_off
		).set_trans(
			tween_mon_pos_y_trans_on if state else tween_mon_pos_y_trans_off
			).set_ease(
				tween_mon_pos_y_ease_on if state else tween_mon_pos_y_ease_off
				)
	
	_tween.tween_property(
		monitor_tween_pivot,
		^"rotation:x",
		deg_to_rad(tween_mon_rot_x_target_on if state else tween_mon_rot_x_target_off),
		tween_mon_rot_x_speed_on if state else tween_mon_rot_x_speed_off
		).set_trans(
			tween_mon_rot_x_trans_on if state else tween_mon_rot_x_trans_off
			).set_ease(
				tween_mon_rot_x_ease_on if state else tween_mon_rot_x_ease_off
				)
	
	slope_monitor_block.visible = not state
	#endregion
	
	#region Keyboard
	_tween.tween_property(
		keyboard_tween_pivot,
		^"position:z",
		tween_kb_pos_z_target_on if state else tween_kb_pos_z_target_off,
		tween_kb_pos_z_speed_on if state else tween_kb_pos_z_speed_off
		).set_trans(
			tween_kb_pos_z_trans_on if state else tween_kb_pos_z_trans_off
			).set_ease(
				tween_kb_pos_z_ease_on if state else tween_kb_pos_z_ease_off
				)
	
	_tween.tween_property(
		keyboard_tween_pivot,
		^"rotation:x",
		deg_to_rad(tween_kb_rot_x_target_on if state else tween_kb_rot_x_target_off),
		tween_kb_rot_x_speed_on if state else tween_kb_rot_x_speed_off
		).set_trans(
			tween_kb_rot_x_trans_on if state else tween_kb_rot_x_trans_off
			).set_ease(
				tween_kb_rot_x_ease_on if state else tween_kb_rot_x_ease_off
				)
	#endregion
#endregion

#region Private Methods
func _ready() -> void:
	super._ready()
	
	if not _is_editor:
		animate(false)
#endregion
