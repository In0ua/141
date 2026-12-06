class_name Fireplace
extends StaticBody2D

var lit := true
var radius := 120.0
var t := 0.0
var game: Node
var cs: CollisionShape2D
var light: PointLight2D
var skin := ""
const PLUME := 300.0

func _ready() -> void:
	add_to_group("heat")
	collision_layer = 1
	cs = CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(64, 96)
	cs.shape = r
	if skin == "hearth":
		r.size = Vector2(120, 96)
	if skin == "chimney":
		r.size = Vector2(56, 96 + PLUME)
		cs.position = Vector2(0, -PLUME * 0.5)
	add_child(cs)
	light = Art.make_light(Color(1.0, 0.5, 0.2), 420.0 if skin != "chimney" else 220.0, 1.5 if skin != "chimney" else 0.9)
	light.position = Vector2(0, -70 if skin == "chimney" else 20)
	add_child(light)

func is_hot() -> bool:
	return lit

func extinguish() -> void:
	if not lit:
		return
	lit = false
	light.visible = false
	remove_from_group("heat")
	cs.set_deferred("disabled", true)
	Sfx.play("extinguish")
	game.puff(global_position, 40, 2.0, Color(0.6, 0.6, 0.65))

func _process(delta: float) -> void:
	t += delta
	if lit:
		light.energy = 1.4 + sin(t * 9.0) * 0.12
	queue_redraw()

func _draw() -> void:
	if skin == "chimney":
		_draw_chimney()
		return
	if skin == "hearth":
		Art.sprite2x(self, Art.tex("hearth_on" if lit else "hearth_off"), Vector2(0, 48), 1.0)
		if lit:
			var f := int(t * 10.0)
			for i in 12:
				var hh := 10 + ((i * 5 + f * 3) % 7) * 5 + (12 if i in [5, 6] else 0)
				for y in range(0, hh, 2):
					var c := Color(1.0, 0.92, 0.5) if y < hh * 0.35 else (Color(1.0, 0.6, 0.15) if y < hh * 0.75 else Color(0.85, 0.25, 0.08))
					draw_rect(Rect2(-24 + i * 4, 38 - y, 4, 2), c)
		else:
			for i in 3:
				var y := floorf(fmod(t * 20.0 + i * 20.0, 60.0) / 2.0) * 2.0
				var sz := 4.0 + floorf(y / 12.0) * 2.0
				draw_rect(Rect2(Vector2(roundf(sin(t + i) * 3.0) * 2.0 - sz * 0.5, 30 - y), Vector2(sz, sz)), Color(0.7, 0.7, 0.75, 0.5 - y / 120.0))
		return
	if skin == "cauldron":
		Art.sprite2x(self, Art.tex("cauldron"), Vector2(0, 48), 1.0, false, Color.WHITE if lit else Color(0.55, 0.6, 0.75))
		if lit:
			for i in 4:
				var y := floorf(fmod(t * 30.0 + i * 18.0, 70.0) / 2.0) * 2.0
				draw_rect(Rect2(Vector2(-12 + i * 8 + roundf(sin(t * 2.0 + i)) * 2.0, -40 - y), Vector2(6, 6)), Color(0.85, 0.9, 1.0, 0.5 - y / 160.0))
		return
	var stone := Art.tex("tile_stone")
	if stone:
		for ty in 3:
			for tx in 2:
				draw_texture_rect(stone, Rect2(-32 + tx * 32, -48 + ty * 32, 32, 32), false, Color(1.0, 0.62, 0.5))
		draw_rect(Rect2(-36, -54, 72, 8), Color(0.32, 0.2, 0.16))
		draw_rect(Rect2(-36, -48, 72, 2), Color(0.18, 0.1, 0.08))
		draw_rect(Rect2(-20, -14, 40, 62), Color(0.07, 0.04, 0.04))
		draw_rect(Rect2(-22, -16, 44, 2), Color(0.2, 0.12, 0.1))
		if lit:
			var f := int(t * 10.0)
			for i in 8:
				var hh := 8 + ((i * 5 + f * 3) % 7) * 4 + (8 if i in [3, 4] else 0)
				for y in range(0, hh, 2):
					var c := Color(1.0, 0.92, 0.5) if y < hh * 0.35 else (Color(1.0, 0.6, 0.15) if y < hh * 0.75 else Color(0.85, 0.25, 0.08))
					draw_rect(Rect2(-16 + i * 4, 46 - y, 4, 2), c)
		else:
			draw_rect(Rect2(-16, 42, 32, 6), Color(0.25, 0.24, 0.27))
			for i in 3:
				var y := floorf(fmod(t * 20.0 + i * 20.0, 60.0) / 2.0) * 2.0
				var sz := 4.0 + floorf(y / 12.0) * 2.0
				draw_rect(Rect2(Vector2(roundf(sin(t + i) * 3.0) * 2.0 - sz * 0.5, 30 - y), Vector2(sz, sz)), Color(0.7, 0.7, 0.75, 0.5 - y / 120.0))
		return
	var brick := Color(0.55, 0.22, 0.16)
	draw_rect(Rect2(-32, -48, 64, 96), brick)
	for y in range(-48, 48, 12):
		var off := 0 if (y / 12) % 2 == 0 else 8
		for x in range(-32 + off, 32, 16):
			draw_rect(Rect2(x, y, 16, 12), Color(0.4, 0.15, 0.1), false, 1.0)
	draw_rect(Rect2(-36, -52, 72, 8), Color(0.35, 0.2, 0.15))
	draw_rect(Rect2(-22, -16, 44, 64), Color(0.08, 0.05, 0.05))
	if lit:
		draw_circle(Vector2(0, 10), radius, Color(1.0, 0.45, 0.1, 0.07))
		for i in 5:
			var x := -16.0 + i * 8.0
			var h := 24.0 + sin(t * 9.0 + i * 1.7) * 8.0 + (8.0 if i == 2 else 0.0)
			draw_colored_polygon(PackedVector2Array([Vector2(x - 6, 46), Vector2(x + sin(t * 5.0 + i) * 3.0, 46 - h), Vector2(x + 6, 46)]), Color(1.0, 0.45 + 0.1 * (i % 2), 0.1))
			draw_colored_polygon(PackedVector2Array([Vector2(x - 3, 46), Vector2(x, 46 - h * 0.55), Vector2(x + 3, 46)]), Color(1.0, 0.9, 0.4))
	else:
		draw_rect(Rect2(-18, 38, 36, 8), Color(0.3, 0.3, 0.33))
		for i in 3:
			var y := fmod(t * 20.0 + i * 20.0, 60.0)
			draw_circle(Vector2(sin(t + i) * 6.0, 30 - y), 5.0 + y * 0.1, Color(0.7, 0.7, 0.75, 0.5 - y / 120.0))

