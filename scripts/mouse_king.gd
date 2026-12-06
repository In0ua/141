class_name MouseKing
extends CharacterBody2D

signal defeated
signal hp_changed

var game: Node
var max_hp := 4
var hp := 4
var active := false
var arena_x := 0.0
var facing := -1
var t := 0.0
var stun := 0.0
var flash := 0.0
var jump_timer := 2.5
var summon_timer := 5.0
var dead := false
var dead_t := 0.0
var bob_y := 0.0
var crown_dropped := false
var my_crown: Node = null
var escaping := false
var carrying := false
var dust_t := 0.0
var kind := 1
var half_h := 35.0
var summoning := 0.0
var heads_lost := 0
var qstate := ""
var qt := 0.0
var qnext := 2.0
var qlast := ""
var fade := 1.0
var tp_done := false
var reveal_t := -1.0
const REVEAL_LEN := 3.2
const REVEAL_BURST := 1.3

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	max_hp = [4, 5, 7][kind - 1]
	hp = max_hp
	half_h = [35.0, 40.0, 46.0][kind - 1]
	position.y -= half_h - 35.0
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(54 if kind == 1 else 60, half_h * 2.0)
	cs.shape = r
	add_child(cs)
	add_child(EyeGlow.new())

func _physics_process(delta: float) -> void:
	t += delta
	flash = maxf(0.0, flash - delta)
	velocity.y = minf(velocity.y + 1400.0 * delta, 900.0)
	summoning = maxf(0.0, summoning - delta)
	if dead:
		if kind == 1:
			_escape_process(delta)
		else:
			_defeat_process(delta)
		return
	var p: Player = game.player
	if reveal_t >= 0.0:
		var was := reveal_t
		reveal_t += delta
		if was < REVEAL_BURST and reveal_t >= REVEAL_BURST:
			game.boss_reveal_burst(global_position)
			flash = 0.5
		if reveal_t >= REVEAL_LEN:
			reveal_t = -1.0
			game.boss_reveal_end()
			active = true
			game.boss_started(self)
		move_and_slide()
		queue_redraw()
		return
	if not active:
		if p.global_position.x > arena_x:
			if kind == 3:
				reveal_t = 0.0
				facing = -1 if p.global_position.x < global_position.x else 1
				game.boss_reveal_begin()
			else:
				active = true
				game.boss_started(self)
		move_and_slide()
		queue_redraw()
		return
	if kind == 2:
		_queen_process(delta)
		move_and_slide()
		queue_redraw()
		return
	var speed := 70.0 + (max_hp - hp) * 25.0
	if stun > 0.0:
		stun -= delta
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
	else:
		facing = 1 if p.global_position.x > global_position.x else -1
		if is_on_floor():
			velocity.x = facing * speed
			jump_timer -= delta
			if jump_timer <= 0.0:
				jump_timer = randf_range(2.0, 3.5)
				velocity = Vector2(facing * 260.0, -620.0)
		summon_timer -= delta
		if summon_timer <= 0.0:
			summon_timer = 6.5
			if get_tree().get_nodes_in_group("mice").size() < 3:
				if kind == 2:
					summoning = 0.9
					game.spawn_bat(global_position + Vector2(-facing * 60.0, -90.0))
				else:
					game.spawn_mouse(global_position + Vector2(-facing * 40.0, half_h - 47.0), -facing)
	move_and_slide()
	queue_redraw()

func hit_small(_ball: Node) -> void:
	if dead or reveal_t >= 0.0:
		return
	stun = maxf(stun, 0.25)
	flash = 0.1

func hit_big(ball: Node) -> bool:
	if dead or flash > 0.3 or reveal_t >= 0.0:
		return true
	hp -= 1
	flash = 0.6
	stun = 1.2
	if kind == 2:
		qstate = ""
		fade = 1.0
		tp_done = false
		collision_layer = 4
		qnext = 0.9
	velocity = Vector2(signf(ball.velocity.x) * 300.0, -300.0)
	Sfx.play("boss_hit")
	game.shake(10.0)
	hp_changed.emit()
	if kind == 3 and heads_lost < 7:
		var h := preload("res://scripts/flying_head.gd").new()
		h.tex = Art.tex("head_%d" % (heads_lost % 6))
		h.flip = facing < 0
		h.position = global_position + Vector2(randf_range(-20, 20), -half_h - 10)
		h.velocity = Vector2(signf(ball.velocity.x) * randf_range(120, 220), -520.0)
		game.add_child(h)
		heads_lost += 1
		if hp > 1:
			call_deferred("_head_spawn")
	if hp <= 0:
		dead = true
		collision_layer = 0
		defeated.emit()
		game.final_blow(global_position)
	else:
		game.hitstop(0.09)
	return true

