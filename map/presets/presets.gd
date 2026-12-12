class_name MapPresets extends RefCounted

#region Enums
enum Type {
	ALPHA_1,
	}
#endregion

#region Constants
const PACK_PATHS: Dictionary[Type, String] = {
	Type.ALPHA_1: "res://map/presets/alpha_1/map_alpha_1.tscn",
	}
#endregion

#region Public Methods
static func get_profile_map_data(type: Type) -> ProfileMapData:
	match type:
		MapPresets.Type.ALPHA_1: return MapAlpha1Data.new() as MapAlpha1Data
		_: return null


static func get_map_preset_instance(type: Type) -> MapPreset:
	if not type in PACK_PATHS:
		push_error(
			"Pack path does not exist for Map Preset of type: %s!"
			% UtilsSystem.enum_to_str_capizalized(Type, type)
			)
		return null
	
	var map_preset_path: String = PACK_PATHS[type]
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
	
	if not type in Hub.profile.map_data:
		Hub.profile.map_data[type] = MapPresets.get_profile_map_data(type)
	
	map_preset_instance._type = type
	
	return map_preset_instance
#endregion
