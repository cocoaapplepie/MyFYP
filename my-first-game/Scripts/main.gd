extends Node2D

@onready var mgr = $DialogueManager
@onready var auto_btn: Button = $UILayer/AutoButton
@onready var menu_btn: Button = $UILayer/MenuButton
@onready var chapter_select = $ChapterSelect
@onready var background: TextureRect = $BackgroundLayer/Background

var _bg_tween: Tween
var _current_bg := ""

var _session := 0

func _ready() -> void:
	await get_tree().process_frame

	chapter_select.chapter_chosen.connect(_on_chapter_chosen)
	menu_btn.pressed.connect(func(): chapter_select.open())
	auto_btn.toggled.connect(_on_auto_toggled)

	auto_btn.button_pressed = GameState.auto_mode
	auto_btn.text = "AUTO:ON" if GameState.auto_mode else "AUTO:OFF"
	mgr.set_auto(GameState.auto_mode)

	var from := GameState.start_chapter
	GameState.skip_chapter_select = false

	await Transition.fade_in()
	_play_from(from)

func _play_from(from: int) -> void:
	_session += 1
	var my_session = _session

	for i in range(from, Chapters.LIST.size()):
		if my_session != _session:
			return
		GameState.last_chapter = i
		await _play_chapter(i, my_session)

	if my_session != _session:
		return
	await _go_game_over()

func _play_chapter(i: int, my_session: int) -> void:
	if my_session != _session:
		return
	match i:
		0:
			await _play("第一幕_醒来", my_session)
			if my_session != _session: return
			await _play("第一幕_祠堂外", my_session)
			if my_session != _session: return
			await _play("第一幕_祠堂内", my_session)
			if my_session != _session: return
			await _play("第一幕_走近查看", my_session)
		1:
			await _play("第二幕_书房", my_session)
			if my_session != _session: return
			await _play("第二幕_回院", my_session)

func _play(key: String, my_session: int) -> void:
	if my_session != _session:
		return
	if not mgr.has_dialogue(key):
		push_error("对话不存在: " + key)
		return
		
	_set_background(mgr.get_background(key), mgr.get_background_region(key))

	mgr.start_dialogue(key)
	await mgr.dialogue_finished

func _set_background(path: String, region: Rect2 = Rect2(), duration := 0.3) -> void:
	print("=== 切背景 ===")
	print("path: [", path, "]")
	print("texture 当前: ", background.texture)
	print("modulate.a: ", background.modulate.a)
	print("size: ", background.size)
	
	
	if path == "" or path == _current_bg:
		return
	if not ResourceLoader.exists(path):
		push_error("背景图不存在: " + path)
		return

	var tex := load(path) as Texture2D
	if tex == null:
		push_error("背景图加载失败: " + path)
		return

	var final_tex: Texture2D
	if region.size != Vector2.ZERO:
		var img_size := tex.get_size()
		# 防止 region 超出原图边界
		region.position.x = clamp(region.position.x, 0, img_size.x)
		region.position.y = clamp(region.position.y, 0, img_size.y)
		region.size.x = min(region.size.x, img_size.x - region.position.x)
		region.size.y = min(region.size.y, img_size.y - region.position.y)
		if region.size.x <= 0 or region.size.y <= 0:
			push_error("background_region 无效: " + path)
			return

		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = region
		final_tex = atlas
	else:
		final_tex = tex

	if _bg_tween and _bg_tween.is_valid():
		_bg_tween.kill()

	_bg_tween = create_tween()
	_bg_tween.tween_property(background, "modulate:a", 0.0, duration)
	_bg_tween.tween_callback(func():
		background.texture = final_tex
		_current_bg = path
	)
	_bg_tween.tween_property(background, "modulate:a", 1.0, duration)

func _on_chapter_chosen(index: int) -> void:
	chapter_select.close()
	_session += 1          # 先废掉旧循环
	mgr.stop_dialogue()
	await get_tree().process_frame
	_play_from(index)

func _on_auto_toggled(on: bool) -> void:
	GameState.auto_mode = on
	mgr.set_auto(on)
	auto_btn.text = "AUTO:ON" if on else "AUTO:OFF"

func _go_game_over() -> void:
	await Transition.change_scene("res://Scenes/game_over.tscn")
