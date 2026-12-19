class_name PlayerController extends FPSController

#region Constants
const PACK_PATH: String = "res://player_controller/player_controller.tscn"

const SURFACE_RAY_START_OFFSET: float = 0.05
const SURFACE_RAY_MIN_DISTANCE: float = 0.2
const SURFACE_SINK_DEPTH: float = 0.35
const SURFACE_SINK_SPEED_ON: float = 0.5
const SURFACE_SINK_SPEED_OFF: float = 8.0

const INTERIOR_CAMERA_DEFAULT_HEIGHT: float = 1.7

const EXTERIOR_CAMERA_PITCH_DEGREES: float = 55.0
const EXTERIOR_CAMERA_YAW_DEGREES: float = 0.0
const EXTERIOR_CAMERA_SIZE: float = 10.0
const EXTERIOR_CAMERA_SIZE_VELOCITY_OFFSET: float = 0.75
const EXTERIOR_CAMERA_SIZE_SMOOTHING: float = 4.0
const EXTERIOR_CAMERA_HEIGHT: float = 10.0
const EXTERIOR_CAMERA_HEIGHT_HALF: float = EXTERIOR_CAMERA_HEIGHT / 2.0
const EXTERIOR_CAMERA_DISTANCE_OFFSET: float = 8.0
const EXTERIOR_CAMERA_ANIMATION_DURATION: float = 0.2
const EXTERIOR_CURSOR_ENABLED: bool = true
const EXTERIOR_MODEL_TURN_SPEED: float = 10.0
#endregion

#region Signals
signal surface_profile_changed(surface_profile: STSurfaceProfile)
#endregion

#region Public References
@onready var model := %Model as PlayerControllerModel

@onready var exterior_cursor := %ExteriorCursor as PlayerControllerExteriorCursor
@onready var exterior_interactable_detector_area := %ExteriorInteractableDetectorArea as Area3D
@onready var exterior_interactable_detector_collision := (
	%ExteriorInteractableDetectorCollision as CollisionShape3D
	)
@onready var exterior_interactable_detector_shape := (
	exterior_interactable_detector_collision.shape as CylinderShape3D
	)
#endregion

#region Private Variables
var _current_surface_profile: STSurfaceProfile

var _is_surface_sinking: bool
var _surface_sinking_detected: bool
#endregion

#region Public Methods
static func instantiate(
	data_reference: FPSControllerData = null,
	camera_data_reference: FPSControllerCameraData = null,
	pack_uid_override: String = PACK_PATH,
	) -> PlayerController:
		if data_reference == null:
			data_reference = FPSControllerData.new()
		
		if camera_data_reference == null:
			camera_data_reference = FPSControllerCameraData.new()
		
		var instance := super.instantiate(
			data_reference, camera_data_reference, pack_uid_override
			) as PlayerController
		
		return instance


func update() -> void:
	#region Update Skill Flags
	data.move_run_enabled = Hub.profile.player_data.skill_unlocked_running
	data.jump_enabled = Hub.profile.player_data.skill_unlocked_jumping
	#endregion
	
	super.update()


func apply_game_mode(mode: Session.GameMode, instant: bool = false) -> void:
	var target_perspective: bool = mode == Session.GameMode.INTERIOR
	var target_yaw: float = deg_to_rad(EXTERIOR_CAMERA_YAW_DEGREES)
	
	if target_perspective:
		_set_current_surface_profile(null)
		
		var movement_direction: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
		
		target_yaw = (
			Basis.looking_at(movement_direction, Vector3.UP).get_euler().y
			if not movement_direction.is_zero_approx()
			else model.basis.get_euler().y
			)
	
	var target_pitch: float = (
		0.0 if target_perspective else -deg_to_rad(EXTERIOR_CAMERA_PITCH_DEGREES)
		)
	var target_offset: Vector3 = (
		Vector3.ZERO if target_perspective else Vector3(0.0, 0.0, EXTERIOR_CAMERA_DISTANCE_OFFSET)
		)
	
	model.set_materials(
		(
			PlayerControllerModel.MaterialType.INTERIOR 
			if target_perspective
			else PlayerControllerModel.MaterialType.EXTERIOR
			),
		target_perspective
		)
	
	exterior_cursor.set_enabled(not target_perspective and EXTERIOR_CURSOR_ENABLED)
	
	if camera_rig.pose_transition_finished.is_connected(_on_pose_transition_finished):
		camera_rig.pose_transition_finished.disconnect(_on_pose_transition_finished)
	
	if instant:
		_set_camera_projection(target_perspective)
		camera.size = EXTERIOR_CAMERA_SIZE
		camera_rig.set_pose(target_yaw, target_pitch, target_offset)
		_apply_input_state(target_perspective)
		return
	
	if target_perspective:
		_set_camera_projection(true)
	
	camera_rig.data.look_enabled = false
	movement_requires_mouse_capture = false
	camera_rig.animate_pose(
		target_yaw, target_pitch, target_offset, EXTERIOR_CAMERA_ANIMATION_DURATION
		)
	camera_rig.pose_transition_finished.connect(
		_on_pose_transition_finished.bind(target_perspective), CONNECT_ONE_SHOT
		)


