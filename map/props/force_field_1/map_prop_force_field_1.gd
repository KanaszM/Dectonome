@tool
class_name MapPropForceField1 extends STWall

#region Constants
const SHADER: Shader = preload("uid://chrnegpuea3n1")

const SHADER_PARAM_TEXTURE: StringName = &"tex"
const SHADER_PARAM_TILING: StringName = &"tilling"
const SHADER_PARAM_MODULATE_COLOR: StringName = &"modulate_color"
const SHADER_PARAM_EMISSION_ENERGY_MULTIPLIER: StringName = &"emission_energy_multiplier"
const SHADER_PARAM_ROTATION_SPEED: StringName = &"rotation_speed"
const SHADER_PARAM_MOVEMENT_SPEED: StringName = &"movement_speed"
const SHADER_PARAM_MAX_RADIUS: StringName = &"max_radius"
const SHADER_PARAM_MIN_RADIUS: StringName = &"min_radius"
const SHADER_PARAM_SCALE: StringName = &"scale"

const SHADER_PARAM_PATH_MIN_RADIUS: NodePath = ^"_material:shader_parameter/min_radius"

const SHADER_VALUE_TILING: Vector2i = Vector2i(2, 1)
#endregion

#region Exports
@export var state: bool = true
@export var animated: bool = true
@export_range(0.0, 2.0, 0.001, "or_greater") var activated_speed_multiplier: float
@export_range(0.0, 2.0, 0.001, "or_greater") var deactivated_speed_multiplier: float = 0.5

@export_group("Shader", "shader_")
@export var shader_texture: CompressedTexture2D
@export var shader_color: Color = Color("13c4f4a3")
@export_range(0.0, 10.0, 0.01) var shader_emission_energy: float = 4.0
@export_range(0.0, 10.0, 0.01, "or_greater") var shader_rotation_speed: float = 0.1
@export_range(0.0, 10.0, 0.01, "or_greater") var shader_movement_speed: float = 0.15
@export var shader_scale: Vector2 = Vector2(1.0, 0.5)
#endregion

#region Private Variables
var _material: ShaderMaterial
var _tween: Tween
#endregion

#region Public Methods
func build() -> void:
	if is_instance_valid(_tween) and _tween.is_running():
		return
	
	#region Shader Material Setup
	_material.set_shader_parameter(SHADER_PARAM_TEXTURE, shader_texture)
	_material.set_shader_parameter(SHADER_PARAM_TILING, SHADER_VALUE_TILING)
	_material.set_shader_parameter(SHADER_PARAM_MODULATE_COLOR, shader_color)
	_material.set_shader_parameter(SHADER_PARAM_EMISSION_ENERGY_MULTIPLIER, shader_emission_energy)
	_material.set_shader_parameter(SHADER_PARAM_ROTATION_SPEED, shader_rotation_speed)
	_material.set_shader_parameter(SHADER_PARAM_MOVEMENT_SPEED, shader_movement_speed)
	_material.set_shader_parameter(SHADER_PARAM_MIN_RADIUS, float(state))
	_material.set_shader_parameter(SHADER_PARAM_SCALE, shader_scale)
	#endregion
	
	#region Data Update
	data.collision_enabled = state
	#endregion
	
	super.build()
	_animate_tween()
#endregion

#region Private Methods
func _ready() -> void:
	_material = ShaderMaterial.new()
	_material.shader = SHADER.duplicate() as Shader
	
	materials = STWallMaterials.new()
	materials.override_material = _material
	materials.override_apply_to_front = true
	materials.override_apply_to_back = true
	materials.override_tile_horizontal = false
	materials.override_tile_vertical = false
	
	super._ready()


func _animate_tween() -> void:
	if is_instance_valid(_tween):
		_tween.kill()
		_tween = null
	
	var value: float = float(not state)
	
	if not animated:
		_material.set_shader_parameter(SHADER_PARAM_MIN_RADIUS, value)
		return
	
	var duration: float = (
		value + (deactivated_speed_multiplier if state else activated_speed_multiplier)
		)
	
	var func_method: Callable = func(method_value: float) -> void:
		_material.set_shader_parameter(SHADER_PARAM_MIN_RADIUS, method_value)
	
	_tween = create_tween()
	_tween.tween_method(
		func_method, float(state), value, duration
		).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	
	#_tween.tween_property(
		#self, SHADER_PARAM_PATH_MIN_RADIUS, value, duration,
		#).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	#_tween.parallel().tween_property(
		#light,
		#^"light_energy",
		#0.0 if state else data.light_base_energy,
		#duration
		#).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
#endregion
