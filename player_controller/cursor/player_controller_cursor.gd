class_name PlayerControllerCursor extends Node3D

#region Public References
@onready var marker_exterior := %MarkerExterior as MeshInstance3D
@onready var marker_interior := %MarkerInterior as MeshInstance3D
#endregion

#region Private Variables
var _controller: PlayerController
var _viewport: Viewport
var _camera: Camera3D

var _is_initialized: bool
var _is_mouse_moved: bool

var _previous_position: Vector3
#endregion

#region Public Methods
func update() -> void:
	if not _is_initialized:
		_controller = Player.get_current_player_controller()
		_viewport = get_viewport()
		_camera = _viewport.get_camera_3d()
		_previous_position = global_position
		_is_initialized = true


func reset_position() -> void:
	if not is_inside_tree():
		return
	
	global_position = _controller.global_position
	_previous_position = global_position
	_is_mouse_moved = false


func apply_physics_process(delta: float) -> void:
	if not visible or not _is_initialized:
		return
	
	var next_position: Vector3 = _previous_position
	var keyboard_direction: Vector2 = _get_keyboard_direction()
	
	var max_radius: float = maxf(0.0, _controller.controller_data.exterior_cursor_radius)
	var smoothing: float = _controller.controller_data.exterior_cursor_smoothing
	
	var mouse_position: Vector2 = _viewport.get_mouse_position()
	var mouse_moved: bool = _is_mouse_moved
	
	_is_mouse_moved = false
	
	#region Keyboard Movement
	if not keyboard_direction.is_zero_approx():
		var yaw: float = deg_to_rad(_controller.controller_data.exterior_camera_yaw_degrees)
		var movement_basis: Basis = Basis(Vector3.UP, yaw)
		var movement_direction: Vector3 = (
			Vector3(keyboard_direction.x, 0.0, keyboard_direction.y) * movement_basis
			)
		
		smoothing = 1.0
		next_position += (
			movement_direction
			* maxf(0.0, _controller.controller_data.exterior_cursor_keyboard_speed)
			* maxf(0.0, delta)
			)
	#endregion
	
	#region Mouse Movement
	elif mouse_moved:
		var ray_origin: Vector3 = _camera.project_ray_origin(mouse_position)
		var mouse_hit: Variant = Plane(Vector3.UP, next_position.y).intersects_ray(
			ray_origin, _camera.project_ray_normal(mouse_position)
			)
		
		if mouse_hit != null:
			next_position.x = mouse_hit.x
			next_position.z = mouse_hit.z
	#endregion
	
	var player_xz: Vector2 = Vector2(_controller.global_position.x, _controller.global_position.z)
	var cursor_xz: Vector2 = Vector2(next_position.x, next_position.z)
	
	cursor_xz = player_xz + (cursor_xz - player_xz).limit_length(max_radius)
	next_position = Vector3(
		cursor_xz.x,
		_controller.global_position.y + _controller.controller_data.exterior_cursor_height_offset,
		cursor_xz.y
		)
	
	global_position = global_position.lerp(next_position, smoothing)
	_previous_position = global_position


func turn_node_towards(node: Node3D) -> void:
	if not is_instance_valid(node):
		return
	
	var direction: Vector3 = global_position - node.global_position
	
	direction.y = 0.0
	
	if direction.is_zero_approx():
		return
	
	node.basis = Basis.looking_at(direction, Vector3.UP)
#endregion

#region Private Methods
func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not _is_initialized:
		return
	
	if event is InputEventMouseMotion:
		_is_mouse_moved = true
		return
	
	if not event is InputEventMouseButton:
		return
	
	var mouse_button_event: InputEventMouseButton = event as InputEventMouseButton
	
	if not mouse_button_event.pressed:
		return
	
	if mouse_button_event.button_index == MOUSE_BUTTON_WHEEL_UP:
		pass
	
	elif mouse_button_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		pass
	
	else:
		return
	
	_viewport.set_input_as_handled()


func _get_keyboard_direction() -> Vector2:
	if not _controller.controller_data.exterior_cursor_keyboard_enabled:
		return Vector2.ZERO
	
	return Vector2(
		_get_action_strength(_controller.controller_data.exterior_cursor_keyboard_input_right)
		- _get_action_strength(_controller.controller_data.exterior_cursor_keyboard_input_left),
		_get_action_strength(_controller.controller_data.exterior_cursor_keyboard_input_backward)
		- _get_action_strength(_controller.controller_data.exterior_cursor_keyboard_input_forward)
		).limit_length()


func _get_action_strength(action_name: StringName) -> float:
	return Input.get_action_strength(action_name) if InputMap.has_action(action_name) else 0.0
#endregion
