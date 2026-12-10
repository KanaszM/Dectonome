extends Node # Autoload #4: Player

#region Constants
const MIN_HEIGHT: float = -50.0
#endregion

#region Signals
signal player_controller_reset_completed(state: bool)
#endregion

#region Private Variables
var _player_dummy_models_removed_bounds: Vector2i
#endregion

#region Private Variables
var _updater_player_controller_reset: Updater = Updater.new(self, [
	_update_step_player_controller_reset_remove_dummy_models,
	_update_step_player_controller_reset_remove_current_player_controller,
	_update_step_player_controller_reset_add_new_player_controller,
	], true, true)

var _current_player_controller: PlayerController
#endregion

#region Public Methods
func get_current_player_controller() -> PlayerController:
	if _current_player_controller != null:
		return _current_player_controller
	
	for child: Node in Hub.player_controller_container.get_children():
		if child is PlayerController:
			return child as PlayerController
	
	return null


func reset_player_controller() -> void:
	var func_on_result: Callable = func(state: bool, error_message: String = "") -> void:
		if not error_message.is_empty():
			push_error(error_message)
		
		player_controller_reset_completed.emit(state)
	
	if _updater_player_controller_reset.is_updating():
		func_on_result.call(false, "Still processing the previous player controller reset request!")
		return
	
	var func_on_updater_player_controller_reset_updated: Callable = func(state: bool) -> void:
		func_on_result.call(state)
	
	_updater_player_controller_reset.updated.connect(
		func_on_updater_player_controller_reset_updated, CONNECT_ONE_SHOT
		)
	_updater_player_controller_reset.start()
#endregion

#region Private Methods
func _update_dummy_models() -> void:
	if Session.is_reseting():
		return
	
	for child: Node in Hub.player_controller_container.get_children():
		if child is PlayerControllerModel:
			(child as PlayerControllerModel).queue_free()
	
	var player_controller: PlayerController = get_current_player_controller()
	var next_dummy_model: PlayerControllerModel = PlayerControllerModel.instantiate_as_dummy(
		player_controller
		)
	var func_on_dummy_model_ready: Callable = func() -> void:
		next_dummy_model.set_materials(
			PlayerControllerModel.MaterialType.INTERIOR
			if Session.game_mode == Session.GameMode.EXTERIOR
			else PlayerControllerModel.MaterialType.EXTERIOR
			)
	
	next_dummy_model.ready.connect(func_on_dummy_model_ready, CONNECT_ONE_SHOT)
	Hub.player_controller_container.add_child.call_deferred(next_dummy_model)


func _on_session_game_mode_changed(mode: Session.GameMode) -> void:
	_update_dummy_models()
	_current_player_controller.apply_game_mode(mode)


func _on_player_height_changed(new_height: float) -> void:
	if new_height <= MIN_HEIGHT:
		_current_player_controller.set_disabled(true)
		Session.reset_session()
#endregion

#region Private Methods (Player Controller Reset Update Steps)
func _update_step_player_controller_reset_remove_dummy_models() -> void:
	var player_dummy_models: Array[PlayerControllerModel]
	
	for child: Node in Hub.player_controller_container.get_children():
		if child is PlayerControllerModel:
			player_dummy_models.append(child as PlayerControllerModel)
	
	if player_dummy_models.is_empty():
		_updater_player_controller_reset.proceed()
		return
	
	var func_on_player_dummy_model_tree_exited: Callable = func() -> void:
		_player_dummy_models_removed_bounds.x += 1
		
		if _player_dummy_models_removed_bounds.x == _player_dummy_models_removed_bounds.y:
			_updater_player_controller_reset.proceed()
	
	_player_dummy_models_removed_bounds = Vector2i(0, player_dummy_models.size())
	
	for player_dummy_model: PlayerControllerModel in player_dummy_models:
		player_dummy_model.tree_exited.connect(
			func_on_player_dummy_model_tree_exited, CONNECT_ONE_SHOT
			)
		player_dummy_model.queue_free()


func _update_step_player_controller_reset_remove_current_player_controller() -> void:
	var current_player_controller: PlayerController = get_current_player_controller()
	
	if current_player_controller == null:
		_updater_player_controller_reset.proceed()
		return
	
	if current_player_controller.height_changed.is_connected(_on_player_height_changed):
		current_player_controller.height_changed.disconnect(_on_player_height_changed)
	
	if Session.game_mode_changed.is_connected(_on_session_game_mode_changed):
		Session.game_mode_changed.disconnect(_on_session_game_mode_changed)
	
	var func_on_current_player_controller_tree_exited: Callable = func() -> void:
		_current_player_controller = null
		_updater_player_controller_reset.proceed()
	
	current_player_controller.tree_exited.connect(
		func_on_current_player_controller_tree_exited, CONNECT_ONE_SHOT
		)
	current_player_controller.queue_free()


func _update_step_player_controller_reset_add_new_player_controller() -> void:
	var current_map_preset: MapPreset = Map.get_current_map_preset()
	
	if current_map_preset == null:
		_updater_player_controller_reset.abort("No map preset was added yet!")
		return
	
	var controller_data: FPSControllerData = FPSControllerData.new()
	
	controller_data.move_run_enabled = Session.data.player_data.skill_unlocked_running
	controller_data.jump_enabled = Session.data.player_data.skill_unlocked_jumping
	
	_current_player_controller = PlayerController.instantiate(
		controller_data,
		FPSControllerCameraData.new(),
		PlayerController.PACK_PATH,
		Session.data.player_data,
		)
	
	if _current_player_controller == null:
		_updater_player_controller_reset.abort()
		return
	
	var checkpoint: MapPropCheckpoint = current_map_preset.get_checkpoint(
		Session.data.map_checkpoint_id
		)
	
	if checkpoint == null:
		_updater_player_controller_reset.abort()
		return
	
	var func_on_current_player_controller_updated: Callable = func(state: bool) -> void:
		if state:
			Session.set_game_mode(checkpoint.game_mode)
			Session.game_mode_changed.connect(_on_session_game_mode_changed)
			
			_current_player_controller.height_changed.connect(_on_player_height_changed)
			_current_player_controller.apply_game_mode(Session.game_mode, true)
		
		_updater_player_controller_reset.proceed_or_abort(state)
	
	_current_player_controller.updated.connect(
		func_on_current_player_controller_updated, CONNECT_ONE_SHOT
		)
	_current_player_controller.position = checkpoint.get_position_3d()
	Hub.player_controller_container.add_child(_current_player_controller)
#endregion