func get_current_surface_profile() -> STSurfaceProfile:
	return _current_surface_profile
#endregion

#region Private Methods
func _ready() -> void:
	super._ready()
	
	Hub.paused.connect(_on_hub_paused)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	
	match Session.game_mode:
		Session.GameMode.INTERIOR: _process_interior()
		Session.GameMode.EXTERIOR: _process_exterior(delta)
	
	_process_surface(delta)


func _process_interior() -> void:
	model.basis = camera_rig.get_yaw_basis()


func _process_exterior(delta: float) -> void:
	_update_exterior_camera_size(delta)
	exterior_cursor.apply_physics_process(delta)
	_update_exterior_model_rotation(delta)


func _process_surface(delta: float) -> void:
	_update_surface_profile()
	_update_surface_sinking(delta)


func _update_surface_profile() -> void:
	if not is_on_floor():
		_set_current_surface_profile(null)
		return
	
	var ray_origin: Vector3 = global_position + up_direction * SURFACE_RAY_START_OFFSET
	var ray_distance: float = maxf(
		SURFACE_RAY_MIN_DISTANCE, floor_snap_length + SURFACE_RAY_START_OFFSET
		)
	var ray_target: Vector3 = global_position - up_direction * ray_distance
	var intersected_ray: IntersectedRay = IntersectedRay.cast(
		Hub.direct_space_state, ray_origin, ray_target, [get_rid()], collision_mask
		)
	
	if not intersected_ray.is_valid():
		_set_current_surface_profile(null)
		return
	
	if intersected_ray.get_normal().angle_to(up_direction) > floor_max_angle:
		_set_current_surface_profile(null)
		return
	
	if intersected_ray.get_collider() is STStaticBody:
		_set_current_surface_profile(
			(intersected_ray.get_collider() as STStaticBody).surface_profile
			)


func _update_surface_sinking(delta: float) -> void:
	_is_surface_sinking = _surface_sinking_detected and not is_moving()
	
	var target: float = -SURFACE_SINK_DEPTH if _is_surface_sinking else 0.0
	var speed: float = SURFACE_SINK_SPEED_ON if _is_surface_sinking else SURFACE_SINK_SPEED_OFF
	var weight: float = 1.0 - exp(-speed * delta)
	
	model.position.y = lerpf(model.position.y, target, weight)



func _update_exterior_camera_size(delta: float) -> void:
	var maximum_movement_speed: float = maxf(
		maxf(data.move_speed_normal, data.move_speed_walk), data.move_speed_run
		)
	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()
	var speed_ratio: float = (
		clampf(horizontal_speed / maximum_movement_speed, 0.0, 1.0)
		if maximum_movement_speed > 0.0
		else 0.0
		)
	var target_size: float = (
		EXTERIOR_CAMERA_SIZE + EXTERIOR_CAMERA_SIZE_VELOCITY_OFFSET * speed_ratio
		)
	var smoothing_weight: float = 1.0 - exp(-maxf(0.0, EXTERIOR_CAMERA_SIZE_SMOOTHING) * delta)
	
	camera.size = lerpf(camera.size, target_size, smoothing_weight)


func _update_exterior_model_rotation(delta: float) -> void:
	var turn_direction: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	
	if turn_direction.is_zero_approx():
		return
	
	var target_basis: Basis = Basis.looking_at(turn_direction, Vector3.UP)
	var turn_weight: float = 1.0 - exp(-maxf(0.0, EXTERIOR_MODEL_TURN_SPEED) * delta)
	
	model.basis = model.basis.slerp(target_basis, turn_weight)


func _set_current_surface_profile(surface_profile: STSurfaceProfile) -> void:
	if _current_surface_profile == surface_profile:
		return
	
	_surface_sinking_detected = (
		surface_profile != null and surface_profile.surface_id in Hub.SINKABLE_SURFACES
		)
	_current_surface_profile = surface_profile
	surface_profile_changed.emit(_current_surface_profile)


func _set_camera_projection(target_perspective: bool) -> void:
	if target_perspective:
		camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		camera_rig.position = Vector3(0.0, INTERIOR_CAMERA_DEFAULT_HEIGHT, 0.0)
	
	else:
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera_rig.position = Vector3(0.0, EXTERIOR_CAMERA_HEIGHT, EXTERIOR_CAMERA_HEIGHT_HALF)


func _apply_input_state(target_perspective: bool) -> void:
	camera_rig.data.look_enabled = target_perspective
	movement_requires_mouse_capture = target_perspective
	camera_rig.set_mouse_captured(target_perspective)
	
	if not target_perspective and EXTERIOR_CURSOR_ENABLED:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


func _on_hub_paused(state: bool) -> void:
	if state:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	
	_apply_input_state(Session.game_mode == Session.GameMode.INTERIOR)


func _on_pose_transition_finished(target_perspective: bool) -> void:
	if not target_perspective:
		_set_camera_projection(false)
		camera.size = EXTERIOR_CAMERA_SIZE
	
	_apply_input_state(target_perspective)
#endregion
