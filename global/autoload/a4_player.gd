extends Node # Autoload #4: Player

#region Constants
const MIN_HEIGHT: float = -50.0
#endregion

#region Signals
signal reset_completed(state: bool)
#endregion

#region Private Variables
var _player_dummy_models_removed_bounds: Vector2i
#endregion

#region Private Variables
var _updater_reset: Updater = Updater.new(self, [
	_update_step_reset_remove_dummy_models,
	_update_step_reset_remove_current_player_controller,
	_update_step_reset_add_new_player_controller,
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


func reset() -> void:
	var func_on_result: Callable = func(state: bool, error_message: String = "") -> void:
		if not error_message.is_empty():
			push_error(error_message)
		
		reset_completed.emit(state)
	
	if _updater_reset.is_updating():
		func_on_result.call(false, "Still processing the previous player controller reset request!")
		return
	
	var func_on_updated: Callable = func(state: bool) -> void:
		func_on_result.call(state)
	
	_updater_reset.updated.connect(func_on_updated, CONNECT_ONE_SHOT)
	_updater_reset.start()
#endregion

#region Private Methods
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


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
	var func_on_ready: Callable = func() -> void:
		next_dummy_model.set_materials(
			PlayerControllerModel.MaterialType.INTERIOR
			if Session.game_mode == Session.GameMode.EXTERIOR
			else PlayerControllerModel.MaterialType.EXTERIOR
			)
	
	next_dummy_model.ready.connect(func_on_ready, CONNECT_ONE_SHOT)
	Hub.player_controller_container.add_child.call_deferred(next_dummy_model)


func _on_session_game_mode_changed(mode: Session.GameMode) -> void:
	_update_dummy_models()
	_current_player_controller.apply_game_mode(mode)


func _on_player_height_changed(new_height: float) -> void:
	if new_height <= MIN_HEIGHT:
		_current_player_controller.set_disabled(true)
		Session.reset()
#endregion

#region Private Methods (Player Controller Reset Update Steps)
func _update_step_reset_remove_dummy_models() -> void:
	var player_dummy_models: Array[PlayerControllerModel]
	
	for child: Node in Hub.player_controller_container.get_children():
		if child is PlayerControllerModel:
			player_dummy_models.append(child as PlayerControllerModel)
	
	if player_dummy_models.is_empty():
		_updater_reset.proceed()
		return
	
	var func_on_tree_exited: Callable = func() -> void:
		_player_dummy_models_removed_bounds.x += 1
		
		if _player_dummy_models_removed_bounds.x == _player_dummy_models_removed_bounds.y:
			_updater_reset.proceed()
	
	_player_dummy_models_removed_bounds = Vector2i(0, player_dummy_models.size())
	
	for player_dummy_model: PlayerControllerModel in player_dummy_models:
		player_dummy_model.tree_exited.connect(func_on_tree_exited, CONNECT_ONE_SHOT)
		player_dummy_model.queue_free()


func _update_step_reset_remove_current_player_controller() -> void:
	var current_player_controller: PlayerController = get_current_player_controller()
	
	if current_player_controller == null:
		_updater_reset.proceed()
		return
	
	if current_player_controller.height_changed.is_connected(_on_player_height_changed):
		current_player_controller.height_changed.disconnect(_on_player_height_changed)
	
	if Session.game_mode_changed.is_connected(_on_session_game_mode_changed):
		Session.game_mode_changed.disconnect(_on_session_game_mode_changed)
	
	var func_on_tree_exited: Callable = func() -> void:
		_current_player_controller = null
		_updater_reset.proceed()
	
	current_player_controller.tree_exited.connect(func_on_tree_exited, CONNECT_ONE_SHOT)
	current_player_controller.queue_free()


func _update_step_reset_add_new_player_controller() -> void:
	var current_map_preset: MapPreset = Map.get_current_map_preset()
	
	if current_map_preset == null:
		_updater_reset.abort("No map preset was added yet!")
		return
	
	var controller_data: PlayerControllerData = PlayerControllerData.new()
	var controller_camera_data: FPSControllerCameraData = FPSControllerCameraData.new()
	
	controller_data.input_move_left = Hub.INPUT_MOVE_LEFT
	controller_data.input_move_right = Hub.INPUT_MOVE_RIGHT
	controller_data.input_move_forward = Hub.INPUT_MOVE_UP
	controller_data.input_move_backward = Hub.INPUT_MOVE_DOWN
	controller_data.input_walk = Hub.INPUT_MOVE_WALK
	controller_data.input_run = Hub.INPUT_MOVE_RUN
	controller_data.input_jump = Hub.INPUT_MOVE_JUMP
	
	controller_camera_data.input_release_mouse = Hub.INPUT_RELEASE_MOUSE
	
	_current_player_controller = PlayerController.instantiate(
		controller_data, controller_camera_data, PlayerController.PACK_PATH
		)
	
	if _current_player_controller == null:
		_updater_reset.abort()
		return
	
	var checkpoint: MapPropCheckpoint = current_map_preset.get_checkpoint(
		Hub.profile.map_current_checkpoint_id
		)
	
	if checkpoint == null:
		_updater_reset.abort()
		return
	
	var func_on_ready: Callable = func() -> void:
		var func_on_updated: Callable = func(state: bool) -> void:
			if state:
				Hub.main.update_hub_references()
				
				Session.set_game_mode(checkpoint.game_mode)
				Session.game_mode_changed.connect(_on_session_game_mode_changed)
				
				_current_player_controller.height_changed.connect(_on_player_height_changed)
				_current_player_controller.apply_game_mode(Session.game_mode, true)
			
			_updater_reset.proceed_or_abort(state)
		
		_current_player_controller.updated.connect(func_on_updated, CONNECT_ONE_SHOT)
		_current_player_controller.update()
	
	_current_player_controller.position = checkpoint.get_position_3d()
	_current_player_controller.ready.connect(func_on_ready, CONNECT_ONE_SHOT)
	Hub.player_controller_container.add_child(_current_player_controller)
#endregion
