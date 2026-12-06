class_name Mouse
extends CharacterBody2D

const SPEED := 70.0
const FREEZE_TIME := 4.0

var game: Node
var dir := -1
var t := 0.0
var frozen := 0.0
var dizzy := 0.0
var dead := false
var ray: RayCast2D
var skin := "mouse"
var torch := false
var throw_t := 2.0
var throw_anim := 0.0

func _ready() -> void:
	add_to_group("mice")
	collision_layer = 4
	collision_mask = 1
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(28, 22)
	cs.shape = r
	add_child(cs)
	ray = RayCast2D.new()
	ray.target_position = Vector2(0, 22)
	ray.collision_mask = 1
	ray.exclude_parent = true
	add_child(ray)
	add_child(EyeGlow.new())

func _physics_process(delta: float) -> void:
	t += delta
	velocity.y = minf(velocity.y + 1400.0 * delta, 900.0)
	if dead:
		position += velocity * delta
		rotation += 10.0 * delta
		if global_position.y > game.world_bottom():
			queue_free()
		queue_redraw()
		return
	if frozen > 0.0:
		frozen -= delta
		velocity.x = 0.0
		if frozen <= 0.0:
			collision_layer = 4
	elif dizzy > 0.0:
		dizzy -= delta
		velocity.x = 0.0
	elif torch and _aim():
		velocity.x = 0.0
		throw_t -= delta
		if throw_t <= 0.0:
			throw_t = 2.4
			throw_anim = 0.35
			var fb := Fireball.new()
			fb.game = game
			fb.position = global_position + Vector2(dir * 18, -12)
			fb.velocity = Vector2(dir * 300.0, -60.0)
			game.add_child(fb)
			Sfx.play("throw", 0.7, -4.0)
	else:
		ray.position = Vector2(dir * 16, 0)
		if is_on_floor() and (is_on_wall() or not ray.is_colliding()):
			dir = -dir
			ray.position = Vector2(dir * 16, 0)
		velocity.x = dir * SPEED
	throw_anim = maxf(0.0, throw_anim - delta)
	move_and_slide()
	if global_position.y > game.world_bottom():
		queue_free()
	queue_redraw()

func _aim() -> bool:
	var p: Node2D = game.player
	var dx := p.global_position.x - global_position.x
	if absf(dx) < 330.0 and absf(p.global_position.y - global_position.y) < 90.0:
		dir = 1 if dx > 0.0 else -1
		return true
	return false

func hit_small(_ball: Node) -> void:
	if dead:
		return
	frozen = FREEZE_TIME
	collision_layer = 1 | 4
	Sfx.play("freeze")

func hit_big(ball: Node) -> bool:
	if frozen > 0.0 and not dead:
		dead = true
		game.puff(global_position, 26, 1.3, Color(0.75, 0.9, 1.0))
		Sfx.play("freeze", 0.6)
		game.player.add_snow(30.0)
		game.popup(global_position + Vector2(0, -30), "+30")
		queue_free()
		return false
	knock(signf(ball.velocity.x))
	return false

func knock(side: float) -> void:
	if dead:
		return
	dead = true
	collision_layer = 0
	collision_mask = 0
	velocity = Vector2((side if side != 0.0 else 1.0) * 260.0, -460.0)
	Sfx.play("hit")
	game.puff(global_position, 10, 0.8)

func touch_player(p: Player) -> void:
	if dead or frozen > 0.0:
		return
	if p.velocity.y > 60.0 and p.global_position.y < global_position.y - 14.0:
		p.bounce()
		dizzy = 1.5
		Sfx.play("hit", 1.4, -4.0)
	elif dizzy <= 0.0:
		p.hurt(global_position.x)

func _draw() -> void:
	if Art.frames("mouse") > 0:
		var fi := 0
		if dead:
			fi = 7
		elif frozen > 0.0:
			fi = 6
		elif dizzy > 0.0:
			fi = 7
		elif game and game.player and absf(game.player.global_position.x - global_position.x) < 70.0 and absf(game.player.global_position.y - global_position.y) < 40.0:
			fi = 4 + int(t * 6.0) % 2
		else:
			fi = Art.mouse_frame(t)
		var blink := frozen > 0.0 and frozen < 1.0 and int(frozen * 8.0) % 2 == 0
		var base := "mouse"
		if skin != "mouse" and fi < 6:
			base = skin
			var walk := 5 if skin == "tmouse" else 4
			if torch:
				fi = 5 if throw_anim > 0.0 else int(t * 10.0) % walk
			elif fi >= 4:
				fi = 4 + int(t * 6.0) % 2
			else:
				fi = int(t * 10.0) % walk
		Art.sprite2x(self, Art.frame(base, fi), Vector2(0, 11), 1.0, dir < 0, Color(1, 1, 1, 0.6) if blink else Color.WHITE)
		if dizzy > 0.0:
			for i in 3:
				var a := t * 6.0 + TAU / 3.0 * i
				Art.snowflake(self, Vector2(cos(a) * 12.0, -22.0 + sin(a) * 4.0), 3.0, a, Art.GOLD)
		return
	Art.mouse(self, Vector2(0, 0), 1.0, dir, t if frozen <= 0.0 and dizzy <= 0.0 else 0.0)
	if frozen > 0.0:
		var a := 0.55 if frozen > 1.0 or int(frozen * 8.0) % 2 == 0 else 0.25
		draw_rect(Rect2(-17, -14, 34, 26), Color(0.7, 0.9, 1.0, a))
		draw_rect(Rect2(-17, -14, 34, 26), Color(0.9, 0.97, 1.0, 0.9), false, 2.0)
		draw_line(Vector2(-12, -10), Vector2(-4, -10), Color(1, 1, 1, 0.9), 2.0)
	if dizzy > 0.0:
		for i in 3:
			var a := t * 6.0 + TAU / 3.0 * i
			Art.snowflake(self, Vector2(cos(a) * 12.0, -18.0 + sin(a) * 4.0), 3.0, a, Art.GOLD)

func eye_points() -> Array:
	if frozen > 0.0:
		return []
	if Art.frames("mouse") > 0:
		return []
	return [[Vector2(dir * 11, -3), 1.8]]
