@tool
class_name MapPropCamera1 extends STContainer

#region Exports
@export_range(0.0, 100.0, 0.001, "or_greater") var length: float = 4.0
@export_range(-360.0, 360.0, 1.0, "degrees") var rotation_z: float

@export_group("Follow", "follow_")
@export var follow_enabled: bool = true
@export_range(0.001, 100.0, 0.001, "or_greater") var follow_speed: float = 1.5
#endregion

#region Public References
@onready var pivot := %Pivot as Node3D
@onready var anchor := %Anchor as STAnchor3D

@onready var slope_base_1 := %SlopeBase1 as STSlope
@onready var slope_base_2 := %SlopeBase2 as STSlope
@onready var slope_side_1 := %SlopeSide1 as STSlope
@onready var slope_side_2 := %SlopeSide2 as STSlope

@onready var light_2d := %Light2D as STPolygon
#endregion

#region Public Methods
func build() -> void:
	var half_length: float = length / 2.0
	
	slope_base_1.data.geometry_height = length
	slope_side_1.data.geometry_height = half_length
	slope_side_1.data.geometry_distance = half_length
	light_2d.data.geometry_height = half_length
	light_2d.data.geometry_distance = half_length
	pivot.rotation.z = deg_to_rad(rotation_z)
	
	set_physics_process(follow_enabled and not Engine.is_editor_hint())
	super.build()
#endregion

#region Private Methods
func _ready() -> void:
	super._ready()
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	var local_target: Vector3 = (
		pivot.to_local(Player.get_current_player_controller().global_position) - anchor.position
		)
	
	anchor.rotation.y = lerp_angle(
		anchor.rotation.y, atan2(local_target.x, local_target.z), follow_speed * delta
		)
#endregion
