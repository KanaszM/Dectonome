class_name ProfileData extends RefCounted

#region Constants
const NAME: StringName = &"ProfileData"
const NESTED_PROPERTY_MAP_DATA: StringName = &"map_data"
#endregion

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
			match typeof(value):
				TYPE_DICTIONARY:
					var dict_value := value as Dictionary
					var dict_value_script := (
						dict_value.get_typed_value_script() as Script
						).get_base_script()
					
					if dict_value_script.get_global_name() == NAME:
						var new_dict: Dictionary
						
						for key: Variant in dict_value:
							new_dict[key] = (dict_value[key] as ProfileData).serialize()
						
						data[property] = new_dict
					
					else:
						data[property] = value
				
				_:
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
			match property:
				NESTED_PROPERTY_MAP_DATA:
					var dict := get(property) as Dictionary
					
					for key: Variant in value:
						var map_type: MapPresets.Type = int(key) as MapPresets.Type
						var map_data: ProfileMapData = MapPresets.get_profile_map_data(map_type)
						
						if map_data == null or not map_data.deserialize(value[key]):
							return false
						
						dict[map_type] = map_data
				
				_:
					if not get(property).deserialize(value):
						return false
		
		else:
			set(property, value)
	
	return true
#endregion
