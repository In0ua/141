extends Control
# Катсцена между главами 2 и 3: Щелкунчик на санках несётся по настоящим крышам панорамы castle_pano
# (камера летит следом с приближением), а с последней крыши взлетает к воротам замка.
# Координаты пути — в пикселях экрана 1280x720 (панорама 640x360, нарисованная в 2 раза крупнее).

const LENGTH := 13.4
const MOON := Vector2(410, 112)
const SHOT_B := 7.0
const SHOT_C := 9.4
const LAND := 10.4
const W := 1280.0
const H := 720.0
const GATE := Vector2(925, 296)
# [время, точка, как добираемся до неё из предыдущей: 0 — скольжение, иначе высота прыжка]
const PATH := [
	[0.9, Vector2(40, 104), 0.0],
	[2.4, Vector2(188, 290), 0.0],
	[3.15, Vector2(332, 452), 70.0],
	[4.4, Vector2(562, 572), 0.0],
	[5.1, Vector2(706, 530), 60.0],
	[6.4, Vector2(905, 612), 0.0],
	[7.0, Vector2(1120, 330), 140.0],
]

var t := 0.0
var leaving := false
var caption: Label
var caption_panel: PanelContainer
var fired := {}
var spray: Array = []
var puffs: Array = []
var flakes: Array = []
var shake := 0.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	caption_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.7)
	sb.set_content_margin_all(12)
	sb.set_corner_radius_all(6)
	caption_panel.add_theme_stylebox_override("panel", sb)
	caption_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	caption_panel.custom_minimum_size = Vector2(900, 0)
	caption_panel.position = Vector2(-450, -110)
	caption = Label.new()
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_font_size_override("font_size", 26)
	caption_panel.add_child(caption)
	add_child(caption_panel)
	var skip := Label.new()
	skip.text = G.t("skip")
	skip.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	skip.position = Vector2(-420, -40)
	skip.custom_minimum_size = Vector2(400, 0)
	skip.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	skip.add_theme_font_size_override("font_size", 16)
	skip.add_theme_color_override("font_color", Color(0.6, 0.65, 0.75))
	add_child(skip)
	for i in 90:
		flakes.append(Vector3(randf() * W, randf() * H, randf_range(1.0, 3.0)))
	Sfx.play_track("jingle", -12.0)
	Sfx.set_wind(0.5)

func _once(key: String, at: float) -> bool:
	if t >= at and not fired.has(key):
		fired[key] = true
		return true
	return false

# --- путь санок ---
func _seg() -> int:
	for i in range(1, PATH.size()):
		if t < PATH[i][0]:
			return i
	return PATH.size() - 1

func _seg_k(i: int) -> float:
	var t0: float = PATH[i - 1][0]
	var t1: float = PATH[i][0]
	return clampf((t - t0) / (t1 - t0), 0.0, 1.0)

func _shot() -> int:
	if t < SHOT_B: return 0
	if t < SHOT_C: return 1
	return 2

func _sled_pos() -> Vector2:
	if _shot() == 1:
		# силуэт на фоне луны, в замедлении
		var k := (t - SHOT_B) / (SHOT_C - SHOT_B)
		return Vector2(lerpf(352, 470, k), lerpf(150, 86, k) - sin(k * PI) * 10.0)
	if _shot() == 2:
		var k := clampf((t - SHOT_C) / (LAND - SHOT_C), 0.0, 1.0)
		var p := Vector2(700, 170).lerp(GATE, k) - Vector2(0, sin(k * PI) * 60.0)
		if t > LAND:
			p = GATE + Vector2(0, -6) * clampf((t - LAND) / 0.5, 0.0, 1.0)
		return p
	if t < PATH[0][0]:
		var k := clampf(t / PATH[0][0], 0.0, 1.0)
		return PATH[0][1] - Vector2(0, (1.0 - k * k) * 160.0)
	var i := _seg()
	var k := _seg_k(i)
	var a: Vector2 = PATH[i - 1][1]
	var b: Vector2 = PATH[i][1]
	var h: float = PATH[i][2]
	if h <= 0.0:
		# скольжение с разгоном
		return a.lerp(b, k * (0.7 + 0.3 * k))
	return a.lerp(b, k) - Vector2(0, sin(k * PI) * h)

func _in_air() -> bool:
	if _shot() > 0:
		return t < LAND
	if t < PATH[0][0]:
		return true
	var i := _seg()
	return PATH[i][2] > 0.0 and _seg_k(i) < 1.0

func _sled_angle() -> float:
	var p0 := _sled_pos()
	t += 0.02
	var p1 := _sled_pos()
	t -= 0.02
	var d := p1 - p0
	if d.length() < 0.01:
		return 0.0
	return clampf(atan2(d.y, absf(d.x) + 0.001), -0.6, 0.7)

