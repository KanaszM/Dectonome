class_name MapPresets extends RefCounted

#region Constants
const TEST_1: String = "uid://cp62ds6vxvobl"
const ALPHA_1: String = "uid://dwdt1n8ymwbbt"
#endregion

#region Public Methods
static func get_map_preset_instance(map_preset_uid: String) -> MapPreset:
	map_preset_uid = map_preset_uid.strip_edges()
	
	if map_preset_uid.is_empty():
		push_error("The provided map preset UID is empty!")
		return null
	
	var map_preset_pack := load(map_preset_uid) as PackedScene
	
	if map_preset_pack == null:
		push_error("Could not load the map preset with UID: %s!" % map_preset_uid)
		return null
	
	if not map_preset_pack.can_instantiate():
		push_error("The map preset with UID: %s, cannot be instantiated!" % map_preset_uid)
		return null
	
	var map_preset_instance := map_preset_pack.instantiate() as MapPreset
	
	if map_preset_instance == null:
		push_error("The map preset with UID: %s, could not be instantiated!" % map_preset_uid)
		return null
	
	return map_preset_instance
#endregion
