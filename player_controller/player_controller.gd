class_name PlayerController extends FPSController

#region Constants
const PACK_PATH: String = "res://player_controller/player_controller.tscn"

const DEFAULT_CAMERA_RIG_POSITION: Vector3 = Vector3(0.0, 1.7, 0.0)
const SURFACE_RAY_START_OFFSET: float = 0.05
const MIN_SURFACE_RAY_DISTANCE: float = 0.2
const SAND_SURFACE_PROFILE: STSurfaceProfile = preload(
	"res://resources/materials/shaper/surface/st_surf_sand_1.tres"
	)
const SAND_PARTICLE_EMITTER_SCENE: PackedScene = preload(
	"res://player_controller/surface_particles/sand_surface_particle_emitter.tscn"
	)
const FOOT_BONE_NAMES: Array[StringName] = [&"foot.l", &"foot.r"]
const FOOT_RAY_DISTANCE: float = 0.5
const FOOT_CONTACT_HEIGHT: float = 0.2
const FOOT_PARTICLE_SURFACE_OFFSET: float = 0.01
const LANDING_PARTICLE_SCALE: float = 2.0
const LANDING_IMPACT_SCALE: float = 0.5
const LANDING_PARTICLE_SCALE_MAX: float = 2.75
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
@onready var _foot_bone_indices: Array[int] = [
	model.mannequin_skeleton.find_bone(FOOT_BONE_NAMES[0]),
	model.mannequin_skeleton.find_bone(FOOT_BONE_NAMES[1])
	]

var _current_surface_profile: STSurfaceProfile
var _foot_contact_states: Array[bool]
var _pending_landing_particle_burst: bool
var _pending_landing_impact_amplitude: float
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
	_update_surface_footsteps()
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


func _update_surface_footsteps() -> void:
	var emit_footsteps: bool = (
		_current_surface_profile == SAND_SURFACE_PROFILE
		and is_grounded()
		and is_moving()
		and not _pending_landing_particle_burst
		)

	for foot_index: int in range(_foot_bone_indices.size()):
		var foot_surface: Dictionary = _get_foot_surface(_foot_bone_indices[foot_index])
		var is_in_contact: bool = not foot_surface.is_empty()

		if (
			emit_footsteps
			and is_in_contact
			and not _foot_contact_states[foot_index]
			and _is_sand_surface(foot_surface)
			):
			_emit_sand_particle(
				foot_surface["position"],
				foot_surface["normal"],
				1.0
				)

		_foot_contact_states[foot_index] = is_in_contact

	if not _pending_landing_particle_burst:
		return

	_pending_landing_particle_burst = false

	if _current_surface_profile != SAND_SURFACE_PROFILE:
		return

	var impact_scale: float = clampf(
		LANDING_PARTICLE_SCALE + _pending_landing_impact_amplitude * LANDING_IMPACT_SCALE,
		LANDING_PARTICLE_SCALE,
		LANDING_PARTICLE_SCALE_MAX
		)

	for foot_bone_index: int in _foot_bone_indices:
		var foot_surface: Dictionary = _get_foot_surface(foot_bone_index, false)

		if not foot_surface.is_empty() and _is_sand_surface(foot_surface):
			_emit_sand_particle(
				foot_surface["position"],
				foot_surface["normal"],
				impact_scale
				)


func _get_foot_surface(foot_bone_index: int, require_contact: bool = true) -> Dictionary:
	if foot_bone_index < 0:
		return {}

	var skeleton: Skeleton3D = model.mannequin_skeleton
	var foot_position: Vector3 = (
		skeleton.global_transform * skeleton.get_bone_global_pose(foot_bone_index)
		).origin
	var ray_origin: Vector3 = foot_position + up_direction * SURFACE_RAY_START_OFFSET
	var ray_target: Vector3 = foot_position - up_direction * FOOT_RAY_DISTANCE
	var ray_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		ray_origin, ray_target, collision_mask, [get_rid()]
		)
	var surface_hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(ray_query)

	if surface_hit.is_empty():
		return {}

	var surface_normal: Vector3 = surface_hit["normal"]
	
	if surface_normal.angle_to(up_direction) > floor_max_angle:
		return {}

	var surface_position: Vector3 = surface_hit["position"]
	var foot_height: float = (foot_position - surface_position).dot(up_direction)

	if require_contact and foot_height > FOOT_CONTACT_HEIGHT:
		return {}

	return surface_hit


func _is_sand_surface(surface_hit: Dictionary) -> bool:
	var collider: Object = surface_hit["collider"]

	return (
		collider is STStaticBody
		and (collider as STStaticBody).surface_profile == SAND_SURFACE_PROFILE
		)


func _emit_sand_particle(
	position: Vector3,
	surface_normal: Vector3,
	effect_scale: float
	) -> void:
	var emitter: SurfaceParticleEmitter = (
		SAND_PARTICLE_EMITTER_SCENE.instantiate() as SurfaceParticleEmitter
		)
	var movement_direction: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var wind_direction: Vector3 = (
		-movement_direction
		if not movement_direction.is_zero_approx()
		else model.global_basis.z
		)
	
	if emitter == null:
		return

	var scene_root: Node = get_tree().current_scene
	
	if scene_root == null:
		scene_root = get_tree().root

	scene_root.add_child(emitter)
	emitter.wind_direction = wind_direction
	emitter.global_position = position + surface_normal * FOOT_PARTICLE_SURFACE_OFFSET
	emitter.emit_burst(surface_normal, effect_scale)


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
	print(surface_profile)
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


func _ready() -> void:
	_foot_contact_states.resize(FOOT_BONE_NAMES.size())
	
	if not landed.is_connected(_on_landed):
		landed.connect(_on_landed)
	
	super._ready()


func _on_landed(_fall_distance: float, impact_amplitude: float) -> void:
	if Session.game_mode != Session.GameMode.EXTERIOR:
		return

	_pending_landing_particle_burst = true
	_pending_landing_impact_amplitude = impact_amplitude
#endregion