func _puff(c: Vector2, sz: float, col: Color) -> void:
	var s := floorf(sz / 4.0) * 4.0
	var p := (c / 2.0).floor() * 2.0
	draw_rect(Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s)), col)
	draw_rect(Rect2(p - Vector2(s * 0.5 + 4, s * 0.25), Vector2(s + 8, s * 0.5)), col)
	draw_rect(Rect2(p - Vector2(s * 0.25, s * 0.5 + 4), Vector2(s * 0.5, s + 8)), col)

func _draw_chimney() -> void:
	var top := -44.0
	if lit:
		for i in 22:
			var k := fmod(t * 0.3 + i / 22.0, 1.0)
			var y := top - 50.0 - k * (PLUME - 20.0)
			var x := sin(t * 1.1 + i * 2.1) * (4.0 + k * 12.0)
			var sz := 34.0 + k * 30.0
			var g := 0.1 + 0.06 * float(i % 3)
			var hot := clampf(1.0 - k * 4.0, 0.0, 1.0)
			_puff(Vector2(x, y), sz, Color(g + hot * 0.35, g + hot * 0.1, g * 1.1, 0.95 - k * 0.25))
		Art.sprite2x(self, Art.tex("chimney_on"), Vector2(0, 48), 1.0)
		for i in 5:
			var k := fmod(t * 1.4 + i / 5.0, 1.0)
			var x := sin(t * 3.0 + i * 1.9) * 8.0
			_puff(Vector2(x, top - 6.0 - k * 36.0), 18.0 + k * 14.0, Color(0.28 + 0.2 * (1.0 - k), 0.16, 0.14, 0.95))
		for i in 6:
			var k := fmod(t * 0.9 + i / 6.0, 1.0)
			var sp := Vector2(sin(i * 3.7 + t * 2.0) * 18.0, top - 20.0 - k * 120.0)
			draw_rect(Rect2((sp / 2.0).floor() * 2.0, Vector2(2, 2)), Color(1.0, 0.75 - k * 0.4, 0.3, 1.0 - k))
	else:
		Art.sprite2x(self, Art.tex("chimney_off"), Vector2(0, 48), 1.0)
		for i in 3:
			var k := fmod(t * 0.4 + i / 3.0, 1.0)
			_puff(Vector2(sin(t + i) * 4.0, top - 6.0 - k * 60.0), 6.0 + k * 8.0, Color(0.85, 0.88, 0.95, 0.45 - k * 0.45))
