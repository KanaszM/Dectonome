class_name PlayerControllerExteriorCursor extends Node3D

#region Constants
const TWEEN_HIGHLIGHT_SPEED_ON: float = 0.25
const TWEEN_HIGHLIGHT_SPEED_OFF: float = 0.2
#endregion

#region Exports
@export var player: PlayerController
#endregion

#region Public References
@onready var outer := %Outer as MeshInstance3D
@onready var outer_mesh := outer.mesh as TorusMesh

@onready var inner := %Inner as MeshInstance3D
@onready var inner_mesh := inner.mesh as CapsuleMesh

@onready var highlight := %Highlight as MeshInstance3D
@onready var highlight_mesh := highlight.mesh as TorusMesh

@onready var light := %Light as OmniLight3D
#endregion

#region Private Variables
var _is_valid: bool
var _is_enabled: bool
var _is_mouse_moved: bool

var _previous_position: Vector3

var _detected_interactables: Array[MapTriggerInteractable]
var _selected_interactable: MapTriggerInteractable
var _manual_interactable_selection_active: bool

var _tween_highlight: Tween
#endregion

#region Public Methods
func set_enabled(state: bool) -> void:
	if not _is_valid:
		return
	
	_is_enabled = state
	visible = state
	
	if state:
		reset_position()
	
	else:
		_select_interactable(null)


func reset_position() -> void:
	if not _is_valid or not is_inside_tree():
		return
	
	global_position = player.global_position
	_previous_position = global_position
	_is_mouse_moved = false


func apply_physics_process(delta: float) -> void:
	if not _is_valid or not _is_enabled:
		return
	
	_process_input_position(delta)
	_process_interactables_detection()
#endregion

#region Private Methods
func _ready() -> void:
	if player == null:
		push_error("No PlayerController reference was provided!")
		return
	
	_is_valid = true
	_previous_position = global_position
	set_enabled(_is_enabled)


func _unhandled_input(event: InputEvent) -> void:
	if not _is_enabled or not is_visible_in_tree():
		return
	
	if event.is_action_pressed(Hub.INPUT_INTERACT):
		if is_instance_valid(_selected_interactable):
			_selected_interactable.interact()
			Hub.viewport.set_input_as_handled()
		
		return
	
	if event.is_action_pressed(Hub.INPUT_CYCLE_LEFT):
		_cycle_selected_interactable(false)
		Hub.viewport.set_input_as_handled()
	
	if event.is_action_pressed(Hub.INPUT_CYCLE_RIGHT):
		_cycle_selected_interactable(true)
		Hub.viewport.set_input_as_handled()
	
	if event is InputEventMouseMotion:
		_is_mouse_moved = true
		return
	
	if event is InputEventMouseButton:
		var mouse_button_event: InputEventMouseButton = event as InputEventMouseButton
		
		if not mouse_button_event.pressed:
			return
		
		if mouse_button_event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cycle_selected_interactable(false)
		
		elif mouse_button_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cycle_selected_interactable(true)
		
		else:
			return
		
		Hub.viewport.set_input_as_handled()


func _process_input_position(delta: float) -> void:
	#region Data
	var next_position: Vector3 = _previous_position
	var current_smoothing: float = player.controller_data.exterior_cursor_smoothing
	var mouse_moved: bool = _is_mouse_moved
	
	_is_mouse_moved = false
	#endregion
	
	#region Mouse Input
	if mouse_moved:
		var mouse_position: Vector2 = Hub.viewport.get_mouse_position()
		var cast_position: Vector3 = IntersectedRay.cast_plane(
			Plane(Vector3.UP, next_position.y),
			Hub.camera.project_ray_origin(mouse_position),
			Hub.camera.project_ray_normal(mouse_position)
			)
		
		if cast_position != Vector3.INF:
			next_position.x = cast_position.x
			next_position.z = cast_position.z
	#endregion
	
	#region Keyboard Input
	else:
		if player.controller_data.exterior_cursor_keyboard_enabled:
			var keyboard_direction: Vector2 = Vector2(
				Input.get_action_strength(Hub.INPUT_CURSOR_MOVE_RIGHT)
				- Input.get_action_strength(Hub.INPUT_CURSOR_MOVE_LEFT),
				Input.get_action_strength(Hub.INPUT_CURSOR_MOVE_DOWN)
				- Input.get_action_strength(Hub.INPUT_CURSOR_MOVE_UP)
				).limit_length()
			
			if not keyboard_direction.is_zero_approx():
				var yaw: float = deg_to_rad(player.controller_data.exterior_camera_yaw_degrees)
				var movement_basis: Basis = Basis(Vector3.UP, yaw)
				var movement_direction: Vector3 = (
					Vector3(keyboard_direction.x, 0.0, keyboard_direction.y) * movement_basis
					)
				
				current_smoothing = 1.0
				next_position += (
					movement_direction
					* maxf(0.0, player.controller_data.exterior_cursor_keyboard_speed)
					* maxf(0.0, delta)
					)
	#endregion
	
	#region Apply Next Position
	next_position.y = (
		player.global_position.y + player.controller_data.exterior_cursor_height_offset
		)
	next_position = _clamp_cursor_position_to_screen(next_position)
	
	global_position = global_position.lerp(next_position, current_smoothing)
	_previous_position = global_position
	#endregion


