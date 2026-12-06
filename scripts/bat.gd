class_name Bat
extends CharacterBody2D

var game: Node
var home := Vector2.ZERO
var t := 0.0
var span := 110.0
var frozen := false
var dead := false
var dir := 1
var state := 0
var st := 0.0
var target := Vector2.ZERO
var cool := 1.5

func _ready() -> void:
	add_to_group("mice")
	collision_layer = 4
	collision_mask = 0
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(30, 18)
	cs.shape = r
	add_child(cs)
	home = position
	t = randf() * 6.0

func _physics_process(delta: float) -> void:
	t += delta
	if dead or frozen:
		velocity.y = minf(velocity.y + 1400.0 * delta, 900.0)
		if frozen:
			move_and_slide()
			if is_on_floor():
				game.puff(global_position, 16, 0.9, Color(0.75, 0.9, 1.0))
				Sfx.play("freeze", 0.7)
				queue_free()
		else:
			position += velocity * delta
			rotation += 9.0 * delta
		if global_position.y > game.world_bottom():
			queue_free()
		queue_redraw()
		return
	cool -= delta
	st += delta
	var pl: Node2D = game.player
	match state:
		0:
			var nx := home.x + sin(t * 0.9) * span
			dir = 1 if nx > position.x else -1
			position = position.lerp(Vector2(nx, home.y + sin(t * 2.7) * 14.0), minf(1.0, delta * 4.0))
			var d := pl.global_position - global_position
			if cool <= 0.0 and absf(d.x) < 260.0 and d.y > -20.0 and d.y < 260.0 and not game.game_over:
				state = 1
				st = 0.0
				dir = 1 if d.x > 0 else -1
				Sfx.play("squeak", 1.6)
		1:
			position.y -= 40.0 * delta
			if st > 0.45:
				state = 2
				st = 0.0
				target = pl.global_position + Vector2(0, -14)
				velocity = (target - global_position).normalized() * 430.0
		2:
			position += velocity * delta
			if st > 0.9 or global_position.distance_to(target) < 16.0:
				state = 3
				st = 0.0
				velocity = Vector2(velocity.x * 0.6, -260.0)
		3:
			velocity = velocity.lerp((home - global_position).normalized() * 220.0, delta * 3.0)
			position += velocity * delta
			if global_position.distance_to(home) < 30.0 or st > 2.5:
				state = 0
				cool = 1.8 + randf() * 1.2
	queue_redraw()

func hit_small(_b: Node) -> void:
	if dead or frozen:
		return
	frozen = true
	collision_mask = 1
	collision_layer = 0
	velocity = Vector2.ZERO
	Sfx.play("freeze")

func hit_big(ball: Node) -> bool:
	knock(signf(ball.velocity.x))
	return false

func knock(side: float) -> void:
	if dead:
		return
	dead = true
	collision_layer = 0
	velocity = Vector2((side if side != 0.0 else 1.0) * 220.0, -380.0)
	Sfx.play("hit")

func touch_player(p: Player) -> void:
	if dead or frozen:
		return
	if p.velocity.y > 60.0 and p.global_position.y < global_position.y - 8.0:
		p.bounce()
		knock(0.0)
	else:
		p.hurt(global_position.x)

func _draw() -> void:
	var fi := 0 if frozen else int(t * (22.0 if state == 1 else 10.0)) % Art.frames("bat")

	var tx := Art.frame("bat", fi)
	if tx == null:
		return
	if state == 1:
		var a := 0.5 + 0.5 * sin(st * 40.0)
		var hy := -tx.get_height() - 22.0
		draw_rect(Rect2(-2, hy, 4, 10), Color(1, 0.3, 0.2, a))
		draw_rect(Rect2(-2, hy + 14, 4, 4), Color(1, 0.3, 0.2, a))
	var mod := Color(0.6, 0.85, 1.0) if frozen else Color.WHITE
	Art.sprite2x(self, tx, Vector2(0, tx.get_height()), 1.0, dir < 0, mod)
