class_name PlayerControllerData extends FPSControllerData

#region Exports
@export_group("Surface", "surface_")
@export_subgroup("Ray Detection", "surface_ray_")
@export_range(0.0, 1.0, 0.001, "or_greater") var surface_ray_start_offset: float = 0.05
@export_range(0.0, 1.0, 0.001, "or_greater") var surface_ray_min_distance: float = 0.2

@export_subgroup("Sinking", "surface_sink_")
@export var surface_sink_enabled: bool = true
@export_range(0.0, 2.0, 0.001, "or_greater") var surface_sink_depth: float = 0.35
@export_range(0.0, 10.0, 0.001, "or_greater") var surface_sink_speed_on: float = 0.5
@export_range(0.0, 10.0, 0.001, "or_greater") var surface_sink_speed_off: float = 8.0

@export_group("Interior Mode", "interior_")
@export_subgroup("Camera", "interior_camera_")
@export_range(0.0, 10.0, 0.001, "or_greater") var interior_camera_default_height: float = 1.7

@export_group("Exterior Mode", "exterior_")
@export_subgroup("Camera", "exterior_camera_")
@export_range(0, 360, 1, "degrees") var exterior_camera_pitch_degrees: float = 55.0
@export_range(0, 360, 1, "degrees") var exterior_camera_yaw_degrees: float = 0.0
@export_range(0.001, 100.0, 0.001, "or_greater") var exterior_camera_size: float = 10.0
@export_range(0.0, 10.0, 0.01, "or_greater") var exterior_camera_size_velocity_offset: float = 0.75
@export_range(0.0, 20.0, 0.01, "or_greater") var exterior_camera_size_smoothing: float = 4.0
@export_range(0.001, 100.0, 0.001, "or_greater") var exterior_camera_height: float = 10.0
@export var exterior_camera_distance_offset: float = 8.0
@export_range(0.0, 10.0, 0.001, "or_greater") var exterior_camera_animation_duration: float = 0.2

@export_subgroup("Cursor", "exterior_cursor_")
@export var exterior_cursor_enabled: bool = true
@export_range(0.001, 10.0, 0.001, "or_greater") var exterior_cursor_height_offset: float = 1.0
@export_range(0.0, 1.0, 0.001) var exterior_cursor_smoothing: float = 0.25
@export_range(0.0, 500.0, 0.1, "or_greater") var exterior_cursor_screen_margin: float = 32.0

@export_subgroup("Cursor/Keyboard", "exterior_cursor_keyboard_")
@export var exterior_cursor_keyboard_enabled: bool = true
@export_range(0.0, 10.0, 0.001, "or_greater") var exterior_cursor_keyboard_speed: float = 6.0

@export_subgroup("Interactables", "exterior_interactables_")
@export_range(0.0, 50.0, 0.001, "or_greater") var exterior_interactables_max_distance: float = 3.0
@export_range(0.0, 500.0, 0.1, "or_greater") var exterior_interactables_screen_radius: float = 64.0

@export_subgroup("Model", "exterior_model_")
@export_range(0.0, 50.0, 0.001, "or_greater") var exterior_model_turn_speed: float = 10.0
#endregion

#region Public Variables
var exterior_camera_height_half: float
#endregion

#region Private Methods
func _init() -> void:
	_set_exterior_camera_orthogonal_height(exterior_camera_height)


func _set_exterior_camera_orthogonal_height(value: float) -> void:
	exterior_camera_height = value
	exterior_camera_height_half = exterior_camera_height / 2.0
#endregion