func _process_interactables_detection() -> void:
	#region Data
	var valid_interactables: Array[MapTriggerInteractable]
	var mapped_interactable_screen_positions: Dictionary[MapTriggerInteractable, Vector2]
	var cursor_screen_position: Vector2 = Hub.camera.unproject_position(global_position)
	#endregion
	
	#region Player-Detected Area3D Nodes Iteration
	for area: Area3D in player.exterior_interactable_detector_area.get_overlapping_areas():
		#region Node Check
		if not area is STArea:
			continue
		
		var st_area := area as STArea
		
		if not st_area.shaper is MapTriggerInteractable:
			continue
		
		var interactable := st_area.shaper as MapTriggerInteractable
		#endregion
		
		#region Player Distance to Interactable Check
		var interactable_position: Vector3 = st_area.get_convex_shape_centroid()
		var player_distance_to_interactable: float = Vector2(
			player.global_position.x, player.global_position.z
			).distance_to(Vector2(interactable_position.x, interactable_position.z))
		
		if (
			player_distance_to_interactable
			> player.controller_data.exterior_interactables_max_distance
			):
				continue
		#endregion
		
		#region Cursor Distance to Interactable Check
		var interactable_screen_position: Vector2 = (
			Hub.camera.unproject_position(interactable_position)
			)
		var cursor_distance_to_interactable: float = cursor_screen_position.distance_to(
			interactable_screen_position
			)
		
		if (
			cursor_distance_to_interactable
			> player.controller_data.exterior_interactables_screen_radius
			):
				continue
		#endregion
		
		#region Collisions Between Player and Interactable Check
		var exclude: Array[RID] = [player.get_rid()]
		
		exclude.append_array(interactable.get_excluded_rids())
		
		var intersected_ray: IntersectedRay = IntersectedRay.cast(
			Hub.direct_space_state,
			player.global_position,
			interactable_position,
			exclude,
			)
		
		if not intersected_ray.is_valid():
			valid_interactables.append(interactable)
			mapped_interactable_screen_positions[interactable] = interactable_screen_position
		#endregion
	#endregion
	
	#region Validate Interactables
	valid_interactables.sort_custom(
		func(a: MapTriggerInteractable, b: MapTriggerInteractable) -> bool:
			return (
				cursor_screen_position.distance_to(mapped_interactable_screen_positions[a])
				< cursor_screen_position.distance_to(mapped_interactable_screen_positions[b])
				)
			)
	
	_detected_interactables = valid_interactables
	#endregion
	
	#region Select First Interactable
	if _manual_interactable_selection_active and valid_interactables.has(_selected_interactable):
		return
	
	_manual_interactable_selection_active = false
	_select_interactable(valid_interactables[0] if not valid_interactables.is_empty() else null)
	#endregion


func _clamp_cursor_position_to_screen(current_position: Vector3) -> Vector3:
	var margin: float = maxf(0.0, player.controller_data.exterior_cursor_screen_margin)
	var viewport_size: Vector2 = Hub.viewport.get_visible_rect().size
	var screen_point: Vector2 = Hub.camera.unproject_position(current_position)
	var clamped_point: Vector2 = Vector2(
		clampf(screen_point.x, margin, maxf(margin, viewport_size.x - margin)),
		clampf(screen_point.y, margin, maxf(margin, viewport_size.y - margin))
		)
	
	if clamped_point.is_equal_approx(screen_point):
		return current_position
	
	var cast_position: Vector3 = IntersectedRay.cast_plane(
		Plane(Vector3.UP, current_position.y),
		Hub.camera.project_ray_origin(clamped_point),
		Hub.camera.project_ray_normal(clamped_point)
		)
	
	return cast_position if cast_position != Vector3.INF else current_position


func _select_interactable(interactable: MapTriggerInteractable) -> void:
	if interactable == _selected_interactable:
		return
	
	var had_selection: bool = is_instance_valid(_selected_interactable)
	var has_selection: bool = is_instance_valid(interactable)
	
	if had_selection:
		_selected_interactable.set_as_player_interactable(false)
	
	_selected_interactable = interactable
	
	if has_selection:
		_selected_interactable.set_as_player_interactable(true)
	
	if has_selection != had_selection:
		_animate_highlight(has_selection)


func _animate_highlight(state: bool) -> void:
	if is_instance_valid(_tween_highlight):
		_tween_highlight.kill()
	
	if state:
		highlight.visible = true
		highlight.scale = Vector3.ZERO
	
	_tween_highlight = create_tween()
	_tween_highlight.tween_property(
		highlight,
		^"scale",
		Vector3.ONE if state else Vector3.ZERO,
		TWEEN_HIGHLIGHT_SPEED_ON if state else TWEEN_HIGHLIGHT_SPEED_OFF
		).set_trans(Tween.TRANS_BACK if state else Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	
	if not state:
		_tween_highlight.tween_callback(func() -> void: highlight.visible = false)


func _cycle_selected_interactable(mode: bool) -> void:
	if _detected_interactables.size() < 2:
		return
	
	var step: int = 1 if mode else -1
	var current_index: int = _detected_interactables.find(_selected_interactable)
	var next_index: int = wrapi(current_index + step, 0, _detected_interactables.size())
	
	_manual_interactable_selection_active = true
	_select_interactable(_detected_interactables[next_index])
#endregion
