class_name Profile extends ProfileData

#region Constants
const FILE_EXTENSION: String = "dat"

const DEFAULT_MAP_PRESET_PATH: MapPresets.Type = MapPresets.Type.ALPHA_1
const DEFAULT_MAP_CHECKPOINT_ID: int = 0
#endregion

#region Public References
var name: String

var date_time_stamp_created: String
var date_time_stamp_modified: String

var map_current_preset_path: MapPresets.Type = DEFAULT_MAP_PRESET_PATH
var map_current_checkpoint_id: int = DEFAULT_MAP_CHECKPOINT_ID

var player_data: ProfilePlayerData = ProfilePlayerData.new()
var settings: ProfileSettings = ProfileSettings.new()
var map_data: Dictionary[MapPresets.Type, ProfileMapData] = {}
#endregion

#region Private Variables
var _uuid: String
#endregion

#region Public Methods
static func get_file_path(uuid: String) -> String:
	return OS.get_user_data_dir().path_join("%s.%s" % [uuid, FILE_EXTENSION])


func get_uuid() -> String:
	return _uuid
#endregion

#region Private Methods
func _init(uuid: String) -> void:
	_uuid = uuid.strip_edges().strip_escapes().validate_filename()


func _to_string() -> String:
	return "<Profile#%s>" % name
#endregion
