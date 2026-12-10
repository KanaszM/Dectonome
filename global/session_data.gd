class_name SessionData extends Resource

#region Exports
@export_group("Map", "map_")
@export var map_preset_uid: String
@export var map_checkpoint_id: int

@export_group("Player", "player_")
@export var player_data: PlayerControllerData
#endregion
