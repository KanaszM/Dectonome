@tool
class_name MapPropWallDetail1 extends STContainer

#region Constants
const DEFAULT_TEXTURE: CompressedTexture2D = preload("uid://8rssv0horsrp")
const DEFAULT_SCALE: Vector3 = Vector3(0.5, 0.5, 1.0)
#endregion

#region Exports
@export_range(0.0, 100.0, 0.001, "or_greater") var height: float = 1.0
@export_range(0.0, 100.0, 0.001, "or_greater") var length_back: float = 32.0
@export_range(0.0, 100.0, 0.001, "or_greater") var length_front: float = 24.0
@export_range(0.0, 100.0, 0.001, "or_greater") var length_offset: float
@export_range(0.0, 100.0, 0.001, "or_greater") var thickness: float = 4.0
@export_color_no_alpha var color: Color = Color("00493d")
#endregion

#region Public References
@onready var poly := %Poly as STPolygon
#endregion

#region Public Methods
func build() -> void:
	#region Geometry Setup
	poly.polygon = PackedVector2Array([
		Vector2(-(length_back + length_offset), 0.0),
		Vector2(-(length_front + length_offset), thickness),
		Vector2(length_front + length_offset, thickness),
		Vector2(length_back + length_offset, 0.0),
		])
	
	poly.data.geometry_height = height
	poly.data.geometry_distance = -(height / 2.0)
	#endregion
	
	#region Materials Setup
	var override_material: StandardMaterial3D = StandardMaterial3D.new()
	var sides_material: StandardMaterial3D = StandardMaterial3D.new()
	var materials: STPolygonMaterials = STPolygonMaterials.new()
	
	override_material.albedo_color = Color.BLACK
	
	sides_material.albedo_texture = DEFAULT_TEXTURE
	sides_material.albedo_color = color
	sides_material.uv1_scale = DEFAULT_SCALE
	
	materials.override_apply_to_top = true
	materials.override_apply_to_bottom = true
	materials.override_material = override_material
	materials.sides_material = sides_material
	poly.materials = materials
	#endregion
	
	super.build()
#endregion
