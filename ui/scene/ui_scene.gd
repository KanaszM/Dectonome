class_name UIScene extends Control

#region Signals
signal updated(state: bool)
#endregion

#region Private Variables
var _type: UIScenes.Type
var _is_valid: bool
#endregion

#region Public Methods
func get_type() -> UIScenes.Type:
	return _type


func is_valid() -> bool:
	return _is_valid


func update() -> void:
	var func_on_result: Callable = func(state: bool, error_message: String = "") -> void:
		if not error_message.is_empty():
			push_error("UIScene %s :: %s" % [
				UtilsSystem.enum_to_str_capizalized(MapPresets.Type, _type), error_message
				])
		
		_is_valid = state
		updated.emit(state)
	
	if not _update():
		func_on_result.call(false, "Local update failed!")
		return
	
	func_on_result.call(true)
#endregion

#region Private Methods
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
#endregion

#region Abstract Methods
func _update() -> bool:
	return false
#endregion
