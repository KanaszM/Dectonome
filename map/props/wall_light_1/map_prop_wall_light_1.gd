@tool
class_name MapPropWallLight1 extends STContainer

#region Exports
@export_range(0.0, 100.0, 0.001, "or_greater") var length: float = 1.5
@export_range(0.0, 100.0, 0.001, "or_greater") var energy: float = 3.5
@export_range(0.0, 100.0, 0.001, "or_greater") var size: float = 4.0
@export_range(0.0, 100.0, 0.001, "or_greater") var distance: float = 0.6
@export_color_no_alpha var color: Color = Color("ce00ff")
#endregion

#region Public References
@onready var light_2d := %Light2D as STPolygon
@onready var light_3d := %Light3D as OmniLight3D

@onready var anchor := %Anchor as STAnchor3D
#endregion

#region Public Methods
func build() -> void:
	#region Geometry Setup
	light_2d.data.geometry_height = length
	anchor.height_offset = length / 2.0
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
	light_2d.materials = materials
	#endregion
	
	#region Light Setup
	light_3d.omni_range = size
	light_3d.light_color = color
	light_3d.light_energy = energy
	light_3d.position.z = distance
	#endregion
	
	#region Editor Setup
	light_2d.color = color
	#endregion
	
	super.build()
#endregion
