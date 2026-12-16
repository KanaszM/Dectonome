@tool
class_name MapTriggerInteractable extends STTrigger

#region Constants
const DEFAULT_COLOR: Color = Color("33ff007f")
#endregion

#region Private Methods
func _ready() -> void:
	super._ready()
	color = DEFAULT_COLOR
	
	build()
#endregion