func touch_player(pl: Player) -> void:
	if dead or not active:
		return
	pl.hurt(global_position.x)

func _draw() -> void:
	var f := float(facing)
	var bob := absf(sin(t * 8.0)) * 3.0 if active and stun <= 0.0 else 0.0
	var body := Color(0.5, 0.5, 0.56) if flash <= 0.0 or int(flash * 20.0) % 2 == 0 else Color(1, 1, 1)
	var o := Vector2(0, -bob)
	bob_y = -bob
	if Art.frames("king") > 0:
		o = Vector2.ZERO
	if carrying:
		Art.marie(self, Vector2(-44, 15), 1.0, int(t * 6.0) % 3)
	if reveal_t >= 0.0:
		_draw_reveal()
		return
	if kind == 3 and not active and not dead:
		Art.king(self, Vector2(0, half_h - 37.0), 1.0, facing, body, 0)
		return
	if kind == 1:
		Art.king(self, o, 1.0, facing, body, _pose())
	else:
		var tx := Art.frame("queen" if kind == 2 else "king7", _pose())
		var mod := Color.WHITE if flash <= 0.0 or int(flash * 20.0) % 2 == 0 else Color(1.0, 0.55, 0.55)
		mod.a = fade
		if kind == 2 and qstate in ["volley", "rain", "summon"]:
			_draw_cast()
		if tx:
			Art.sprite2x(self, tx, Vector2(0, half_h), 1.0, facing < 0, mod)
	if stun > 0.0 and not dead:
		for i in 3:
			var a := t * 6.0 + TAU / 3.0 * i
			Art.snowflake(self, o + Vector2(f * 6 + cos(a) * 20.0, -half_h - 21.0 + sin(a) * 5.0), 4.0, a, Art.ICE)

func _pose() -> int:
	if kind == 2:
		if dead:
			return 11 if dead_t < 0.6 else 12
		if stun > 0.0:
			return 10
		if summoning > 0.0:
			return 5 + int((0.9 - summoning) * 3.4) % 3
		if qstate in ["volley", "rain", "summon"]:
			return 5 + mini(2, int(qt * 4.0))
		if not is_on_floor():
			return 8 if velocity.y < 0.0 else 9
		return int(t * 8.0) % 5 if active else 0
	if kind == 3:
		if dead:
			return 8
		if stun > 0.0:
			return 6 if stun > 0.8 else 7
		if not is_on_floor():
			return 4
		var pk: Player = game.player
		if active and pk and absf(pk.global_position.x - global_position.x) < 120.0:
			return 4 + int(t * 5.0) % 2
		return int(t * 8.0) % 4 if active else 0
	if escaping:
		return int(t * 12.0) % 4
	if dead:
		return 7
	if not active or stun > 0.0:
		return 0
	if not is_on_floor():
		return 5
	var p: Player = game.player
	if p and absf(p.global_position.x - global_position.x) < 110.0:
		return 4 + int(t * 8.0) % 3
	return int(t * 8.0) % 4

func eye_points() -> Array:
	if dead:
		return []
	if Art.frames("king") > 0:
		return []
	var f := float(facing)
	return [[Vector2(f * 14, -22 + bob_y), 3.2], [Vector2(f * 4, -23 + bob_y), 2.6]]


func _escape_process(delta: float) -> void:
	dead_t += delta
	if dead_t > 0.7 and not crown_dropped:
		crown_dropped = true
		my_crown = game.spawn_pickup("crown", global_position + Vector2(-facing * 56.0, 18.0))
		Sfx.play("pickup", 0.6)
	if dead_t > 1.8 and not escaping and (not is_instance_valid(my_crown) or dead_t > 8.0):
		escaping = true
		collision_mask = 0
		facing = 1
		game.king_escape_started()
	if escaping:
		global_position.x += 330.0 * delta
		dust_t -= delta
		if dust_t <= 0.0:
			dust_t = 0.12
			game.puff(global_position + Vector2(-20, 34), 4, 0.5)
		if not carrying and global_position.x >= game.marie.global_position.x - 8.0:
			carrying = true
			game.marie.visible = false
			Sfx.play("hurt", 1.4)
		if global_position.x > game.exit_x - 40.0:
			game.break_wall()
		if global_position.x > game.exit_x + 420.0:
			game.chapter_done()
			set_physics_process(false)
			visible = false
	else:
		velocity.x = 0.0
		velocity.y = minf(velocity.y + 1400.0 * delta, 900.0)
		move_and_slide()
	queue_redraw()


