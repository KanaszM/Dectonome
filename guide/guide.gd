@tool
class_name Guide extends Control

#region Enums
#endregion

#region Constants
const FRAME_OPEN: int = 0
const FRAME_CLOSED: int = 3

const BLINK_TEXTURES: Array[Texture2D] = [
	preload("res://resources/images/img_guide_1_blink_01.png"),
	preload("res://resources/images/img_guide_1_blink_02.png"),
	preload("res://resources/images/img_guide_1_blink_03.png"),
	preload("res://resources/images/img_guide_1_blink_04.png"),
	preload("res://resources/images/img_guide_1_blink_05.png"),
	preload("res://resources/images/img_guide_1_blink_06.png"),
	preload("res://resources/images/img_guide_1_blink_07.png")
]

const LEFT_EYE_MASKS: Array[Texture2D] = [
	preload("res://resources/images/img_guide_1_blink_01_left_eye_mask.png"),
	preload("res://resources/images/img_guide_1_blink_02_left_eye_mask.png"),
	preload("res://resources/images/img_guide_1_blink_03_left_eye_mask.png"),
	preload("res://resources/images/img_guide_1_blink_04_left_eye_mask.png"),
	preload("res://resources/images/img_guide_1_blink_05_left_eye_mask.png"),
	preload("res://resources/images/img_guide_1_blink_06_left_eye_mask.png"),
	preload("res://resources/images/img_guide_1_blink_07_left_eye_mask.png")
]

const RIGHT_EYE_MASKS: Array[Texture2D] = [
	preload("res://resources/images/img_guide_1_blink_01_right_eye_mask.png"),
	preload("res://resources/images/img_guide_1_blink_02_right_eye_mask.png"),
	preload("res://resources/images/img_guide_1_blink_03_right_eye_mask.png"),
	preload("res://resources/images/img_guide_1_blink_04_right_eye_mask.png"),
	preload("res://resources/images/img_guide_1_blink_05_right_eye_mask.png"),
	preload("res://resources/images/img_guide_1_blink_06_right_eye_mask.png"),
	preload("res://resources/images/img_guide_1_blink_07_right_eye_mask.png")
]
#endregion

#region Signals
signal animation_finished(animation_name: StringName)
#endregion

#region Exports
@export_group("Editor Preview")
@export_tool_button("Fade In") var tool_fade_in: Callable = fade_in
@export_tool_button("Fade Out") var tool_fade_out: Callable = fade_out
@export_tool_button("Blink In") var tool_blink_in: Callable = blink_in
@export_tool_button("Blink Out") var tool_blink_out: Callable = blink_out
@export_tool_button("Blink Once") var tool_blink_once: Callable = blink_once

@export_group("Display")
@export_range(0.0, 1.0, 0.01) var opacity: float = 1.0:
	set(value):
		opacity = clampf(value, 0.0, 1.0)
		modulate.a = opacity

@export_group("Eyes")
@export_color_no_alpha var eye_color_left: Color = Color.WHITE:
	set(value):
		eye_color_left = value
		_update_eye_material()
@export_color_no_alpha var eye_color_right: Color = Color.WHITE:
	set(value):
		eye_color_right = value
		_update_eye_material()
@export_range(0.0, 8.0, 0.05, "or_greater") var eye_emission_left: float = 0.0:
	set(value):
		eye_emission_left = maxf(value, 0.0)
		_update_eye_material()
@export_range(0.0, 8.0, 0.05, "or_greater") var eye_emission_right: float = 0.0:
	set(value):
		eye_emission_right = maxf(value, 0.0)
		_update_eye_material()

@export_group("Animation")
@export_range(0.0, 10.0, 0.01, "or_greater") var fade_in_duration: float = 0.4
@export_range(0.0, 10.0, 0.01, "or_greater") var fade_out_duration: float = 0.4
@export_range(0.0, 1.0, 0.01, "or_greater") var blink_frame_duration: float = 0.04
@export_range(0.0, 1.0, 0.01, "or_greater") var blink_closed_hold_duration: float = 0.04
#endregion

#region Public References
@onready var portrait: TextureRect = %Portrait
@onready var eye_material: ShaderMaterial = portrait.material as ShaderMaterial
#endregion

