class_name Fireworks
extends Node2D

var game: Node
var center := Vector2.ZERO
var t := 0.0
var next := 0.0
var bursts: Array = []
const COLS := [Color(1.0, 0.35, 0.3), Color(1.0, 0.85, 0.3), Color(0.45, 1.0, 0.5), Color(0.5, 0.75, 1.0), Color(1.0, 1.0, 1.0)]

func _ready() -> void:
	z_index = 50
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m

func _process(delta: float) -> void:
	t += delta
	next -= delta
	if next <= 0.0 and t < 6.0:
		next = randf_range(0.25, 0.5)
		var p := center + Vector2(randf_range(-420, 420), randf_range(-60, 120))
		bursts.append({"p": p, "t": 0.0, "c": COLS[randi() % COLS.size()], "snow": randf() < 0.4})
		Sfx.play("big_throw", randf_range(1.6, 2.2), -6.0)
	for b in bursts:
		b.t += delta
	bursts = bursts.filter(func(b): return b.t < 1.6)
	if t > 8.0 and bursts.is_empty():
		queue_free()
	queue_redraw()

func _draw() -> void:
	for b in bursts:
		var k: float = b.t
		var col: Color = b.c
		col.a = clampf(1.6 - k, 0.0, 1.0)
		var n := 22
		for i in n:
			var a := i * TAU / n
			var r := 170.0 * (1.0 - pow(1.0 - minf(k, 1.0), 3.0))
			var p: Vector2 = b.p + Vector2(cos(a), sin(a)) * r + Vector2(0, k * k * 40.0)
			p = (p / 4.0).floor() * 4.0
			if b.snow:
				draw_rect(Rect2(p - Vector2(2, 6), Vector2(4, 12)), col)
				draw_rect(Rect2(p - Vector2(6, 2), Vector2(12, 4)), col)
			else:
				draw_rect(Rect2(p, Vector2(6, 6)), col)
				var tail: Vector2 = b.p + Vector2(cos(a), sin(a)) * r * 0.8
				draw_rect(Rect2((tail / 4.0).floor() * 4.0, Vector2(2, 2)), col.darkened(0.3))
		if k < 0.15:
			draw_rect(Rect2(b.p - Vector2(8, 8), Vector2(16, 16)), Color(1, 1, 0.9, 1.0 - k * 6.0))
