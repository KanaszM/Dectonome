@tool
class_name MapPropGroundLight1 extends STContainer

#region Exports
@export_range(0.0, 100.0, 0.001, "or_greater") var length: float = 1.0
@export_range(0.0, 100.0, 0.001, "or_greater") var energy: float = 3.5
@export_range(0.0, 100.0, 0.001, "or_greater") var size: float = 4.0
@export_range(0.0, 100.0, 0.001, "or_greater") var distance: float = 0.3
@export_color_no_alpha var color: Color = Color("00efffff")

@export_group("Wind", "wind_")
@export var wind_enabled: bool = true
@export var wind_enabled_in_editor: bool
@export var wind_direction: Vector3 = Vector3.RIGHT
@export_range(0.0, 45.0, 0.001, "or_greater", "degrees") var wind_strength: float = 4.0
@export_range(0.0, 10.0, 0.001, "or_greater") var wind_speed: float = 1.0
@export_range(0.0, 1.0, 0.001) var wind_turbulence: float = 0.35
@export_range(0.0, 1.0, 0.001) var wind_randomness: float = 0.5
#endregion

#region Public References
@onready var animator_wind := %AnimatorWind as MapAnimatorWind
@onready var anchor := %Anchor as STAnchor3D
@onready var light_3d := %Light3D as OmniLight3D

@onready var poly_light_1 := %PolyLight1 as STPolygon
@onready var poly_light_2 := %PolyLight2 as STPolygon

@onready var slope_1 := %Slope1 as STSlope
@onready var slope_2 := %Slope2 as STSlope
@onready var slope_3 := %Slope3 as STSlope
@onready var slope_4 := %Slope4 as STSlope
#endregion

#region Public Methods
func build() -> void:
	#region Geometry Setup
	poly_light_1.data.geometry_distance = length
	slope_1.data.geometry_height = length
	#endregion
	
	#region Materials Setup
	var override_material: StandardMaterial3D = StandardMaterial3D.new()
	var materials: STPolygonMaterials = STPolygonMaterials.new()
	
	override_material.albedo_color = color
	override_material.emission_enabled = true
	override_material.emission = color
	override_material.emission_energy_multiplier = energy
	
	materials.override_apply_to_top = true
	materials.override_apply_to_bottom = true
	materials.override_apply_to_sides = true
	materials.override_material = override_material
	
	poly_light_1.materials = materials
	poly_light_2.materials = materials
	#endregion
	
	#region Light Setup
	light_3d.omni_range = size
	light_3d.light_color = color
	light_3d.light_energy = energy
	light_3d.position.y = 1.0 + height_offset + distance
	#endregion
	
	#region Editor Setup
	poly_light_1.color = color
	poly_light_2.color = color
	#endregion
	
	super.build()
	
	#region Wind Setup
	animator_wind.enabled = wind_enabled
	animator_wind.enabled_in_editor = wind_enabled_in_editor
	animator_wind.direction = wind_direction
	animator_wind.strength = wind_strength
	animator_wind.speed = wind_speed
	animator_wind.turbulence = wind_turbulence
	animator_wind.randomness = wind_randomness
	animator_wind.update()
	#endregion
#endregion
