extends Node

#region Enums
enum Level {
	ARCANE = -5,
	VOID = -4,
	ABYSS = -3,
	DUNGEON = -2,
	UNDERGROUND = -1,
	GROUND = 0,
	SETTLEMENT = 1,
	HILLS = 2,
	MOUNTAINS = 3,
	SKY = 4,
	SPACE = 5,
	}

enum Biome {
	ARCANE_FORGOTTEN = -50,
	VOID_SHARDS = -40,
	ABYSS_CHASM = -30,
	DUNGEON_CRYPT = -20,
	UNDERGROUND_CAVERNS = -10,
	GROUND_PLAINS = 0,
	SETTLEMENT_OUTPOST = 10,
	HILLS_HIGHLANDS = 20,
	MOUNTAINS_PEAKS = 30,
	SKY_ISLANDS = 40,
	SPACE_ORBIT = 50,
	}

enum SegmentType {STRAIGHT, BIOME_CHANGE, LEVEL_CHANGE}
#endregion

#region Constants
const PATH_SEGMENTS: String = "res://map/segments/"
const MIN_SEGMENTS_COUNT: int = 3
const MAX_SEGMENTS_COUNT: int = 100
#endregion

#region Signals
signal segment_added(state: bool, index: int)
signal segment_removed(state: bool, index: int)

signal all_segments_removed
#endregion

#region Private Variables
var _mapped_levels: Dictionary[Level, _MappedSegmentTypes]
var _mapped_path_levels: Dictionary[String, Level]
var _mapped_path_biomes: Dictionary[String, Biome]
var _mapped_path_segment_types: Dictionary[String, SegmentType]

var _active_segments: Dictionary[int, MapSegment]
#endregion

#region Public Methods
static func get_levels() -> Array[Level]:
	return Array(Level.values(), TYPE_INT, &"", null) as Array[Level]


static func get_biomes() -> Array[Biome]:
	return Array(Biome.values(), TYPE_INT, &"", null) as Array[Biome]


static func get_segment_types() -> Array[SegmentType]:
	return Array(SegmentType.values(), TYPE_INT, &"", null) as Array[SegmentType]


static func level_to_str(flag: Level, replace_spaces: bool = true) -> String:
	return Utils.enum_to_str(Level, flag, true, replace_spaces)


static func biome_to_str(flag: Biome, replace_spaces: bool = true) -> String:
	return Utils.enum_to_str(Biome, flag, true, replace_spaces).get_slice(" ", 1)


static func segment_type_to_str(flag: SegmentType, replace_spaces: bool = true) -> String:
	return Utils.enum_to_str(SegmentType, flag, true, replace_spaces)


func get_segment(index: int) -> MapSegment:
	return _active_segments[index] if index in _active_segments else null


func add_segment(type: SegmentType, index: int, method: Callable = Callable()) -> void:
	var func_on_error: Callable = func(error_message: String) -> void:
		if not error_message.is_empty():
			push_error("%s Level: %s, Biome: %s, Segment Type: %s" % [
				error_message,
				level_to_str(Session.data.map_level),
				biome_to_str(Session.data.map_biome),
				segment_type_to_str(type),
				])
		
		segment_added.emit(false, index)
		
		if not method.is_null() and method.is_valid():
			method.call(false, index)
	
	var segment_pack_path: String = get_random_segment_pack_path(
		Session.data.map_level, Session.data.map_biome, type
		)
	
	if segment_pack_path.is_empty():
		func_on_error.call("No segment pack path could be found!")
		return
	
	var segment: MapSegment = MapSegment.instantiate(
		segment_pack_path, index, Session.data.map_level, Session.data.map_biome, type
		)
	
	if segment == null:
		func_on_error.call(
			"Could not create an instance of the map segment at path: %s!" % segment_pack_path
			)
		return
	
	var func_on_segment_ready: Callable = func() -> void:
		_active_segments[index] = segment
		segment_added.emit(true, index)
		
		if not method.is_null() and method.is_valid():
			method.call(true, index)
	
	segment.ready.connect(func_on_segment_ready, CONNECT_ONE_SHOT)
	Global.map_segments_container.add_child.call_deferred(segment)


func remove_segment(index: int) -> void:
	var segment: MapSegment = get_segment(index)
	
	if segment == null:
		push_error("Cannot remove non-existing segment at index: %d!" % index)
		segment_removed.emit(false, index)
		return
	
	var func_on_segment_tree_exited: Callable = func() -> void:
		_active_segments.erase(index)
		segment_removed.emit(true, index)
		
		if _active_segments.is_empty():
			all_segments_removed.emit()
	
	segment.tree_exited.connect(func_on_segment_tree_exited, CONNECT_ONE_SHOT)
	segment.queue_free()


