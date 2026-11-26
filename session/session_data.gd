class_name SessionData extends Resource

#region Map
var map_level: Map.Level
var map_biome: Map.Biome
var map_index: int: set = _set_map_index
var map_size: int: set = _set_map_size
#endregion

#region Public Methods
func get_clamped_index(index: int) -> int:
	return clampi(index, 0, map_size - 1)
#endregion

#region Private Methods
func _set_map_index(value: int) -> void:
	map_index = maxi(value, 0)


func _set_map_size(value: int) -> void:
	map_size = clampi(value, Map.MIN_SEGMENTS_COUNT, Map.MAX_SEGMENTS_COUNT)
#endregion
