@tool
class_name MapPropFoliage1 extends Node3D

#region Constants
const SIZE_BOUNDS: Vector2 = Vector2(0.75, 1.0)
const DARKEN_BOUNDS: Vector2 = Vector2(0.25, 0.5)
const ALPHA_BOUNDS: Vector2 = Vector2(0.5, 0.75)

const COLOR: Color = Color.DARK_KHAKI
const HEIGHT_OFFSET: float = 0.1
const TEXTURES: Array[CompressedTexture2D] = [
	ResourcesFoliage.TXT_1,
	ResourcesFoliage.TXT_2,
	ResourcesFoliage.TXT_3,
	ResourcesFoliage.TXT_4,
	ResourcesFoliage.TXT_5,
	ResourcesFoliage.TXT_6,
	ResourcesFoliage.TXT_11,
	ResourcesFoliage.TXT_12,
	ResourcesFoliage.TXT_17,
	ResourcesFoliage.TXT_41,
	ResourcesFoliage.TXT_42,
	ResourcesFoliage.TXT_43,
	ResourcesFoliage.TXT_44,
	]
#endregion

#region Exports
@export_tool_button("Update") var editor_update: Callable = update
#endregion

#region Public References
@onready var animator_wind := %AnimatorWind as MapAnimatorWind
@onready var object := %Object as MeshInstance3D

var mesh: QuadMesh
var material: StandardMaterial3D
#endregion

#region Public Methods
func update() -> void:
	if not is_inside_tree():
		return
	
	#region Data Setup
	var size: Vector2 = Vector2.ONE * randf_range(SIZE_BOUNDS.x, SIZE_BOUNDS.y)
	var size_half_y: float = size.y / 2.0
	var texture: CompressedTexture2D = TEXTURES[randi() % TEXTURES.size()]
	var alpha: float = randf_range(ALPHA_BOUNDS.x, ALPHA_BOUNDS.y)
	var dark: float = randf_range(DARKEN_BOUNDS.x, DARKEN_BOUNDS.y)
	var color: Color = COLOR.darkened(dark)
	
	color.a = alpha
	#endregion
	
	#region Mesh Update
	if mesh == null:
		mesh = QuadMesh.new()
		object.mesh = mesh
	
	mesh.size = size
	#endregion
	
	#region Matarials Update
	if material == null:
		material = StandardMaterial3D.new()
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		material.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		mesh.material = material
	
	material.albedo_color = color
	material.albedo_texture = texture
	#endregion
	
	#region Objects Update
	object.position.y = size_half_y - HEIGHT_OFFSET
	#endregion
	
	#region Animator Update
	animator_wind.update()
	#endregion
#endregion

#region Private Methods
func _ready() -> void:
	update()
#endregion
