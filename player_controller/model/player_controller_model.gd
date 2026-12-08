class_name PlayerControllerModel extends Node3D

#region Constants
const PACK_PATH: String = "res://player_controller/model/player_controller_model.tscn"

const ANIMATION_IDLE: StringName = &"idle"
const ANIMATION_WALK: StringName = &"walk"
const ANIMATION_RUN: StringName = &"run"
const ANIMATION_AIR_JUMP: StringName = &"air_jump"
const ANIMATION_AIR_LAND: StringName = &"air_jump_anticipation"
const ANIMATIONS_LOOPED: Array[StringName] = [
	ANIMATION_IDLE, ANIMATION_WALK, ANIMATION_RUN,
	]

const BLEND_TIME: float = 0.2

const DUMMY_TURN_SPEED: float = 1.5
const DUMMY_POSITION_OFFSET: float = 1.0
const DUMMY_POSITION_MIN_DIRECTION: float = 0.001
const DUMMY_POSITION_SNAP_OFFSET_Y: float = 0.5
const DUMMY_POSITION_SNAP_DEPTH: float = 20.0

const ANIMATION_SPEED_IDLE: float = 1.0
const ANIMATION_SPEED_MOVE_WALK: float = 0.8
const ANIMATION_SPEED_MOVE_NORMAL: float = 1.2
const ANIMATION_SPEED_MOVE_RUN: float = 0.75
const ANIMATION_SPEED_AIR_JUMP: float = 0.75
const ANIMATION_SPEED_AIR_LAND: float = 1.0
#endregion

#region Public References
@onready var mannequin := %Mannequin as Node3D
@onready var mannequin_animation_player := mannequin.get_node(^"AnimationPlayer") as AnimationPlayer
@onready var mannequin_mesh := mannequin.get_node(^"root/Skeleton3D/body_001") as MeshInstance3D

@onready var material_azul := mannequin_mesh.mesh.surface_get_material(0) as StandardMaterial3D
@onready var material_negro := mannequin_mesh.mesh.surface_get_material(1) as StandardMaterial3D
@onready var material_blanco := mannequin_mesh.mesh.surface_get_material(2) as StandardMaterial3D
#endregion

#region Private Variables
var _controller: PlayerController

var _is_dummy: bool
var _initial_dummy_transform: Transform3D

var _animation_air_jump_played: bool
var _animation_air_land_played: bool
var _can_animate_locomotion: bool
#endregion

#region Public Methods
static func instantiate_as_dummy(
	initial_dummy_transform: Transform3D = Transform3D.IDENTITY
	) -> PlayerControllerModel:
		var pack := load(PACK_PATH) as PackedScene
		
		if pack == null or not pack.can_instantiate():
			push_error("PlayerControllerModel could not be loaded from path: %s!" % PACK_PATH)
			return null
		
		var instance := pack.instantiate() as PlayerControllerModel
		
		if instance == null:
			push_error("PlayerControllerModel could not be instantiated from path: %s!" % PACK_PATH)
			return null
		
		instance._is_dummy = true
		instance._initial_dummy_transform = initial_dummy_transform
		
		return instance


func update() -> void:
	set_physics_process(false)
	_controller = Player.get_current_player_controller()
	
	#region Update Animations
	for looped_animation_name: StringName in ANIMATIONS_LOOPED:
		mannequin_animation_player.get_animation(
			looped_animation_name
			).loop_mode = Animation.LOOP_LINEAR
	#endregion
	
	if _is_dummy:
		_update_dummy_rotation()
		_update_dummy_position()
		_play_animation(ANIMATION_IDLE, ANIMATION_SPEED_IDLE)
	
	set_physics_process(true)
	_physics_process(0.0)
#endregion

#region Private Methods
func _ready() -> void:
	set_physics_process(false)
	
	if _is_dummy:
		transform = _initial_dummy_transform
		update()


func _physics_process(delta: float) -> void:
	if _is_dummy:
		_process_dummy(delta)
	
	else:
		_process_player()


func _process_player() -> void:
	if _controller.is_grounded():
		if _animation_air_jump_played:
			var func_on_animation_finished: Callable = func(_anim_name: StringName) -> void:
				_can_animate_locomotion = true
			
			_can_animate_locomotion = false
			_animation_air_jump_played = false
			
			mannequin_animation_player.animation_finished.connect(
				func_on_animation_finished, CONNECT_ONE_SHOT
				)
			_play_animation(ANIMATION_AIR_LAND, ANIMATION_SPEED_AIR_LAND)
		
		if _can_animate_locomotion:
			if _controller.is_moving():
				match _controller.get_move_type():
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


func _process_dummy(delta: float) -> void:
	_update_dummy_rotation(delta)


func _update_dummy_rotation(delta: float = 0.0) -> void:
	var target_position: Vector3 = _controller.global_position
	
	target_position.y = global_position.y
	
	if not global_position.is_equal_approx(target_position):
		var direction: Vector3 = global_position.direction_to(target_position)
		var angle: float = atan2(-direction.x, -direction.z)
		
		rotation.y = (
			angle if delta == 0.0 else lerp_angle(rotation.y, angle, DUMMY_TURN_SPEED * delta)
			)


func _update_dummy_position() -> void:
	var player_direction: Vector3 = _controller.global_position.direction_to(global_position)
	
	player_direction.y = 0.0
	
	if player_direction.length_squared() > DUMMY_POSITION_MIN_DIRECTION:
		player_direction = player_direction.normalized()
		global_position += player_direction * DUMMY_POSITION_OFFSET
	
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var ray_start: Vector3 = Vector3(
		global_position.x,
		_controller.global_position.y + DUMMY_POSITION_SNAP_OFFSET_Y,
		global_position.z
		)
	var ray_end: Vector3 = ray_start + Vector3.DOWN * DUMMY_POSITION_SNAP_DEPTH
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_start, ray_end)
	
	query.exclude = [_controller.get_rid()]
	
	var result: Dictionary = space_state.intersect_ray(query)
	
	if not result.is_empty():
		global_position.y = result.position.y


func _play_animation(animation_name: StringName, speed_scale: float = 1.0) -> void:
	mannequin_animation_player.speed_scale = speed_scale
	
	if mannequin_animation_player.current_animation != animation_name:
		mannequin_animation_player.play(animation_name, BLEND_TIME)
#endregion
