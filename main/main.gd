class_name Main extends Node

#region Public References
@onready var map_preset_container := %MapPresetContainer as Node3D
@onready var player_controller_container := %PlayerControllerContainer as Node3D
#endregion

#region Private Methods
func _ready() -> void:
	# Set global Hub references:
	Hub.main = self
	Hub.map_preset_container = map_preset_container
	Hub.player_controller_container = player_controller_container
	
	# Set proof-of-concept test:
	Session.data = SessionData.new()
	Session.data.map_preset_uid = MapPresets.TEST_1
	Session.reset_session()
#endregion
