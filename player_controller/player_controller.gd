class_name PlayerController extends FPSController

#region Constants
const PACK_PATH: String = "res://player_controller/player_controller.tscn"

const DEFAULT_CAMERA_RIG_POSITION: Vector3 = Vector3(0.0, 1.7, 0.0)
const SURFACE_RAY_START_OFFSET: float = 0.05
const MIN_SURFACE_RAY_DISTANCE: float = 0.2
#endregion

#region Signals
signal surface_profile_changed(surface_profile: STSurfaceProfile)
#endregion

#region Public References
@onready var model := %Model as PlayerControllerModel
@onready var cursor := %Cursor as PlayerControllerCursor

var controller_data: PlayerControllerData
#endregion

#region Private Variables
var _current_surface_profile: STSurfaceProfile
#endregion

#region Public Methods
static func instantiate(
	data_reference: FPSControllerData = null,
	camera_data_reference: FPSControllerCameraData = null,
	pack_uid_override: String = PACK_PATH,
	) -> PlayerController:
		if data_reference == null:
			data_reference = PlayerControllerData.new()
		
		if camera_data_reference == null:
			camera_data_reference = FPSControllerCameraData.new()
		
		var instance := super.instantiate(
			data_reference, camera_data_reference, pack_uid_override
			) as PlayerController
		
		instance.controller_data = data_reference as PlayerControllerData
		
		return instance


func update() -> void:
	#region Update Skill Flags
	controller_data.move_run_enabled = Hub.profile.player_data.skill_unlocked_running
	controller_data.jump_enabled = Hub.profile.player_data.skill_unlocked_jumping
	#endregion
	
	super.update()


func apply_game_mode(mode: Session.GameMode, instant: bool = false) -> void:
	var target_perspective: bool = mode == Session.GameMode.INTERIOR
	var target_yaw: float = deg_to_rad(controller_data.exterior_camera_yaw_degrees)
	
	if target_perspective:
		_set_current_surface_profile(null)
		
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
	
	model.set_materials(
		(
			PlayerControllerModel.MaterialType.INTERIOR 
			if target_perspective
			else PlayerControllerModel.MaterialType.EXTERIOR
			),
		target_perspective
		)
	cursor.set_enabled(
		not target_perspective and controller_data.exterior_cursor_enabled
		)
	
	if camera_rig.pose_transition_finished.is_connected(_on_pose_transition_finished):
		camera_rig.pose_transition_finished.disconnect(_on_pose_transition_finished)
	
	if instant:
		_set_camera_projection(target_perspective)
		camera.size = controller_data.exterior_camera_size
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


func get_current_surface_profile() -> STSurfaceProfile:
	return _current_surface_profile
#endregion

#region Private Methods
func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	
	match Session.game_mode:
		Session.GameMode.INTERIOR: _process_interior()
		Session.GameMode.EXTERIOR: _process_exterior(delta)
	
	#region First Person Model Turning
	if Session.game_mode == Session.GameMode.INTERIOR:
		model.basis = camera_rig.get_yaw_basis()
		return
	#endregion


func _process_interior() -> void:
	model.basis = camera_rig.get_yaw_basis()


func _process_exterior(delta: float) -> void:
	_update_exterior_surface_profile()
	_update_exterior_camera_size(delta)
	cursor.apply_physics_process(delta)
	_update_exterior_model_rotation(delta)


func _update_exterior_surface_profile() -> void:
	if not is_on_floor():
		_set_current_surface_profile(null)
		return
	
	var ray_origin: Vector3 = global_position + up_direction * SURFACE_RAY_START_OFFSET
	var ray_distance: float = maxf(
		MIN_SURFACE_RAY_DISTANCE, floor_snap_length + SURFACE_RAY_START_OFFSET
		)
	var ray_target: Vector3 = global_position - up_direction * ray_distance
	var ray_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		ray_origin, ray_target, collision_mask, [get_rid()]
		)
	var surface_hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(ray_query)
	
	if surface_hit.is_empty():
		_set_current_surface_profile(null)
		return
	
	if surface_hit.normal.angle_to(up_direction) > floor_max_angle:
		_set_current_surface_profile(null)
		return
	
	if surface_hit.collider is STStaticBody:
		_set_current_surface_profile((surface_hit.collider as STStaticBody).surface_profile)


func _update_exterior_camera_size(delta: float) -> void:
	var maximum_movement_speed: float = maxf(
		maxf(controller_data.move_speed_normal, controller_data.move_speed_walk),
		controller_data.move_speed_run
		)
	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()
	var speed_ratio: float = (
		clampf(horizontal_speed / maximum_movement_speed, 0.0, 1.0)
		if maximum_movement_speed > 0.0
		else 0.0
		)
	var target_size: float = (
		controller_data.exterior_camera_size
		+ controller_data.exterior_camera_size_velocity_offset * speed_ratio
		)
	var smoothing_weight: float = (
		1.0
		- exp(-maxf(0.0, controller_data.exterior_camera_size_smoothing) * delta)
		)
	
	camera.size = lerpf(camera.size, target_size, smoothing_weight)


func _update_exterior_model_rotation(delta: float) -> void:
	var turn_direction: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	
	if turn_direction.is_zero_approx():
		return
	
	var target_basis: Basis = Basis.looking_at(turn_direction, Vector3.UP)
	var turn_weight: float = (
		1.0 - exp(-maxf(0.0, controller_data.exterior_model_turn_speed) * delta)
		)
	
	model.basis = model.basis.slerp(target_basis, turn_weight)


func _set_current_surface_profile(surface_profile: STSurfaceProfile) -> void:
	if _current_surface_profile == surface_profile:
		return
	
	_current_surface_profile = surface_profile
	surface_profile_changed.emit(_current_surface_profile)


func _set_camera_projection(target_perspective: bool) -> void:
	camera.projection = (
		Camera3D.PROJECTION_PERSPECTIVE if target_perspective else Camera3D.PROJECTION_ORTHOGONAL
		)
	
	camera_rig.position = DEFAULT_CAMERA_RIG_POSITION if target_perspective else Vector3(
		0.0, controller_data.exterior_camera_height, controller_data.exterior_camera_height_half,
		)


func _apply_input_state(target_perspective: bool) -> void:
	camera_rig.data.look_enabled = target_perspective
	movement_requires_mouse_capture = target_perspective
	camera_rig.capture_mouse_on_click = target_perspective
	camera_rig.set_mouse_captured(target_perspective)
	
	if not target_perspective and controller_data.exterior_cursor_enabled:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


func _on_pose_transition_finished(target_perspective: bool) -> void:
	if not target_perspective:
		_set_camera_projection(false)
		camera.size = controller_data.exterior_camera_size
	
	_apply_input_state(target_perspective)
#endregion