#region Public Variables
#endregion

#region Private Variables
var _fade_tween: Tween
var _blink_tween: Tween
var _current_frame_index: int = FRAME_OPEN
#endregion

#region Public Methods
func fade_in() -> void:

	if not is_inside_tree():
		return

	var tween: Tween = _start_animation_tween(_fade_tween)
	_fade_tween = tween

	tween.tween_property(
		self,
		"modulate:a",
		opacity,
		fade_in_duration
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(_emit_animation_finished.bind(&"fade_in"))



func fade_out() -> void:

	if not is_inside_tree():
		return

	var tween: Tween = _start_animation_tween(_fade_tween)
	_fade_tween = tween

	tween.tween_property(
		self,
		"modulate:a",
		0.0,
		fade_out_duration
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(_emit_animation_finished.bind(&"fade_out"))



func blink_in() -> void:

	if not is_inside_tree():
		return

	var tween: Tween = _start_animation_tween(_blink_tween)
	_blink_tween = tween

	_append_blink_frames(tween, _current_frame_index, FRAME_CLOSED)
	tween.tween_callback(_emit_animation_finished.bind(&"blink_in"))



func blink_out() -> void:

	if not is_inside_tree():
		return

	var tween: Tween = _start_animation_tween(_blink_tween)
	_blink_tween = tween

	_append_blink_frames(tween, _current_frame_index, FRAME_OPEN)
	tween.tween_callback(_emit_animation_finished.bind(&"blink_out"))



func blink_once() -> void:

	if not is_inside_tree():
		return

	var tween: Tween = _start_animation_tween(_blink_tween)
	_blink_tween = tween

	_append_blink_frames(tween, _current_frame_index, FRAME_CLOSED)
	tween.tween_interval(blink_closed_hold_duration)
	_append_blink_frames(tween, FRAME_CLOSED, FRAME_OPEN)
	tween.tween_callback(_emit_animation_finished.bind(&"blink_once"))
#endregion

#region Private Methods
func _ready() -> void:
	modulate.a = opacity
	_apply_blink_frame(FRAME_OPEN)



func _start_animation_tween(current_tween: Tween) -> Tween:

	if current_tween != null and current_tween.is_running():
		current_tween.kill()

	var tween: Tween = create_tween()

	tween.set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	return tween



func _append_blink_frames(
	tween: Tween,
	start_frame_index: int,
	target_frame_index: int
	) -> void:
	var frame_step: int = 1
	var frame_count: int = absi(target_frame_index - start_frame_index)

	if target_frame_index < start_frame_index:
		frame_step = -1

	for step_index: int in range(frame_count):
		var frame_index: int = start_frame_index + frame_step * (step_index + 1)
		tween.tween_interval(blink_frame_duration)
		tween.tween_callback(_apply_blink_frame.bind(frame_index))



func _apply_blink_frame(frame_index: int) -> void:
	var safe_frame_index: int = clampi(frame_index, 0, BLINK_TEXTURES.size() - 1)
	_current_frame_index = safe_frame_index

	if not is_instance_valid(portrait):
		return

	portrait.texture = BLINK_TEXTURES[safe_frame_index]

	if not is_instance_valid(eye_material):
		return

	eye_material.set_shader_parameter(
		&"eye_mask_left", LEFT_EYE_MASKS[safe_frame_index]
		)
	eye_material.set_shader_parameter(
		&"eye_mask_right", RIGHT_EYE_MASKS[safe_frame_index]
		)
	_update_eye_material()



func _update_eye_material() -> void:

	if not is_instance_valid(eye_material):
		return

	eye_material.set_shader_parameter(&"eye_color_left", eye_color_left)
	eye_material.set_shader_parameter(&"eye_color_right", eye_color_right)
	eye_material.set_shader_parameter(&"eye_emission_left", eye_emission_left)
	eye_material.set_shader_parameter(&"eye_emission_right", eye_emission_right)



func _emit_animation_finished(animation_name: StringName) -> void:
	animation_finished.emit(animation_name)
#endregion

#region Public SubClasses
#endregion

#region Private SubClasses
#endregion
