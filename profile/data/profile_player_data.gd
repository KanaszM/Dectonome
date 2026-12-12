class_name ProfilePlayerData extends ProfileData

#region Public References
var skill_unlocked_running: bool
var skill_unlocked_jumping: bool
#endregion

#region Private Methods
func _init() -> void:
	_key = &"player_data"
#endregion
