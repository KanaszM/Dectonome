extends Node

#region Signals
signal current_scene_removed
signal current_scene_changed(state: bool, type: UIScene.Type)
#endregion

#region Private Variables
var _current_ui_scene: UIScene
#endregion

#region Public Methods
func get_current_scene() -> UIScene:
	if _current_ui_scene != null:
		return _current_ui_scene
	
	for child: Node in Global.ui_container.get_children():
		if child is UIScene:
			return child as UIScene
	
	return null


func remove_current_scene() -> void:
	var func_on_current_scene_tree_exited: Callable = func() -> void:
		_current_ui_scene = null
		current_scene_removed.emit()
	
	var current_scene: UIScene = get_current_scene()
	
	if current_scene == null:
		func_on_current_scene_tree_exited.call()
		return
	
	current_scene.tree_exited.connect(func_on_current_scene_tree_exited, CONNECT_ONE_SHOT)
	current_scene.queue_free()


func change_current_scene(type: UIScene.Type) -> void:
	var func_on_result: Callable = func(state: bool, error_message: String = "") -> void:
		if not state and not error_message.is_empty():
			push_error(error_message)
		
		current_scene_changed.emit(state, type)
	
	var current_scene: UIScene = get_current_scene()
	
	if current_scene != null:
		func_on_result.call(false, "An UIScene is already set!")
		return
	
	_current_ui_scene = UIScene.instantiate(type)
	
	if _current_ui_scene == null:
		func_on_result.call(false)
		return
	
	_current_ui_scene.ready.connect(func_on_result.bind(true), CONNECT_ONE_SHOT)
	Global.ui_container.add_child.call_deferred(_current_ui_scene)


func replace_current_scene(type: UIScene.Type) -> void:
	current_scene_removed.connect(change_current_scene.bind(type), CONNECT_ONE_SHOT)
	remove_current_scene()
#endregion