func _defeat_process(delta: float) -> void:
	dead_t += delta
	velocity.x = 0.0
	velocity.y = minf(velocity.y + 1400.0 * delta, 900.0)
	move_and_slide()
	if dead_t > 0.8 and not crown_dropped:
		crown_dropped = true
		my_crown = game.spawn_pickup("crown", global_position + Vector2(-facing * 56.0, half_h - 17.0))
		Sfx.play("pickup", 0.6)
		if kind == 2:
			game.puff(global_position, 40, 1.6, Color(0.55, 1.0, 0.5))
	if kind == 2 and dead_t > 1.4:
		modulate.a = maxf(0.0, 1.0 - (dead_t - 1.4))
	if dead_t > 2.0 and not escaping and (not is_instance_valid(my_crown) or dead_t > 8.0):
		escaping = true
		if kind == 2:
			game.chapter_done()
		else:
			game.free_marie()
	queue_redraw()


func _queen_process(delta: float) -> void:
	var p: Player = game.player
	var rage := hp <= 2
	if stun > 0.0:
		stun -= delta
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
		return
	qt += delta
	match qstate:
		"":
			facing = 1 if p.global_position.x > global_position.x else -1
			var dx := p.global_position.x - global_position.x
			var want := 0.0
			if absf(dx) < 150.0:
				want = -signf(dx)
			elif absf(dx) > 300.0:
				want = signf(dx)
			velocity.x = move_toward(velocity.x, want * (110.0 if rage else 80.0), 500.0 * delta)
			qnext -= delta
			if qnext <= 0.0 and is_on_floor():
				var opts := ["volley", "rain", "teleport", "summon"]
				if get_tree().get_nodes_in_group("mice").size() >= 2:
					opts.erase("summon")
				opts.erase(qlast)
				qstate = opts[randi() % opts.size()]
				qlast = qstate
				qt = 0.0
				velocity.x = 0.0
				if qstate != "teleport":
					Sfx.play("laugh", 1.3)
		"volley":
			velocity.x = 0.0
			if qt > 0.7:
				var n := 5 if rage else 3
				var base := (p.global_position + Vector2(0, -20) - global_position).angle()
				for i in n:
					var fb := Fireball.new()
					fb.magic = true
					fb.homing = 1.4
					fb.life = 3.5
					fb.game = game
					fb.position = global_position + Vector2(facing * 30.0, -30.0)
					fb.velocity = Vector2.from_angle(base + (i - (n - 1) * 0.5) * 0.32) * 230.0
					game.add_child(fb)
				Sfx.play("throw", 0.6)
				_end_attack(rage)
		"rain":
			velocity.x = 0.0
			if qt > 0.6:
				var floor_y := global_position.y + half_h
				var xs := [p.global_position.x]
				var step := 120.0
				for i in (3 if rage else 2):
					xs.append(p.global_position.x + step * (i + 1))
					xs.append(p.global_position.x - step * (i + 1))
				for x in xs:
					var gf := GreenFlame.new()
					gf.game = game
					gf.position = Vector2(clampf(x, arena_x + 40.0, game.map_w * game.TILE - 60.0), floor_y)
					game.add_child(gf)
				_end_attack(rage)
		"teleport":
			velocity.x = 0.0
			if qt < 0.5:
				fade = 1.0 - qt * 2.0
				if qt > 0.25:
					collision_layer = 0
			elif not tp_done:
				tp_done = true
				fade = 0.0
				var side := -1.0 if randf() < 0.5 else 1.0
				var nx := p.global_position.x + side * 210.0
				if nx < arena_x + 60.0 or nx > game.map_w * game.TILE - 80.0:
					nx = p.global_position.x - side * 210.0
				global_position.x = nx
				facing = 1 if p.global_position.x > nx else -1
				game.puff(global_position, 24, 1.2, Color(0.55, 1.0, 0.5))
				Sfx.play("freeze", 0.5)
			else:
				fade = minf(1.0, (qt - 0.5) * 4.0)
				if fade >= 1.0:
					collision_layer = 4
					tp_done = false
					var fb := Fireball.new()
					fb.magic = true
					fb.homing = 0.8
					fb.game = game
					fb.position = global_position + Vector2(facing * 30.0, -30.0)
					fb.velocity = Vector2(facing * 260.0, 0)
					game.add_child(fb)
					_end_attack(rage)
		"summon":
			velocity.x = 0.0
			if qt > 0.8:
				game.spawn_bat(global_position + Vector2(-facing * 60.0, -90.0))
				if rage:
					game.spawn_bat(global_position + Vector2(facing * 60.0, -110.0))
				_end_attack(rage)

