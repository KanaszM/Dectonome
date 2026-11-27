class_name UISceneSessionReset extends UIScene

#region Public References
@onready var background_panel := %BackgroundPanel as PanelContainer
@onready var background_margin := %BackgroundMargin as MarginContainer

@onready var loading_panel := %LoadingPanel as PanelContainer
@onready var loading_v_box := %LoadingVBox as VBoxContainer
@onready var loading_label_title := %LoadingLabelTitle as Label

@onready var loading_h_box_progress_main := %LoadingHBoxProgressMain as HBoxContainer
@onready var loading_label_progress_main_count_current := (
	%LoadingLabelProgressMainCountCurrent as Label
	)
@onready var loading_progres_main := %LoadingProgresMain as ProgressBar
@onready var loading_label_progress_main_count_max := %LoadingLabelProgressMainCountMax as Label

@onready var loading_h_box_progress_sub := %LoadingHBoxProgressSub as HBoxContainer
@onready var loading_label_progress_sub_count_current := (
	%LoadingLabelProgressSubCountCurrent as Label
	)
@onready var loading_progres_sub := %LoadingProgresSub as ProgressBar
@onready var loading_label_progress_sub_count_max := %LoadingLabelProgressSubCountMax as Label

@onready var loading_h_box_labels := %LoadingHBoxLabels as HBoxContainer
@onready var loading_label_main_step := %LoadingLabelMainStep as Label
@onready var loading_label_sub_step := %LoadingLabelSubStep as Label
#endregion

#region Public Methods (Main Progress)
func set_main_progress_max_value(value: int) -> void:
	loading_progres_main.max_value = float(value)
	loading_label_progress_main_count_max.text = str(value)
	_update_nodes_visibility()


func set_main_progress_text(text: String) -> void:
	loading_label_main_step.text = text
	_update_nodes_visibility()


func increment_main_progress_current_value() -> void:
	loading_progres_main.value += 1.0
	loading_label_progress_main_count_current.text = str(int(loading_progres_main.value))
	_update_nodes_visibility()
#endregion

#region Public Methods (Sub Progress)
func set_sub_progress_max_value(value: int) -> void:
	loading_progres_sub.max_value = float(value)
	loading_label_progress_sub_count_max.text = str(value)
	_update_nodes_visibility()


func set_sub_progress_text(text: String) -> void:
	loading_label_sub_step.text = text
	_update_nodes_visibility()


func increment_sub_progress_current_value() -> void:
	loading_progres_sub.value += 1.0
	loading_label_progress_sub_count_current.text = str(int(loading_progres_sub.value))
	_update_nodes_visibility()
#endregion

#region Private Methods
func _ready() -> void:
	_update_nodes_visibility()


func _update_nodes_visibility() -> void:
	var main_progress_available: bool = loading_progres_main.max_value > 0.0
	var sub_progress_available: bool = loading_progres_sub.max_value > 0.0
	
	loading_h_box_progress_main.visible = main_progress_available
	loading_h_box_progress_sub.visible = sub_progress_available
	loading_label_main_step.visible = (
		not loading_label_main_step.text.is_empty() and main_progress_available
		)
	loading_label_sub_step.visible = (
		not loading_label_sub_step.text.is_empty() and sub_progress_available
		)
	loading_h_box_labels.visible = main_progress_available or sub_progress_available
#endregion
