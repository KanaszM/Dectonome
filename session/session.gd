extends Node # Session

#region Signals
signal reset_requested
signal reset_completed(state: bool)
#endregion

#region Public References
@onready var updater_reset: Updater = Updater.new(self, [
	_update_step_reset_initialization,
	_update_step_reset_remove_player,
	_update_step_reset_remove_active_map_segments,
	_update_step_reset_add_active_map_segments,
	_update_step_reset_add_player,
	], true, true)
#endregion

#region Public Variables
var data: SessionData
#endregion

#region Private Variables
var _segment_add_count: int
#endregion

#region Public Methods
func reset(data_override: SessionData = null) -> void:
	var func_on_finished: Callable = func(state: bool, error_message: String = "") -> void:
		if not state and not error_message.is_empty():
			push_error(error_message)
		
		reset_completed.emit(state)
	
	reset_requested.emit()
	
	if updater_reset.is_updating():
		func_on_finished.call(false, "The previous request has not been finished yet!")
		return
	
	if data_override != null:
		data = data_override
	
	else:
		if data == null:
			func_on_finished.call(false, "No session data was provided!")
			return
	
	updater_reset.updated.connect(func_on_finished, CONNECT_ONE_SHOT)
	updater_reset.start()
#endregion

#region Private Methods (Reset Updater)
func _update_step_reset_initialization() -> void:
	_segment_add_count = 0
	
	updater_reset.proceed()


func _update_step_reset_remove_player() -> void:
	var func_on_player_removed: Callable = func() -> void:
		if Player.segment_index_changed.is_connected(_on_player_segment_index_changed):
			Player.segment_index_changed.disconnect(_on_player_segment_index_changed)
		
		updater_reset.proceed()
	
	Player.removed.connect(func_on_player_removed, CONNECT_ONE_SHOT)
	Player.remove()


func _update_step_reset_remove_active_map_segments() -> void:
	Map.all_segments_removed.connect(updater_reset.proceed, CONNECT_ONE_SHOT)
	Map.remove_all_segments()


func _update_step_reset_add_active_map_segments() -> void:
	var func_on_map_segment_added: Callable = func(state: bool, index: int) -> void:
		if not state:
			updater_reset.abort(
				"Failed to add active map segment at index: %d!" % _segment_add_count
				)
			return
		
		var map_segment: MapSegment = Map.get_segment(index)
		
		if index != data.map_index + 1:
			map_segment.enable_back_collision(false)
		
		if index > data.map_index + 2:
			map_segment.visible = false
		
		_segment_add_count += 1
		
		if _segment_add_count == data.map_size:
			updater_reset.proceed()
	
	if data.map_size < Map.MIN_SEGMENTS_COUNT:
		updater_reset.abort("Map size cannot be lower than: %d!" % Map.MIN_SEGMENTS_COUNT)
		return
	
	for index: int in data.map_size:
		Map.add_segment(
			Map.SegmentType.STRAIGHT, data.map_index + index, func_on_map_segment_added
			)


func _update_step_reset_add_player() -> void:
	var func_on_player_added: Callable = func(state: bool) -> void:
		if state:
			if not Player.segment_index_changed.is_connected(_on_player_segment_index_changed):
				Player.segment_index_changed.connect(_on_player_segment_index_changed)
			
			updater_reset.proceed()
		
		else:
			updater_reset.abort()
	
	Player.added.connect(func_on_player_added, CONNECT_ONE_SHOT)
	Player.add(data.map_index + 1)
#endregion

#region Private Methods (Controller)
func _on_player_segment_index_changed(current_index: int) -> void:
	data.map_index = current_index
	
	Map.get_segment(current_index).enable_back_collision(true)
	Map.get_segment(data.get_clamped_index(current_index + 1)).visible = true
	Map.remove_segment(data.get_clamped_index(current_index - 2))
#endregion
