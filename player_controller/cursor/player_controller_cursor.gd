class_name PlayerControllerCursor extends Node3D

#region Public References
@onready var marker_exterior := %MarkerExterior as MeshInstance3D
@onready var marker_interior := %MarkerInterior as MeshInstance3D
#endregion

#region Private Variables
var _data: PlayerControllerData
var _origin: CollisionObject3D
var _viewport: Viewport
var _camera: Camera3D

var _initialized: bool

var _previous_position: Vector3
var _mouse_moved: bool
#endregion

#region Public Methods
func update(player_controller_data: PlayerControllerData) -> void:
	if not is_node_ready():
		return
	
	if player_controller_data == null:
		player_controller_data = PlayerControllerData.new()
	
	_data = player_controller_data
	
	if not _initialized:
		_origin = get_parent() as CollisionObject3D
		
		if _origin == null:
			push_error("PlayerControllerCursor must be a child of a CollisionObject3D!")
		
		_viewport = get_viewport()
		_camera = _viewport.get_camera_3d()
		_previous_position = global_position
		_initialized = true


func reset_position() -> void:
	if not is_inside_tree() or not is_instance_valid(_origin):
		return
	
	global_position = _origin.global_position
	_previous_position = global_position
	_mouse_moved = false


func apply_physics_process(delta: float) -> void:
	if (
		not visible
		or _data == null
		or not _initialized
		or not is_instance_valid(_origin)
		):
			return
	
	var next_position: Vector3 = _previous_position
	var keyboard_direction: Vector2 = _get_keyboard_direction()
	var origin_position: Vector3 = _origin.global_position
	
	var max_radius: float = maxf(0.0, _data.exterior_cursor_radius)
	var smoothing: float = _data.exterior_cursor_smoothing
	
	var mouse_position: Vector2 = _viewport.get_mouse_position()
	var mouse_moved: bool = _mouse_moved
	
	_mouse_moved = false
	
	#region Keyboard Movement
	if not keyboard_direction.is_zero_approx():
		var yaw: float = deg_to_rad(_data.exterior_camera_yaw_degrees)
		var movement_basis: Basis = Basis(Vector3.UP, yaw)
		var movement_direction: Vector3 = (
			Vector3(keyboard_direction.x, 0.0, keyboard_direction.y) * movement_basis
			)
		
		smoothing = 1.0
		next_position += (
			movement_direction
			* maxf(0.0, _data.exterior_cursor_keyboard_speed)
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
	
	var player_xz: Vector2 = Vector2(origin_position.x, origin_position.z)
	var cursor_xz: Vector2 = Vector2(next_position.x, next_position.z)
	
	cursor_xz = player_xz + (cursor_xz - player_xz).limit_length(max_radius)
	next_position = Vector3(
		cursor_xz.x, origin_position.y + _data.exterior_cursor_height_offset, cursor_xz.y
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


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or _data == null or not _initialized:
		return
	
	if event is InputEventMouseMotion:
		_mouse_moved = true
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
	if not _data.exterior_cursor_keyboard_enabled:
		return Vector2.ZERO
	
	return Vector2(
		_get_action_strength(_data.exterior_cursor_keyboard_input_right)
		- _get_action_strength(_data.exterior_cursor_keyboard_input_left),
		_get_action_strength(_data.exterior_cursor_keyboard_input_backward)
		- _get_action_strength(_data.exterior_cursor_keyboard_input_forward)
		).limit_length()


func _get_action_strength(action_name: StringName) -> float:
	return Input.get_action_strength(action_name) if InputMap.has_action(action_name) else 0.0
#endregion
