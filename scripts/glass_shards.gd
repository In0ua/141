extends Node2D
# Осколки стекла, которые разлетаются, когда Король вышибает окно (замедленно вместе с hitstop)

var shards := []
var life := 3.0

func _ready() -> void:
	z_index = 20
	for k in 14:
		shards.append({
			"p": Vector2(randf_range(-30, 30), randf_range(-140, -10)),
			"v": Vector2(randf_range(60, 420), randf_range(-320, -40)),
			"r": randf() * TAU, "w": randf_range(-9, 9), "i": k % 6,
		})

func _process(delta: float) -> void:
	life -= delta
	for sh in shards:
		sh["v"].y += 900.0 * delta
		sh["p"] += sh["v"] * delta
		sh["r"] += sh["w"] * delta
	modulate.a = clampf(life, 0.0, 1.0)
	if life <= 0.0:
		queue_free()
	queue_redraw()

func _draw() -> void:
	for sh in shards:
		var t := Art.tex("shard_%d" % sh["i"])
		if t == null:
			continue
		draw_set_transform(sh["p"], sh["r"], Vector2.ONE)
		var sz := Vector2(t.get_size()) * 2.0
		draw_texture_rect(t, Rect2(-sz * 0.5, sz), false)
	draw_set_transform(Vector2.ZERO)
