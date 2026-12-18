@tool
class_name MapTriggerInteractable extends STTrigger

#region Enum
enum Type {
	NONE,
	TERMINAL,
	}
#endregion

#region Constants
const DEFAULT_COLOR: Color = Color("33ff007f")
#endregion

#region Signals
signal is_player_interactable(state: bool)
#endregion

#region Private Variables
var _type: Type
var _is_player_interactable: bool
#endregion

#region Public Methods
func get_type() -> Type:
	return _type


func set_as_player_interactable(state: bool) -> void:
	if state != _is_player_interactable:
		is_player_interactable.emit(state)
	
	_is_player_interactable = state
#endregion

#region Private Methods
func _ready() -> void:
	super._ready()
	color = DEFAULT_COLOR
	
	build()
#endregion
