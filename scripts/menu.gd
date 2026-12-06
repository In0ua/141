extends Control

const R := 200.0

var title: Label
var subtitle: Label
var story: Label
var controls: Label
var play_btn: Button
var lang_btn: Button
var music_btn: Button
var quit_btn: Button
var chapter_btn: Button
var t := 0.0
var center := Vector2.ZERO
var off := Vector2.ZERO
var off_v := Vector2.ZERO
var dragging := false
var drag_last := Vector2.ZERO
var flakes: Array = []
var leaving := -1.0
var zoom := 1.0
var shake_hint := 1.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var snowfx := CPUParticles2D.new()
	snowfx.amount = 200
	snowfx.preprocess = 8.0
	snowfx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	snowfx.direction = Vector2(-0.6, 1)
	snowfx.gravity = Vector2(-40, 10)
	snowfx.initial_velocity_min = 40.0
	snowfx.initial_velocity_max = 120.0
	snowfx.lifetime = 7.0
	snowfx.emission_rect_extents = Vector2(1400, 10)
	snowfx.position = Vector2(900, -20)
	snowfx.scale_amount_min = 1.0
	snowfx.scale_amount_max = 3.0
	snowfx.color = Color(1, 1, 1, 0.5)
	add_child(snowfx)

	var top := VBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_top = 18
	top.add_theme_constant_override("separation", 4)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	title = _label(top, 52, Color(0.88, 0.92, 1.0))
	subtitle = _label(top, 26, Color(0.85, 0.25, 0.25))

	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 12)
	side.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	side.anchor_left = 0.62
	side.anchor_right = 0.95
	side.anchor_top = 0.3
	side.anchor_bottom = 0.92
	side.offset_left = 0
	side.offset_right = 0
	side.offset_top = 0
	side.offset_bottom = 0
	side.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(side)
	story = _label(side, 19, Color(0.72, 0.76, 0.85))
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 8)
	side.add_child(sp)
	play_btn = _button(side, _on_play)
	chapter_btn = _button(side, func():
		G.chapter = G.chapter % 3 + 1
		_shake(Vector2(randf_range(-1, 1), -1) * 260.0)
		_refresh())
	lang_btn = _button(side, _on_lang)
	music_btn = _button(side, _on_music)
	quit_btn = _button(side, func(): get_tree().quit())
	quit_btn.visible = not OS.has_feature("web")
	controls = _label(self, 16, Color(0.7, 0.75, 0.85))
	controls.anchor_left = 0.0
	controls.anchor_right = 1.0
	controls.anchor_top = 1.0
	controls.anchor_bottom = 1.0
	controls.offset_left = 20
	controls.offset_right = -20
	controls.offset_top = -64
	controls.offset_bottom = -10
	controls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for i in 170:
		var a := randf() * TAU
		var d := sqrt(randf()) * (R - 14.0)
		flakes.append({"p": Vector2(cos(a), absf(sin(a))) * d, "v": Vector2.ZERO, "s": 2.0 + float(randi() % 2) * 2.0})
	_refresh()
	play_btn.grab_focus()
	Sfx.play_track("carol")

