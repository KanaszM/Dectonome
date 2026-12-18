class_name MapPropToolEditorSprite extends Sprite2D

#region Private Methods
func _ready() -> void:
	if not Engine.is_editor_hint():
		queue_free()
#endregion