func _sled_scale() -> float:
	if _shot() == 1:
		return 0.9
	if _shot() == 2:
		var k := clampf((t - SHOT_C) / (LAND - SHOT_C), 0.0, 1.0)
		var s := lerpf(1.1, 0.5, k)
		if t > LAND:
			s *= 1.0 - clampf((t - LAND - 0.3) / 0.4, 0.0, 1.0)
		return s
	return 1.0

# --- камера: вблизи за санками, к финалу отъезжает и показывает весь замок ---
func _zoom() -> float:
	if _shot() == 1:
		return lerpf(4.2, 4.6, (t - SHOT_B) / (SHOT_C - SHOT_B))
	if _shot() == 2:
		return lerpf(1.9, 1.55, clampf((t - SHOT_C) / 3.0, 0.0, 1.0))
	return 2.2

func _cam_center() -> Vector2:
	var z := _zoom()
	if _shot() == 1:
		return MOON + Vector2(0, 8)
	if _shot() == 2:
		var half2 := Vector2(W, H) * 0.5 / z
		var c2 := Vector2(860, 300)
		return Vector2(clampf(c2.x, half2.x, W - half2.x), clampf(c2.y, half2.y, H - half2.y))
	var half := Vector2(W, H) * 0.5 / z
	var c := _sled_pos() + Vector2(120, -20) / z
	c.x = clampf(c.x, half.x, W - half.x)
	c.y = clampf(c.y, half.y, H - half.y)
	return c

func _to_screen(p: Vector2) -> Vector2:
	return (p - _cam_center()) * _zoom() + Vector2(W, H) * 0.5

func _process(delta: float) -> void:
	t += delta
	var cap := ""
	if t > 0.5: cap = G.t("sled1")
	if t > 4.6: cap = G.t("sled2")
	if caption.text != cap:
		caption.text = cap
		caption_panel.modulate.a = 0.0
	caption_panel.modulate.a = minf(1.0, caption_panel.modulate.a + delta * 2.5)
	caption_panel.visible = cap != "" and t < SHOT_B
	for i in range(1, PATH.size()):
		var h: float = PATH[i][2]
		if h > 0.0 and _once("jump%d" % i, PATH[i - 1][0]):
			Sfx.play("jump", 1.0 if i < PATH.size() - 1 else 0.7)
			_puff(PATH[i - 1][1], 1.0)
		if h > 0.0 and i < PATH.size() - 1 and _once("land%d" % i, PATH[i][0]):
			Sfx.play("hit", 0.6, -4.0)
			_puff(PATH[i][1], 1.3)
			shake = 8.0
	if _once("land0", PATH[0][0]):
		Sfx.play("hit", 0.6, -4.0)
		_puff(PATH[0][1], 1.2)
		shake = 6.0
	if _once("moon", SHOT_B):
		Sfx.play("freeze", 0.6, -2.0)
	if _once("land_gate", LAND):
		Sfx.play("crash", 0.8, 0.0)
		Sfx.play("boss_hit", 0.6, -4.0)
		for k in 5:
			_puff(GATE + Vector2(randf_range(-30, 30), randf_range(-4, 6)), randf_range(1.2, 2.2))
		shake = 16.0
	if _once("title", LAND + 0.7):
		Sfx.play("clock", 0.5, -2.0)
	if _shot() == 1 and randf() < 0.8:
		var sp := _sled_pos()
		spray.append({"p": sp + Vector2(randf_range(-16, 0), randf_range(-10, 2)), "v": Vector2(randf_range(-20, -6), randf_range(-4, 8)), "a": 1.0, "s": randf_range(1.0, 2.0), "gold": randf() < 0.4})
	if _shot() == 0 and not _in_air() and t > PATH[0][0] and t < PATH[PATH.size() - 2][0]:
		var p := _sled_pos()
		for k in 3:
			spray.append({"p": p + Vector2(-18, -4), "v": Vector2(randf_range(-160, -40), randf_range(-150, -40)), "a": 1.0, "s": randf_range(2.0, 4.0)})
	for s in spray:
		if not s.has("gold"):
			s["v"].y += 420.0 * delta
		s["p"] += s["v"] * delta
		s["a"] -= delta * (0.7 if s.has("gold") else 1.6)
	spray = spray.filter(func(s): return s["a"] > 0.0)
	for p in puffs:
		p["a"] -= delta * 1.2
	puffs = puffs.filter(func(p): return p["a"] > 0.0)
	shake = maxf(0.0, shake - delta * 30.0)
	for i in flakes.size():
		var f: Vector3 = flakes[i]
		f.y += (40.0 + f.z * 30.0) * delta
		f.x += (-30.0 - f.z * 40.0) * delta
		if f.y > H: f.y -= H
		if f.x < 0: f.x += W
		flakes[i] = f
	if t >= LENGTH:
		_finish()
	queue_redraw()

func _puff(p: Vector2, s: float) -> void:
	puffs.append({"p": p, "a": 1.0, "s": s})

