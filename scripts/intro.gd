extends Control

const LENGTH := 20.5
const W := 1280.0
const H := 720.0
const FLOOR := 650.0

var t := 0.0
var caption: Label
var caption_panel: PanelContainer
var skip_label: Label
var cur_caption := ""
var fired := {}
var snowfx: CPUParticles2D
var leaving := false
var sparkles: CPUParticles2D

const CAPTIONS := [[0.6, "intro1"], [4.2, "intro2"], [8.2, "intro3"], [11.2, "intro4"], [15.4, "intro5"]]
# Свечи и камин на фоне intro_room (координаты в мире 1280x720, фон нарисован в 4 раза крупнее)
const CANDLES := [Vector2(136, 186), Vector2(342, 190)]
const CANDLE_SRC := [Rect2(28, 38, 14, 16), Rect2(79, 40, 14, 14)]
const FIRE_SRC := Rect2(40, 96, 32, 56)
const HOLE := Vector2(344, 528)
const TOY_X := 560.0
const MARIE_X := 660.0
const CANDLE_OUT := [5.6, 6.2]
const FIRE_OUT := 7.0
var dust := []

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
	caption_panel.position = Vector2(-450, -120)
	caption = Label.new()
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_font_size_override("font_size", 26)
	caption_panel.add_child(caption)
	caption_panel.modulate.a = 0.0
	add_child(caption_panel)
	skip_label = Label.new()
	skip_label.text = G.t("skip")
	skip_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	skip_label.position = Vector2(-420, -40)
	skip_label.custom_minimum_size = Vector2(400, 0)
	skip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	skip_label.add_theme_font_size_override("font_size", 16)
	skip_label.add_theme_color_override("font_color", Color(0.6, 0.65, 0.75))
	add_child(skip_label)
	snowfx = CPUParticles2D.new()
	snowfx.emitting = false
	snowfx.amount = 220
	snowfx.lifetime = 2.5
	snowfx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	snowfx.emission_rect_extents = Vector2(60, 90)
	snowfx.direction = Vector2(-1, 0.25)
	snowfx.spread = 18.0
	snowfx.gravity = Vector2(0, 60)
	snowfx.initial_velocity_min = 250.0
	snowfx.initial_velocity_max = 520.0
	snowfx.scale_amount_min = 2.0
	snowfx.scale_amount_max = 5.0
	add_child(snowfx)
	sparkles = CPUParticles2D.new()
	sparkles.emitting = false
	sparkles.one_shot = true
	sparkles.amount = 90
	sparkles.lifetime = 1.6
	sparkles.explosiveness = 0.85
	sparkles.direction = Vector2(0, -1)
	sparkles.spread = 180.0
	sparkles.gravity = Vector2(0, 60)
	sparkles.initial_velocity_min = 80.0
	sparkles.initial_velocity_max = 260.0
	sparkles.scale_amount_min = 2.0
	sparkles.scale_amount_max = 5.0
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.95, 0.6))
	grad.set_color(1, Color(1.0, 0.6, 0.2, 0.0))
	sparkles.color_ramp = grad
	add_child(sparkles)
	Sfx.play_track("carol", -16.0)

func _stage_offset() -> Vector2:
	var s := get_viewport_rect().size
	return Vector2((s.x - W) * 0.5, (s.y - H) * 0.5)

func _once(key: String, at: float) -> bool:
	if t >= at and not fired.has(key):
		fired[key] = true
		return true
	return false

