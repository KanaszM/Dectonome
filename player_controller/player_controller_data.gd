class_name PlayerControllerData extends Resource

#region Exports
@export_group("Unlocked Skills", "skill_unlocked_")
@export var skill_unlocked_running: bool
@export var skill_unlocked_jumping: bool

@export_group("Exterior Mode", "exterior_")
@export_subgroup("Camera", "exterior_camera_")
@export_range(0, 360, 1, "degrees") var exterior_camera_pitch_degrees: float = 55.0
@export_range(0, 360, 1, "degrees") var exterior_camera_yaw_degrees: float = 0.0
@export_range(0.001, 100.0, 0.001, "or_greater") var exterior_camera_orthogonal_size: float = 10.0
@export_range(0.001, 100.0, 0.001, "or_greater") var exterior_camera_orthogonal_height: float = 10.0
@export var exterior_camera_distance_offset: float = 8.0
@export_range(0.0, 10.0, 0.001, "or_greater") var exterior_camera_animation_duration: float = 0.2

@export_subgroup("Cursor", "exterior_cursor_")
@export var exterior_cursor_enabled: bool = true
@export_range(0.001, 1000.0, 0.001, "or_greater") var exterior_cursor_radius: float = 3.0
@export_range(0.001, 10.0, 0.001, "or_greater") var exterior_cursor_height_offset: float = 1.0
@export_range(0.0, 1.0, 0.001) var exterior_cursor_smoothing: float = 0.25

@export_subgroup("Cursor/Keyboard", "exterior_cursor_keyboard_")
@export var exterior_cursor_keyboard_enabled: bool = true
@export_range(0.0, 10.0, 0.001, "or_greater") var exterior_cursor_keyboard_speed: float = 6.0

@export_subgroup("Cursor/Keyboard/Input", "exterior_cursor_keyboard_input_")
@export var exterior_cursor_keyboard_input_left: StringName = &"ui_left"
@export var exterior_cursor_keyboard_input_right: StringName = &"ui_right"
@export var exterior_cursor_keyboard_input_forward: StringName = &"ui_up"
@export var exterior_cursor_keyboard_input_backward: StringName = &"ui_down"
@export var exterior_cursor_keyboard_input_up: StringName = &"ui_page_up"
@export var exterior_cursor_keyboard_input_down: StringName = &"ui_page_down"

@export_subgroup("Model", "exterior_model_")
@export_range(0.0, 50.0, 0.001, "or_greater") var exterior_model_turn_speed: float = 10.0
#endregion

#region Public Variables
var exterior_camera_orthogonal_height_half: float
#endregion

#region Private Methods
func _init() -> void:
	_set_exterior_camera_orthogonal_height(exterior_camera_orthogonal_height)


func _set_exterior_camera_orthogonal_height(value: float) -> void:
	exterior_camera_orthogonal_height = value
	exterior_camera_orthogonal_height_half = exterior_camera_orthogonal_height / 2.0
#endregion