func remove_all_segments() -> void:
	var func_on_nodes_removed: Callable = func() -> void:
		_active_segments.clear()
		all_segments_removed.emit()
	
	Utils.remove_nodes_and_execute(Global.map_segments_container, func_on_nodes_removed)


func iterate_level(origin: Level, mode: bool, step: int = 1, wrap_around: bool = true) -> Level:
	var levels: Array[Level] = get_levels()
	var current: int = levels.find(origin)
	
	if current == -1:
		return origin
	
	step = absi(step)
	
	var target: int = current + (step if mode else -step)
	var size: int = levels.size()
	
	return levels[(wrapi(target, 0, size) if wrap_around else clampi(target, 0, size - 1))]


func get_random_segment_pack_path(level: Level, biome: Biome, segment_type: SegmentType) -> String:
	if (
		not level in _mapped_levels
		or not segment_type in _mapped_levels[level].map
		or not biome in _mapped_levels[level].map[segment_type].map
		):
			push_error("Level flags were not mapped yet!")
			return ""
	
	var paths_map: Array = Array(_mapped_levels[level].map[segment_type].map[biome])
	var segment_paths := Array(paths_map, TYPE_STRING, &"", null) as Array[String]
	var pack_path: String = segment_paths[randi() % segment_paths.size() - 1]
	
	return pack_path
#endregion

#region Private Methods
func _ready() -> void:
	_map_level_flags()
	#_print_mapped_repositories()


func _map_level_flags() -> void:
	var levels: Array[Level] = get_levels()
	var biomes: Array[Biome] = get_biomes()
	var types: Array[SegmentType] = get_segment_types()
	
	var level_names: PackedStringArray = PackedStringArray(Level.keys())
	var biome_names: PackedStringArray = PackedStringArray(Biome.keys())
	var type_names: PackedStringArray = PackedStringArray(SegmentType.keys())
	
	for level_path: Utils.Path in Utils.get_paths_from_dir(PATH_SEGMENTS):
		var level: Level = levels[level_names.find(level_path.name.to_upper())]
		
		if not level in _mapped_levels:
			_mapped_levels[level] = _MappedSegmentTypes.new()
		
		for type_path: Utils.Path in Utils.get_paths_from_dir(level_path.path):
			var type: SegmentType = types[type_names.find(type_path.name.to_upper())]
			
			if not type in _mapped_levels[level].map:
				_mapped_levels[level].map[type] = _MappedBiomes.new()
			
			for biome_path: Utils.Path in Utils.get_paths_from_dir(type_path.path):
				var biome_name: String = ("%s_%s" % [level_path.name, biome_path.name]).to_upper()
				var biome: Biome = biomes[biome_names.find(biome_name)]
				
				if not biome in _mapped_levels[level].map[type].map:
					_mapped_levels[level].map[type].map[biome] = PackedStringArray([])
				
				for file_path: Utils.Path in Utils.get_paths_from_dir(biome_path.path):
					if file_path.extension == "tscn":
						_mapped_levels[level].map[type].map[biome].append(file_path.path)
						_mapped_path_levels[file_path.path] = level
						_mapped_path_biomes[file_path.path] = biome
						_mapped_path_segment_types[file_path.path] = type


func _print_mapped_repositories() -> void:
	print("\n> ALL")
	for level: Level in _mapped_levels:
		print("[%s] %s" % [level, level_to_str(level)])
		
		for type: SegmentType in _mapped_levels[level].map:
			print("\t [%s] %s" % [type, segment_type_to_str(type)])
			
			for biome: Biome in _mapped_levels[level].map[type].map:
				print("\t\t [%s] %s" % [biome, biome_to_str(biome)])
				
				for path: String in _mapped_levels[level].map[type].map[biome]:
					print("\t\t\t  %s" % path)
	
	print("\n> LEVELS")
	for path: String in _mapped_path_levels:
		print("[%s] %s = %s" % [
			_mapped_path_levels[path], level_to_str(_mapped_path_levels[path]), path
			])
	
	print("\n> SEGMENT TYPES")
	for path: String in _mapped_path_segment_types:
		print("[%s] %s = %s" % [
			_mapped_path_segment_types[path],
			segment_type_to_str(_mapped_path_segment_types[path]),
			path
			])
	
	print("\n> SEGMENT BIOMES")
	for path: String in _mapped_path_biomes:
		print("[%s] %s = %s" % [
			_mapped_path_biomes[path], biome_to_str(_mapped_path_biomes[path]), path
			])
#endregion

#region SubClasses
class _MappedBiomes extends RefCounted:
	#region Public Variables
	var map: Dictionary[Biome, PackedStringArray]
	#endregion


class _MappedSegmentTypes extends RefCounted:
	#region Public Variables
	var map: Dictionary[SegmentType, _MappedBiomes]
	#endregion
#endregion
