extends Node

#region Signals
signal removed
signal added(state: bool)
signal segment_index_changed(index: int)
#endregion

#region Private Variables
var _controller: FPSController
var _controller_data: FPSControllerData
var _camera_data: FPSControllerCameraData

var _current_segment_index: int
#endregion

#region Public Methods
func get_controller() -> FPSController:
	if _controller != null:
		return _controller
	
	for child: Node in Global.player_container.get_children():
		if child is FPSController:
			return child as FPSController
	
	return null


func add(
	current_segment_index: int,
	controller_data: FPSControllerData = null,
	camera_data: FPSControllerCameraData = null,
	) -> void:
		var func_on_finished: Callable = func(state: bool, error_message: String) -> void:
			if not error_message.is_empty():
				push_error(error_message)
			
			added.emit(state)
		
		if get_controller() != null:
			func_on_finished.call(false, "Player is already present!")
			return
		
		if controller_data == null:
			controller_data = FPSControllerData.new()
		
		if camera_data == null:
			camera_data = FPSControllerCameraData.new()
		
		var func_on_controller_updated: Callable = func(state: bool) -> void:
			set_physics_process(state)
			added.emit(state)
		
		_controller_data = controller_data
		_controller_data.light_mode = FPSControllerData.LightMode.OMNI
		_controller_data.light_color = Color.DARK_GRAY
		_controller_data.light_size = 10.0
		#_controller_data.general_start_disabled = true
		
		_camera_data = camera_data
		
		_controller = FPSController.instantiate(_controller_data, _camera_data)
		_controller.position = Vector3(0.0, 0.0, -current_segment_index * MapSegment.LENGTH_3D)
		_current_segment_index = current_segment_index
		
		_controller.updated.connect(func_on_controller_updated, CONNECT_ONE_SHOT)
		Global.player_container.add_child(_controller)


func remove() -> void:
	var func_on_removed: Callable = func() -> void:
		set_physics_process(false)
		_controller = null
		_controller_data = null
		_camera_data = null
		_current_segment_index = 0
		removed.emit()
	
	var controller: FPSController = get_controller()
	
	if controller == null:
		func_on_removed.call()
		return
	
	controller.tree_exited.connect(func_on_removed, CONNECT_ONE_SHOT)
	controller.queue_free()
#endregion

#region Private Methods
func _ready() -> void:
	set_physics_process(false)


func _physics_process(_delta: float) -> void:
	var current_segment_index: int = roundi(-_controller.global_position.z / MapSegment.LENGTH_3D)
	
	if current_segment_index > _current_segment_index:
		_current_segment_index = current_segment_index
		segment_index_changed.emit(current_segment_index)
#endregion
