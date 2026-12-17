class_name Main extends Node3D

#region Public References
@onready var map_preset_container := %MapPresetContainer as Node3D
@onready var player_controller_container := %PlayerControllerContainer as Node3D
@onready var ui_container := %UIContainer as CanvasLayer
#endregion

#region Public Methods
func update_hub_references() -> void:
	Hub.viewport = get_viewport()
	Hub.camera = Hub.viewport.get_camera_3d()
	Hub.world_3d = get_world_3d()
	Hub.direct_space_state = Hub.world_3d.direct_space_state
#endregion

#region Private Methods
func _ready() -> void:
	# Set global Hub references:
	Hub.main = self
	Hub.map_preset_container = map_preset_container
	Hub.player_controller_container = player_controller_container
	Hub.ui_container = ui_container
	
	update_hub_references()
	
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
				KEY_F11:
					Session.reset()
				
				KEY_F5:
					ProfileManager.save_profile(Hub.profile)
				
				KEY_F9:
					Hub.profile = ProfileManager.load_profile(ProfileManager.get_all_uuids()[0])
					Session.reset()
#endregion
