class_name PlayerController extends FPSController

#region Constants
const PACK_UID_LOCAL: String = "uid://dxo8xx7d1f5yd"

const DEFAULT_CAMERA_RIG_POSITION: Vector3 = Vector3(0.0, 1.7, 0.0)
#endregion

#region Exports
@export var controller_data: PlayerControllerData
#endregion

#region Public References
@onready var model := %Model as PlayerControllerModel
@onready var cursor := %Cursor as PlayerControllerCursor
#endregion

#region Private Variables
var _current_game_mode: Session.GameMode
#endregion

#region Public Methods
static func instantiate(
	data_reference: FPSControllerData = null,
	camera_data_reference: FPSControllerCameraData = null,
	pack_uid_override: String = PACK_UID_LOCAL,
	controller_data_reference: PlayerControllerData = null,
	) -> PlayerController:
		var instance := super.instantiate(
			data_reference, camera_data_reference, pack_uid_override
			) as PlayerController
		
		instance.controller_data = controller_data_reference
		
		return instance


func update() -> void:
	var func_on_updated: Callable = func(state: bool) -> void:
		if not state:
			return
		
		if controller_data == null:
			controller_data = PlayerControllerData.new()
		
		cursor.update(controller_data)
		model.update(self)
	
	updated.connect(func_on_updated, CONNECT_ONE_SHOT)
	super.update()


func apply_game_mode(mode: Session.GameMode, instant: bool = false) -> void:
	var target_perspective: bool = mode != Session.GameMode.EXTERIOR
	var target_yaw: float = deg_to_rad(controller_data.exterior_camera_yaw_degrees)
	
	if target_perspective:
		var movement_direction: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
		
		target_yaw = (
			Basis.looking_at(movement_direction, Vector3.UP).get_euler().y
			if not movement_direction.is_zero_approx()
			else model.basis.get_euler().y
			)
	
	var target_pitch: float = (
		0.0 if target_perspective else -deg_to_rad(controller_data.exterior_camera_pitch_degrees)
		)
	var target_offset: Vector3 = (
		Vector3.ZERO
		if target_perspective
		else Vector3(0.0, 0.0, controller_data.exterior_camera_distance_offset)
		)
	
	_current_game_mode = mode
	model.visible = not target_perspective
	cursor.visible = not target_perspective and controller_data.exterior_cursor_enabled
	
	if cursor.visible:
		cursor.reset_position()
	
	if camera_rig.pose_transition_finished.is_connected(_on_pose_transition_finished):
		camera_rig.pose_transition_finished.disconnect(_on_pose_transition_finished)
	
	if instant:
		_set_camera_projection(target_perspective)
		camera.size = controller_data.exterior_camera_orthogonal_size
		camera_rig.set_pose(target_yaw, target_pitch, target_offset)
		_apply_input_state(target_perspective)
		return
	
	if target_perspective:
		_set_camera_projection(true)
	
	camera_rig.data.look_enabled = false
	movement_requires_mouse_capture = false
	camera_rig.animate_pose(
		target_yaw, target_pitch, target_offset, controller_data.exterior_camera_animation_duration
		)
	camera_rig.pose_transition_finished.connect(
		_on_pose_transition_finished.bind(target_perspective), CONNECT_ONE_SHOT
		)
#endregion

#region Private Methods
func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	
	if _current_game_mode != Session.GameMode.EXTERIOR:
		return
	
	cursor.apply_physics_process(
		delta,
		)
	
	var movement_direction: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	
	if movement_direction.is_zero_approx():
		return
	
	var target_basis: Basis = Basis.looking_at(movement_direction, Vector3.UP)
	var turn_weight: float = 1.0 - exp(-maxf(0.0, controller_data.exterior_model_turn_speed) * delta)
	
	model.basis = model.basis.slerp(target_basis, turn_weight)


func _set_camera_projection(target_perspective: bool) -> void:
	camera.projection = (
		Camera3D.PROJECTION_PERSPECTIVE if target_perspective else Camera3D.PROJECTION_ORTHOGONAL
		)
	
	camera_rig.position = DEFAULT_CAMERA_RIG_POSITION if target_perspective else Vector3(
		0.0,
		controller_data.exterior_camera_orthogonal_height,
		controller_data.exterior_camera_orthogonal_height_half,
		)


func _on_pose_transition_finished(target_perspective: bool) -> void:
	if not target_perspective:
		_set_camera_projection(false)
		camera.size = controller_data.exterior_camera_orthogonal_size
	
	_apply_input_state(target_perspective)


func _apply_input_state(target_perspective: bool) -> void:
	camera_rig.data.look_enabled = target_perspective
	movement_requires_mouse_capture = target_perspective
	camera_rig.capture_mouse_on_click = target_perspective
	camera_rig.set_mouse_captured(target_perspective)
	
	if not target_perspective and controller_data.exterior_cursor_enabled:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
#endregion
