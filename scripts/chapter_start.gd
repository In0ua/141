extends Node2D
# Короткие вставки в начале глав, чтобы главы продолжали сюжет:
# глава 1 — Щелкунчик выскакивает из мышиной норы, куда нырнул в заставке;
# глава 2 — выпрыгивает из разбитого окна Мари на крышу, а из трубы
# выглядывает Мышильда, хохочет и улетает вперёд.

var game: Node
var chapter := 1
var t := 0.0
var spot := Vector2.ZERO      # низ норы / подоконник окна
var chimney := Vector2.ZERO   # низ трубы, из которой вылезает Мышильда
var popped := false
var released := false
var q_pos := Vector2.ZERO
var q_alpha := 0.0
var laughed := false
var smoked := false
var sparks: Array = []

func setup(g: Node, ch: int, spawn: Vector2) -> void:
	game = g
	chapter = ch
	z_index = -3
	var T := 32
	var floor_y := spawn.y + 24.0
	if chapter == 1:
		spot = Vector2(T * 1.9, floor_y)
	else:
		spot = Vector2(T * 1.7, floor_y)
		var cx := 16
		for x in range(14, 24):
			var y: int = game._surface_y(x)
			if y > 0 and game._clear_above(x, y, 4) and game.tile_at(x, y - 1) == " ":
				cx = x
				break
		chimney = Vector2((cx + 0.5) * T, game._surface_y(cx) * T)
		q_pos = chimney + Vector2(0, -40)
	var p: Player = game.player
	p.frozen_controls = true
	p.visible = false
	p.global_position = spot + Vector2(0, -30)

func _process(delta: float) -> void:
	t += delta
	var p: Player = game.player
	if chapter == 1:
		if t > 0.5 and t < 1.0 and int(t * 20.0) % 3 == 0:
			_dust(spot + Vector2(randf_range(-14, 14), -4), Vector2(randf_range(-40, 40), -60))
		if not popped and t >= 1.0:
			popped = true
			p.visible = true
			p.global_position = spot + Vector2(0, -26)
			p.velocity = Vector2(230, -430)
			p.facing = 1
			game.puff(spot + Vector2(0, -10), 18, 1.0, Color(0.75, 0.65, 0.55))
			game.shake(4.0)
			Sfx.play("squeak", 1.3, -6.0)
			Sfx.play("jump", 1.0, -4.0)
		if not released and t >= 1.7:
			released = true
			p.frozen_controls = false
	else:
		if not popped and t >= 0.5:
			popped = true
			p.visible = true
			p.global_position = spot + Vector2(0, -60)
			p.velocity = Vector2(260, -380)
			p.facing = 1
			p.auto_dir = 1.0
			var gs := preload("res://scripts/glass_shards.gd").new()
			gs.position = spot + Vector2(10, -20)
			game.add_child(gs)
			Sfx.play("crash", 1.4, -8.0)
			Sfx.play("jump", 1.0, -4.0)
		if popped and t > 0.7 and p.is_on_floor():
			p.auto_dir = 0.0
		if not released and t >= 1.3:
			released = true
			p.auto_dir = 0.0
			p.frozen_controls = false
		_mousilda(delta)
	for s in sparks:
		s["v"].y += 120.0 * delta
		s["p"] += s["v"] * delta
		s["l"] -= delta
	sparks = sparks.filter(func(s): return s["l"] > 0.0)
	if t > 7.0 and sparks.is_empty():
		set_process(false)
	queue_redraw()

func _mousilda(delta: float) -> void:
	var top := chimney + Vector2(0, -92)
	if t < 1.3:
		return
	if not smoked:
		smoked = true
		game.puff(top, 14, 1.2, Color(0.5, 0.45, 0.55))
		Sfx.play("squeak", 0.7, -6.0)
	if t < 2.0:
		var k := (t - 1.3) / 0.7
		q_pos = top + Vector2(0, 50.0 - 110.0 * (1.0 - pow(1.0 - k, 3.0)))
		q_alpha = 1.0
	elif t < 3.4:
		q_pos = top + Vector2(0, -30.0 + sin(t * 4.0) * 4.0)
		if not laughed:
			laughed = true
			Sfx.play("laugh", 1.35, -2.0)
			_taunt(q_pos + Vector2(36, -70))
	elif t < 5.0:
		var e := (t - 3.4) / 1.6
		q_pos = top + Vector2(0, -30) + Vector2(520.0 * e * e, -260.0 * e)
		q_alpha = 1.0 - e
		if randf() < 0.6:
			sparks.append({"p": q_pos + Vector2(randf_range(-10, 10), -40), "v": Vector2(randf_range(-30, 30), randf_range(-20, 20)), "l": 0.8,
				"c": [Color(0.75, 0.5, 1.0), Color(0.6, 1.0, 0.6), Color(1, 1, 1)][randi() % 3]})
	else:
		q_alpha = 0.0

