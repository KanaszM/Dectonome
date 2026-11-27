class_name Main extends Node

#region Public References
@onready var world_environment := %WorldEnvironment as WorldEnvironment
@onready var environment: Environment = world_environment.environment

@onready var map_segments_container := %MapSegmentsContainer as Node3D
@onready var player_container := %PlayerContainer as Node3D
@onready var ui_container := %UIContainer as Control
#endregion

#region Private Methods
func _ready() -> void:
	Global.main = self
	Global.map_segments_container = map_segments_container
	Global.player_container = player_container
	Global.ui_container = ui_container
	
	var session_data: SessionData = SessionData.new()
	
	session_data.map_level = Map.Level.DUNGEON
	session_data.map_biome = Map.Biome.DUNGEON_CRYPT
	session_data.map_index = 2
	session_data.map_size = 100
	
	Session.reset_completed.connect(_on_session_reset_completed)
	Session.reset(session_data)


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		
		if key_event.is_pressed():
			match key_event.keycode:
				Key.KEY_L:
					Session.reset()
				
				Key.KEY_E:
					pass


func _on_session_reset_completed(state: bool) -> void:
	if state:
		print("SUCCESS!")
#endregion
