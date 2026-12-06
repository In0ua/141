class_name GreenFlame
extends Area2D

var game: Node
var t := 0.0
var warn := 0.9
var burn := 0.7
var hit := false
const H := 150.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(36, H)
	cs.shape = r
	cs.position = Vector2(0, -H * 0.5)
	add_child(cs)
	monitoring = false

func _physics_process(delta: float) -> void:
	t += delta
	if t >= warn and not monitoring:
		monitoring = true
		Sfx.play("extinguish", 0.6, -2.0)
		game.shake(3.0)
		var l := Art.make_light(Color(0.45, 1.0, 0.4), 200.0, 1.2)
		l.position = Vector2(0, -60)
		add_child(l)
	if monitoring and not hit:
		for b in get_overlapping_bodies():
			if b is Player:
				hit = true
				b.hurt(global_position.x)
				b.melt_coat(40.0)
	if t > warn + burn:
		queue_free()
	queue_redraw()

func _draw() -> void:
	if t < warn:
		var on := int(t * 12.0) % 2 == 0
		var c := Color(0.45, 1.0, 0.4, 0.9 if on else 0.35)
		for i in 5:
			draw_rect(Rect2(-20 + i * 8, -4, 6, 4), c)
		for i in 3:
			var y := -8.0 - fmod(t * 60.0 + i * 10.0, 30.0)
			draw_rect(Rect2(-10 + i * 8, floorf(y / 2.0) * 2.0, 2, 2), c)
		return
	var k := t - warn
	var h := minf(1.0, k * 8.0) * H * (1.0 - maxf(0.0, (k - burn + 0.2) * 5.0))
	for x in range(-18, 18, 4):
		var hh := h * (0.7 + 0.3 * absf(sin(x * 0.7 + t * 20.0)))
		for y in range(0, int(hh), 4):
			var f := float(y) / maxf(1.0, hh)
			var c := Color(0.75, 1.0, 0.65) if absf(x + 2) < 4 and f < 0.5 else (Color(0.3, 0.85, 0.3) if f < 0.8 else Color(0.1, 0.45, 0.2))
			c.a = 0.9
			draw_rect(Rect2(x, -y - 4, 4, 4), c)
