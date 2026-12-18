@tool
class_name MapPropToolShaperVisibilityToggler extends Node

#region Exports
@export_tool_button("Show") var editor_button_show: Callable = _update.bind(true)
@export_tool_button("Hide") var editor_button_hide: Callable = _update.bind(false)

@export var shaper_parents: Array[Node]
@export var editor_sprite: MapPropToolEditorSprite
#endregion

#region Private Methods
func _update(state: bool) -> void:
	for node: Node in shaper_parents:
		for child: Node in node.get_children():
			if child is CanvasItem:
				(child as CanvasItem).visible = state
	
	if editor_sprite != null:
		editor_sprite.visible = not state
#endregion
