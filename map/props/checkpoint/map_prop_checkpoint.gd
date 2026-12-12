@tool
class_name MapPropCheckpoint extends STMarker

#region Constants
const GROUP: StringName = &"MapPropCheckpoint"

const LIGHT_SPECULAR_BOUNDS: Vector2 = Vector2(0.5, 2.0)
const LIGHT_SPECULAR_TWEEN_SPEED: float = 2.0
#endregion

#region Exports
@export var game_mode: Session.GameMode
#endregion

#region Public References
@onready var container := %Container as STContainer
@onready var anchor := %Anchor as STAnchor3D
@onready var trigger := %Trigger as STTrigger

@onready var platform := %Platform as STPolygon
@onready var light_2d := %Light2D as STFloor
@onready var light_3d := %Light3D as OmniLight3D
#endregion

#region Public Methods
func build() -> void:
	container.height_offset = height
	height = height + platform.data.geometry_distance
	
	if _is_editor:
		container.build()
	
	#else:
	#	await trigger.ready
	#	var area: Area3D = trigger.get_area()
	#	
	#	if not area.body_entered.is_connected(_on_area_body_entered):
	#		area.body_entered.connect(_on_area_body_entered)
	#	
	#	set_active(Hub.profile.map_current_checkpoint_id == id_index)
	
	super.build()


func set_active(state: bool) -> void:
	light_3d.visible = state
	light_2d.visible = state
	
	if state:
		create_tween().tween_property(
			light_3d, ^"light_specular", LIGHT_SPECULAR_BOUNDS.x, LIGHT_SPECULAR_TWEEN_SPEED
			).from(LIGHT_SPECULAR_BOUNDS.y)


func get_all_checkpoints() -> Array[MapPropCheckpoint]:
	return Array(
		get_tree().get_nodes_in_group(GROUP), TYPE_OBJECT, &"Node2D", MapPropCheckpoint
		) as Array[MapPropCheckpoint]
#endregion

#region Private Methods
func _ready() -> void:
	super._ready()
	add_to_group(GROUP)
	
	if not _is_editor:
		trigger.callback_body_entered = _on_area_body_entered
		set_active(Hub.profile.map_current_checkpoint_id == id_index)


func _on_area_body_entered(body: Node3D) -> void:
	if not body is PlayerController:
		return
	
	if id_index != Hub.profile.map_current_checkpoint_id:
		Hub.profile.map_current_checkpoint_id = id_index
		
		if Hub.profile.settings.auto_save_on_checkpoints:
			ProfileManager.save_profile(Hub.profile)
		
		for checkpoint: MapPropCheckpoint in get_all_checkpoints():
			checkpoint.set_active(checkpoint.id_index == id_index)
#endregion
