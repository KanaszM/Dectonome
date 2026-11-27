class_name UIScene extends Control

#region Enums
enum Type {
	SESSION_RESET,
	}
#endregion

#region Constants
const PACKS: Dictionary[Type, PackedScene] = {
	Type.SESSION_RESET: preload("uid://cwm8pe3qgr2dr"),
	}
#endregion

#region Private Variable
var _type: Type
#endregion

#region Public Methods
static func get_types() -> Array[Type]:
	return Array(Type.values(), TYPE_INT, &"", null) as Array[Type]


static func type_to_str(flag: Type, replace_spaces: bool = true) -> String:
	return Utils.enum_to_str(Type, flag, true, replace_spaces)


static func instantiate(type: Type) -> UIScene:
	var pack: PackedScene = PACKS[type] if type in PACKS else null
	
	if pack == null or not pack.can_instantiate():
		push_error("PackedScene of UI scene of type: %s, is invalid!" % type_to_str(type))
		return null
	
	var instance := pack.instantiate() as UIScene
	
	if instance == null:
		push_error("UI scene of type: %s, could not be instantiated!" % type_to_str(type))
		return null
	
	instance._type = type
	
	return instance


func get_type() -> Type:
	return _type
#endregion
