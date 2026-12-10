extends CanvasLayer

@onready var portrait = $Portrait
@onready var panel = $PanelContainer
@onready var name_label = $PanelContainer/MarginContainer/VBoxContainer/Name
@onready var text_label = $PanelContainer/MarginContainer/VBoxContainer/Text
@onready var hint_label = $Hint
@onready var click_area = $ClickArea

var manager: Node
var is_typing = false
var tween: Tween
var _auto_token := 0

func _ready():
	hint_label.anchor_left = 1.0
	hint_label.anchor_top = 1.0
	hint_label.anchor_right = 1.0
	hint_label.anchor_bottom = 1.0
	hint_label.offset_left = -60
	hint_label.offset_top = -80
	hint_label.offset_right = -20
	hint_label.offset_bottom = -40

	manager = get_parent().get_node("DialogueManager")
	manager.line_changed.connect(_on_new_line)
	manager.dialogue_finished.connect(_on_finished)
	click_area.gui_input.connect(_on_click)

	panel.hide()
	portrait.hide()
	hint_label.text = ""

func _on_new_line(speaker, text, portrait_path):
	panel.show()
	_cancel_auto()

	if speaker == "旁白":
		name_label.text = ""
		name_label.modulate = Color(1, 1, 1, 0)
	else:
		name_label.text = speaker
		name_label.modulate = manager.get_color(speaker)

	if speaker == "旁白" or portrait_path == "":
		portrait.hide()
	else:
		portrait.texture = load(portrait_path)
		portrait.show()

	text_label.text = text
	text_label.visible_ratio = 0.0
	is_typing = true
	hint_label.text = ""

	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(text_label, "visible_ratio", 1.0, text.length() * 0.04)
	tween.finished.connect(_on_typing_finished)

func _on_typing_finished():
	is_typing = false
	hint_label.text = "▼"
	_start_auto_wait()

func _start_auto_wait():
	if not manager.auto_mode:
		return
	_cancel_auto()
	var my_token = _auto_token
	var t = get_tree().create_timer(manager.auto_delay)
	await t.timeout
	if my_token != _auto_token:
		return
	if not manager.auto_mode:
		return
	if not panel.visible:
		return
	manager.advance()

func _cancel_auto():
	_auto_token += 1

func _on_finished():
	_cancel_auto()
	if tween and tween.is_valid():
		tween.kill()
	is_typing = false
	panel.hide()
	portrait.hide()
	hint_label.text = ""

func _on_click(event):
	if not (event is InputEventMouseButton and event.pressed):
		return
	if not panel.visible:
		return

	if is_typing:
		if tween:
			tween.kill()
		text_label.visible_ratio = 1.0
		is_typing = false
		hint_label.text = "▼"
		_start_auto_wait()
	else:
		_cancel_auto()
		manager.advance()
