class_name IceBridge
extends StaticBody2D

const LIFE := 9.0
var game: Node
var life := LIFE
var appear := 0.0
var crust := false

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	set_meta("ground", "I")
	add_to_group("ice_bridge")
	add_to_group("melts")
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(32, 32)
	cs.shape = r
	add_child(cs)
	if crust:
		life = 5.0
	game.puff(global_position + Vector2(0, -12), 10, 0.6, Color(0.6, 0.6, 0.65) if crust else Color(0.7, 0.9, 1.0))

func refresh() -> void:
	life = 5.0 if crust else LIFE

func heat(delta: float) -> void:
	life -= delta * 3.0

func _process(delta: float) -> void:
	life -= delta
	appear = minf(1.0, appear + delta * 8.0)
	if life <= 0.0:
		game.puff(global_position, 12, 0.8, Color(0.5, 0.7, 1.0))
		Sfx.play("melt", 1.3, -6.0)
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	if crust:
		_draw_crust()
		return
	var tt := Art.tex("tile_ice_m")
	var blink := life < 2.0 and int(life * 8.0) % 2 == 0
	var mod := Color(1, 1, 1, 0.55 if blink else 0.95)
	var h := roundf(32.0 * appear / 2.0) * 2.0
	if tt:
		draw_texture_rect_region(tt, Rect2(-16, -16, 32, h), Rect2(0, 0, 16, h / 2.0), mod)
	if life < 3.0:
		draw_rect(Rect2(-6, -10, 2, 8), Color(1, 1, 1, 0.8))
		draw_rect(Rect2(-4, -4, 6, 2), Color(1, 1, 1, 0.8))
		draw_rect(Rect2(4, -12, 2, 6), Color(1, 1, 1, 0.8))

func _draw_crust() -> void:
	var h := roundf(32.0 * appear / 2.0) * 2.0
	var k := clampf(life / 5.0, 0.0, 1.0)
	var top := Color(0.55, 0.6, 0.72).lerp(Color(0.4, 0.2, 0.15), 1.0 - k)
	draw_rect(Rect2(-16, -16, 32, h), Color(0.18, 0.17, 0.22))
	draw_rect(Rect2(-16, -16, 32, minf(h, 6.0)), top)
	draw_rect(Rect2(-16, -16, 32, 2), Color(0.85, 0.9, 1.0))
	for i in 3:
		draw_rect(Rect2(-12 + i * 10, -6 + (i % 2) * 6, 6, 2), Color(0.3, 0.3, 0.36))
	if life < 2.0:
		var c := Color(1.0, 0.5, 0.15, 0.9 if int(life * 8.0) % 2 == 0 else 0.4)
		draw_rect(Rect2(-8, -10, 2, 10), c)
		draw_rect(Rect2(-6, -2, 8, 2), c)
		draw_rect(Rect2(4, -12, 2, 8), c)
