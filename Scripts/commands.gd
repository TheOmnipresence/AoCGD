class_name Commands extends RefCounted


const DESCRIPTIONS: Dictionary[String, String] = {
	"help": "displays this list",
	"id [lb]code[rb]": "stores your identification code into the current profile",
	"profile [lb]prof_name[rb]": "switches the profile to the one with prof_name, or makes a new one",
	"folder": "opens the file location of the stored data",
	"year [lb]value[rb]": "sets the year to value",
	"puzzle_input [lb]day[rb]": "logs the puzzle input for day",
}

var main: Main


func _init(main_ref: Main) -> void:
	main = main_ref


func help() -> Callable:
	var string: String = ""
	var key_length: int = 0
	for key in DESCRIPTIONS:
		var replaced = _replace_brackets(key)
		if replaced.length() > key_length:
			key_length = replaced.length()
	
	for key in DESCRIPTIONS:
		string += key + ":"
		for i in range(key_length - _replace_brackets(key).length() + 1):
			string += " "
		string += DESCRIPTIONS[key] + "\n\n"
	string.trim_suffix("\n")
	return main.log_message.bind(string, Color.GOLD)


func _replace_brackets(input: String) -> String:
	return input.replace("[lb]", "[").replace("[rb]", "]")


func id(code: String) -> Callable:
	main.profile.code = code
	main.profile.save()
	return main.log_message.bind("ID set")


func profile(prof_name: String) -> Callable:
	var action: Callable
	main.profile.save()
	if Profile.profile_exists(prof_name):
		action = main.log_message.bind("Switched to profile '%s'" % prof_name)
		main.profile = Profile.load_profile(prof_name)
	else:
		action = main.log_message.bind("Created new profile '%s'" % prof_name)
		main.profile = Profile.new(prof_name)
		main.profile.save()
	return action


func folder() -> Callable:
	OS.shell_open(ProjectSettings.globalize_path("user://Data"))
	return Callable()


func year(input: String) -> Callable:
	var value: int
	var invalid := main.log_error.bind("'%s' is not a valid year" % input)
	if not input.is_valid_int():
		return invalid
	value = input.to_int()
	if value < 2000:
		return invalid
	main.profile.year = value
	return main.log_message.bind("Set year to: " + str(value))


func puzzle_input(day: String): 
	var value: int
	var invalid := main.log_error.bind("'%s' is not a valid day" % day)
	if not day.is_valid_int():
		return invalid
	value = day.to_int()
	if value < 1 or value > 31:
		return invalid
	return main.queue_day_input.bind(value, 0, false)
