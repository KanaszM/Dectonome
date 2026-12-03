@tool
class_name MapPreset extends STContainer

#region Signals
signal build_completed
signal _local_init_completed
#endregion

#region Public References
@onready var map_environment := %MapEnvironment as MapEnvironment
@onready var anchor_3d := %Anchor3D as STAnchor3D
@onready var marker_player_spawn := %MarkerPlayerSpawn as STMarker
#endregion

#region Public Methods
func build() -> void:
	var func_on_local_init_completed: Callable = func() -> void:
		super.build()
		build_completed.emit()
	
	_local_init_completed.connect(func_on_local_init_completed, CONNECT_ONE_SHOT)
	_local_init()
#endregion

#region Private Methods
func _ready() -> void:
	build()
#endregion

#region Abstract Methods
func _local_init() -> void:
	_local_init_completed.emit()
#endregion
