class_name Art
extends RefCounted

const SpriteMeta := preload("res://scripts/sprite_meta.gd")

const RED := Color(0.78, 0.12, 0.16)
const DARK_RED := Color(0.5, 0.06, 0.1)
const GOLD := Color(0.98, 0.78, 0.2)
const SKIN := Color(0.98, 0.86, 0.72)
const BLACK := Color(0.08, 0.08, 0.1)
const WHITE := Color(0.97, 0.98, 1.0)
const SNOW := Color(0.92, 0.96, 1.0)
const ICE := Color(0.62, 0.86, 0.98)
const MOUSE := Color(0.36, 0.34, 0.38)

static var _cache := {}

static func tex(name: String) -> Texture2D:
	if not _cache.has(name):
		var p := "res://assets/sprites/%s.png" % name
		_cache[name] = load(p) if ResourceLoader.exists(p) else null
	return _cache[name]

static func sprite(ci: CanvasItem, t: Texture2D, foot: Vector2, height: float, flip := false, mod := Color.WHITE) -> void:
	var w := height * t.get_width() / float(t.get_height())
	var r := Rect2(foot - Vector2(w * 0.5, height), Vector2(w, height))
	ci.draw_texture_rect(flipped(t) if flip else t, r, false, mod)

static func frame(base: String, i: int) -> Texture2D:
	return tex("%s_%d" % [base, i])

static func frames(base: String) -> int:
	return SpriteMeta.META.get(base, {}).get("n", 0)

static func sprite2x(ci: CanvasItem, t: Texture2D, foot: Vector2, s: float, flip := false, mod := Color.WHITE) -> void:
	var size := Vector2(t.get_width(), t.get_height()) * 2.0 * s
	ci.draw_texture_rect(flipped(t) if flip else t, Rect2(foot - Vector2(size.x * 0.5, size.y), size), false, mod)

static func pixel_flake(ci: CanvasItem, o: Vector2, col: Color, blink := false) -> void:
	var px := [Vector2(0, -3), Vector2(0, -2), Vector2(0, -1), Vector2(0, 0), Vector2(0, 1), Vector2(0, 2), Vector2(0, 3),
		Vector2(-3, 0), Vector2(-2, 0), Vector2(-1, 0), Vector2(1, 0), Vector2(2, 0), Vector2(3, 0),
		Vector2(-2, -2), Vector2(2, -2), Vector2(-2, 2), Vector2(2, 2), Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]
	ci.draw_rect(Rect2(o - Vector2(9, 9), Vector2(18, 18)), Color(0.6, 0.85, 1.0, 0.18))
	for p in px:
		var c: Color = col
		if blink and (absf(p.x) == 3 or absf(p.y) == 3):
			c = Color(0.6, 0.85, 1.0)
		ci.draw_rect(Rect2(o + p * 2.0 - Vector2(1, 1), Vector2(2, 2)), c)

static var _sil := {}
static func silhouette(t: Texture2D) -> Texture2D:
	if not _sil.has(t):
		var img := t.get_image()
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				if img.get_pixel(x, y).a > 0.5:
					img.set_pixel(x, y, Color(1, 1, 1, 1))
		_sil[t] = ImageTexture.create_from_image(img)
	return _sil[t]

static func eye(base: String, i: int, facing: int, s := 1.0) -> Array:
	var e = SpriteMeta.META.get(base, {}).get("eyes", [])
	if i < e.size() and e[i] != null:
		return [Vector2(e[i][0] * facing, e[i][1]) * s]
	return []

static var _flip_cache := {}

static func flipped(t: Texture2D) -> Texture2D:
	if not _flip_cache.has(t):
		var img := t.get_image()
		if img.is_compressed():
			img.decompress()
		img.flip_x()
		_flip_cache[t] = ImageTexture.create_from_image(img)
	return _flip_cache[t]

