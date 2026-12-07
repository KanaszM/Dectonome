class_name PlayerControllerModel extends Node3D

#region Constants
const ANIMATION_IDLE: StringName = &"idle"
const ANIMATION_WALK: StringName = &"walk"
const ANIMATION_RUN: StringName = &"run"
const ANIMATION_AIR_LAND: StringName = &"air_jump_anticipation"
const ANIMATION_AIR_JUMP: StringName = &"air_jump"
const ANIMATIONS_LOOPED: Array[StringName] = [
	ANIMATION_IDLE, ANIMATION_WALK, ANIMATION_RUN,
	]

const BLEND_TIME: float = 0.2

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
var _controller: FPSController

var _animation_air_jump_played: bool
var _animation_air_land_played: bool
var _can_animate_locomotion: bool
#endregion

#region Public Methods
func update(controller: FPSController) -> void:
	set_physics_process(false)
	
	if controller == null:
		push_error("FPSController reference not provided!")
		return
	
	_controller = controller
	
	#region Update Animations
	for looped_animation_name: StringName in ANIMATIONS_LOOPED:
		mannequin_animation_player.get_animation(
			looped_animation_name
			).loop_mode = Animation.LOOP_LINEAR
	#endregion
	
	set_physics_process(true)
	_physics_process(0.0)
#endregion

#region Private Methods
func _ready() -> void:
	set_physics_process(false)


func _physics_process(_delta: float) -> void:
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


func _play_animation(animation_name: StringName, speed_scale: float = 1.0) -> void:
	mannequin_animation_player.speed_scale = speed_scale
	
	if mannequin_animation_player.current_animation != animation_name:
		mannequin_animation_player.play(animation_name, BLEND_TIME)
#endregion
