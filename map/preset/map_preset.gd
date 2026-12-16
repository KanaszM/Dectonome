@tool
class_name MapPreset extends STContainer

#region Signals
signal update_completed(state: bool)
#endregion

#region Public References
@onready var environment := %Environment as MapEnvironment
@onready var checkpoints := %Checkpoints as STContainer
#endregion

#region Private Variables
var _is_valid: bool
var _type: MapPresets.Type
#endregion

#region Public Methods
func is_valid() -> bool:
	return _is_valid


func get_type() -> MapPresets.Type:
	return _type


func update() -> void:
	if _is_editor:
		super.build()
		return
	
	var func_on_result: Callable = func(state: bool, error_message: String = "") -> void:
		if not error_message.is_empty():
			push_error("Map %s :: %s" % [
				UtilsSystem.enum_to_str_capizalized(MapPresets.Type, _type), error_message
				])
		
		_is_valid = state
		update_completed.emit(state)
	
	if not _set_data():
		func_on_result.call(false, "The ProfileMapData was not set!")
		return
	
	if not _update():
		func_on_result.call(false, "Local update failed!")
		return
	
	if not environment.update():
		func_on_result.call(false, "Environment update failed!")
		return
	
	super.build()
	func_on_result.call(true)


func get_checkpoint(id: int) -> MapPropCheckpoint:
	var valid_checkpoints: Array[MapPropCheckpoint]
	
	for child: Node in checkpoints.get_children():
		if child is MapPropCheckpoint:
			var checkpoint := child as MapPropCheckpoint
			
			if checkpoint.id_index == id:
				valid_checkpoints.append(checkpoint)
	
	if valid_checkpoints.is_empty():
		push_error("No checkpoints exists with ID: %d!" % id)
		return null
	
	return valid_checkpoints[randi() % valid_checkpoints.size()]
#endregion

#region Abstract Methods
func _set_data() -> bool:
	return false


func _update() -> bool:
	return false
#endregion