static func nutcracker(ci: CanvasItem, o: Vector2, s: float, facing: int, walk_t: float, jaw_open := false, pose := -1) -> void:
	if pose >= 0 and frames("nut") > 0:
		sprite2x(ci, frame("nut", pose), o + Vector2(0, 22 * s), s, facing < 0)
		return
	var st := tex("nutcracker")
	if st:
		var bob := absf(sin(walk_t * 12.0)) * 2.0 * s
		sprite(ci, st, o + Vector2(0, 22 * s), (66.0 - bob * 0.5) * s, facing < 0)
		return
	var f := float(facing)
	var leg := sin(walk_t * 12.0) * 3.0 * s
	ci.draw_rect(Rect2(o + Vector2(-8, 8) * s + Vector2(0, -leg * 0.3), Vector2(6, 14) * s), Color(0.95, 0.95, 0.95))
	ci.draw_rect(Rect2(o + Vector2(2, 8) * s + Vector2(0, leg * 0.3), Vector2(6, 14) * s), Color(0.95, 0.95, 0.95))
	ci.draw_rect(Rect2(o + Vector2(-9, 16) * s + Vector2(leg, 0), Vector2(8, 6) * s), BLACK)
	ci.draw_rect(Rect2(o + Vector2(1, 16) * s - Vector2(leg, 0), Vector2(8, 6) * s), BLACK)
	ci.draw_rect(Rect2(o + Vector2(-10, -8) * s, Vector2(20, 17) * s), RED)
	ci.draw_rect(Rect2(o + Vector2(-10, 5) * s, Vector2(20, 3) * s), BLACK)
	ci.draw_rect(Rect2(o + Vector2(-1, -8) * s, Vector2(2, 13) * s), GOLD)
	ci.draw_rect(Rect2(o + Vector2(-12, -8) * s, Vector2(5, 3) * s), GOLD)
	ci.draw_rect(Rect2(o + Vector2(7, -8) * s, Vector2(5, 3) * s), GOLD)
	ci.draw_rect(Rect2(o + Vector2(f * 8 - 3, -6) * s, Vector2(6, 12) * s), DARK_RED)
	ci.draw_rect(Rect2(o + Vector2(-8, -22) * s, Vector2(16, 14) * s), SKIN)
	var jaw := 3.0 if jaw_open else 0.0
	ci.draw_rect(Rect2(o + Vector2(-8, -12 + jaw) * s, Vector2(16, 4) * s), WHITE)
	ci.draw_rect(Rect2(o + Vector2(-4, -14) * s, Vector2(8, 2 + jaw) * s), BLACK)
	ci.draw_rect(Rect2(o + Vector2(f * 3 - 1.5, -19) * s, Vector2(3, 3) * s), BLACK)
	ci.draw_rect(Rect2(o + Vector2(-6, -15) * s, Vector2(12, 2) * s), Color(0.9, 0.9, 0.9))
	ci.draw_circle(o + Vector2(f * 6, -16) * s, 2.0 * s, Color(1, 0.55, 0.55))
	ci.draw_rect(Rect2(o + Vector2(-8, -36) * s, Vector2(16, 14) * s), BLACK)
	ci.draw_rect(Rect2(o + Vector2(-9, -24) * s, Vector2(18, 3) * s), GOLD)
	ci.draw_circle(o + Vector2(0, -31) * s, 2.5 * s, GOLD)
	ci.draw_rect(Rect2(o + Vector2(-2, -42) * s, Vector2(4, 6) * s), Color(1, 1, 1))

