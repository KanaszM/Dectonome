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
	#Hub.profile = ProfileManager.new_profile("Test")
	#ProfileManager.save_profile(Hub.profile)
	
	Hub.profile = ProfileManager.load_profile(ProfileManager.get_all_uuids()[0])
	
	Session.reset_session()


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		
		if key_event.is_pressed():
			match key_event.keycode:
				KEY_P: Session.reset_session()
				KEY_F5: ProfileManager.save_profile(Hub.profile)
#endregion