func _end_attack(rage: bool) -> void:
	qstate = ""
	qt = 0.0
	fade = 1.0
	qnext = randf_range(1.0, 1.6) if rage else randf_range(1.6, 2.4)

func _draw_cast() -> void:
	var g := Color(0.45, 1.0, 0.4)
	for i in 8:
		var a := t * 5.0 + i * TAU / 8.0
		var r := 46.0 - minf(qt, 0.8) * 30.0
		var pp := (Vector2(cos(a) * r, sin(a) * r * 0.5 - 20.0) / 2.0).floor() * 2.0
		draw_rect(Rect2(pp, Vector2(4, 4)), g)
	draw_circle(Vector2(0, -10), 50.0, Color(0.3, 1.0, 0.3, 0.08 + 0.05 * sin(t * 20.0)))


func _head_spawn() -> void:
	var at := global_position + Vector2(0, -half_h - 20.0)
	game.puff(at, 16, 0.9, Color(0.6, 0.5, 0.7))
	if randf() < 0.5:
		game.spawn_bat(at + Vector2(0, -30))
	else:
		for i in 2:
			var m: Mouse = game.spawn_mouse(Vector2(global_position.x + (i * 2 - 1) * 50.0, global_position.y + half_h - 47.0), i * 2 - 1)
			m.skin = "mouse"
			m.velocity.y = -300.0

# Превращение: Король хохочет, его накрывает тёмный вихрь, из вихря встаёт Семиглавый.
func _draw_reveal() -> void:
	var r := reveal_t
	var foot := Vector2(0, half_h)
	var body := Color(0.5, 0.5, 0.56)
	if r < REVEAL_BURST:
		var k := r / REVEAL_BURST
		var jit := Vector2(sin(r * 50.0) * 2.0 * k, 0)
		# вихрь сгущается вокруг Короля
		for i in 14:
			var a := r * (3.0 + k * 9.0) + TAU / 14.0 * i
			var rad := 70.0 - 40.0 * k + sin(i * 1.7) * 8.0
			var pt := Vector2(cos(a) * rad, sin(a) * rad * 0.55 + 6.0)
			draw_rect(Rect2(pt.snapped(Vector2(2, 2)), Vector2(4, 4)), Color(0.3, 0.16, 0.4, 0.35 + 0.6 * k))
		Art.king(self, foot - Vector2(0, 37) + jit, 1.0, facing, body.lerp(Color(0.2, 0.1, 0.25), k * k), 0)
		if k > 0.75:
			var g := (k - 0.75) / 0.25
			for i in 16:
				var a := TAU / 16.0 * i
				var ln := 20.0 + 70.0 * g
				for j in int(ln / 6.0):
					var pt := (Vector2(cos(a), sin(a)) * (12.0 + j * 6.0)).snapped(Vector2(2, 2))
					draw_rect(Rect2(pt - Vector2(2, 2), Vector2(4, 4)), Color(0.9, 0.8, 1.0, g * (1.0 - j * 6.0 / ln)))
		return
	var e := r - REVEAL_BURST
	# вспышка и кольцо ударной волны
	if e < 0.5:
		var q := e / 0.5
		var rad := 40.0 + 170.0 * q
		var n := 48
		for i in n:
			var a := TAU / n * i
			var pt := Vector2(cos(a) * rad, sin(a) * rad * 0.6).snapped(Vector2(4, 4))
			draw_rect(Rect2(pt - Vector2(3, 3), Vector2(6, 6)), Color(0.85, 0.75, 1.0, 1.0 - q))
	var s := 1.0 + 0.25 * maxf(0.0, 1.0 - e / 0.35)
	var tx := Art.frame("king7", int(e * 8.0) % 4 if e > 0.6 else 1)
	if tx:
		var mod := Color.WHITE if flash <= 0.0 or int(flash * 20.0) % 2 == 0 else Color(1.0, 0.7, 1.0)
		Art.sprite2x(self, tx, foot, s, facing < 0, mod)
