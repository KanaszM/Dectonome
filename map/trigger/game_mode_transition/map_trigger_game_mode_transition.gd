@tool
class_name MapTriggerGameModeTransition extends STTrigger

#region Constants
const DEFAULT_COLOR: Color = Color("00eaff7f")
#endregion

#region Private Methods
func _ready() -> void:
	super._ready()
	color = DEFAULT_COLOR
	
	build()
	
	var area: Area3D = get_area()
	
	if is_instance_valid(area):
		area.body_entered.connect(_on_area_body_entered)
		area.body_exited.connect(_on_area_body_exited)


func _on_area_body_entered(body: Node3D) -> void:
	if body is PlayerController and Session.game_mode == Session.GameMode.EXTERIOR:
		Session.set_game_mode(Session.GameMode.INTERIOR)


func _on_area_body_exited(body: Node3D) -> void:
	if body is PlayerController and Session.game_mode == Session.GameMode.INTERIOR:
		Session.set_game_mode(Session.GameMode.EXTERIOR)
#endregion
