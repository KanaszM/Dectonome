class_name ProfileData extends RefCounted

#region Private Variables
var _key: StringName
#endregion

#region Public Methods
func serialize() -> Dictionary[String, Variant]:
	var data: Dictionary[String, Variant]
	var properties: Dictionary[StringName, Variant] = UtilsSystem.get_properties(self, true)
	
	for property: StringName in properties:
		var value: Variant = properties[property]
		
		if value is ProfileData:
			var profile_data := value as ProfileData
			
			data[profile_data._key] = profile_data.serialize()
		
		else:
			data[property] = value
	
	return data


func deserialize(data: Dictionary) -> bool:
	var properties: Dictionary[StringName, Variant] = UtilsSystem.get_properties(self, true)
	
	for property: String in properties:
		if not property in data:
			push_warning("Missing property: %s!" % property)
			continue
		
		var value: Variant = data[property]
		
		if value is Dictionary:
			if not get(property).deserialize(value):
				return false
		
		else:
			set(property, value)
	
	return true
#endregion
