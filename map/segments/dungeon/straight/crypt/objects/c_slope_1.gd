@tool
extends STContainer

#region Public References
@onready var slope_1 := %Slope1 as STSlope
#endregion

#region Public Methods
func build() -> void:
	var height: float = randf_range(1.0, MapSegment.WALL_MAX_HEIGHT_HALF)
	var slope: float = randf_range(-1.0, 1.0)
	
	slope_1.data.geometry_curve_value = slope
	slope_1.data.geometry_distance = MapSegment.WALL_MAX_HEIGHT - height
	slope_1.data.geometry_height = height
	
	super.build()
#endregion
