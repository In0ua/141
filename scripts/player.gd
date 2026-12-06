class_name Player
extends CharacterBody2D

signal died
signal hp_changed

const SPEED := 250.0
const ACCEL := 2000.0
const FRICTION := 2200.0
const ICE_ACCEL := 420.0
const ICE_FRICTION := 90.0
const GRAVITY := 1400.0
const JUMP_VELOCITY := -500.0
const CHARGE_TIME := 1.0
const SMALL_COST := 8.0
const BIG_EXTRA_COST := 37.0
const BIG_THRESHOLD := 0.4
const SNOW_REGEN := 45.0
const HEAT_DRAIN := 14.0
const BLIZZARD_REGEN := 14.0

var game: Node
const COAT_MAX := 3
const COAT_CHARGE := [0.6, 0.8, 1.0, 1.0]
const OVERFLOW_TO_COAT := 0.3
const COAT_MELT := 12.0
var coat := 1
var coat_fill := 0.0
var snow := 60.0
var max_snow := 100.0
var facing := 1
var charging := false
var charge := 0.0
var spent := 0.0
var invuln := 0.0
var coyote := 0.0
var jump_buffer := 0.0
var walk_t := 0.0
var ground_type := ""
var in_heat := false
var frozen_controls := false
var auto_dir := 0.0
var celebrate := false
var cel_t := 0.0
var hurtbox: Area2D
var light: PointLight2D
var dig_fx := 0.0
var throw_anim := 0.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 6.0
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(20, 50)
	cs.shape = rect
	cs.position = Vector2(0, -3)
	add_child(cs)
	hurtbox = Area2D.new()
	hurtbox.collision_layer = 0
	hurtbox.collision_mask = 4
	hurtbox.monitorable = false
	var hs := CollisionShape2D.new()
	var hr := RectangleShape2D.new()
	hr.size = Vector2(18, 46)
	hs.shape = hr
	hs.position = Vector2(0, -3)
	hurtbox.add_child(hs)
	add_child(hurtbox)
	light = Art.make_light(Color(0.8, 0.88, 1.0), 300.0, 1.0)
	light.position = Vector2(0, -10)
	add_child(light)

func _physics_process(delta: float) -> void:
	var dir := auto_dir if frozen_controls else Input.get_axis("left", "right")
	var on_ice := ground_type == "I" and is_on_floor()

	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, 900.0)
		coyote -= delta
	else:
		coyote = 0.1
	jump_buffer -= delta
	if celebrate:
		cel_t += delta
		if is_on_floor() and cel_t > 0.35:
			cel_t = 0.0
			velocity.y = -330.0
	if not frozen_controls and Input.is_action_just_pressed("jump"):
		jump_buffer = 0.12
	if jump_buffer > 0.0 and coyote > 0.0:
		velocity.y = JUMP_VELOCITY
		jump_buffer = 0.0
		coyote = 0.0
		Sfx.play("jump", randf_range(0.95, 1.05), -6.0)
	if not frozen_controls and Input.is_action_just_released("jump") and velocity.y < -200.0:
		velocity.y *= 0.55

	var max_speed := SPEED * (0.6 if charging and charge > BIG_THRESHOLD else 1.0)
	var wind: float = game.wind
	if dir != 0.0:
		facing = 1 if dir > 0.0 else -1
		var acc := ICE_ACCEL if on_ice else ACCEL
		velocity.x = move_toward(velocity.x, dir * max_speed + wind * 0.25, acc * delta)
	else:
		var fr := ICE_FRICTION if on_ice else (FRICTION if is_on_floor() else 600.0)
		velocity.x = move_toward(velocity.x, wind * (0.3 if is_on_floor() else 0.0), fr * delta)
	if not is_on_floor():
		velocity.x += wind * delta

	move_and_slide()
	_detect_ground()

	var mult := 1.5 if coat == COAT_MAX else 1.0
	if ground_type == "S" and is_on_floor() and not charging:
		add_snow(SNOW_REGEN * mult * delta)
	if game.blizzard and not charging:
		add_snow(BLIZZARD_REGEN * mult * delta)
	if in_heat:
		snow = maxf(0.0, snow - HEAT_DRAIN * delta)
		melt_coat(COAT_MELT * delta)
	in_heat = false

	_handle_throw(delta)
	_check_enemies()

	invuln = maxf(0.0, invuln - delta)
	throw_anim = maxf(0.0, throw_anim - delta)
	if absf(velocity.x) > 10.0 and is_on_floor():
		walk_t += delta
	queue_redraw()

func _detect_ground() -> void:
	ground_type = ""
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		if c.get_normal().y < -0.7:
			var col := c.get_collider()
			if col and col.has_meta("ground"):
				ground_type = col.get_meta("ground")
			elif col:
				ground_type = "#"

func _cost(c: float) -> float:
	return SMALL_COST + BIG_EXTRA_COST * clampf((c - BIG_THRESHOLD) / (1.0 - BIG_THRESHOLD), 0.0, 1.0)

