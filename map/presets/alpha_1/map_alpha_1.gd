@tool
class_name MapAlpha1 extends MapPreset

#region Public References
@onready var force_field_1 := $Structure2/ForceField1 as MapPropForceField1
#endregion

#region Private Variables
var _data: MapAlpha1Data
#endregion

#region Private Methods
func _local_init() -> bool:
	force_field_1.state = not _data.structure_2_gate_opened
	return true


func _set_data() -> bool:
	_data = Hub.profile.map_data[_type] as MapAlpha1Data
	return true
#endregion