static func mouse(ci: CanvasItem, o: Vector2, s: float, facing: int, t: float) -> void:
	if frames("mouse") > 0:
		sprite2x(ci, frame("mouse", mouse_frame(t)), o + Vector2(0, 11 * s), s, facing < 0)
		return
	var st := tex("mouse")
	if st:
		sprite(ci, st, o + Vector2(0, 11 * s), (30.0 - absf(sin(t * 14.0)) * 2.0) * s, facing < 0)
		return
	var f := float(facing)
	var bob := absf(sin(t * 14.0)) * 2.0
	ci.draw_line(o + Vector2(-f * 12, 4) * s, o + Vector2(-f * 22, -2 - bob) * s, Color(0.9, 0.6, 0.65), 2.0 * s)
	ci.draw_circle(o + Vector2(0, 2 - bob * 0.3) * s, 11.0 * s, MOUSE)
	ci.draw_circle(o + Vector2(f * 9, -1 - bob * 0.3) * s, 7.0 * s, MOUSE)
	ci.draw_circle(o + Vector2(f * 4, -9) * s, 4.5 * s, Color(0.55, 0.38, 0.42))
	glow_eye(ci, o + Vector2(f * 11, -3) * s, 1.8 * s)
	ci.draw_circle(o + Vector2(f * 16, 0) * s, 1.6 * s, Color(0.95, 0.5, 0.55))
	ci.draw_rect(Rect2(o + Vector2(-7, 9) * s, Vector2(4, 2) * s), Color(0.9, 0.6, 0.65))
	ci.draw_rect(Rect2(o + Vector2(4, 9) * s, Vector2(4, 2) * s), Color(0.9, 0.6, 0.65))

static func snowflake(ci: CanvasItem, o: Vector2, r: float, rot: float, col := Color(1, 1, 1)) -> void:
	for i in 3:
		var a := rot + PI / 3.0 * i
		var d := Vector2(cos(a), sin(a)) * r
		ci.draw_line(o - d, o + d, col, 2.0)
	ci.draw_circle(o, r * 0.25, col)

static func heart(ci: CanvasItem, o: Vector2, s: float, col: Color) -> void:
	ci.draw_circle(o + Vector2(-5, -3) * s, 5.5 * s, col)
	ci.draw_circle(o + Vector2(5, -3) * s, 5.5 * s, col)
	ci.draw_colored_polygon(PackedVector2Array([o + Vector2(-10.5, -1.5) * s, o + Vector2(10.5, -1.5) * s, o + Vector2(0, 10) * s]), col)

static func mouse_frame(t: float) -> int:
	return 0 if t <= 0.0 else int(t * 10.0) % 4

static func marie(ci: CanvasItem, o: Vector2, s: float, pose := 0) -> void:
	if frames("marie") > 0:
		sprite2x(ci, frame("marie", pose), o + Vector2(0, 22 * s), s)
		return
	var st := tex("marie")
	if st:
		sprite(ci, st, o + Vector2(0, 22 * s), 58.0 * s)
		return
	var dress := Color(0.95, 0.95, 1.0)
	var hair := Color(0.55, 0.35, 0.2)
	ci.draw_colored_polygon(PackedVector2Array([o + Vector2(-9, -6) * s, o + Vector2(9, -6) * s, o + Vector2(13, 22) * s, o + Vector2(-13, 22) * s]), dress)
	ci.draw_rect(Rect2(o + Vector2(-9, 4) * s, Vector2(18, 3) * s), Color(0.75, 0.15, 0.25))
	ci.draw_circle(o + Vector2(0, -16) * s, 9.0 * s, SKIN)
	ci.draw_arc(o + Vector2(0, -18) * s, 10.0 * s, PI, TAU, 12, hair, 5.0 * s)
	ci.draw_rect(Rect2(o + Vector2(-10, -18) * s, Vector2(4, 16) * s), hair)
	ci.draw_rect(Rect2(o + Vector2(6, -18) * s, Vector2(4, 16) * s), hair)
	ci.draw_circle(o + Vector2(-3, -16) * s, 1.3 * s, BLACK)
	ci.draw_circle(o + Vector2(3, -16) * s, 1.3 * s, BLACK)
	ci.draw_circle(o + Vector2(8, -26) * s, 4.0 * s, Color(0.85, 0.2, 0.35))

