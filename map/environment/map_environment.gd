class_name MapEnvironment extends Node3D

#region Exports
@export_group("Interior Sky", "interior_sky_")
@export var interior_sky_shader_material: ShaderMaterial
#endregion

#region Public References
@onready var sun := %Sun as DirectionalLight3D

@onready var interior_sky := %InteriorSky as MeshInstance3D
@onready var interior_sky_distant := %InteriorSkyDistant as MeshInstance3D
@onready var interior_sky_mesh := interior_sky.mesh as SphereMesh

@onready var world_environment := %WorldEnvironment as WorldEnvironment
@onready var environment: Environment = world_environment.environment
#endregion

#region Public Methods
func update() -> void:
	interior_sky_mesh.material = interior_sky_shader_material
	_update_sky_visibility()
	set_physics_process(not Engine.is_editor_hint())
#endregion

#region Private Methods
func _ready() -> void:
	Session.game_mode_changed.connect(_on_session_game_mode_changed)
	set_physics_process(false)


func _update_sky_visibility() -> void:
	interior_sky.visible = (
		interior_sky_mesh.material != null and Session.game_mode == Session.GameMode.INTERIOR
		)


func _physics_process(_delta: float) -> void:
	interior_sky.global_position = Player.get_current_player_controller().global_position


func _on_session_game_mode_changed(_mode: Session.GameMode) -> void:
	_update_sky_visibility()
#endregion
