@tool
class_name MapAnimatorWind extends Node

#region Constants
const MIN_SPEED: float = 0.001
#endregion

#region Exports
@export var node: Node3D
@export var enabled: bool = true
@export var enabled_in_editor: bool
@export var direction: Vector3 = Vector3.RIGHT
@export_range(0.0, 45.0, 0.001, "or_greater", "degrees") var strength: float = 4.0
@export_range(0.0, 10.0, 0.001, "or_greater") var speed: float = 1.0
@export_range(0.0, 1.0, 0.001) var turbulence: float = 0.35
@export_range(0.0, 1.0, 0.001) var randomness: float = 0.5
#endregion

#region Private Variables
var _tween: Tween
var _half_turbulance: float
#endregion

#region Public Methods
func update() -> void:
	if node == null:
		return
	
	if not enabled_in_editor and Engine.is_editor_hint():
		return
	
	if is_instance_valid(_tween):
		_tween.kill()
	
	if not enabled:
		node.rotation = Vector3.ZERO
		return
	
	_half_turbulance = turbulence / 2.0
	_animate()
#endregion

#region Private Methods
func _animate() -> void:
	var wind_direction: Vector3 = (
		direction.normalized() if not direction.is_zero_approx() else Vector3.RIGHT
		)
	var random_axis: Vector3 = Vector3(
		randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)
		)
	var gust_axis: Vector3 = (wind_direction + random_axis * randomness).normalized()
	var gust_angle: float = deg_to_rad(strength) * randf_range(0.4, 1.0)
	var gust_rotation: Vector3 = gust_axis * gust_angle
	var gust_duration: float = (1.0 / maxf(MIN_SPEED, speed)) * randf_range(
		1.0 - _half_turbulance, 1.0 + _half_turbulance
		)
	
	_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(node, ^"rotation", gust_rotation, gust_duration)
	_tween.tween_callback(_animate)
#endregion
