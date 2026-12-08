class_name MapPresets extends RefCounted

#region Constants
const ALPHA_1: String = "res://map/presets/alpha_1/map_alpha_1.tscn"
#endregion

#region Public Methods
static func get_map_preset_instance(map_preset_path: String) -> MapPreset:
	map_preset_path = map_preset_path.strip_edges()
	
	if map_preset_path.is_empty():
		push_error("The provided map preset path is empty!")
		return null
	
	var map_preset_pack := load(map_preset_path) as PackedScene
	
	if map_preset_pack == null:
		push_error("Could not load the map preset at path: %s!" % map_preset_path)
		return null
	
	if not map_preset_pack.can_instantiate():
		push_error("The map preset at path: %s, cannot be instantiated!" % map_preset_path)
		return null
	
	var map_preset_instance := map_preset_pack.instantiate() as MapPreset
	
	if map_preset_instance == null:
		push_error("The map preset at path: %s, could not be instantiated!" % map_preset_path)
		return null
	
	return map_preset_instance
#endregion
