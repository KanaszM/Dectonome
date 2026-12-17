class_name UISceneSessionMenu extends UIScene

#region Public References
@onready var background_color := %BackgroundColor as ColorRect

@onready var buttons_center := %ButtonsCenter as CenterContainer
@onready var buttons_v_box := %ButtonsVBox as VBoxContainer
@onready var button_continue := %ButtonContinue as Button
@onready var button_exit := %ButtonExit as Button
#endregion

#region Private Methods
func _update() -> bool:
	for button: Button in [
		button_continue, button_exit
		] as Array[Button]:
			if not button.pressed.is_connected(_on_button_pressed):
				button.pressed.connect(_on_button_pressed.bind(button))
	
	return true


func _on_button_pressed(button: Button) -> void:
	match button:
		button_continue:
			Hub.set_paused(false)
			UI.remove_scene(_type)
		
		button_exit:
			Hub.exit()
#endregion
