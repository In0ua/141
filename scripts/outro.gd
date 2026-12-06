extends Control
# Финал-закольцовка: камера выезжает из снежного шара, и оказывается, что вся история была
# внутри подарка Дроссельмейера под ёлкой Мари. Снег в шаре оседает, появляется «С Рождеством!».

const W := 1280.0
const H := 720.0
const R := 200.0
const GLOBE := Vector2(560, 452)     # центр шара в комнате
const GS := 0.55                     # масштаб шара в комнате
const FOCUS := Vector2(-20, 70)      # куда смотрит камера внутри шара (Щелкунчик и Мари)
const PULL := 4.5                    # сколько секунд камера выезжает

var t := 0.0
var flakes: Array = []
var box: VBoxContainer
var shown := false

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for i in 140:
		var a := randf() * TAU
		var r := sqrt(randf()) * (R - 20.0)
		flakes.append({"p": Vector2(cos(a), sin(a)) * r, "v": Vector2(randf_range(-60, 60), randf_range(-80, 20)), "s": [2.0, 2.0, 4.0][randi() % 3]})
	box = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	box.position = Vector2(-450, 40)
	box.custom_minimum_size = Vector2(900, 0)
	box.add_theme_constant_override("separation", 10)
	box.modulate.a = 0.0
	add_child(box)
	var title := _label(G.t("story_done"), 56, Color(1.0, 0.9, 0.6))
	box.add_child(title)
	box.add_child(_label(G.t("story_sub"), 26, Color(0.95, 0.95, 1.0)))
	box.add_child(_label(G.outro_stats, 20, Color(0.8, 0.85, 0.95)))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	box.add_child(row)
	for key in ["menu", "retry"]:
		var b := Button.new()
		b.text = G.t(key)
		b.custom_minimum_size = Vector2(260, 52)
		b.add_theme_font_size_override("font_size", 24)
		b.pressed.connect(_on_button.bind(key))
		row.add_child(b)
	Sfx.play_track("carol", -12.0)

func _label(text: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 8)
	return l

func _on_button(key: String) -> void:
	if key == "menu":
		get_tree().change_scene_to_file("res://scenes/menu.tscn")
	else:
		G.chapter = 3
		get_tree().change_scene_to_file("res://scenes/game.tscn")

func _ease() -> float:
	var k := clampf((t - 0.6) / PULL, 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)

func _zoom() -> float:
	# от «внутри шара» (как в игре) до всей комнаты
	var start := 9.0 / GS
	return exp(lerpf(log(start), 0.0, _ease()))

func _process(delta: float) -> void:
	t += delta
	# снег в шаре: сначала кружится (как будто шар встряхнули), потом оседает
	var calm := clampf((t - 1.5) / 5.0, 0.0, 1.0)
	for f in flakes:
		f["v"] *= pow(0.4, delta)
		f["v"].y += 30.0 * delta
		f["p"] += (f["v"] * (1.0 - calm * 0.5) + Vector2(sin(t + f["p"].y * 0.05) * 8.0, 18.0)) * delta
		var fl := 96.0 + absf(f["p"].x) * 0.05
		if f["p"].y > fl:
			f["p"].y = fl
			f["v"] = Vector2.ZERO
		if f["p"].length() > R - 10.0:
			f["p"] = f["p"].normalized() * (R - 10.0)
			f["v"] *= -0.3
	if t > PULL + 0.8:
		box.modulate.a = minf(1.0, box.modulate.a + delta * 1.2)
		if not shown:
			shown = true
			Sfx.play("win", 1.0, -6.0)
			var first: Button = box.get_child(3).get_child(0)
			first.call_deferred("grab_focus")
	queue_redraw()

func _draw() -> void:
	var vs := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vs), Color.BLACK)
	var o := Vector2((vs.x - W) * 0.5, (vs.y - H) * 0.5)
	var z := _zoom()
	var fw := GLOBE + FOCUS * GS
	var cam := fw.lerp(Vector2(W, H) * 0.5, _ease())
	var screen_of := func(w: Vector2) -> Vector2: return o + (w - cam) * z + Vector2(W, H) * 0.5
	# комната Мари: свечи снова горят
	draw_set_transform(screen_of.call(Vector2.ZERO), 0.0, Vector2(z, z))
	var room := Art.tex("intro_room")
	if room:
		draw_texture_rect(room, Rect2(0, 0, W, H), false)
	# тёплое мерцание камина и свечей
	for p in [Vector2(136, 186), Vector2(342, 190)]:
		draw_circle(p, 44.0 + sin(t * 11.0 + p.x) * 4.0, Color(1.0, 0.62, 0.25, 0.06))
	draw_circle(Vector2(225, 460), 120.0 + sin(t * 7.0) * 10.0, Color(1.0, 0.62, 0.25, 0.05))
	# шар под ёлкой
	draw_set_transform(screen_of.call(GLOBE), 0.0, Vector2(z, z) * GS)
	_draw_globe()
	draw_set_transform(o)
	# затемнение под текстом
	draw_rect(Rect2(0, 0, W, 300), Color(0, 0, 0, 0.45 * box.modulate.a))
	draw_set_transform(Vector2.ZERO)
	var fade := clampf(1.0 - t / 0.6, 0.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, vs), Color(1, 1, 1, fade))

func _draw_globe() -> void:
	var back := Art.tex("globe_back")
	var front := Art.tex("globe_front")
	var org := Vector2(-120, -104) * 2.0
	draw_circle(Vector2(0, 250), 210.0, Color(1.0, 0.75, 0.4, 0.06))
	if back:
		draw_texture_rect(back, Rect2(org, back.get_size() * 2.0), false)
	var fl := 102.0
	if Art.tex("tree"):
		Art.sprite2x(self, Art.tex("tree"), Vector2(80, fl), 1.0)
	if Art.tex("gifts_a"):
		Art.sprite2x(self, Art.tex("gifts_a"), Vector2(128, fl + 2), 1.0)
	# Щелкунчик и Мари радуются внутри шара
	var hop := -absf(sin(t * 6.0)) * 6.0
	Art.nutcracker(self, Vector2(-60, fl - 33.0 + hop), 1.5, 1, 0.0, false, 0)
	var mj := Art.frames("marie_joy")
	if mj > 0:
		Art.sprite2x(self, Art.frame("marie_joy", int(t * 6.0) % mj), Vector2(10, fl), 1.0)
	for f in flakes:
		draw_rect(Rect2((f["p"] / 2.0).floor() * 2.0, Vector2(f["s"], f["s"])), Color(1, 1, 1, 0.95))
	if front:
		draw_texture_rect(front, Rect2(org, front.get_size() * 2.0), false)
	for i in 6:
		var on := (int(t * 3.0) + i) % 3 != 0
		var col: Color = [Color(1, 0.35, 0.3), Color(1, 0.85, 0.35), Color(0.45, 0.9, 1.0)][i % 3]
		var sw := [[-66, 94], [-56, 96], [-45, 95], [45, 95], [56, 96], [66, 94]]
		var p := Vector2(sw[i][0], sw[i][1] + 2) * 2.0
		draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), col if on else col.darkened(0.6))
	draw_string(get_theme_default_font(), Vector2(-56, 207.0), "1816", HORIZONTAL_ALIGNMENT_CENTER, 112, 16, Color(1.0, 0.88, 0.5))
