extends Node # Autoload #5: UI

#region Signals
signal scene_set(state: bool)
signal scene_removed(state: bool)
#endregion

#region Private Variables
var _cached_scenes: Dictionary[UIScenes.Type, UIScene]
#endregion

#region Public Methods
func get_scene(type: UIScenes.Type) -> UIScene:
	if type in _cached_scenes:
		return _cached_scenes[type]
	
	for child: Node in Hub.ui_container.get_children():
		if child is UIScene:
			var scene := child as UIScene
			
			if scene.get_type() == type:
				return scene
	
	return null


func get_all_scenes() -> Array[UIScene]:
	var all_scenes: Array[UIScene]
	
	for child: Node in Hub.ui_container.get_children():
		if child is UIScene:
			all_scenes.append(child as UIScene)
	
	return all_scenes


func set_scene(type: UIScenes.Type) -> void:
	var func_on_result: Callable = func(state: bool, error_message: String = "") -> void:
		if not error_message.is_empty():
			push_error("Set UI Scene :: %s! Type: %s" % [
				error_message, UtilsSystem.enum_to_str_capizalized(UIScenes.Type, type)
				])
		
		scene_set.emit(state)
	
	if get_scene(type) != null:
		func_on_result.call(false, "Already exists")
		return
	
	var scene_instance: UIScene = UIScenes.get_instance(type)
	
	if scene_instance == null:
		func_on_result.call(false, "Could not be instanced")
		return
	
	var func_on_ready: Callable = func() -> void:
		var func_on_updated: Callable = func(state: bool) -> void:
			if not state:
				func_on_result.call(false, "Update failed")
				return
			
			if not scene_instance.is_valid():
				func_on_result.call(false, "Is invalid")
				return
			
			_cached_scenes[type] = scene_instance
			func_on_result.call(true)
		
		scene_instance.updated.connect(func_on_updated, CONNECT_ONE_SHOT)
		scene_instance.update()
	
	scene_instance.ready.connect(func_on_ready, CONNECT_ONE_SHOT)
	Hub.ui_container.add_child(scene_instance)


func remove_scene(type: UIScenes.Type) -> void:
	var func_on_result: Callable = func(state: bool, error_message: String = "") -> void:
		if not error_message.is_empty():
			push_error("Remove UI Scene :: %s! Type: %s" % [
				error_message, UtilsSystem.enum_to_str_capizalized(UIScenes.Type, type)
				])
		
		scene_removed.emit(state)
	
	var scene_instance: UIScene = get_scene(type)
	
	if scene_instance == null:
		func_on_result.call(false, "Does not exist")
		return
	
	var func_on_tree_exited: Callable = func() -> void:
		_cached_scenes.erase(type)
		func_on_result.call(true)
	
	scene_instance.tree_exited.connect(func_on_tree_exited, CONNECT_ONE_SHOT)
	scene_instance.queue_free()


func remove_all_scenes() -> void:
	for scene: UIScene in get_all_scenes():
		remove_scene(scene.get_type())


func toggle_scene(type: UIScenes.Type) -> void:
	if get_scene(type):
		remove_scene(type)
	
	else:
		set_scene(type)
#endregion

#region Private Methods
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
#endregion
