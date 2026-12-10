extends Control

@onready var retry_btn: Button = $Center/VBoxContainer/RetryButton
@onready var title_btn: Button = $Center/VBoxContainer/TitleButton

func _ready() -> void:
	retry_btn.pressed.connect(_on_retry)
	title_btn.pressed.connect(_on_title)
	await Transition.fade_in()

func _on_retry() -> void:
	GameState.start_chapter = GameState.last_chapter
	GameState.skip_chapter_select = true
	await Transition.change_scene("res://Scenes/main.tscn")

func _on_title() -> void:
	GameState.start_chapter = 0
	GameState.skip_chapter_select = true
	await Transition.change_scene("res://Scenes/game_start.tscn")