func _process(delta: float) -> void:
	t += delta
	for c in CAPTIONS:
		if t >= c[0]:
			if cur_caption != c[1]:
				cur_caption = c[1]
				caption.text = G.t(c[1])
				caption_panel.modulate.a = 0.0
	caption_panel.modulate.a = minf(1.0, caption_panel.modulate.a + delta * 2.5)
	if _once("clock1", 4.3): Sfx.play("clock", 1.0)
	if _once("clock2", 5.0): Sfx.play("clock", 0.98)
	for i in CANDLE_OUT.size():
		if _once("candle%d" % i, CANDLE_OUT[i]): Sfx.play("melt", 1.8, -4.0)
	if _once("crash", 7.4):
		Sfx.play("crash", 0.6, -6.0)
		_puff(HOLE, 14)
	if _once("dive", 14.9):
		Sfx.play("squeak", 0.7)
		_puff(HOLE, 10)
	if _once("jump", 18.0):
		Sfx.play("jump", 1.2)
	if _once("dive2", 18.6):
		_puff(HOLE, 8)
	if _once("sq1", 8.6): Sfx.play("squeak", 1.0)
	if _once("sq2", 9.1): Sfx.play("squeak", 1.2)
	if _once("sq3", 9.7): Sfx.play("squeak", 0.9)
	if _once("laugh", 11.6): Sfx.play("laugh")
	if _once("grab", 13.0): Sfx.play("hurt", 1.4)
	if _once("alive", 15.2):
		Sfx.play("freeze", 0.7)
		sparkles.position = _stage_offset() + Vector2(TOY_X, FLOOR - 40)
		sparkles.restart()
	if _once("clack1", 16.6): Sfx.play("hit", 1.6)
	if _once("clack2", 16.9): Sfx.play("hit", 1.7)
	for d in dust:
		d["p"] += d["v"] * delta
		d["v"] *= pow(0.1, delta)
		d["a"] -= delta * 0.8
	dust = dust.filter(func(d): return d["a"] > 0.0)
	if t >= LENGTH:
		_finish()
	queue_redraw()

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
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _darkness() -> float:
	var d := 0.0
	for i in CANDLE_OUT.size():
		if t >= CANDLE_OUT[i]:
			d += 0.2
	if t >= FIRE_OUT:
		d += 0.45 * clampf((t - FIRE_OUT) / 0.6, 0.0, 1.0)
	return d

func _puff(p: Vector2, n: int) -> void:
	for k in n:
		dust.append({"p": p + Vector2(randf_range(-20, 20), randf_range(-24, 0)), "v": Vector2(randf_range(-90, 90), randf_range(-80, -10)), "a": 1.0, "r": randf_range(4, 9)})

# Путь между норой (вглубь сцены, мелко) и передним планом (крупно): k=0 нора, k=1 передний план
func _path(k: float, front_x: float) -> Vector2:
	return Vector2(lerpf(HOLE.x, front_x, k), lerpf(HOLE.y, FLOOR, k))

func _scale(k: float, big: float) -> float:
	return lerpf(big * 0.3, big, k)

const KING_WALK := 11.7
const KING_GRAB := 12.75
const HOLE_S := 0.72
const KING_END := 150.0

# Король: выходит из норы, подходит к Мари, хватает её и ныряет обратно
func _king_k() -> float:
	if t < 10.8: return -1.0
	if t < KING_WALK: return 0.0
	if t < KING_GRAB: return clampf((t - KING_WALK) / (KING_GRAB - KING_WALK), 0.0, 1.0)
	if t < 13.6: return 1.0
	return 1.0 - clampf((t - 13.6) / 1.3, 0.0, 1.0)

func _patch(tex: Texture2D, src: Rect2) -> void:
	draw_texture_rect_region(tex, Rect2(src.position * 4.0, src.size * 4.0), src)

func _glow(p: Vector2, r: float, a: float) -> void:
	for k in 3:
		draw_circle(p, r * (1.0 - k * 0.3), Color(1.0, 0.62, 0.25, a))

func _draw_hole() -> void:
	# мышиная нора в цоколе камина
	var open := clampf((t - 7.4) / 0.25, 0.0, 1.0)
	if open <= 0.0:
		draw_rect(Rect2(HOLE + Vector2(-22, -6), Vector2(44, 6)), Color(0.08, 0.04, 0.03, 0.7))
		return
	var ht := Art.tex("kingx_hole")
	if ht:
		Art.sprite2x(self, ht, HOLE, HOLE_S * open, false, Color.WHITE.lerp(Color(0.5, 0.52, 0.7), _darkness()))
		return
	var w := 30.0 * open
	var h := 44.0 * open
	var pts := PackedVector2Array()
	for k in 13:
		var a := PI + PI * k / 12.0
		pts.append(HOLE + Vector2(cos(a) * w, sin(a) * h))
	draw_colored_polygon(pts, Color(0.02, 0.01, 0.01))
	for k in 6:
		var a := PI + PI * (k + 0.5) / 6.0
		var p := HOLE + Vector2(cos(a) * (w + 4), sin(a) * (h + 4))
		draw_rect(Rect2((p / 4.0).floor() * 4.0, Vector2(4, 4)), Color(0.45, 0.3, 0.2))

