@tool
class_name MapPreset extends STContainer

#region Signals
signal build_completed
signal _local_init_completed
#endregion

#region Public References
@onready var map_environment := %MapEnvironment as MapEnvironment
@onready var player_spawn_markers := %PlayerSpawnMarkers as STContainer
#endregion

#region Public Methods
func build() -> void:
	var func_on_local_init_completed: Callable = func() -> void:
		super.build()
		build_completed.emit()
	
	map_environment.update()
	
	_local_init_completed.connect(func_on_local_init_completed, CONNECT_ONE_SHOT)
	_local_init()


func get_player_spawn_marker(id: int) -> MapMarkerSpawnPlayer:
	var markers: Array[MapMarkerSpawnPlayer]
	
	for child: Node in player_spawn_markers.get_children():
		if child is MapMarkerSpawnPlayer:
			var marker := child as MapMarkerSpawnPlayer
			
			if marker.id_index == id:
				markers.append(marker)
	
	if markers.is_empty():
		push_error("No player spawn markers exists with ID: %d!" % id)
		return null
	
	return markers[randi() % markers.size()]
#endregion

#region Private Methods
func _ready() -> void:
	build()
#endregion

#region Abstract Methods
func _local_init() -> void:
	_local_init_completed.emit()
#endregion
