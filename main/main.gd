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
	var player_data: PlayerControllerData = PlayerControllerData.new()
	
	player_data.skill_unlocked_running = true
	player_data.skill_unlocked_jumping = true
	
	Session.data = SessionData.new()
	Session.data.player_data = player_data
	
	Session.data.map_preset_uid = MapPresets.ALPHA_1
	Session.data.map_checkpoint_id = 0
	
	Session.reset_session()


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		
		if key_event.is_pressed():
			match key_event.keycode:
				KEY_P: Session.reset_session()
#endregion