func _draw() -> void:
	var o := _stage_offset()
	var s := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, s), Color.BLACK)
	# в конце камера ныряет в нору следом за Щелкунчиком
	var z := 1.0 + pow(clampf((t - 18.6) / 1.6, 0.0, 1.0), 2.0) * 7.0
	draw_set_transform(o + HOLE * (1.0 - z), 0.0, Vector2(z, z))
	var dark := _darkness()
	var room := Art.tex("intro_room")
	var out := Art.tex("intro_room_out")
	if room:
		draw_texture_rect(room, Rect2(0, 0, W, H), false)
	if out:
		for i in CANDLES.size():
			if t >= CANDLE_OUT[i]:
				_patch(out, CANDLE_SRC[i])
		if t >= FIRE_OUT:
			_patch(out, FIRE_SRC)
	for i in CANDLES.size():
		if t < CANDLE_OUT[i]:
			_glow(CANDLES[i], 46.0 + sin(t * 11.0 + i * 2.0) * 4.0, 0.05)
		elif t < CANDLE_OUT[i] + 1.6:
			var k: float = (t - float(CANDLE_OUT[i])) / 1.6
			draw_circle(CANDLES[i] + Vector2(sin(t * 3.0) * 4.0, -k * 50.0), 4.0 + k * 8.0, Color(0.6, 0.6, 0.65, 0.5 * (1.0 - k)))
	if t < FIRE_OUT:
		_glow(Vector2(225, 460), 120.0 + sin(t * 7.0) * 10.0, 0.04)
	else:
		for i in 3:
			var y := fmod((t - FIRE_OUT) * 30.0 + i * 25.0, 80.0)
			draw_circle(Vector2(225 + sin(t + i) * 8.0, 490 - y), 7.0 + y * 0.1, Color(0.5, 0.5, 0.55, 0.4 - y / 220.0))
	var clock := Vector2(775, 182)
	var minute := -PI * 0.5 + (0.0 if t > 4.3 else -0.35)
	draw_line(clock, clock + Vector2(cos(minute), sin(minute)) * 26.0, Color(0.1, 0.07, 0.05), 4.0)
	draw_line(clock, clock + Vector2(0, -18), Color(0.1, 0.07, 0.05), 5.0)
	_draw_hole()
	var tint := Color.WHITE.lerp(Color(0.5, 0.52, 0.7), dark)
	# мыши выбегают из норы к Мари и потом убегают обратно
	if t > 7.8 and t < 15.6:
		for k in 5:
			var kin := clampf((t - 7.8 - k * 0.3) / 1.6, 0.0, 1.0)
			var kout := clampf((t - 13.8 - k * 0.2) / 1.2, 0.0, 1.0)
			var kk := kin * (1.0 - kout)
			if kk <= 0.02:
				continue
			var p := _path(kk, 760.0 + k * 70.0)
			var sc := _scale(kk, 2.5)
			Art.mouse(self, p - Vector2(0, 11.0 * sc), sc, 1 if kout <= 0.0 else -1, t + k)
	var kk := _king_k()
	# Мари: сидит с игрушкой, пугается, потом Король уносит её в нору
	if t < 8.2:
		var mt := Art.tex("marie_sit")
		if mt:
			Art.sprite2x(self, mt, Vector2(MARIE_X, FLOOR), 3.0, true, tint)
	elif t < 13.0:
		var shake := Vector2(sin(t * 40.0) * 2.0, 0) if t > 10.8 else Vector2.ZERO
		var st := Art.tex("marie_scared")
		if st:
			Art.sprite2x(self, st, Vector2(MARIE_X, FLOOR) + shake, 3.0, false, tint)
	if kk >= 0.0 and t < 14.95:
		var kp := _path(kk, MARIE_X - KING_END)
		var ks := _scale(kk, 3.0)
		# к Мари идёт лицом вправо, обратно в нору — влево
		var kf := 1 if t < 13.6 else -1
		var kpose: int = int(t * 9.0) % 4 if t < 12.8 or t > 13.6 else 4
		var carry := Art.tex("king_carry_0")
		var ktint := Color.WHITE.lerp(tint, 0.6)
		if t < 13.0 and Art.tex("kingx_walk_0"):
			# новые кадры из листа: выход из норы, шаг, хватает
			if t < KING_WALK:
				var fo := mini(3, int((t - 10.8) / (KING_WALK - 10.8) * 4.0))
				Art.sprite2x(self, Art.tex("kingx_out_%d" % fo), HOLE, HOLE_S, false, ktint)
			elif t < KING_GRAB:
				var kw := kp + Vector2((1.0 - kk) * 23.0 * 2.0 * HOLE_S, 0)
				Art.sprite2x(self, Art.tex("kingx_walk_%d" % (int((t - KING_WALK) * 10.0) % 6)), kw, ks * 0.8, false, ktint)
			else:
				var fg := mini(2, int((t - KING_GRAB) / (13.0 - KING_GRAB) * 3.0))
				Art.sprite2x(self, Art.tex("kingx_grab_%d" % fg), kp, ks * 0.8, false, ktint)
		elif t >= 13.0 and carry:
			# Король с Мари в охапке: хватает, бежит к норе, ныряет
			var fi := 0
			if t >= 13.6:
				fi = 2 if kk < 0.3 else 1
			var bob := absf(sin(t * 12.0)) * 5.0 * ks / 3.0 if fi == 1 else 0.0
			Art.sprite2x(self, Art.tex("king_carry_%d" % fi), kp - Vector2(0, bob), ks * 50.0 / 60.0, true, Color.WHITE.lerp(tint, 0.6))
		else:
			Art.king(self, kp - Vector2(0, 37.0 * ks), ks, kf, Color(0.32, 0.3, 0.34), kpose)
			if t >= 13.0:
				var rt := Art.tex("marie_reach")
				var hop := absf(sin(t * 9.0)) * 6.0 * ks / 3.0
				if rt:
					Art.sprite2x(self, rt, kp + Vector2(26.0, -30.0) * ks - Vector2(0, hop), ks, true, Color.WHITE.lerp(tint, 0.5))
	# игрушечный щелкунчик: у Мари в руках, потом на полу, потом оживает маленьким и прыгает в нору
	var nut_tex := Art.tex("toy_nut")
	if t >= 8.2 and t < 15.35:
		var drop := clampf((t - 8.2) / 0.35, 0.0, 1.0)
		var p := Vector2(lerpf(MARIE_X - 20.0, TOY_X, drop), FLOOR - sin(drop * PI) * 40.0)
		var gt := Art.tex("toy_nut_glow")
		if t > 14.6 and gt:
			var pulse := 1.0 + 0.25 * sin(t * 30.0)
			Art.sprite2x(self, gt, p, 3.0, false, Color(pulse, pulse, pulse))
			_glow(p - Vector2(0, 24), 60.0 + sin(t * 20.0) * 8.0, 0.08)
		elif nut_tex:
			Art.sprite2x(self, nut_tex, p, 3.0, false, tint)
	for d in dust:
		draw_circle(d["p"], d["r"], Color(0.55, 0.5, 0.5, d["a"] * 0.6))
	draw_rect(Rect2(0, 0, W, H), Color(0.01, 0.02, 0.08, dark * 0.6))
	if t > 15.2 and t < 18.75:
		var pose := 0
		if t < 16.4:
			pose = int(t * 10.0) % 6
		var np := Vector2(TOY_X, FLOOR)
		var ns := 1.5
		if t > 17.2:
			# бежит к норе и ныряет
			var k := clampf((t - 17.2) / 1.4, 0.0, 1.0)
			np = Vector2(lerpf(TOY_X, HOLE.x, k), lerpf(FLOOR, HOLE.y, k) - sin(clampf((t - 18.0) / 0.6, 0.0, 1.0) * PI) * 60.0)
			ns = lerpf(1.5, 0.8, k)
			pose = int(t * 10.0) % 6
		Art.nutcracker(self, np - Vector2(0, 22.0 * ns), ns, -1 if t > 17.2 else 1, 0.0, false, pose)
		var a := clampf(1.0 - (t - 15.2) / 1.2, 0.0, 1.0)
		draw_circle(Vector2(TOY_X, FLOOR - 40.0), 160.0 * (1.0 - a) + 20.0, Color(1.0, 0.9, 0.6, a * 0.5))
		draw_circle(Vector2(TOY_X, FLOOR - 40.0), 50.0 * (1.0 - a) + 8.0, Color(1.0, 1.0, 0.9, a * 0.8))
	draw_set_transform(Vector2.ZERO)
	var fade := 0.0
	if t < 1.0:
		fade = 1.0 - t
	elif t > LENGTH - 1.2:
		fade = (t - (LENGTH - 1.2)) / 1.2
	draw_rect(Rect2(Vector2.ZERO, s), Color(0, 0, 0, clampf(fade, 0.0, 1.0)))
