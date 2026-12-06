class_name BigBall
extends CharacterBody2D

var game: Node
var radius := 16.0
var dir := 1
var life := 0.0
var spin := 0.0
var hit_list: Array = []
var hitbox: Area2D
var done := false

func setup(size: float, facing: int) -> void:
	radius = 12.0 + 10.0 * size
	dir = facing
	velocity = Vector2(facing * (260.0 + 80.0 * size), -120.0)

func _ready() -> void:
	collision_layer = 8
	collision_mask = 1
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = radius
	cs.shape = c
	add_child(cs)
	hitbox = Area2D.new()
	hitbox.collision_layer = 0
	hitbox.collision_mask = 4
	hitbox.monitorable = false
	var hs := CollisionShape2D.new()
	var hc := CircleShape2D.new()
	hc.radius = radius + 3.0
	hs.shape = hc
	hitbox.add_child(hs)
	add_child(hitbox)

func _physics_process(delta: float) -> void:
	if done:
		return
	life += delta
	velocity.y = minf(velocity.y + 1400.0 * delta, 900.0)
	if is_on_floor():
		velocity.x = move_toward(velocity.x, 0.0, 70.0 * delta)
	velocity.x += game.wind * 0.3 * delta
	move_and_slide()
	spin += velocity.x * delta / radius

	for b in hitbox.get_overlapping_bodies():
		if b in hit_list or not b.has_method("hit_big"):
			continue
		hit_list.append(b)
		var stop: bool = b.hit_big(self)
		if stop:
			game.puff(global_position, 24, 1.2)
			queue_free()
			done = true
			return

	if is_on_wall():
		for i in get_slide_collision_count():
			var c := get_slide_collision(i)
			var col := c.get_collider()
			if absf(c.get_normal().x) > 0.7:
				if col and col.has_method("extinguish"):
					col.extinguish()
					game.puff(global_position, 30, 1.5)
					queue_free()
					done = true
					return
				_settle(c.get_normal().x)
				return
	if is_on_floor() and (absf(velocity.x) < 40.0 or life > 6.0):
		_settle(0.0)
		return
	if global_position.y > game.world_bottom():
		queue_free()
	queue_redraw()

func _settle(normal_x: float) -> void:
	done = true
	var half := SnowBlock.SIZE * 0.5
	var p := global_position + Vector2(normal_x * (half - radius), radius - half)
	game.spawn_block(p)
	queue_free()

func _draw() -> void:
	var bt := Art.tex("ball_big")
	if bt:
		draw_set_transform(Vector2.ZERO, spin, Vector2.ONE)
		draw_texture_rect(bt, Rect2(-radius - 1, -radius - 1, radius * 2 + 2, radius * 2 + 2), false)
		draw_set_transform(Vector2.ZERO)
		return
	draw_circle(Vector2.ZERO, radius, Art.SNOW)
	draw_arc(Vector2.ZERO, radius, 0, TAU, 32, Color(0.6, 0.75, 0.95), 2.0)
	for i in 3:
		var a := spin + TAU / 3.0 * i
		draw_circle(Vector2(cos(a), sin(a)) * radius * 0.55, radius * 0.12, Color(0.8, 0.88, 1.0))