func _unhandled_input(event: InputEvent) -> void:
	if t < 0.4:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_finish()
	elif event is InputEventScreenTouch and event.pressed:
		_finish()

func _finish() -> void:
	if leaving:
		return
	leaving = true
	Sfx.stop_wind()
	G.chapter = 3
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _draw() -> void:
	var vs := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vs), Color.BLACK)
	var o := Vector2((vs.x - W) * 0.5, (vs.y - H) * 0.5) + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
	var z := _zoom()
	var c := _cam_center()
	# мир (панорама) в координатах камеры
	draw_set_transform(o + Vector2(W, H) * 0.5 - c * z, 0.0, Vector2(z, z))
	var pano := Art.tex("castle_pano")
	if pano:
		draw_texture_rect(pano, Rect2(0, 0, W, H), false)
	# зелёный дым Мышильды, из которого выпадают санки
	if t < 2.2:
		var a := clampf(1.0 - t / 2.2, 0.0, 1.0)
		for i in 7:
			var p: Vector2 = PATH[0][1] + Vector2(sin(i * 1.9) * 40.0, -60.0 - i * 10.0 - t * 20.0)
			draw_circle(p, 14.0 + i * 3.0 + t * 12.0, Color(0.35, 0.85, 0.45, a * 0.28))
	for s in spray:
		var col := Color(1.0, 0.85, 0.45, s["a"]) if s.get("gold", false) else Color(0.95, 0.97, 1.0, s["a"])
		draw_rect(Rect2(s["p"], Vector2(s["s"], s["s"])), col)
	var pt := Art.tex("snow_puff")
	for p in puffs:
		if pt:
			var sz: Vector2 = Vector2(pt.get_size()) * 2.0 * float(p["s"]) * (1.6 - float(p["a"]) * 0.6)
			draw_texture_rect(pt, Rect2(p["p"] - Vector2(sz.x * 0.5, sz.y - 4.0), sz), false, Color(1, 1, 1, p["a"]))
	# санки
	var sp := _sled_pos()
	var sc := _sled_scale()
	var frame := Art.tex("sled_1" if _in_air() else "sled_0")
	draw_set_transform(o + Vector2(W, H) * 0.5 + (sp - c) * z, _sled_angle(), Vector2(z, z) * sc * 0.5)
	if frame:
		Art.sprite2x(self, frame, Vector2(0, 4), 1.0, false, Color(0.02, 0.02, 0.06) if _shot() == 1 else Color.WHITE)
	draw_set_transform(o + Vector2(W, H) * 0.5 - c * z, 0.0, Vector2(z, z))
	# ворота распахиваются: из щели бьёт тёплый свет
	if t > LAND - 0.1:
		var k := clampf((t - LAND + 0.1) / 0.6, 0.0, 1.0)
		var gw := 3.0 + k * 9.0
		draw_rect(Rect2(GATE + Vector2(-gw, -22), Vector2(gw * 2.0, 22)), Color(1.0, 0.78, 0.4, 0.9))
		draw_circle(GATE + Vector2(0, -10), 16.0 + k * 50.0, Color(1.0, 0.75, 0.4, 0.35 * (1.0 - k * 0.5)))
	draw_set_transform(o)
	# снегопад поверх кадра
	for f in flakes:
		draw_rect(Rect2(Vector2(f.x, f.y).floor(), Vector2(f.z, f.z)), Color(1, 1, 1, 0.75))
	# вспышка при приземлении
	if t > LAND and t < LAND + 0.5:
		draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, (1.0 - (t - LAND) / 0.5) * 0.7))
	# киношные полосы (без тряски)
	draw_set_transform(Vector2((vs.x - W) * 0.5, (vs.y - H) * 0.5))
	draw_rect(Rect2(0, 0, W, 64), Color.BLACK)
	draw_rect(Rect2(0, H - 64, W, 64), Color.BLACK)
	# склейка кадров: короткая чернота
	if absf(t - SHOT_B) < 0.12 or absf(t - SHOT_C) < 0.12:
		draw_rect(Rect2(0, 0, W, H), Color.BLACK)
	# титр главы
	if t > LAND + 0.7:
		var k := clampf((t - LAND - 0.7) / 0.35, 0.0, 1.0)
		var fnt := get_theme_default_font()
		var title := G.t("title_ch3")
		var fs := int(lerpf(84.0, 52.0, k))
		var tw := fnt.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var pos := Vector2((W - tw) * 0.5, H * 0.5 + 220.0)
		draw_string_outline(fnt, pos, title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 10, Color(0, 0, 0, k))
		draw_string(fnt, pos, title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1.0, 0.88, 0.55, k))
	draw_set_transform(Vector2.ZERO)
	var fade := clampf(1.0 - t / 0.6, 0.0, 1.0)
	if t > LENGTH - 0.5:
		fade = (t - (LENGTH - 0.5)) / 0.5
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0, 0, 0, clampf(fade, 0.0, 1.0)))
