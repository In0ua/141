class_name Drift
extends StaticBody2D

const SIZE := 32.0
var tiles := 3
var hp := 3.0
var game: Node
var digging := 0.0
var shape: RectangleShape2D
var cs: CollisionShape2D

func setup(n: int) -> void:
	tiles = n
	hp = float(n)

func _ready() -> void:
	add_to_group("drifts")
	add_to_group("melts")
	add_to_group("diggable")
	collision_layer = 1
	collision_mask = 0
	set_meta("ground", "S")
	cs = CollisionShape2D.new()
	shape = RectangleShape2D.new()
	cs.shape = shape
	add_child(cs)
	_resize()

func height() -> float:
	return SIZE * hp

func dig_top() -> float:
	return global_position.y - height()

func _resize() -> void:
	shape.size = Vector2(SIZE, maxf(2.0, height()))
	cs.position = Vector2(0, -height() * 0.5)

func dig(delta: float) -> float:
	var amount := minf(hp, delta * 1.5)
	hp -= amount
	digging = 0.15
	if hp <= 0.5:
		game.puff(global_position + Vector2(0, -8), 14, 1.0)
		queue_free()
	else:
		_resize()
	return amount * 30.0

func heat(delta: float) -> void:
	hp -= delta / 4.0
	if hp <= 0.5:
		Sfx.play("melt", 1.0, -6.0)
		queue_free()
	else:
		_resize()

func _process(delta: float) -> void:
	digging = maxf(0.0, digging - delta)
	queue_redraw()

func _draw() -> void:
	var sh := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 2.0 if digging > 0.0 else Vector2.ZERO
	var h := height()
	if Art.tex("drift_top"):
		sh = sh.round()
		var rows := int(h / 2.0)
		for k in rows:
			var from_top := rows - 1 - k
			var bump: int = [0, 1, 1, 0, -1, 0, 1, 2, 1, 0][(k / 3 + int(position.x / 32.0)) % 10]
			var half: int = 8 + bump + (2 if k < 4 else 0) - (3 - from_top if from_top < 3 else 0)
			var y := -2.0 * (k + 1)
			var x0: float = -2.0 * half
			var w: float = 4.0 * half
			draw_rect(Rect2(Vector2(x0, y) + sh, Vector2(w, 2)), Color(0.55, 0.64, 0.84))
			draw_rect(Rect2(Vector2(x0 + 2, y) + sh, Vector2(w - 4, 2)), Color(0.86, 0.92, 1.0))
			draw_rect(Rect2(Vector2(x0 + w - 10, y) + sh, Vector2(8, 2)), Color(0.72, 0.8, 0.95))
			if from_top < 2:
				draw_rect(Rect2(Vector2(x0 + 2, y) + sh, Vector2(w - 4, 2)), Color(0.97, 0.99, 1.0))
			if (k * 7 + int(position.x)) % 11 == 0:
				draw_rect(Rect2(Vector2(x0 + 6 + (k * 5) % 14, y) + sh, Vector2(2, 2)), Color(1, 1, 1))
		if digging > 0.0:
			for i in 4:
				draw_rect(Rect2(Vector2(randi_range(-8, 8) * 2, -rows * 2 + randi_range(-5, 2) * 2), Vector2(4, 4)), Color(1, 1, 1))
		return
	var c := Color(0.86, 0.9, 0.98)
	draw_rect(Rect2(Vector2(-17, -h + 6) + sh, Vector2(34, h - 6)), c)
	draw_circle(Vector2(-7, -h + 8) + sh, 10, c)
	draw_circle(Vector2(8, -h + 6) + sh, 11, c)
	var line := Color(0.68, 0.76, 0.9)
	var y := -12.0
	while y > -h + 10:
		draw_line(Vector2(-12, y) + sh, Vector2(8, y - 3) + sh, line, 2.0)
		y -= 22.0
	if digging > 0.0:
		for i in 4:
			draw_circle(Vector2(randf_range(-16, 16), -h + randf_range(-10, 4)), 2.5, Color(1, 1, 1))
