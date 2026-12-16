class_name UIScene extends Control

#region Enums
enum Type {
	NONE,
	MAP_ENTER,
	}
#endregion

#region Signals
signal update_completed(state: bool)
#endregion

#region Private Variables
var _type: Type
var _is_valid: bool
#endregion

#region Public Methods
func is_valid() -> bool:
	return _is_valid


func get_type() -> Type:
	return _type


func update() -> void:
	var func_on_result: Callable = func(state: bool, error_message: String = "") -> void:
		if not error_message.is_empty():
			push_error("UIScene %s :: %s" % [
				UtilsSystem.enum_to_str_capizalized(MapPresets.Type, _type), error_message
				])
		
		_is_valid = state
		update_completed.emit(state)
	
	if not _update():
		func_on_result.call(false, "Local update failed!")
		return
	
	if _type == Type.NONE:
		func_on_result.call(false, "Type cannot be NONE!")
		return
	
	func_on_result.call(true)
#endregion

#region Private Variables
func _ready() -> void:
	pass
#endregion

#region Abstract Methods
func _update() -> bool:
	return false
#endregion
