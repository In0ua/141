class_name Fireball
extends Area2D

var velocity := Vector2.ZERO
var game: Node
var life := 2.5
var t := 0.0
var magic := false
var homing := 0.0
const GREEN := Color(0.45, 1.0, 0.4)

func _ready() -> void:
	collision_layer = 16
	collision_mask = 1 | 2
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 7.0
	cs.shape = c
	add_child(cs)
	body_entered.connect(_on_body)
	var l := Art.make_light(GREEN if magic else Color(1.0, 0.6, 0.25), 110.0, 0.9)
	add_child(l)

func _physics_process(delta: float) -> void:
	t += delta
	if magic:
		if homing > 0.0 and game.player:
			var want: Vector2 = (game.player.global_position + Vector2(0, -20) - global_position).normalized() * velocity.length()
			velocity = velocity.lerp(want, minf(1.0, homing * delta))
	else:
		velocity.y += 120.0 * delta
	position += velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()
	queue_redraw()

func _on_body(b: Node) -> void:
	if is_queued_for_deletion():
		return
	if b is Player:
		b.hurt(global_position.x)
		b.melt_coat(30.0)
	game.puff(global_position, 8, 0.6, GREEN if magic else Color(1.0, 0.6, 0.3))
	queue_free()

func hit_small(_b: Node) -> void:
	game.puff(global_position, 10, 0.7, Color(0.75, 0.75, 0.8))
	Sfx.play("melt", 1.5, -4.0)
	queue_free()

func _draw() -> void:
	if magic:
		for i in 4:
			var tp := -velocity.normalized() * (i * 6.0)
			var sz := 10.0 - i * 2.0
			var c := GREEN if i > 0 else Color(0.85, 1.0, 0.8)
			c.a = 1.0 - i * 0.22
			draw_rect(Rect2((tp / 2.0).floor() * 2.0 - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), c)
		var r := 4.0 + 2.0 * float(int(t * 12.0) % 2)
		draw_rect(Rect2(-r, -1, r * 2.0, 2), Color(0.9, 1, 0.85, 0.8))
		draw_rect(Rect2(-1, -r, 2, r * 2.0), Color(0.9, 1, 0.85, 0.8))
		return
	var tx := Art.tex("fireball")
	if tx:
		Art.sprite2x(self, tx, Vector2(0, tx.get_height()), 1.0, velocity.x < 0.0)
