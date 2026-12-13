class_name Resources extends RefCounted

#region Materials
const MAT_PLAYER_ACCENT_EXTERIOR: StandardMaterial3D = preload(
	"res://resources/materials/standard/mat_player_accent_exterior.tres"
	)
const MAT_PLAYER_ACCENT_INTERIOR: StandardMaterial3D = preload(
	"res://resources/materials/standard/mat_player_accent_interior.tres"
	)
const MAT_PLAYER_BASE_EXTERIOR: StandardMaterial3D = preload(
	"res://resources/materials/standard/mat_player_base_exterior.tres"
	)
const MAT_PLAYER_BASE_INTERIOR: StandardMaterial3D = preload(
	"res://resources/materials/standard/mat_player_base_interior.tres"
	)
const MAT_PLAYER_MISC_ALL: StandardMaterial3D = preload(
	"res://resources/materials/standard/mat_player_misc_all.tres"
	)
#endregion

#region Shaders (Spatial)
const SHD_SPATIAL_FORCE_FIELD_1: Shader = preload(
	"res://resources/shaders/spatial/shd_spatial_force_field_1.gdshader"
	)
#endregion

#region Textures (Pattern)
const TXT_PATTERN_11: CompressedTexture2D = preload(
	"res://resources/textures/patterns/txt_pattern_11.png"
	)
const TXT_PATTERN_12: CompressedTexture2D = preload(
	"res://resources/textures/patterns/txt_pattern_12.png"
	)
#endregion
