class_name SnowBall
extends Area2D

var velocity := Vector2.ZERO
var life := 2.0
var game: Node

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 | 4 | 16 | 32
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 6.0
	cs.shape = c
	add_child(cs)
	body_entered.connect(_on_body)
	area_entered.connect(func(a): _on_body(a if a.has_method("hit_small") else a.get_parent()))

func _physics_process(delta: float) -> void:
	velocity.y += 400.0 * delta
	velocity.x += game.wind * 0.6 * delta
	position += velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()
	queue_redraw()

func _on_body(b: Node) -> void:
	if is_queued_for_deletion():
		return
	if b.has_method("hit_small"):
		b.hit_small(self)
	game.puff(global_position, 8, 0.6)
	queue_free()

func _draw() -> void:
	var bt := Art.tex("ball_small")
	if bt:
		draw_texture_rect(bt, Rect2(-7, -7, 14, 14), false)
		return
	draw_circle(Vector2.ZERO, 6.0, Art.SNOW)
	draw_arc(Vector2.ZERO, 6.0, 0, TAU, 12, Color(0.6, 0.75, 0.95), 1.0)
