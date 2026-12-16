class_name IntersectedRay extends RefCounted

#region Private Variables
var _is_valid: bool
var _query: PhysicsRayQueryParameters3D

var _collider: Object
var _collider_id: int
var _normal: Vector3
var _position: Vector3
var _face_index: int = -1
var _rid: RID = RID()
var _shape: int = -1
#endregion

#region Public Methods
static func cast(
	direct_space_state: PhysicsDirectSpaceState3D,
	from: Vector3,
	to: Vector3,
	exclude: Array[RID] = [],
	collision_mask: int = 0xFFFFFFFF,
	collide_with_bodies: bool = true,
	collide_with_areas: bool = false,
	) -> IntersectedRay:
		var ray: IntersectedRay = IntersectedRay.new()
		
		ray.recast(
			direct_space_state,
			from,
			to,
			exclude,
			collision_mask,
			collide_with_bodies,
			collide_with_areas
			)
		
		return ray


static func cast_plane(plane: Plane, from: Vector3, direction: Vector3) -> Vector3:
	var result: Variant = plane.intersects_ray(from, direction)
	
	return Vector3.INF if result == null else result as Vector3


func is_valid() -> bool:
	return _is_valid


func get_collider() -> Object:
	return _collider


func get_collider_id() -> int:
	return _collider_id


func get_normal() -> Vector3:
	return _normal


func get_position() -> Vector3:
	return _position


func get_face_index() -> int:
	return _face_index


func get_rid() -> RID:
	return _rid


func get_shape() -> int:
	return _shape


func intersect(
	direct_space_state: PhysicsDirectSpaceState3D,
	ray_query: PhysicsRayQueryParameters3D,
	) -> bool:
		_reset()
		
		if direct_space_state == null or ray_query == null:
			return false
		
		var results: Dictionary = direct_space_state.intersect_ray(ray_query)
		
		if results.is_empty():
			return false
		
		_is_valid = true
		_collider = results.collider
		_collider_id = results.collider_id
		_normal = results.normal
		_position = results.position
		_face_index = results.face_index
		_rid = results.rid
		_shape = results.shape
		
		return true


func recast(
	direct_space_state: PhysicsDirectSpaceState3D,
	from: Vector3,
	to: Vector3,
	exclude: Array[RID] = [],
	collision_mask: int = 0xFFFFFFFF,
	collide_with_bodies: bool = true,
	collide_with_areas: bool = false,
	) -> bool:
		if _query == null:
			_query = PhysicsRayQueryParameters3D.new()
		
		_query.from = from
		_query.to = to
		_query.collision_mask = collision_mask
		_query.exclude = exclude
		_query.collide_with_bodies = collide_with_bodies
		_query.collide_with_areas = collide_with_areas
		
		return intersect(direct_space_state, _query)
#endregion

#region Private Methods
func _init(
	direct_space_state: PhysicsDirectSpaceState3D = null,
	ray_query: PhysicsRayQueryParameters3D = null,
	) -> void:
		intersect(direct_space_state, ray_query)


func _reset() -> void:
	_is_valid = false
	_collider = null
	_collider_id = 0
	_normal = Vector3.ZERO
	_position = Vector3.ZERO
	_face_index = -1
	_rid = RID()
	_shape = -1
#endregion
