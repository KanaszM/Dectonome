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


static func get_instance(type: Type) -> MapPreset:
	if not type in PACK_PATHS:
		push_error(
			"Pack path does not exist for map preset of type: %s!"
			% UtilsSystem.enum_to_str_capizalized(Type, type)
			)
		return null
	
	var path: String = PACK_PATHS[type]
	var pack := load(path) as PackedScene
	
	if pack == null:
		push_error("Could not load the map preset at path: %s!" % path)
		return null
	
	if not pack.can_instantiate():
		push_error("The map preset at path: %s, cannot be instantiated!" % path)
		return null
	
	var instance := pack.instantiate() as MapPreset
	
	if instance == null:
		push_error("The map preset at path: %s, could not be instantiated!" % path)
		return null
	
	if not type in Hub.profile.map_data:
		Hub.profile.map_data[type] = MapPresets.get_profile_map_data(type)
	
	instance._type = type
	
	return instance
#endregion
