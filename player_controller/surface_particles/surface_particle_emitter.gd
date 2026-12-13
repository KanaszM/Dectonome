class_name SurfaceParticleEmitter extends Node3D

#region Enums
#endregion

#region Constants
const MIN_EFFECT_SCALE: float = 0.1
const MAX_EFFECT_SCALE: float = 3.0
#endregion

#region Signals
#endregion

#region Exports
@export var wind_direction: Vector3 = Vector3(1.0, 0.0, 0.0)
@export_range(0.0, 20.0, 0.1) var wind_force: float = 2.5
@export_range(0.0, 9.8, 0.1) var gravity_strength: float = 0.8
#endregion

#region Public References
@onready var particles: GPUParticles3D = %Particles
#endregion

#region Public Variables
#endregion

#region Private Variables
#endregion

#region Public Methods
func emit_burst(surface_normal: Vector3, effect_scale: float = 1.0) -> void:
	var normalized_normal: Vector3 = surface_normal.normalized()
	var wind_tangent: Vector3
	var forward_axis: Vector3
	var emitter_position: Vector3 = global_position
	var process_material: ParticleProcessMaterial = (
		particles.process_material as ParticleProcessMaterial
		)
	
	if process_material == null:
		return

	if normalized_normal.is_zero_approx():
		normalized_normal = Vector3.UP

	wind_tangent = wind_direction - (
		normalized_normal * wind_direction.dot(normalized_normal)
		)
	
	if wind_tangent.is_zero_approx():
		wind_tangent = Vector3.UP.cross(normalized_normal)
	
	if wind_tangent.is_zero_approx():
		wind_tangent = Vector3.RIGHT
	
	wind_tangent = wind_tangent.normalized()
	forward_axis = wind_tangent.cross(normalized_normal).normalized()
	global_transform = Transform3D(
		Basis(wind_tangent, normalized_normal, forward_axis), emitter_position
		)
	scale = Vector3.ONE * clampf(effect_scale, MIN_EFFECT_SCALE, MAX_EFFECT_SCALE)
	process_material = process_material.duplicate() as ParticleProcessMaterial
	process_material.gravity = Vector3(
		maxf(0.0, wind_force), -maxf(0.0, gravity_strength), 0.0
		)
	particles.process_material = process_material
	particles.emitting = true
	particles.restart()
	
	await particles.finished
	queue_free()
#endregion

#region Private Methods
#endregion

#region Public SubClasses
#endregion

#region Private SubClasses
#endregion
