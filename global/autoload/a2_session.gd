extends Node # Autoload #2: Session

#region Enums
enum GameMode {EXTERIOR, INTERIOR}
#endregion

#region Signals
signal reset_completed(state: bool)
signal game_mode_changed(mode: GameMode)
#endregion

#region Public References
var game_mode: GameMode
#endregion

#region Private Variables
var _updater_reset: Updater = Updater.new(self, [
	_update_step_reset_change_map_preset,
	_update_step_reset_player_controller,
	], true, true)

var _is_reseting: bool
#endregion

#region Public Methods
func reset() -> void:
	_is_reseting = true
	
	var func_on_result: Callable = func(state: bool, error_message: String = "") -> void:
		if not error_message.is_empty():
			push_error(error_message)
		
		_is_reseting = false
		reset_completed.emit(state)
	
	if _updater_reset.is_updating():
		func_on_result.call(false, "Still processing the previous session reset request!")
		return
	
	if Hub.profile == null:
		func_on_result.call(false, "No profile was activated!")
		return
	
	var func_on_updated: Callable = func(state: bool) -> void:
		func_on_result.call(state)
	
	_updater_reset.updated.connect(func_on_updated, CONNECT_ONE_SHOT)
	_updater_reset.start()


func set_game_mode(mode: GameMode) -> void:
	if mode != game_mode:
		game_mode = mode
		game_mode_changed.emit(game_mode)


func is_reseting() -> bool:
	return _is_reseting
#endregion

#region Private Methods
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
#endregion

#region Private Methods (Session Reset Update Steps)
func _update_step_reset_change_map_preset() -> void:
	Map.changed.connect(_updater_reset.proceed_or_abort, CONNECT_ONE_SHOT)
	Map.change(Hub.profile.map_current_preset_path)


func _update_step_reset_player_controller() -> void:
	Player.reset_completed.connect(_updater_reset.proceed_or_abort, CONNECT_ONE_SHOT)
	Player.reset()
#endregion
