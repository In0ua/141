class_name SnowCage
extends Area2D

var game: Node
var t := 0.0
var hits := 0
var broken := false
var spirit_t := -1.0

func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	monitoring = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(48, 64)
	cs.shape = r
	cs.position = Vector2(0, -32)
	add_child(cs)
	var l := Art.make_light(Color(0.6, 0.8, 1.0), 120.0, 0.7)
	l.position = Vector2(0, -30)
	add_child(l)

func hit_small(_b: Node) -> void:
	if broken:
		return
	hits += 1
	game.puff(global_position + Vector2(0, -30), 6, 0.5, Color(0.8, 0.9, 1.0))
	Sfx.play("hit", 1.4 + hits * 0.1)
	if hits >= 3:
		broken = true
		call_deferred("_break")

func _break() -> void:
	if true:
		spirit_t = 0.0
		set_deferred("collision_layer", 0)
		Sfx.play("win", 1.5)
		game.shake(4.0)
		game.puff(global_position + Vector2(0, -30), 30, 1.2, Color(0.85, 0.95, 1.0))
		var p: Player = game.player
		p.snow = p.max_snow
		p.grow_coat(100.0)
		p.hp_changed.emit()
		for i in 5:
			var pk: Pickup = game.spawn_pickup("nut", global_position + Vector2(-40 + i * 20, -60 - (i % 2) * 16))
		game.popup(global_position + Vector2(0, -90), G.t("cage_free"))

func _process(delta: float) -> void:
	t += delta
	if spirit_t >= 0.0:
		spirit_t += delta
	queue_redraw()

func _draw() -> void:
	var bar := Color(0.38, 0.34, 0.4)
	var hi := Color(0.6, 0.56, 0.62)
	if not broken:
		var y := -24.0 + roundf(sin(t * 3.0) * 2.0) * 2.0
		Art.pixel_flake(self, Vector2(0, y), Color(0.85, 0.95, 1.0), int(t * 2.0) % 2 == 0)
		for x in range(-22, 23, 8):
			draw_rect(Rect2(x, -60, 4, 60), bar)
			draw_rect(Rect2(x, -60, 2, 60), hi)
		draw_rect(Rect2(-26, -64, 52, 6), Color(0.25, 0.22, 0.27))
		draw_rect(Rect2(-26, -4, 52, 4), Color(0.25, 0.22, 0.27))
		draw_rect(Rect2(-4, -40, 8, 8), Color(0.7, 0.55, 0.2))
		for i in hits:
			draw_rect(Rect2(-18 + i * 14, -52 + i * 10, 10, 2), Color(0.9, 0.95, 1.0))
		return
	for i in 4:
		draw_rect(Rect2(-24 + i * 14, -6, 4, 6 + (i % 2) * 2), bar)
	draw_rect(Rect2(-26, -4, 52, 4), Color(0.25, 0.22, 0.27))
	if spirit_t < 1.5:
		var y2 := -24.0 - spirit_t * 80.0
		var c := Color(0.85, 0.95, 1.0, 1.0 - spirit_t / 1.5)
		Art.pixel_flake(self, Vector2(0, roundf(y2 / 2.0) * 2.0), c, true)
