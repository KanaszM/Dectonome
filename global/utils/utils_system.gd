class_name UtilsSystem

#region Public Methods
static func enum_to_typed_dict(enum_arg: Dictionary) -> Dictionary[String, int]:
	return Dictionary(
		enum_arg, TYPE_STRING, &"", null, TYPE_INT, &"", null
		) as Dictionary[String, int]


static func enum_to_str(
	enum_arg: Dictionary, idx: int, to_lower: bool = false, replace_underscores: bool = false
	) -> String:
		var result: String
		var enum_dict: Dictionary[String, int] = enum_to_typed_dict(enum_arg)
		
		for key: String in enum_dict:
			if enum_dict[key] == idx:
				result = str(key).replace("_", " ") if replace_underscores else str(key)
				break
		
		return result.to_lower() if to_lower else result


static func enum_to_str_capizalized(enum_param: Dictionary, idx: int) -> String:
	return enum_to_str(enum_param, idx).capitalize()


static func get_gd_script_from_object(object: Object) -> GDScript:
	var script: Variant = object.get_script()
	
	if script == null or script is not Resource:
		return null
	
	return script as GDScript if script is GDScript else null


static func get_property_names_from_gd_script(
	origin: GDScript, property_names_to_ignore: Array[StringName] = []
	) -> Array[StringName]:
		var property_names: Array[StringName]
		
		for property_data: Dictionary in origin.get_script_property_list():
			var property_data_usage := property_data.get(
				"usage", PROPERTY_USAGE_NONE
				) as PropertyUsageFlags
			var property_data_name := property_data.get("name", "") as String
			
			if property_data_usage in [
				PROPERTY_USAGE_GROUP, PROPERTY_USAGE_SUBGROUP, PROPERTY_USAGE_CATEGORY
				]:
					continue
			
			var property_name: StringName = StringName(property_data_name)
			
			if property_name in property_names_to_ignore:
				continue
			
			property_names.append(property_name)
		
		return property_names


static func get_properties(
	object: Object,
	allow_other_objects: bool = false,
	allow_privates: bool = false,
	property_names_to_ignore: Array[StringName] = [],
	privates_prefix: String = "_",
	) -> Dictionary[StringName, Variant]:
		var script: GDScript = get_gd_script_from_object(object)
		
		if script == null:
			return {}
		
		var properties_map: Dictionary[StringName, Variant]
		var property_names: Array[StringName] = get_property_names_from_gd_script(
			script, property_names_to_ignore
			)
		
		for property_name: StringName in property_names:
			if property_name.is_empty():
				continue
			
			if property_name.begins_with(privates_prefix) and not allow_privates:
				continue
			
			var property_value: Variant = object.get(property_name)
			
			if (property_value == null or property_value is Object) and not allow_other_objects:
				continue
			
			if property_value is Array:
				var array_property_value: = property_value as Array
				
				if array_property_value.is_typed():
					if (
						array_property_value.get_typed_builtin() == TYPE_OBJECT
						and not allow_other_objects
						):
							continue
			
			properties_map[property_name] = property_value
		
		return properties_map
#endregion
