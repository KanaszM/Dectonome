class_name ProfileManager extends RefCounted

#region Public Methods
static func new_profile(name: String) -> Profile:
	name = name.strip_edges()
	
	if name.is_empty():
		push_error("Profile name cannot be empty!")
		return null
	
	var profile: Profile = Profile.new(UUID.get_formatted())
	var date_time_stamp: String = DateTime.stamp()
	
	profile.name = name
	profile.date_time_stamp_created = date_time_stamp
	profile.date_time_stamp_modified = date_time_stamp
	
	return profile


static func save_profile(profile: Profile) -> bool:
	if profile == null:
		push_error("No Profile reference was provided!")
		return false
	
	profile.date_time_stamp_modified = DateTime.stamp()
	
	var profile_data: Dictionary[String, Variant] = profile.serialize()
	
	if profile_data.is_empty():
		return false
	
	var json_text: String = JSON.stringify(profile_data, "\t")
	
	if json_text.is_empty():
		push_error("Could not convert %s data to JSON!" % profile)
		return false
	
	var file_path: String = Profile.get_file_path(profile.get_uuid())
	var file: FileAccess = FileAccess.open(file_path, FileAccess.WRITE)
	
	if file == null:
		push_error("Could not open Profile at path: %s! Error: %s" % [
			file_path, error_string(FileAccess.get_open_error())
			])
		return false
	
	if not file.store_string(json_text):
		push_error("Could not save Profile at path: %s!" % file_path)
		return false
	
	file.flush()
	file.close()
	file = null
	
	return true


static func load_profile(uuid: String) -> Profile:
	var file_path: String = Profile.get_file_path(uuid)
	
	if not FileAccess.file_exists(file_path):
		push_error("Profile does not exist at path: %s!" % file_path)
		return null
	
	var file: FileAccess = FileAccess.open(file_path, FileAccess.READ)
	
	if file == null:
		push_error("Profile at path: %s, could not be read!" % file_path)
		return null
	
	var json: JSON = JSON.new()
	var json_parse_status: Error = json.parse(file.get_as_text())
	
	if json_parse_status != OK:
		push_error("Could not parse JSON data for Profile file at path: %s! Error: %s" % [
			file_path, json.get_error_message()
			])
		return null
	
	var profile: Profile = Profile.new(uuid)
	
	if not profile.deserialize(json.data):
		return null
	
	return profile


static func get_all_uuids() -> PackedStringArray:
	var dir_path: String = OS.get_user_data_dir()
	var dir: DirAccess = DirAccess.open(dir_path)
	
	if dir == null:
		push_error("Could not open the dir at path: %s!" % dir_path)
		return PackedStringArray([])
	
	var all_uuids: PackedStringArray
	
	dir.list_dir_begin()
	
	var current_file_name: String = dir.get_next()
	
	while not current_file_name.is_empty():
		if (
			not dir.current_is_dir()
			and current_file_name.get_extension() == Profile.FILE_EXTENSION
			):
				all_uuids.append(current_file_name.get_slice(".", 0))
			
		current_file_name = dir.get_next()
	
	return all_uuids
#endregion
