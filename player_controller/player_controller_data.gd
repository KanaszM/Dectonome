class_name PlayerControllerData extends Resource

#region Exports
@export_group("Exterior Mode", "exterior_")
@export_subgroup("Camera", "exterior_camera_")
@export_range(0, 360, 1, "degrees") var exterior_camera_pitch_degrees: float = 55.0
@export_range(0, 360, 1, "degrees") var exterior_camera_yaw_degrees: float = 0.0
@export_range(
	0.001, 100.0, 0.001, "or_greater", "suffix:m"
	) var exterior_camera_orthogonal_size: float = 10.0
@export var exterior_camera_distance_offset: float = 6.0
@export_range(0.0, 10.0, 0.001, "or_greater") var exterior_camera_animation_duration: float = 0.2

@export_subgroup("Cursor", "exterior_cursor_")
@export var exterior_cursor_enabled: bool = true
@export_flags_3d_physics var exterior_cursor_collision_mask: int = 1
@export_range(
	0.001, 1000.0, 0.001, "or_greater", "suffix:m"
	) var exterior_cursor_max_interact_radius: float = 3.0
@export var exterior_cursor_keyboard_movement_enabled: bool = true
@export var exterior_cursor_keyboard_move_speed: float = 6.0
@export var exterior_cursor_keyboard_move_left: StringName = &"ui_left"
@export var exterior_cursor_keyboard_move_right: StringName = &"ui_right"
@export var exterior_cursor_keyboard_move_forward: StringName = &"ui_up"
@export var exterior_cursor_keyboard_move_backward: StringName = &"ui_down"
#endregion
