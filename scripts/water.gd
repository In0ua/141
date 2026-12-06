class_name Water
extends Node2D

const T := 32.0
var game: Node
var cols := 1
var depth := 1
var t := 0.0
var tar := false

func setup(n: int, d: int) -> void:
	cols = n
	depth = d

func _ready() -> void:
	var body := Area2D.new()
	body.collision_layer = 0
	body.collision_mask = 2
	body.monitorable = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(cols * T, depth * T - 12.0)
	cs.shape = r
	cs.position = Vector2(cols * T * 0.5, depth * T * 0.5 + 6.0)
	body.add_child(cs)
	body.body_entered.connect(_on_player)
	add_child(body)
	var frost := Area2D.new()
	frost.collision_layer = 32
	frost.collision_mask = 0
	frost.monitoring = false
	var fs := CollisionShape2D.new()
	var fr := RectangleShape2D.new()
	fr.size = Vector2(cols * T, 48.0)
	fs.shape = fr
	fs.position = Vector2(cols * T * 0.5, -18.0)
	frost.add_child(fs)
	add_child(frost)

func _on_player(b: Node) -> void:
	if b is Player:
		game.puff(b.global_position + Vector2(0, 10), 24, 1.2, Color(0.3, 0.25, 0.25) if tar else Color(0.5, 0.7, 1.0))
		Sfx.play("melt", 0.7)
		game.call_deferred("_on_player_died")

func hit_small(ball: Node) -> void:
	var c := clampi(int((ball.global_position.x - global_position.x) / T), 0, cols - 1)
	var dir := 1 if ball.velocity.x >= 0.0 else -1
	for k in [c, c + dir]:
		if k >= 0 and k < cols:
			call_deferred("_freeze", k)
	Sfx.play("freeze", 1.0, -2.0)

func _freeze(k: int) -> void:
	var pos := global_position + Vector2((k + 0.5) * T, T * 0.5)
	for b in get_tree().get_nodes_in_group("ice_bridge"):
		if b.global_position.distance_to(pos) < 4.0:
			b.refresh()
			return
	var ice := IceBridge.new()
	ice.game = game
	ice.crust = tar
	ice.position = pos
	game.add_child(ice)

func _process(delta: float) -> void:
	t += delta
	queue_redraw()

func _draw() -> void:
	if tar:
		_draw_tar()
		return
	draw_rect(Rect2(0, 6, cols * T, depth * T - 6), Color(0.08, 0.16, 0.3))
	draw_rect(Rect2(0, 4, cols * T, 4), Color(0.35, 0.55, 0.8))
	for i in cols * 4:
		var ph := int(t * 4.0 + i * 1.7) % 6
		if ph < 2:
			draw_rect(Rect2(i * 8 + ph * 2, 4 + ph * 2, 4, 2), Color(0.7, 0.85, 1.0))
		var y := 18 + ((i * 13) % int(depth * T - 24))
		if (i + int(t * 2.0)) % 5 == 0:
			draw_rect(Rect2(i * 8, y, 6, 2), Color(0.15, 0.28, 0.45))

func _draw_tar() -> void:
	draw_rect(Rect2(0, 6, cols * T, depth * T - 6), Color(0.07, 0.04, 0.05))
	draw_rect(Rect2(0, 4, cols * T, 4), Color(0.35, 0.14, 0.08))
	for i in cols * 2:
		var ph := fmod(t * 0.9 + i * 0.37, 1.0)
		var x := i * 16 + 4 + (i * 7) % 8
		if ph < 0.7:
			var r := 2.0 + floorf(ph * 6.0) * 2.0
			draw_rect(Rect2(x - r * 0.5, 6 - r, r, r), Color(0.18, 0.08, 0.06))
			draw_rect(Rect2(x - r * 0.5 + 2, 6 - r, 2, 2), Color(1.0, 0.45, 0.15, 0.8))
		elif ph < 0.8:
			draw_rect(Rect2(x - 4, -8 - (ph - 0.7) * 120.0, 2, 2), Color(1.0, 0.6, 0.2))
			draw_rect(Rect2(x + 2, -4 - (ph - 0.7) * 90.0, 2, 2), Color(1.0, 0.6, 0.2))
	for i in cols * 4:
		if (i + int(t * 3.0)) % 7 == 0:
			draw_rect(Rect2(i * 8, 12 + (i * 5) % 10, 6, 2), Color(0.5, 0.18, 0.06, 0.7))