func _taunt(pos: Vector2) -> void:
	var l := Label.new()
	l.text = G.t("mousilda_taunt")
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", Color(0.85, 0.7, 1.0))
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.04, 0.12))
	l.add_theme_constant_override("outline_size", 8)
	l.position = pos
	l.z_index = 30
	game.add_child(l)
	var tw := l.create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)

func _dust(pos: Vector2, v: Vector2) -> void:
	sparks.append({"p": pos, "v": v, "l": 0.6, "c": Color(0.7, 0.6, 0.5)})

func _draw() -> void:
	if chapter == 1:
		_draw_hole()
	else:
		_draw_house()
		if q_alpha > 0.0:
			var pose := 8
			if t >= 2.0 and t < 3.4:
				pose = 5 + int(t * 6.0) % 3
			elif t >= 3.4:
				pose = 8
			var tx := Art.frame("queen", pose)
			if tx:
				Art.sprite2x(self, tx, q_pos, 1.0, true, Color(1, 1, 1, q_alpha))
		var ch := Art.tex("chimney_off")
		if ch:
			Art.sprite2x(self, ch, chimney, 1.0)
	for s in sparks:
		var c: Color = s["c"]
		c.a = clampf(s["l"] * 2.0, 0.0, 1.0)
		draw_rect(Rect2((s["p"] / 2.0).floor() * 2.0, Vector2(4, 4)), c)

# Мышиная нора в плинтусе: тёмная арка с деревянной рамкой, всё по пиксельной сетке.
func _draw_hole() -> void:
	var w := 26
	var h := 24
	for yy in h + 3:
		for xx in range(-w - 3, w + 4):
			var dx := float(xx)
			var dy := float(h - yy)
			var inside := yy >= h or (dx * dx) / float(w * w) + (dy * dy) / float(h * h) <= 1.0
			var rim := (dx * dx) / float((w + 3) * (w + 3)) + (dy * dy) / float((h + 3) * (h + 3)) <= 1.0
			if not rim:
				continue
			var c := Color(0.06, 0.03, 0.04) if inside else Color(0.62, 0.4, 0.22) if (xx + yy) % 5 != 0 else Color(0.45, 0.28, 0.15)
			if inside and yy > h - 8 and absf(dx) < w - 6:
				c = Color(0.03, 0.01, 0.02)
			draw_rect(Rect2(spot.x + xx * 2 - 1, spot.y - (h + 3 - yy) * 2, 2, 2), c)
	# опилки и крошки у входа
	for i in 6:
		draw_rect(Rect2(spot.x - 30 + i * 11, spot.y - 2, 4, 2), Color(0.6, 0.45, 0.3))

# Кусок стены дома Мари с разбитым окном, откуда выпрыгивает герой.
func _draw_house() -> void:
	var left := -40.0
	var right := spot.x + 70.0
	var top := spot.y - 230.0
	draw_rect(Rect2(left, top, right - left, spot.y - top), Color(0.22, 0.17, 0.2))
	var row := 0
	var y := top
	while y < spot.y:
		var off := 0.0 if row % 2 == 0 else 16.0
		var x := left - off
		while x < right:
			draw_rect(Rect2(x, y, 30, 2), Color(0.17, 0.12, 0.15))
			draw_rect(Rect2(x, y, 2, 14), Color(0.17, 0.12, 0.15))
			x += 32.0
		y += 16.0
		row += 1
	# карниз со снегом
	draw_rect(Rect2(left, top - 10, right - left + 12, 10), Color(0.3, 0.2, 0.18))
	draw_rect(Rect2(left, top - 18, right - left + 16, 8), Color(0.9, 0.94, 1.0))
	draw_rect(Rect2(right - 2, top, 4, spot.y - top), Color(0.14, 0.1, 0.12))
	var wt := Art.tex("window_broken")
	if wt:
		Art.sprite2x(self, wt, spot + Vector2(0, -16), 1.0)
