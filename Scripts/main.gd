class_name Main extends Control


var days := Days.new(self)

var commands := Commands.new(self)
var past_entries: Array[String]
var past_entry_index: int

var profile: Profile = null


func _ready() -> void:
	if Profile.profile_exists("default"):
		profile = Profile.load_profile("default")
	else:
		profile = Profile.new()
	
	$VBoxContainer/LineEdit.grab_focus()
	$VBoxContainer/LineEdit.caret_column = 0
	
	log_message("AoCGD Version " + ProjectSettings.get_setting("application/config/version"))
	log_message()
	
	#$HTTPRequest.request_completed.connect(func (_r, _r_c, _h, body): log_message(body.get_string_from_utf8()), CONNECT_ONE_SHOT)
	#$HTTPRequest.request("https://adventofcode.com/2026/day/4")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("up"):
		move_past_entry(1)
	elif event.is_action_pressed("down"):
		move_past_entry(-1)


func log_message(message: Variant = "", color := Color.GREEN) -> void:
	var text := str(message)
	var bbcode := "[color=%s]%s[/color]"
	bbcode = bbcode % [color.to_html(false), text]
	print_rich(bbcode)
	$VBoxContainer/RichTextLabel.append_text(bbcode + "\n")


func log_error(error: String, color := Color.RED) -> void:
	log_message("ERROR" if error.is_empty() else ("ERROR: " + error), color)


func queue_day_input(day: int, part: int = 0, run := true):
	if run:
		log_message("--- Day #%d ---" % day, Color.BLUE)
	else:
		log_message("Puzzle input for day %d:" % day, Color.AQUA)
	
	if profile.code.is_empty():
		log_error("No identification code entered")
		log_message("Set code by using \"id [code here]\"")
		return
	
	$HTTPRequest.request_completed.connect(request_done.bind(day, part, run), ConnectFlags.CONNECT_ONE_SHOT)
	$HTTPRequest.request("https://adventofcode.com/%d/day/%d/input" % [profile.year, day], ["Cookie: session=" + profile.code])


func request_done(_r: int, _r_c: int, _h: PackedStringArray, body: PackedByteArray, day: int, part: int = 0, run := true) -> void:
	if run:
		log_message(call_day(create_id(day, part), body.get_string_from_utf8()))
		log_message()
	else:
		log_message(body.get_string_from_utf8(), Color.AZURE)


func get_ints(stringified: String) -> Array[int]:
	var result: Array[int]
	for string: String in stringified.split("\n"):
		result.append(string.to_int())
	return result


func _on_line_edit_text_submitted(new_text: String) -> void:
	if new_text.is_empty():
		log_message()
		return
	
	var used := true
	var action: Callable
	if is_valid_id(new_text):
		action = queue_day_input.bind(get_day(new_text), get_part(new_text))
	elif new_text[0] == "_" and is_valid_id(new_text.trim_prefix("_")):
		action = log_day.bind(new_text.trim_prefix("_"))
	else:
		var cmd: String = new_text.get_slice(" ", 0)
		var parameters: Array[String]
		parameters.assign(Array(new_text.split(" ")))
		parameters.remove_at(0)
		
		if is_valid_id(cmd):
			var split := new_text.split(" ")
			action = log_day.bind(split[0], split[1])
		elif cmd in commands and not cmd.begins_with("_"):
			action = commands.callv(cmd, parameters)
		else:
			log_message(new_text)
			used = false
	
	if used:
		log_message("> " + new_text, Color.WEB_GREEN)
		if not action.is_null():
			action.call()
	
	past_entry_index = -1
	past_entries.push_front(new_text)
	$VBoxContainer/LineEdit.clear()


func move_past_entry(by: int) -> void:
	past_entry_index += by
	if past_entry_index < -1:
		past_entry_index = -1
	elif past_entry_index >= past_entries.size():
		past_entry_index = past_entries.size() - 1
	if past_entry_index == -1:
		$VBoxContainer/LineEdit.clear()
	else:
		$VBoxContainer/LineEdit.text = past_entries[past_entry_index]
		$VBoxContainer/LineEdit.caret_column = len($VBoxContainer/LineEdit.text)


static func _get_sect(id: String, idx: int) -> int:
	if id.contains(":"):
		return id.get_slice(":", idx).to_int()
	return id.to_int() if idx == 0 else 0


static func get_day(id: String) -> int:
	return _get_sect(id, 0)


static func get_part(id: String) -> int:
	return _get_sect(id, 1)


static func create_id(day: int, part: int = 0) -> String:
	if part == 0:
		return str(day)
	else:
		return "%d:%d" % [day, part]


static func is_valid_id(id: String) -> bool:
	var split := id.split(":")
	match split.size():
		1:
			return split[0].is_valid_int()
		2:
			return split[0].is_valid_int() and split[1].is_valid_int()
		_:
			return false


func log_day(id: String, value: String = "") -> void:
	log_message(call_day(id, value))


func call_day(id: String, value: String = "") -> Variant:
	var func_name: String = "day_%d" % get_day(id)
	if get_part(id) > 0:
		func_name += "_part_%d" % get_part(id)
	if value.is_empty():
		return days.call(func_name)
	else:
		return days.call(func_name, value)
