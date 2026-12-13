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
	var map_preset_data: MapAlpha1Data = MapAlpha1Data.new()
	map_preset_data.structure_2_gate_opened = true
	
	Hub.profile = ProfileManager.new_profile("Test")
	Hub.profile.player_data.skill_unlocked_jumping = true
	Hub.profile.player_data.skill_unlocked_running = true
	Hub.profile.map_current_checkpoint_id = 1
	Hub.profile.map_data = {MapPresets.Type.ALPHA_1: map_preset_data}
	
	#ProfileManager.save_profile(Hub.profile)
	#Hub.profile = ProfilmeManager.load_profile(ProfileManager.get_all_uuids()[0])
	
	Session.reset()


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		
		if key_event.is_pressed():
			match key_event.keycode:
				KEY_P:
					Session.reset()
				
				KEY_F5:
					ProfileManager.save_profile(Hub.profile)
				
				KEY_F9:
					Hub.profile = ProfileManager.load_profile(ProfileManager.get_all_uuids()[0])
					Session.reset()
#endregion