func _label(parent: Node, sz: int, col: Color) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func _button(parent: Node, cb: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(320, 50)
	b.add_theme_font_size_override("font_size", 22)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func _refresh() -> void:
	title.text = G.t("title")
	subtitle.text = G.t("subtitle")
	story.text = G.t("story")
	play_btn.text = G.t("play")
	lang_btn.text = G.t("language")
	chapter_btn.text = G.t("chapter_btn") % G.chapter
	music_btn.text = G.t("music_on") if G.music_on else G.t("music_off")
	quit_btn.text = G.t("quit")
	controls.text = G.t("globe_help") + "\n" + G.t("controls")

func _shake(impulse: Vector2) -> void:
	off_v += impulse
	shake_hint = 0.0
	for f in flakes:
		f.v += Vector2(randf_range(-1.0, 1.0), randf_range(-1.6, 0.2)) * impulse.length() * 1.4

func _on_play() -> void:
	if leaving >= 0.0:
		return
	leaving = 0.0
	_shake(Vector2(0, -400))
	Sfx.play("win", 1.2)
	for b in [play_btn, chapter_btn, lang_btn, music_btn, quit_btn]:
		b.disabled = true

func _start() -> void:
	if G.chapter == 1:
		get_tree().change_scene_to_file("res://scenes/intro.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_lang() -> void:
	G.cycle_language()
	_refresh()

func _on_music() -> void:
	Sfx.set_music(not G.music_on)
	_refresh()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and event.position.distance_to(center + off) < R + 40.0:
			dragging = true
			drag_last = event.position
			_shake(Vector2(randf_range(-1, 1), -1) * 120.0)
		elif not event.pressed:
			dragging = false
	elif event is InputEventMouseMotion and dragging:
		var d: Vector2 = event.position - drag_last
		drag_last = event.position
		off += d * 0.5
		_shake(d * 6.0)

func _unhandled_input(event: InputEvent) -> void:
	if leaving >= 0.0:
		return
	for a in ["left", "right", "jump", "throw"]:
		if event.is_action_pressed(a):
			var dir := Vector2(-1, -0.3) if a == "left" else (Vector2(1, -0.3) if a == "right" else Vector2(randf_range(-0.4, 0.4), -1))
			_shake(dir * 300.0)
			Sfx.play("freeze", randf_range(1.4, 1.8), -8.0)

func _process(delta: float) -> void:
	t += delta
	shake_hint = minf(1.0, shake_hint + delta * 0.15)
	var s := size
	center = Vector2(s.x * 0.33, s.y * 0.58)
	off_v += -off * 60.0 * delta
	off_v *= pow(0.02, delta)
	off += off_v * delta
	off = off.limit_length(60.0)
	if leaving >= 0.0:
		leaving += delta
		zoom = 1.0 + pow(leaving / 1.1, 3.0) * 9.0
		off = off.lerp(Vector2.ZERO, delta * 6.0)
		for n in [title, subtitle, story, controls, play_btn, chapter_btn, lang_btn, music_btn, quit_btn]:
			n.modulate.a = maxf(0.0, 1.0 - leaving * 2.0)
		if leaving > 1.2:
			leaving = -10.0
			_start()
	for f in flakes:
		f.v.y += 40.0 * delta
		f.v *= pow(0.25, delta)
		f.p += (f.v + Vector2(sin(t + f.p.y * 0.05) * 6.0, 14.0)) * delta
		var fl := _floor_y(f.p.x)
		if f.p.y > fl:
			f.p.y = fl
			f.v = Vector2.ZERO
		if f.p.length() > R - 10.0:
			f.p = f.p.normalized() * (R - 10.0)
			f.v *= -0.3
	queue_redraw()

func _floor_y(x: float) -> float:
	return 96.0 + absf(x) * 0.05

func _draw() -> void:
	var s := size
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.02, 0.025, 0.05))
	var c := center + off
	for r in [R * 1.9, R * 1.5, R * 1.2]:
		draw_circle(c, r, Color(0.45, 0.6, 1.0, 0.03))
	var focus := Vector2(-50, _floor_y(0.0) - 30.0)
	draw_set_transform(c + focus - focus * zoom, sin(off.x * 0.004) * 0.1, Vector2(zoom, zoom))
	_draw_globe()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if shake_hint > 0.99 and leaving < 0.0:
		var a := 0.5 + 0.5 * sin(t * 4.0)
		var hp := center + Vector2(R + 26.0, -R * 0.6)
		for i in 3:
			draw_rect(Rect2(hp + Vector2(i * 10.0 + sin(t * 10.0) * 4.0, i * -6.0), Vector2(6, 6)), Color(0.8, 0.9, 1.0, a))
	if leaving > 0.6:
		draw_rect(Rect2(Vector2.ZERO, s), Color(0.95, 0.97, 1.0, clampf((leaving - 0.6) / 0.5, 0.0, 1.0)))

# Точки гирлянды на подставке (в пикселях арта относительно центра шара, см. tools/gen_globe.py)
const SWAG := [[-66, 94], [-56, 96], [-45, 95], [45, 95], [56, 96], [66, 94]]

func _draw_globe() -> void:
	var back := Art.tex("globe_back")
	var front := Art.tex("globe_front")
	var org := Vector2(-120, -104) * 2.0
	if back:
		draw_texture_rect(back, Rect2(org, back.get_size() * 2.0), false)
	var fl := _floor_y(0.0) + 6.0
	if Art.tex("tree"):
		Art.sprite2x(self, Art.tex("tree"), Vector2(70, fl), 1.0)
	if Art.tex("gifts_a"):
		Art.sprite2x(self, Art.tex("gifts_a"), Vector2(118, fl + 2), 1.0)
	var jump := 0.0
	if leaving >= 0.0:
		jump = -absf(sin(leaving * 9.0)) * 10.0
	Art.nutcracker(self, Vector2(-50, fl - 33.0 + jump), 1.5, 1, 0.0, false, 0)
	for f in flakes:
		draw_rect(Rect2((f.p / 2.0).floor() * 2.0, Vector2(f.s, f.s)), Color(1, 1, 1, 0.95))
	if front:
		draw_texture_rect(front, Rect2(org, front.get_size() * 2.0), false)
	for i in SWAG.size():
		var on := (int(t * 3.0) + i) % 3 != 0
		var col: Color = [Color(1, 0.35, 0.3), Color(1, 0.85, 0.35), Color(0.45, 0.9, 1.0), Color(0.5, 1, 0.5)][i % 4]
		var p := Vector2(SWAG[i][0], SWAG[i][1] + 2) * 2.0
		if on:
			draw_rect(Rect2(p - Vector2(5, 5), Vector2(10, 10)), Color(col.r, col.g, col.b, 0.25))
		draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), col if on else col.darkened(0.6))
	var fnt := get_theme_default_font()
	draw_string(fnt, Vector2(-56, 207.0), "1816", HORIZONTAL_ALIGNMENT_CENTER, 112, 16, Color(1.0, 0.88, 0.5))
