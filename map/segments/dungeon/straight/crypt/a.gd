@tool
extends MapSegment

#region Constants
const OBJECTS_A: Array[PackedScene] = [
	preload("uid://dxnh0hscviot"), # Staircase 1
	preload("uid://b5kstqhwcgwga"), # Slope 1
	preload("uid://bg6h3a0gv1gph"), # Column 1
	]

const OBJECTS_B: Array[PackedScene] = [
	preload("uid://bxqjqcsql14wo"), # Bridge 1
	]

const OBJECTS_C: Array[PackedScene] = [
	preload("uid://dv4voo4w51u31"), # Slope 1
	preload("uid://ks8u46gge10m"), # Wall 1
	]

const OBJECTS_D: Array[PackedScene] = [
	preload("uid://cdq05gajk1x4s"), # Wall 1
	preload("uid://268ghk21oi42"), # Wall 2
	]
#endregion

#region Public References
@onready var components := %Components as STContainer

@onready var indicator_object_a1 := %IndicatorObjectA1 as Marker2D
@onready var indicator_object_a2 := %IndicatorObjectA2 as Marker2D

@onready var indicator_object_b := %IndicatorObjectB as Marker2D

@onready var indicator_object_c1 := %IndicatorObjectC1 as Marker2D
@onready var indicator_object_c2 := %IndicatorObjectC2 as Marker2D
@onready var indicator_object_c3 := %IndicatorObjectC3 as Marker2D
@onready var indicator_object_c4 := %IndicatorObjectC4 as Marker2D
@onready var indicator_object_c5 := %IndicatorObjectC5 as Marker2D
@onready var indicator_object_c6 := %IndicatorObjectC6 as Marker2D

@onready var indicator_object_d1 := %IndicatorObjectD1 as Marker2D
@onready var indicator_object_d2 := %IndicatorObjectD2 as Marker2D
@onready var indicator_object_d3 := %IndicatorObjectD3 as Marker2D
@onready var indicator_object_d4 := %IndicatorObjectD4 as Marker2D
@onready var indicator_object_d5 := %IndicatorObjectD5 as Marker2D
@onready var indicator_object_d6 := %IndicatorObjectD6 as Marker2D
@onready var indicator_object_d7 := %IndicatorObjectD7 as Marker2D
@onready var indicator_object_d8 := %IndicatorObjectD8 as Marker2D
@onready var indicator_object_d9 := %IndicatorObjectD9 as Marker2D
@onready var indicator_object_d10 := %IndicatorObjectD10 as Marker2D
@onready var indicator_object_d11 := %IndicatorObjectD11 as Marker2D
@onready var indicator_object_d12 := %IndicatorObjectD12 as Marker2D
#endregion

#region Public Methods
func build() -> void:
	components.rotation_degrees = 180.0 if randi() % 2 else 0.0
	modulate = Color.from_hsv(
		randf(), randf_range(0.0, 0.25), randf_range(0.90, 1.0)
		).darkened(0.5)
	
	_add_object(indicator_object_a1, OBJECTS_A)
	_add_object(indicator_object_a2, OBJECTS_A, true)
	_add_object(indicator_object_b, OBJECTS_B)
	
	for marker: Marker2D in [
		indicator_object_c1, indicator_object_c2, indicator_object_c3,
		indicator_object_c4, indicator_object_c5, indicator_object_c6
		] as Array[Marker2D]:
			_add_object(marker, OBJECTS_C, false, false)
	
	for marker: Marker2D in [
		indicator_object_d1, indicator_object_d2, indicator_object_d3,
		indicator_object_d4, indicator_object_d5, indicator_object_d6
		] as Array[Marker2D]:
			_add_object(marker, OBJECTS_D, false, false)
	
	for marker: Marker2D in [
		indicator_object_d7, indicator_object_d8, indicator_object_d9,
		] as Array[Marker2D]:
			_add_object(marker, OBJECTS_D, true, false)
	
	for marker: Marker2D in [
		indicator_object_d10, indicator_object_d11, indicator_object_d12,
		] as Array[Marker2D]:
			_add_object(marker, OBJECTS_D, true, false, 4.0)
	
	super.build()
#endregion

#region Private Methods
func _add_object(
	marker: Marker2D,
	pool: Array[PackedScene],
	rotated: bool = false,
	random: bool = true,
	custom_height: float = 0.0,
	) -> void:
		if Engine.is_editor_hint():
			for child: Node in marker.get_children():
				child.queue_free()
		
		if random and randi() % 2:
			return
		
		var object := pool[randi() % pool.size()].instantiate() as STContainer
		
		if rotated:
			object.rotation_degrees = 180.0
		
		object.height_offset = custom_height
		
		marker.add_child(object)
#endregion
