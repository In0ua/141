class_name Candle
extends Node2D

var radius := 105.0
var t := 0.0
var lit := true
var light: PointLight2D
var smoke := 0.0
var skin := ""
const SKINS := {"candle_big": ["candle_big_on", "candle_big_off", -96.0], "lamp": ["lamp_on", "lamp_off", -66.0], "brazier": ["brazier_lit", "brazier_out", -22.0]}

func _ready() -> void:
	add_to_group("heat")
	t = randf() * 10.0
	light = Art.make_light(Color(1.0, 0.62, 0.3), 300.0, 1.3)
	light.position = Vector2(0, SKINS[skin][2] if skin != "" else -32.0)
	add_child(light)
	var a := Area2D.new()
	a.collision_layer = 16
	a.collision_mask = 0
	a.monitoring = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(16, 40)
	cs.shape = r
	cs.position = Vector2(0, -10)
	if skin == "candle_big":
		r.size = Vector2(28, 110)
		cs.position = Vector2(0, -40)
	a.add_child(cs)
	add_child(a)

func is_hot() -> bool:
	return lit

func hit_small(_b: Node) -> void:
	if not lit:
		return
	lit = false
	smoke = 2.0
	remove_from_group("heat")
	light.visible = false
	Sfx.play("melt", 1.6, -2.0)

func _process(delta: float) -> void:
	t += delta
	smoke = maxf(0.0, smoke - delta)
	if lit:
		light.energy = 1.2 + sin(t * 13.0) * 0.08 + sin(t * 5.3) * 0.1
	queue_redraw()

func _draw() -> void:
	if skin != "":
		var tx := Art.tex(SKINS[skin][0] if lit else SKINS[skin][1])
		if tx:
			Art.sprite2x(self, tx, Vector2(0, 16), 1.0)
		return
	if Art.tex("candle_lit"):
		var ct := Art.tex("candle_out")
		Art.sprite2x(self, ct, Vector2(0, 16), 1.0)
		var tip := 16.0 - ct.get_height() * 2.0
		if lit:
			var f := int(t * 9.0) % 3
			var hgt: int = [10, 12, 8][f]
			var sway: int = [0, 2, -2][f]
			for k in range(0, hgt, 2):
				var w := 6.0 if k < hgt / 2 else (4.0 if k < hgt - 2 else 2.0)
				var col := Color(1.0, 0.95, 0.6) if k < 4 else Color(1.0, 0.6, 0.15)
				draw_rect(Rect2(-w * 0.5 + (sway if k >= hgt / 2 else 0), tip - 2 - k, w, 2), col)
		elif smoke > 0.0:
			for i in 3:
				var y := floorf(((2.0 - smoke) * 20.0 + i * 8.0) / 2.0) * 2.0
				var sz := 2.0 + i * 2.0
				draw_rect(Rect2(Vector2(roundf(sin(t * 3.0 + i) * 2.0) * 2.0 - sz * 0.5, tip - 6 - y), Vector2(sz, sz)), Color(0.7, 0.7, 0.75, smoke * 0.3))
		return
	var st := Art.tex("candle")
	if st:
		Art.sprite(self, st, Vector2(0, 16), 34.0)
		if lit:
			var f2 := sin(t * 13.0) * 1.5 + sin(t * 7.0)
			draw_colored_polygon(PackedVector2Array([Vector2(-5, -20), Vector2(f2, -34 - f2), Vector2(5, -20), Vector2(0, -16)]), Color(1.0, 0.65, 0.15))
			draw_circle(Vector2(0, -21), 3.0, Color(1.0, 0.95, 0.5))
		return
	var fl := sin(t * 13.0) * 1.5 + sin(t * 7.0)
	draw_rect(Rect2(-12, 10, 24, 6), Color(0.5, 0.42, 0.25))
	draw_rect(Rect2(-6, -14, 12, 26), Color(0.85, 0.8, 0.7))
	draw_rect(Rect2(-6, -14, 4, 20), Color(0.95, 0.9, 0.8))
	draw_line(Vector2(0, -14), Vector2(0, -18), Art.BLACK, 1.5)
	if lit:
		draw_circle(Vector2(0, -20), radius, Color(1.0, 0.5, 0.15, 0.05))
		draw_colored_polygon(PackedVector2Array([Vector2(-5, -20), Vector2(fl, -34 - fl), Vector2(5, -20), Vector2(0, -16)]), Color(1.0, 0.65, 0.15))
		draw_circle(Vector2(0, -21), 3.0, Color(1.0, 0.95, 0.5))
	elif smoke > 0.0:
		for i in 3:
			var y := (2.0 - smoke) * 20.0 + i * 8.0
			draw_circle(Vector2(sin(t * 3.0 + i) * 4.0, -20 - y), 3.0 + i, Color(0.7, 0.7, 0.75, smoke * 0.25))
