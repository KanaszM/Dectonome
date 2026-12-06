class_name Updater

#region Constants
const DEFAULT_UPDATE_STEP_PREFIX: String = "_update_step_"
const DEFAULT_ERROR_MESSAGE: String = "Update failed! :: %s"
#endregion

#region Signals
signal updated(state: bool)
signal proceeded
#endregion

#region Private Methods
var _is_valid: bool
var _is_updating: bool

var _origin: Node

var _update_steps: Array[Callable]
var _update_steps_size: int
var _update_steps_names: Dictionary[int, String]
var _update_idx: int
var _wait_process_frames: bool

var _print_info_enabled: bool
var _print_warnings_enabled: bool
#endregion

#region Public Methods
func start() -> void:
	if not _is_valid:
		push_error("This updater was not properly initialized!")
		return
	
	if _is_updating:
		if _print_warnings_enabled:
			push_warning("Update busy :: %s" % _origin)
		
		return
	
	_is_updating = true
	_update_idx = -1
	
	if _print_info_enabled:
		print("Update started :: %s" % _origin)
	
	enable_process(false)
	proceed()


func abort(error_message: String = DEFAULT_ERROR_MESSAGE % _origin) -> void:
	if not _is_updating:
		if _print_warnings_enabled:
			push_warning("Nothing to abort. This updater was not started yet :: %s" % _origin)
		
		return
	
	if not error_message.is_empty():
		push_error(error_message)
	
	_is_updating = false
	updated.emit(false)


func proceed(message: String = "") -> void:
	_update_idx += 1
	proceeded.emit()
	
	if _wait_process_frames:
		await _origin.get_tree().process_frame
	
	if _update_idx == _update_steps_size:
		if _print_info_enabled:
			print("Update finished :: %s" % _origin)
		
		enable_process(true)
		
		_is_updating = false
		updated.emit(true)
		
		return
	
	_print_info_message(message)
	_update_steps[_update_idx].call()


func proceed_or_abort(state: bool, error_message: String = DEFAULT_ERROR_MESSAGE % _origin) -> void:
	if state:
		proceed()
	
	else:
		abort(error_message)


func enable_process(state: bool) -> void:
	_origin.set_process(state)
	_origin.set_physics_process(state)
	_origin.set_process_input(state)
	_origin.set_process_unhandled_input(state)


func is_updating() -> bool:
	return _is_updating


func get_update_steps_count() -> int:
	return _update_steps_size


func get_current_update_index() -> int:
	return _update_idx


func get_update_step_name(idx: int) -> String:
	return _update_steps_names[idx] if idx in _update_steps_names else ""


func get_current_update_step_name() -> String:
	return get_update_step_name(_update_idx)
#endregion

#region Private Methods
func _init(
	origin: Node,
	update_steps: Array[Callable],
	print_info_enabled: bool = false,
	print_warnings_enabled: bool = true,
	wait_process_frames: bool = false,
	) -> void:
		if origin == null:
			push_error("Origin reference not provided!")
			return
		
		if update_steps.is_empty():
			push_error("Update steps not provided!")
			return
		
		_origin = origin
		
		_update_steps = update_steps
		_update_steps_size = update_steps.size()
		_wait_process_frames = wait_process_frames
		
		_print_info_enabled = print_info_enabled
		_print_warnings_enabled = print_warnings_enabled
		
		for idx: int in _update_steps_size:
			var method: StringName = _update_steps[idx].get_method()
			
			_update_steps_names[idx] = method.trim_prefix(DEFAULT_UPDATE_STEP_PREFIX).capitalize()
		
		_is_valid = true
		enable_process(false)


func _print_info_message(message: String, block_on_empty_message: bool = false) -> void:
	var message_is_empty: bool = message.is_empty()
	
	if not _print_info_enabled or (block_on_empty_message and message_is_empty):
		return
	
	print("\t%s%s :: %d / %d" % [
		_update_steps_names[_update_idx],
		("" if message_is_empty else (" > %s" % message)),
		_update_idx + 1,
		_update_steps_size
		])
#endregion
