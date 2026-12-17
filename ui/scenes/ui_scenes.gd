class_name UIScenes extends RefCounted

#region Enums
enum Type {
	MENU_SESSION,
	}
#endregion

#region Constants
const PACK_PATHS: Dictionary[Type, String] = {
	Type.MENU_SESSION: "res://ui/scenes/session_menu/ui_scene_session_menu.tscn",
	}
#endregion

#region Public Methods
static func get_instance(type: Type) -> UIScene:
	if not type in PACK_PATHS:
		push_error(
			"Pack path does not exist for UI scene of type: %s!"
			% UtilsSystem.enum_to_str_capizalized(Type, type)
			)
		return null
	
	var path: String = PACK_PATHS[type]
	var pack := load(path) as PackedScene
	
	if pack == null:
		push_error("Could not load the UI scene at path: %s!" % path)
		return null
	
	if not pack.can_instantiate():
		push_error("The UI scene at path: %s, cannot be instantiated!" % path)
		return null
	
	var instance := pack.instantiate() as UIScene
	
	if instance == null:
		push_error("The UI scene at path: %s, could not be instantiated!" % path)
		return null
	
	instance._type = type
	
	return instance
#endregion
