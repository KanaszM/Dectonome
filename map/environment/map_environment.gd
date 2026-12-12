@tool
class_name MapEnvironment extends Node3D

#region Public References
@onready var sun := %Sun as DirectionalLight3D
@onready var world_environment := %WorldEnvironment as WorldEnvironment
@onready var environment: Environment = world_environment.environment

@onready var player_follow_nodes := %PlayerFollowNodes as Node3D
@onready var pf_exterior := %PFExterior as Node3D
@onready var pf_interior := %PFInterior as Node3D

@onready var pfe_dust := %PFEDust as MeshInstance3D
@onready var pfe_dust_mesh := pfe_dust.mesh as PlaneMesh
@onready var pfe_dust_material := pfe_dust_mesh.material as ShaderMaterial
@onready var pfe_dust_shader := pfe_dust_material.shader as Shader

@onready var pfi_sky := %PFISky as MeshInstance3D
@onready var pfi_sky_mesh := pfi_sky.mesh as SphereMesh
@onready var pfi_sky_material := pfi_sky_mesh.material as ShaderMaterial
@onready var pfi_sky_shader := pfi_sky_material.shader as Shader

@onready var pfi_dust := %PFIDust as MeshInstance3D
@onready var pfi_dust_mesh := pfi_dust.mesh as SphereMesh
@onready var pfi_dust_material := pfi_dust_mesh.material as ShaderMaterial
@onready var pfi_dust_shader := pfi_dust_material.shader as Shader
#endregion

#region Public Methods
func update() -> bool:
	if Engine.is_editor_hint():
		return false
	
	if not Session.game_mode_changed.is_connected(_on_session_game_mode_changed):
		Session.game_mode_changed.connect(_on_session_game_mode_changed)
	
	_update_player_follow_nodes_visibility()
	set_physics_process(true)
	
	return true
#endregion

#region Private Methods
func _ready() -> void:
	set_physics_process(false)
	player_follow_nodes.visible = false


func _update_player_follow_nodes_visibility() -> void:
	player_follow_nodes.visible = true
	
	match Session.game_mode:
		Session.GameMode.EXTERIOR:
			pf_interior.visible = false
			pf_exterior.visible = true
		
		Session.GameMode.INTERIOR:
			pf_interior.visible = true
			pf_exterior.visible = false


func _physics_process(_delta: float) -> void:
	pf_interior.global_position = Player.get_current_player_controller().global_position


func _on_session_game_mode_changed(_mode: Session.GameMode) -> void:
	_update_player_follow_nodes_visibility()
#endregion
