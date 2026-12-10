extends CanvasLayer

var _rect: ColorRect

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.color = Color(0, 0, 0, 1)
	_rect.modulate.a = 0.0
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.visible = false
	add_child(_rect)

func fade_out(d := 0.3) -> void:
	_rect.visible = true
	_rect.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(_rect, "modulate:a", 1.0, d)
	await t.finished

func fade_in(d := 0.3) -> void:
	_rect.visible = true
	var t := create_tween()
	t.tween_property(_rect, "modulate:a", 0.0, d)
	await t.finished
	_rect.visible = false

func change_scene(path: String, d := 0.3) -> void:
	if not ResourceLoader.exists(path):
		push_error("场景不存在: " + path)
		await fade_in(d)
		return
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("场景加载失败，文件可能损坏: " + path)
		await fade_in(d)
		return
	await fade_out(d)
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("change_scene_to_file 失败，错误码 %d" % err)
		await fade_in(d)
		return
	await get_tree().process_frame
	await get_tree().process_frame
	await fade_in(d)
