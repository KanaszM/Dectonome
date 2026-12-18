extends Node # Autoload #1: Hub

#region Constants (Input)
const INPUT_MOVE_LEFT: String = &"move_left"
const INPUT_MOVE_RIGHT: String = &"move_right"
const INPUT_MOVE_UP: String = &"move_up"
const INPUT_MOVE_DOWN: String = &"move_down"
const INPUT_MOVE_WALK: String = &"move_walk"
const INPUT_MOVE_RUN: String = &"move_run"
const INPUT_MOVE_JUMP: String = &"move_jump"

const INPUT_CURSOR_MOVE_LEFT: String = &"cursor_move_left"
const INPUT_CURSOR_MOVE_RIGHT: String = &"cursor_move_right"
const INPUT_CURSOR_MOVE_UP: String = &"cursor_move_up"
const INPUT_CURSOR_MOVE_DOWN: String = &"cursor_move_down"

const INPUT_RELEASE_MOUSE: String = &"release_mouse"
const INPUT_PAUSE: String = &"pause"
const INPUT_INTERACT: String = &"interact"
const INPUT_BACK: String = &"back"
const INPUT_SCREENSHOT: String = &"screenshot"
const INPUT_CYCLE_LEFT: String = &"cycle_left"
const INPUT_CYCLE_RIGHT: String = &"cycle_right"
#endregion

#region Constants (Surfaces)
const SURFACE_GLASS_1: StringName = &"glass_1"
const SURFACE_METAL_1: StringName = &"metal_1"
const SURFACE_SAND_1: StringName = &"sand_1"
const SURFACE_STONE_1: StringName = &"stone_1"

const SINKABLE_SURFACES: Array[StringName] = [SURFACE_SAND_1]
#endregion

#region Constants (File Data)
const SCREENSHOT_DIR: String = "screenshots"
const SCREENSHOT_EXTENSION: String = "png"
const SCREENSHOT_PREFIX: String = "img"
#endregion

#region Signals
signal paused(state: bool)
#endregion

#region Public References
var main: Main
var profile: Profile

var map_preset_container: Node3D
var player_controller_container: Node3D
var ui_container: CanvasLayer

var viewport: Viewport
var camera: Camera3D
var world_3d: World3D
var direct_space_state: PhysicsDirectSpaceState3D
#endregion

#region Private Varaibles
var _is_paused: bool
#endregion

#region Public Methods
func is_paused() -> bool:
	return _is_paused


func set_paused(state: bool, paused_time_scale: float = 0.0) -> void:
	_is_paused = state
	
	Engine.time_scale = paused_time_scale if state else 1.0
	
	paused.emit(state)
	get_tree().paused = state


func toggle_paused() -> void:
	set_paused(not _is_paused)


func exit() -> void:
	get_tree().quit()


func take_screenshot() -> void:
	if viewport == null:
		push_error("The viewport reference is currently null!")
		return
	
	var path_dir: String = OS.get_user_data_dir().path_join(SCREENSHOT_DIR)
	
	if not DirAccess.dir_exists_absolute(path_dir):
		var error_dir: Error = DirAccess.make_dir_absolute(path_dir)
		
		if error_dir != OK:
			push_error(
				"Could not create dir at path: %s! Error: %s" % [path_dir, error_string(error_dir)]
				)
			return
	
	await RenderingServer.frame_post_draw
	var texture: ViewportTexture = viewport.get_texture()
	
	if texture == null:
		push_error("Could not capture the viewport texture!")
		return
	
	var image: Image = texture.get_image()
	
	if image == null:
		push_error("Could not fetch the image from the viewpoer texture!")
		return
	
	var path_file: String = path_dir.path_join("%s_%s.%s" % [
		SCREENSHOT_PREFIX, DateTime.stamp(), SCREENSHOT_EXTENSION
		])
	var error_file: Error = image.save_png(path_file)
	
	if error_file != OK:
		push_error(
			"Could not save image at path: %s! Error: %s" % [path_file, error_string(error_file)]
			)
		return
#endregion

#region Private Methods
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(INPUT_SCREENSHOT):
		take_screenshot()
	
	elif event.is_action_pressed(INPUT_PAUSE):
		toggle_paused()
		UI.toggle_scene(UIScenes.Type.MENU_SESSION)
#endregion
