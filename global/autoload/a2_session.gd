extends Node # Autoload #2: Session

#region Enums
enum GameMode {EXTERIOR, INTERIOR}
#endregion

#region Signals
signal session_reset_completed(state: bool)
signal game_mode_changed(mode: GameMode)
#endregion

#region Public References
var game_mode: GameMode
#endregion

#region Private Variables
var _updater_session_reset: Updater = Updater.new(self, [
	_update_step_session_reset_change_map_preset,
	_update_step_session_reset_player_controller,
	], true, true)

var _is_reseting: bool
#endregion

#region Public Methods
func reset_session() -> void:
	_is_reseting = true
	
	var func_on_result: Callable = func(state: bool, error_message: String = "") -> void:
		if not error_message.is_empty():
			push_error(error_message)
		
		_is_reseting = false
		session_reset_completed.emit(state)
	
	if _updater_session_reset.is_updating():
		func_on_result.call(false, "Still processing the previous session reset request!")
		return
	
	if Hub.profile == null:
		func_on_result.call(false, "No profile was activated!")
		return
	
	Hub.profile = ProfileManager.load_profile(Hub.profile.get_uuid())
	
	var func_on_updater_session_reset_updated: Callable = func(state: bool) -> void:
		func_on_result.call(state)
	
	_updater_session_reset.updated.connect(func_on_updater_session_reset_updated, CONNECT_ONE_SHOT)
	_updater_session_reset.start()


func set_game_mode(mode: GameMode) -> void:
	if mode != game_mode:
		game_mode = mode
		game_mode_changed.emit(game_mode)


func is_reseting() -> bool:
	return _is_reseting
#endregion

#region Private Methods (Session Reset Update Steps)
func _update_step_session_reset_change_map_preset() -> void:
	if Hub.profile.map_current_preset_path.is_empty():
		_updater_session_reset.abort("No map preset path was provided!")
		return
	
	Map.map_preset_changed.connect(_updater_session_reset.proceed_or_abort, CONNECT_ONE_SHOT)
	Map.change_map_preset(Hub.profile.map_current_preset_path)


func _update_step_session_reset_player_controller() -> void:
	Player.player_controller_reset_completed.connect(
		_updater_session_reset.proceed_or_abort, CONNECT_ONE_SHOT
		)
	Player.reset_player_controller()
#endregion
