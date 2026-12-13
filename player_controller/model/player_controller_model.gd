class_name PlayerControllerModel extends Node3D

#region Enums
enum MaterialType {INTERIOR, EXTERIOR, TRANSPARENT}
#endregion

#region Constants
const PACK_PATH: String = "res://player_controller/model/player_controller_model.tscn"

const ANIMATION_IDLE: StringName = &"idle"
const ANIMATION_WALK: StringName = &"walk"
const ANIMATION_RUN: StringName = &"run"
const ANIMATION_AIR_JUMP: StringName = &"air_jump"
const ANIMATION_AIR_LAND: StringName = &"air_jump_anticipation"

const BLEND_TIME: float = 0.2

const DUMMY_TURN_SPEED: float = 0.1
const DUMMY_POSITION_OFFSET: float = 0.5
const DUMMY_POSITION_MIN_DIRECTION: float = 0.001
const DUMMY_POSITION_SNAP_OFFSET_Y: float = 0.5
const DUMMY_POSITION_SNAP_DEPTH: float = 20.0

const DUMMY_HEAD_LOOK_AT_BONE_NAME: StringName = &"head"
const DUMMY_HEAD_LOOK_AT_MAX_ANGLE_DEGREES: float = 90.0
const DUMMY_HEAD_LOOK_AT_RETARGET_DURATION: float = 0.15

const ANIMATION_SPEED_IDLE: float = 1.0
const ANIMATION_SPEED_MOVE_WALK: float = 0.8
const ANIMATION_SPEED_MOVE_NORMAL: float = 1.2
const ANIMATION_SPEED_MOVE_RUN: float = 0.75
const ANIMATION_SPEED_AIR_JUMP: float = 0.75
const ANIMATION_SPEED_AIR_LAND: float = 1.0
#endregion

#region Exports
@export var player: PlayerController
#endregion

#region Public References
@onready var mannequin := %Mannequin as Node3D
@onready var mannequin_root := mannequin.get_node(^"root") as Node3D
@onready var mannequin_skeleton := mannequin_root.get_node(^"Skeleton3D") as Skeleton3D
@onready var mannequin_mesh := mannequin_skeleton.get_node(^"body_001") as MeshInstance3D
@onready var mannequin_animations := mannequin.get_node(^"AnimationPlayer") as AnimationPlayer
#endregion

#region Private Variables
var _is_valid: bool
var _is_dummy: bool
var _is_shadows_only: bool

var _dummy_initial_transform: Transform3D
var _dummy_head_look_at_modifier: LookAtModifier3D

var _animation_air_jump_played: bool
var _animation_air_land_played: bool
var _animation_locomotion_enabled: bool = true
#endregion

#region Public Methods
static func instantiate_as_dummy(player_reference: PlayerController) -> PlayerControllerModel:
	if player_reference == null:
		push_error("No PlayerController reference was provided!")
		return null
	
	var pack := load(PACK_PATH) as PackedScene
	
	if pack == null or not pack.can_instantiate():
		push_error("PlayerControllerModel could not be loaded from path: %s!" % PACK_PATH)
		return null
	
	var instance := pack.instantiate() as PlayerControllerModel
	
	if instance == null:
		push_error("PlayerControllerModel could not be instantiated from path: %s!" % PACK_PATH)
		return null
	
	var initial_transform: Transform3D = player_reference.model.global_transform
	var movement_direction: Vector3 = Vector3(
		player_reference.velocity.x, 0.0, player_reference.velocity.z
		)
	
	if not movement_direction.is_zero_approx():
		initial_transform.basis = Basis.looking_at(movement_direction, Vector3.UP)
	
	instance.player = player_reference
	instance._dummy_initial_transform = initial_transform
	instance._is_dummy = true
	
	return instance


func set_materials(material_type: MaterialType, shadows_only: bool = false) -> void:
	var material_base: StandardMaterial3D
	var material_misc: StandardMaterial3D
	var material_accent: StandardMaterial3D
	
	match material_type:
		MaterialType.INTERIOR:
			material_base = Resources.MAT_PLAYER_BASE_INTERIOR
			material_misc = Resources.MAT_PLAYER_MISC_ALL
			material_accent = Resources.MAT_PLAYER_ACCENT_INTERIOR
		
		MaterialType.EXTERIOR:
			material_base = Resources.MAT_PLAYER_BASE_EXTERIOR
			material_misc = Resources.MAT_PLAYER_MISC_ALL
			material_accent = Resources.MAT_PLAYER_ACCENT_EXTERIOR
	
	_is_shadows_only = shadows_only
	mannequin_mesh.cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		if shadows_only
		else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		)
	_apply_materials(material_base, material_misc, material_accent)
#endregion

#region Private Methods
func _ready() -> void:
	if player == null:
		push_error("No PlayerController reference was provided!")
		return
	
	for animation_name: StringName in [
		ANIMATION_IDLE, ANIMATION_WALK, ANIMATION_RUN
		] as Array[StringName]:
			mannequin_animations.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
	
	if _is_dummy and not Engine.is_editor_hint():
		_update_dummy()
	
	_is_valid = true


func _physics_process(delta: float) -> void:
	if not _is_valid:
		return
	
	if _is_dummy:
		_update_dummy_rotation(delta)
	
	else:
		_process_animations()


