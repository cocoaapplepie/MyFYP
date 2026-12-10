extends CanvasLayer

signal chapter_chosen(index: int)

@onready var vbox: VBoxContainer = $Panel/VBoxContainer
@onready var close_btn: Button = $Panel/CloseButton

func _ready() -> void:
	close_btn.pressed.connect(close)
	_build()
	visible = false

func _build() -> void:
	for i in Chapters.LIST.size():
		var b := Button.new()
		b.text = Chapters.LIST[i]["label"]
		b.custom_minimum_size = Vector2(240, 48)
		b.pressed.connect(func(): chapter_chosen.emit(i))
		vbox.add_child(b)

func open() -> void:
	visible = true

func close() -> void:
	visible = false
