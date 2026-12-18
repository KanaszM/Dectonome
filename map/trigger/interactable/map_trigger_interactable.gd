@tool
class_name MapTriggerInteractable extends STTrigger

#region Enum
enum Type {
	NONE,
	TERMINAL,
	}
#endregion

#region Constants
const DEFAULT_COLOR: Color = Color("33ff007f")
#endregion

#region Signals
signal is_player_interactable(state: bool)
signal interacted
#endregion

#region Private Variables
var _type: Type
var _is_player_interactable: bool

var _excluded_rids: Array[RID]
var _excluded_rids_is_calculated: bool
#endregion

#region Public Methods
func get_type() -> Type:
	return _type


func set_as_player_interactable(state: bool) -> void:
	if state != _is_player_interactable:
		is_player_interactable.emit(state)
	
	_is_player_interactable = state


func interact() -> void:
	interacted.emit()


func get_excluded_rids() -> Array[RID]:
	if _excluded_rids_is_calculated:
		return _excluded_rids
	
	_excluded_rids = _get_collision_rids(get_parent())
	_excluded_rids_is_calculated = true
	
	return _excluded_rids
#endregion

#region Private Methods
func _ready() -> void:
	super._ready()
	color = DEFAULT_COLOR
	
	build()


func _get_collision_rids(node: Node) -> Array[RID]:
	var rids: Array[RID]
	
	if node == null:
		return rids
	
	if node is CollisionObject3D:
		rids.append((node as CollisionObject3D).get_rid())
	
	for child: Node in node.get_children():
		rids.append_array(_get_collision_rids(child))
	
	return rids
#endregion
