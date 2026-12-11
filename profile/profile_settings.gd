class_name ProfileSettings extends ProfileData

#region Public References
var auto_save_on_checkpoints: bool = true
#endregion

#region Private Methods
func _init() -> void:
	_key = &"settings"
#endregion
