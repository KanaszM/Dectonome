class_name MapEnvironment extends Node3D

#region Public References
@onready var sun := %Sun as DirectionalLight3D
@onready var world_environment := %WorldEnvironment as WorldEnvironment
@onready var environment: Environment = world_environment.environment
#endregion
