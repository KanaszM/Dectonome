@tool
class_name MapTriggerInteractableTerminal extends MapTriggerInteractable

#region Exports
@export var terminal: MapPropTerminal
#endregion

#region Private Methods
func _ready() -> void:
	if terminal == null:
		push_error("MapPropTerminal reference not set!")
		return
	
	_type = Type.TERMINAL
	is_player_interactable.connect(_on_is_player_interactable)
	super._ready()


func _on_is_player_interactable(state: bool) -> void:
	terminal.animate(state)
#endregion