func _handle_throw(delta: float) -> void:
	if frozen_controls:
		charging = false
		return
	dig_fx = maxf(0.0, dig_fx - delta)
	if not charging and Input.is_action_pressed("throw"):
		var d = _drift_in_front()
		if d:
			add_snow(d.dig(delta))
			dig_fx = 0.1
			if Engine.get_physics_frames() % 8 == 0:
				Sfx.play("throw", randf_range(0.5, 0.7), -8.0)
			return
	if Input.is_action_just_pressed("throw") and not charging:
		if snow >= SMALL_COST:
			charging = true
			charge = 0.0
			spent = SMALL_COST
			snow -= SMALL_COST
		else:
			Sfx.play("hit", 1.8, -10.0)
			game.flash_snow_meter()
	if charging and Input.is_action_pressed("throw"):
		var nc := minf(COAT_CHARGE[coat], charge + delta / CHARGE_TIME)
		var need := _cost(nc) - spent
		if need <= snow:
			snow -= need
			spent += need
			charge = nc
	elif charging:
		charging = false
		throw_anim = 0.25
		var hand := global_position + Vector2(facing * 16, 4)
		if charge < BIG_THRESHOLD:
			game.spawn_small_ball(hand, facing, velocity.x)
			Sfx.play("throw", randf_range(0.9, 1.15))
		else:
			game.spawn_big_ball(global_position + Vector2(facing * 26, 0), facing, charge)
			Sfx.play("big_throw")

func _drift_in_front() -> Node:
	for d in get_tree().get_nodes_in_group("diggable"):
		var dx: float = (d.global_position.x - global_position.x) * facing
		if dx > 0.0 and dx < 36.0 and global_position.y + 22.0 > d.dig_top() + 2.0:
			return d
	return null

func _check_enemies() -> void:
	for b in hurtbox.get_overlapping_bodies():
		if b.has_method("touch_player"):
			b.touch_player(self)

func add_snow(amount: float) -> void:
	var room := max_snow - snow
	snow = minf(max_snow, snow + amount)
	if amount > room:
		grow_coat((amount - room) * OVERFLOW_TO_COAT)

func grow_coat(points: float) -> void:
	if coat >= COAT_MAX:
		coat_fill = 0.0
		return
	coat_fill += points
	if coat_fill >= 100.0:
		coat_fill = 0.0
		coat += 1
		Sfx.play("pickup", 0.7)
		game.puff(global_position + Vector2(0, -10), 18, 0.8)
		game.popup(global_position + Vector2(0, -60), G.t("coat_up"))
		hp_changed.emit()

func melt_coat(points: float) -> void:
	coat_fill -= points
	if coat_fill < 0.0:
		if coat > 0:
			coat -= 1
			coat_fill = 80.0
			game.popup(global_position + Vector2(0, -60), G.t("coat_melt"))
			hp_changed.emit()
		else:
			coat_fill = 0.0

func hurt(from_x: float) -> void:
	if invuln > 0.0 or frozen_controls:
		return
	invuln = 1.3
	velocity = Vector2(signf(global_position.x - from_x) * 320.0, -320.0)
	Sfx.play("hurt")
	game.shake(8.0)
	if coat > 0:
		coat -= 1
		coat_fill = 0.0
		game.puff(global_position + Vector2(0, -10), 24, 1.2)
		hp_changed.emit()
	else:
		died.emit()

func bounce() -> void:
	velocity.y = -420.0

func _draw() -> void:
	if invuln > 0.0 and int(invuln * 12.0) % 2 == 0:
		return
	var pose := 0
	if charging or dig_fx > 0.0:
		pose = 9 if charge < BIG_THRESHOLD else 10
	elif throw_anim > 0.0:
		pose = 11
	elif not is_on_floor():
		pose = 6 if velocity.y < -120.0 else (7 if velocity.y < 120.0 else 8)
	elif absf(velocity.x) > 20.0:
		pose = int(walk_t * 11.0) % 6
	_draw_coat_back(pose)
	Art.nutcracker(self, Vector2(0, 0), 1.0, facing, walk_t, charging or dig_fx > 0.0, pose)
	_draw_coat_front(pose)
	if charging:
		var r := 4.0 + 16.0 * charge
		var p := Vector2(facing * (16 + r), -14 - r * 0.5)
		var bt := Art.tex("ball_big")
		if bt:
			draw_texture_rect(bt, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false)
		else:
			draw_circle(p, r, Art.SNOW)
			draw_arc(p, r, 0, TAU, 24, Color(0.6, 0.75, 0.95), 1.5)
		if charge >= BIG_THRESHOLD:
			draw_arc(p, r + 4, -PI / 2, -PI / 2 + TAU * charge, 24, Art.GOLD, 2.0)


func _draw_coat_back(pose: int) -> void:
	if coat < 2:
		return
	var t := Art.frame("nut", pose)
	if t == null:
		return
	var sil := Art.silhouette(t)
	var col := Color(0.62, 0.8, 1.0, 0.85) if coat == 2 else Color(0.95, 0.98, 1.0)
	for o in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2)]:
		Art.sprite2x(self, sil, Vector2(0, 22) + o, 1.0, facing < 0, col)

func _draw_coat_front(pose: int) -> void:
	if coat < 1:
		return
	var t := Art.frame("nut", pose)
	if t == null:
		return
	var top := 22.0 - t.get_height() * 2.0
	draw_rect(Rect2(-8, top - 2, 16, 4), Color(0.95, 0.98, 1.0))
	draw_rect(Rect2(-6, top - 4, 10, 2), Color(0.95, 0.98, 1.0))
	draw_rect(Rect2(-8, top + 2, 16, 2), Color(0.7, 0.82, 0.98))
	if coat == COAT_MAX:
		var ms := Time.get_ticks_msec()
		for k in 3:
			var ph := int(ms / 120.0 + k * 5) % 14
			if ph < 4:
				var p := Vector2(((k * 37 + int(ms / 1680.0) * 13) % 13 - 6) * 4, -((k * 23 + int(ms / 1680.0) * 7) % 20) * 3)
				draw_rect(Rect2(p, Vector2(2, 2)), Color(1, 1, 1))
