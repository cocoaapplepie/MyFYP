extends Control

@onready var start_btn: Button = $VBoxContainer/StartButton
@onready var chapter_btn: Button = $VBoxContainer/ChapterButton
@onready var chapter_select = $ChapterSelect

func _ready() -> void:
	start_btn.pressed.connect(_on_start)
	chapter_btn.pressed.connect(func(): chapter_select.open())
	chapter_select.chapter_chosen.connect(_on_chapter_chosen)
	await Transition.fade_in()

func _on_start() -> void:
	GameState.start_chapter = 0
	GameState.skip_chapter_select = true
	await Transition.change_scene("res://Scenes/main.tscn")

func _on_chapter_chosen(index: int) -> void:
	chapter_select.close()
	GameState.start_chapter = index
	GameState.skip_chapter_select = true
	await Transition.change_scene("res://Scenes/main.tscn")