static func king(ci: CanvasItem, o: Vector2, s: float, facing: int, body: Color, pose := 0) -> void:
	if frames("king") > 0:
		var mod := Color.WHITE if body.r < 0.9 else Color(1.0, 0.45, 0.45)
		sprite2x(ci, frame("king", pose), o + Vector2(0, 37 * s), s, facing < 0, mod)
		return
	var st := tex("mouse_king")
	if st:
		var mod := Color.WHITE if body.r < 0.9 else Color(3, 3, 3)
		sprite(ci, st, o + Vector2(0, 37 * s), 118.0 * s, facing < 0, mod)
		return
	var f := float(facing)
	ci.draw_line(o + Vector2(-f * 26, 26) * s, o + Vector2(-f * 50, 6) * s, Color(0.55, 0.4, 0.42), 4.0 * s)
	ci.draw_colored_polygon(PackedVector2Array([o + Vector2(-30, -12) * s, o + Vector2(30, -12) * s, o + Vector2(40, 38) * s, o + Vector2(-40, 38) * s]), Color(0.25, 0.05, 0.1))
	ci.draw_colored_polygon(PackedVector2Array([o + Vector2(-30, -12) * s, o + Vector2(-24, -12) * s, o + Vector2(-34, 38) * s, o + Vector2(-40, 38) * s]), Color(0.5, 0.1, 0.15))
	ci.draw_circle(o + Vector2(0, 10) * s, 26.0 * s, body)
	ci.draw_rect(Rect2(o + Vector2(-26, 12) * s, Vector2(52, 6) * s), Color(0.75, 0.72, 0.7))
	ci.draw_line(o + Vector2(-10, 0) * s, o + Vector2(-2, 14) * s, Color(0.25, 0.22, 0.25), 2.0 * s)
	ci.draw_circle(o + Vector2(f * 8, -18) * s, 18.0 * s, body)
	ci.draw_circle(o + Vector2(-f * 6, -34) * s, 8.0 * s, Color(0.6, 0.4, 0.42))
	ci.draw_circle(o + Vector2(f * 26, -14) * s, 3.5 * s, Color(0.2, 0.15, 0.15))
	ci.draw_colored_polygon(PackedVector2Array([o + Vector2(f * 18, -8) * s, o + Vector2(f * 24, -8) * s, o + Vector2(f * 21, -1) * s]), Color(0.95, 0.9, 0.75))
	var c := o + Vector2(f * 6, -36) * s
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-14, 4) * s, c + Vector2(-14, -10) * s, c + Vector2(-7, -3) * s, c + Vector2(0, -15) * s, c + Vector2(7, -3) * s, c + Vector2(14, -11) * s, c + Vector2(14, 4) * s]), Color(0.75, 0.58, 0.18))
	ci.draw_line(o + Vector2(f * 26, 10) * s, o + Vector2(f * 50, -26) * s, Color(0.7, 0.72, 0.78), 4.0 * s)
	ci.draw_line(o + Vector2(f * 22, 6) * s, o + Vector2(f * 32, 14) * s, Color(0.5, 0.4, 0.2), 4.0 * s)
	ci.draw_rect(Rect2(o + Vector2(-20, 32) * s, Vector2(12, 5) * s), Color(0.55, 0.4, 0.42))
	ci.draw_rect(Rect2(o + Vector2(8, 32) * s, Vector2(12, 5) * s), Color(0.55, 0.4, 0.42))
	glow_eye(ci, o + Vector2(f * 14, -22) * s, 3.2 * s)
	glow_eye(ci, o + Vector2(f * 4, -23) * s, 2.6 * s)

static func glow_eye(ci: CanvasItem, p: Vector2, r: float) -> void:
	ci.draw_circle(p, r * 3.0, Color(1.0, 0.05, 0.05, 0.15))
	ci.draw_circle(p, r * 1.8, Color(1.0, 0.1, 0.05, 0.3))
	ci.draw_circle(p, r, Color(1.0, 0.25, 0.15))

static var _light_tex: Texture2D

static func light_tex() -> Texture2D:
	if _light_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.4, Color(1, 1, 1, 0.55))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 256
		t.height = 256
		_light_tex = t
	return _light_tex

static func make_light(color: Color, radius: float, energy: float) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = light_tex()
	l.color = color
	l.energy = energy
	l.texture_scale = radius / 128.0
	return l
