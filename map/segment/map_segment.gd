@tool
class_name MapSegment extends STContainer

#region Constants
const LENGTH_2D: float = 768.0
const LENGTH_3D: float = 24.0
const HEIGHT_STEP_2D: float = 10.0
const WALL_MAX_HEIGHT: float = 8.0
const WALL_MAX_HEIGHT_HALF: float = WALL_MAX_HEIGHT / 2.0
#endregion

#region Public References
@onready var back_collision := %BackCollision as STWall
#endregion

#region Private Variables
var _path: String
var _index: int
var _level: Map.Level
var _biome: Map.Biome
var _type: Map.SegmentType
#endregion

#region Public Methods
static func instantiate(
	path: String,
	index: int,
	level: Map.Level,
	biome: Map.Biome,
	type: Map.SegmentType,
	) -> MapSegment:
		if not FileAccess.file_exists(path):
			push_error("Map segment file does not exist at path: %s!" % path)
			return null
		
		var pack := load(path) as PackedScene
		
		if pack == null or not pack.can_instantiate():
			push_error("Map segment scene could not be loaded from path: %s!" % path)
			return null
		
		var instance: MapSegment = pack.instantiate() as MapSegment
		
		if instance == null:
			push_error("Invalid map segment instance from path: %s!" % path)
			return null
		
		instance._path = path
		instance._index = index
		instance._level = level
		instance._biome = biome
		instance._type = type
		instance.position.y = -(LENGTH_2D * index)
		
		return instance


func enable_back_collision(state: bool) -> void:
	back_collision.get_collision_shape().disabled = not state
#endregion
