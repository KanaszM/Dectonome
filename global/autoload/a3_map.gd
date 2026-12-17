extends Node # Autoload #3: Map

#region Signals
signal changed(state: bool)
#endregion

#region Private Variables
var _updater_change: Updater = Updater.new(self, [
	_update_step_change_remove_current_map_preset,
	_update_step_change_add_new_map_preset,
	], true, true)

var _current_map_preset: MapPreset
var _requested_map_preset_type: MapPresets.Type
#endregion

#region Public Methods
func get_current_map_preset() -> MapPreset:
	if _current_map_preset != null:
		return _current_map_preset
	
	for child: Node in Hub.map_preset_container.get_children():
		if child is MapPreset:
			return child as MapPreset
	
	return null


func change(map_preset_type: MapPresets.Type) -> void:
	var func_on_result: Callable = func(state: bool, error_message: String = "") -> void:
		if not error_message.is_empty():
			push_error(error_message)
		
		changed.emit(state)
	
	if _updater_change.is_updating():
		func_on_result.call(false, "Still processing the previous map preset change request!")
		return
	
	var func_on_updated: Callable = func(state: bool) -> void:
		func_on_result.call(state)
	
	_requested_map_preset_type = map_preset_type
	_updater_change.updated.connect(func_on_updated, CONNECT_ONE_SHOT)
	_updater_change.start()
#endregion

#region Private Methods
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
#endregion

#region Private Methods (Map Preset Change Update Steps)
func _update_step_change_remove_current_map_preset() -> void:
	var current_map_preset: MapPreset = get_current_map_preset()
	
	if current_map_preset == null:
		_updater_change.proceed()
		return
	
	var func_on_tree_exited: Callable = func() -> void:
		_current_map_preset = null
		_updater_change.proceed()
	
	current_map_preset.tree_exited.connect(func_on_tree_exited, CONNECT_ONE_SHOT)
	current_map_preset.queue_free()


func _update_step_change_add_new_map_preset() -> void:
	_current_map_preset = MapPresets.get_map_preset_instance(_requested_map_preset_type)
	
	if _current_map_preset == null:
		_updater_change.abort()
		return
	
	var func_on_ready: Callable = func() -> void:
		_current_map_preset.update_completed.connect(
			_updater_change.proceed_or_abort, CONNECT_ONE_SHOT
			)
		_current_map_preset.update()
	
	_current_map_preset.ready.connect(func_on_ready, CONNECT_ONE_SHOT)
	Hub.map_preset_container.add_child(_current_map_preset)
#endregion
