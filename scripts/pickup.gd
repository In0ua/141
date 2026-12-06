class_name Pickup
extends Area2D

var kind := "nut"
var game: Node
var t := 0.0
var taken := false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 14.0 if kind == "nut" else 20.0
	cs.shape = c
	add_child(cs)
	body_entered.connect(_on_enter)
	t = position.x * 0.01
	if kind != "nut":
		var l := Art.make_light(Color(1.0, 0.85, 0.4), 120.0, 0.7)
		add_child(l)

func _on_enter(b: Node) -> void:
	if taken or not b is Player:
		return
	taken = true
	game.collect(kind, global_position)
	queue_free()

func _process(delta: float) -> void:
	t += delta
	queue_redraw()

func _draw() -> void:
	var tex_name: String = {"nut": "walnut", "krakatuk": "krakatuk", "crown": "crown_pickup"}[kind]
	var tx := Art.tex(tex_name)
	if tx == null:
		return
	var bob := roundf(sin(t * 3.0) * 1.5) * 2.0
	Art.sprite2x(self, tx, Vector2(0, tx.get_height() + bob), 1.0)
	if kind != "nut" and int(t * 4.0) % 6 == 0:
		draw_rect(Rect2(Vector2(tx.get_width() - 2, -tx.get_height() + bob), Vector2(2, 2)), Color(1, 1, 0.85))
