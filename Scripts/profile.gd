class_name Profile extends RefCounted


const PROFILE_FOLDER := "user://Data/Profiles/"
const PROFILE_SAVE := PROFILE_FOLDER + "%s.dat"


var name: String
var code: String
var year: int = 2026


static func _static_init() -> void:
	DirAccess.make_dir_recursive_absolute(PROFILE_FOLDER)


static func load_profile(prof_name: String = "default") -> Profile:
	if not profile_exists(prof_name):
		return
	var result := Profile.new(prof_name)
	var file := FileAccess.open(PROFILE_SAVE % prof_name, FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	for i in data:
		if i in result and i != "name":
			result.set(i, data[i])
	return result


static func save_profile(prof: Profile) -> void:
	var file := FileAccess.open(PROFILE_SAVE % prof.name, FileAccess.WRITE)
	var data: Dictionary = {
		"code": prof.code,
		"year": prof.year
	}
	file.store_string(JSON.stringify(data))
	file.close()


static func profile_exists(prof_name: String) -> bool:
	return FileAccess.file_exists(PROFILE_SAVE % prof_name)


func _init(name_val: String = "default") -> void:
	name = name_val


func save() -> void:
	save_profile(self)
