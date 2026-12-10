extends Node

signal line_changed(speaker: String, text: String, portrait: String)
signal dialogue_finished()

var all_data: Dictionary = {}
var current_lines: Array = []
var current_index: int = 0
var is_active: bool = false

var auto_mode := false
@export var auto_delay := 1.2

func _ready():
	var file = FileAccess.open("res://Data/dialogues.json", FileAccess.READ)
	if file == null:
		print("找不到 dialogues.json！")
		return
	all_data = JSON.parse_string(file.get_as_text())

func has_dialogue(key: String) -> bool:
	return all_data.has(key)

func set_auto(on: bool) -> void:
	auto_mode = on

func start_dialogue(key: String):
	if is_active:
		return
	if not all_data.has(key):
		print("台词本里没有这段：", key)
		dialogue_finished.emit()
		return

	current_lines = all_data[key]["lines"]
	current_index = 0
	is_active = true
	_say_current_line()

func stop_dialogue():
	if not is_active:
		return
	is_active = false
	dialogue_finished.emit()

func advance():
	if not is_active:
		return
	current_index += 1
	if current_index >= current_lines.size():
		is_active = false
		dialogue_finished.emit()
		return
	_say_current_line()

func _say_current_line():
	var line = current_lines[current_index]
	var speaker = line["speaker"]
	var text = line["text"]

	var portrait = line.get("portrait", "")
	if portrait == "" and all_data["characters"].has(speaker):
		portrait = all_data["characters"][speaker].get("portrait", "")

	line_changed.emit(speaker, text, portrait)

func get_color(speaker: String) -> Color:
	if all_data["characters"].has(speaker):
		return Color(all_data["characters"][speaker]["color"])
	return Color.WHITE
	
func get_background(key: String) -> String:
	if not all_data.has(key):
		return ""
	return all_data[key].get("background", "")
	
func get_background_region(key: String) -> Rect2:
	if not all_data.has(key):
		return Rect2()
	var arr = all_data[key].get("background_region", [])
	if arr.size() != 4:
		return Rect2()
	return Rect2(arr[0], arr[1], arr[2], arr[3])