func _process_animations() -> void:
	if player.is_grounded():
		if _animation_air_jump_played:
			if _is_shadows_only:
				_animation_air_jump_played = false
				_animation_locomotion_enabled = true
			
			else:
				var func_on_animation_finished: Callable = func(_anim_name: StringName) -> void:
					_animation_locomotion_enabled = true
				
				_animation_locomotion_enabled = false
				_animation_air_jump_played = false
				
				mannequin_animations.animation_finished.connect(
					func_on_animation_finished, CONNECT_ONE_SHOT
					)
				_play_animation(ANIMATION_AIR_LAND, ANIMATION_SPEED_AIR_LAND)
		
		if _animation_locomotion_enabled:
			if player.is_moving():
				match player.get_move_type():
					FPSControllerData.MoveType.WALK:
						_play_animation(ANIMATION_WALK, ANIMATION_SPEED_MOVE_WALK)
					
					FPSControllerData.MoveType.NORMAL:
						_play_animation(ANIMATION_WALK, ANIMATION_SPEED_MOVE_NORMAL)
					
					FPSControllerData.MoveType.RUN:
						_play_animation(ANIMATION_RUN, ANIMATION_SPEED_MOVE_RUN)
			
			else:
				_play_animation(ANIMATION_IDLE, ANIMATION_SPEED_IDLE)
	
	else:
		if not _animation_air_jump_played:
			_play_animation(ANIMATION_AIR_JUMP, ANIMATION_SPEED_AIR_JUMP)
			_animation_air_land_played = false
			_animation_air_jump_played = true


func _update_dummy() -> void:
	_update_dummy_head_look()
	_update_dummy_transform()
	_play_animation(ANIMATION_IDLE, ANIMATION_SPEED_IDLE)


func _update_dummy_transform() -> void:
	global_transform = _dummy_initial_transform
	_update_dummy_position()
	_update_dummy_rotation(0.0, true)


func _update_dummy_rotation(delta: float, instant: bool = false) -> void:
	var target_position: Vector3 = player.global_position
	
	target_position.y = global_position.y
	
	if not global_position.is_equal_approx(target_position):
		var direction: Vector3 = global_position.direction_to(target_position)
		var angle: float = atan2(-direction.x, -direction.z)
		
		rotation.y = (
			angle if instant else lerp_angle(rotation.y, angle, DUMMY_TURN_SPEED * delta)
			)


func _update_dummy_position() -> void:
	var player_backward_direction: Vector3 = global_basis.z
	player_backward_direction.y = 0.0
	
	if player_backward_direction.length_squared() > DUMMY_POSITION_MIN_DIRECTION:
		player_backward_direction = player_backward_direction.normalized()
		global_position += player_backward_direction * DUMMY_POSITION_OFFSET
	
	var ray_start: Vector3 = Vector3(
		global_position.x,
		player.global_position.y + DUMMY_POSITION_SNAP_OFFSET_Y,
		global_position.z
		)
	var ray_end: Vector3 = ray_start + Vector3.DOWN * DUMMY_POSITION_SNAP_DEPTH
	var intersected_ray: IntersectedRay = IntersectedRay.cast(
		Hub.direct_space_state, ray_start, ray_end, [player.get_rid()]
		)
	
	if intersected_ray.is_valid():
		global_position.y = intersected_ray.get_position().y


func _update_dummy_head_look() -> void:
	var max_angle: float = deg_to_rad(DUMMY_HEAD_LOOK_AT_MAX_ANGLE_DEGREES)
	
	_dummy_head_look_at_modifier = LookAtModifier3D.new()
	_dummy_head_look_at_modifier.bone_name = DUMMY_HEAD_LOOK_AT_BONE_NAME
	_dummy_head_look_at_modifier.forward_axis = SkeletonModifier3D.BONE_AXIS_PLUS_Z
	_dummy_head_look_at_modifier.primary_rotation_axis = Vector3.AXIS_Y
	_dummy_head_look_at_modifier.use_secondary_rotation = true
	_dummy_head_look_at_modifier.use_angle_limitation = true
	_dummy_head_look_at_modifier.symmetry_limitation = true
	_dummy_head_look_at_modifier.primary_limit_angle = max_angle
	_dummy_head_look_at_modifier.secondary_limit_angle = max_angle
	_dummy_head_look_at_modifier.duration = DUMMY_HEAD_LOOK_AT_RETARGET_DURATION
	_dummy_head_look_at_modifier.active = true
	_dummy_head_look_at_modifier.target_node = player.camera.get_path()
	
	mannequin_skeleton.add_child(_dummy_head_look_at_modifier)


func _apply_materials(
	base: StandardMaterial3D, misc: StandardMaterial3D, accent: StandardMaterial3D
	) -> void:
		mannequin_mesh.set_surface_override_material(0, base)
		mannequin_mesh.set_surface_override_material(1, misc)
		mannequin_mesh.set_surface_override_material(2, accent)


func _play_animation(animation_name: StringName, speed_scale: float = 1.0) -> void:
	mannequin_animations.speed_scale = speed_scale
	
	if mannequin_animations.current_animation != animation_name:
		mannequin_animations.play(animation_name, BLEND_TIME)
#endregion
