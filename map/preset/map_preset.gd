@tool
class_name MapPreset extends STContainer

#region Signals
signal build_completed
signal _local_init_completed
#endregion

#region Public References
@onready var environment := %Environment as MapEnvironment
@onready var checkpoints := %Checkpoints as STContainer
#endregion

#region Public Methods
func build() -> void:
	var func_on_local_init_completed: Callable = func() -> void:
		super.build()
		build_completed.emit()
	
	environment.update()
	
	_local_init_completed.connect(func_on_local_init_completed, CONNECT_ONE_SHOT)
	_local_init()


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

#region Private Methods
func _ready() -> void:
	build()
#endregion

#region Abstract Methods
func _local_init() -> void:
	_local_init_completed.emit()
#endregion
