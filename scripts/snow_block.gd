class_name SnowBlock
extends StaticBody2D

const SIZE := 32.0
const MELT_TIME := 2.2

var hp := 1.0
var game: Node
var shape: RectangleShape2D
var cs: CollisionShape2D
var heated := false
var appear := 0.0

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	set_meta("ground", "S")
	add_to_group("melts")
	add_to_group("diggable")
	cs = CollisionShape2D.new()
	shape = RectangleShape2D.new()
	shape.size = Vector2(SIZE, SIZE)
	cs.shape = shape
	add_child(cs)

func heat(delta: float) -> void:
	hp -= delta / MELT_TIME
	heated = true
	if hp <= 0.0:
		game.puff(global_position, 16, 1.0, Color(0.7, 0.85, 1.0))
		Sfx.play("melt", 1.0, -4.0)
		queue_free()

func _process(delta: float) -> void:
	appear = minf(1.0, appear + delta * 6.0)
	var h := SIZE * (0.35 + 0.65 * hp)
	shape.size.y = h
	cs.position.y = SIZE * 0.5 - h * 0.5
	queue_redraw()
	heated = false

func _draw() -> void:
	var h := SIZE * (0.35 + 0.65 * hp) * appear
	var r := Rect2(Vector2(-SIZE * 0.5, SIZE * 0.5 - h), Vector2(SIZE, h))
	var st := Art.tex("snow_block")
	if st:
		var px := int(h / 2.0)
		if px > 0:
			draw_texture_rect_region(st, Rect2(-SIZE * 0.5, SIZE * 0.5 - px * 2, SIZE, px * 2), Rect2(0, 16 - px, 16, px))
		if heated:
			for i in 3:
				var dy := floorf(fmod(Time.get_ticks_msec() * 0.01 + i * 3.0, 6.0)) * 2.0
				draw_rect(Rect2(-10 + i * 8, SIZE * 0.5 + 2 + dy, 2, 4), Color(0.5, 0.75, 1.0, 0.8))
		return
	draw_rect(r, Art.SNOW)
	draw_rect(r, Color(0.6, 0.75, 0.95), false, 2.0)
	draw_line(r.position + Vector2(4, 6), r.position + Vector2(SIZE - 6, 6), Color(1, 1, 1), 2.0)
	if heated:
		for i in 3:
			var x := -SIZE * 0.3 + i * SIZE * 0.3
			draw_circle(Vector2(x, SIZE * 0.5 + 3 + fmod(Time.get_ticks_msec() * 0.01 + i * 3.0, 6.0)), 2.0, Color(0.5, 0.75, 1.0, 0.8))

func cur_height() -> float:
	return SIZE * (0.35 + 0.65 * hp)

func dig_top() -> float:
	return global_position.y + SIZE * 0.5 - cur_height()

func dig(delta: float) -> float:
	hp -= delta * 1.6
	if hp <= 0.0:
		game.puff(global_position, 12, 0.9)
		queue_free()
	return delta * 30.0
