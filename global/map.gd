extends Node # Autoload #3: Map

#region Signals
signal map_preset_changed(state: bool)
#endregion

#region Private Variables
var _updater_map_preset_change: Updater = Updater.new(self, [
	_update_step_map_preset_change_remove_current_map_preset,
	_update_step_map_preset_change_add_new_map_preset,
	], true, true)

var _current_map_preset: MapPreset
var _requested_map_preset_change_uid: String
#endregion

#region Public Methods
func get_current_map_preset() -> MapPreset:
	if _current_map_preset != null:
		return _current_map_preset
	
	for child: Node in Hub.map_preset_container.get_children():
		if child is MapPreset:
			return child as MapPreset
	
	return null


func change_map_preset(map_preset_uid: String) -> void:
	var func_on_result: Callable = func(state: bool, error_message: String = "") -> void:
		if not error_message.is_empty():
			push_error(error_message)
		
		map_preset_changed.emit(state)
	
	if _updater_map_preset_change.is_updating():
		func_on_result.call(false, "Still processing the previous map preset change request!")
		return
	
	var func_on_updater_map_preset_change_updated: Callable = func(state: bool) -> void:
		func_on_result.call(state)
	
	_requested_map_preset_change_uid = map_preset_uid
	
	_updater_map_preset_change.updated.connect(
		func_on_updater_map_preset_change_updated, CONNECT_ONE_SHOT
		)
	_updater_map_preset_change.start()
#endregion

#region Private Methods (Map Preset Change Update Steps)
func _update_step_map_preset_change_remove_current_map_preset() -> void:
	var current_map_preset: MapPreset = get_current_map_preset()
	
	if current_map_preset == null:
		_updater_map_preset_change.proceed()
		return
	
	var func_on_current_map_preset_tree_exited: Callable = func() -> void:
		_current_map_preset = null
		_updater_map_preset_change.proceed()
	
	current_map_preset.tree_exited.connect(
		func_on_current_map_preset_tree_exited, CONNECT_ONE_SHOT
		)
	current_map_preset.queue_free()


func _update_step_map_preset_change_add_new_map_preset() -> void:
	_current_map_preset = MapPresets.get_map_preset_instance(_requested_map_preset_change_uid)
	
	if _current_map_preset == null:
		_updater_map_preset_change.abort()
		return
	
	var func_on_current_map_preset_build_completed: Callable = func() -> void:
		_updater_map_preset_change.proceed()
	
	_current_map_preset.build_completed.connect(
		func_on_current_map_preset_build_completed, CONNECT_ONE_SHOT
		)
	Hub.map_preset_container.add_child(_current_map_preset)
#endregion
