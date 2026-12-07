@tool
class_name MapAlpha1 extends MapPreset

#region Public References
@onready var dust_shader := %DustShader as STFloor
#endregion

#region Private Methods
func _local_init() -> void:
	Session.game_mode_changed.connect(_on_session_game_mode_changed)
	_local_init_completed.emit()


func _update_dust_shader_visibility() -> void:
	dust_shader.visible = Session.game_mode == Session.GameMode.EXTERIOR


func _on_session_game_mode_changed(_mode: Session.GameMode) -> void:
	_update_dust_shader_visibility()
#endregion
