class_name Trigger
extends Area2D

enum Kind { SIGN, CHECKPOINT, FLAKE, MARIE }

var kind: Kind = Kind.SIGN
var key := ""
var game: Node
var t := 0.0
var active := false
var cooldown := 0.0
var unlocked := false
var act_t := -1.0
var joy_t := -1.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(40, 64) if kind != Kind.FLAKE else Vector2(28, 28)
	if kind == Kind.SIGN:
		r.size = Vector2(80, 200)
		cs.position = Vector2(0, -60)
	cs.shape = r
	add_child(cs)
	body_entered.connect(_on_enter)
	t = randf() * 5.0

func _on_enter(b: Node) -> void:
	if not b is Player:
		return
	match kind:
		Kind.SIGN:
			game.show_hint(key)
		Kind.CHECKPOINT:
			if not active:
				active = true
				act_t = 0.0
				game.set_checkpoint(global_position + Vector2(0, -10))
				b.coat = b.COAT_MAX
				b.snow = b.max_snow
				b.hp_changed.emit()
				Sfx.play("win", 1.6)
				game.puff(global_position + Vector2(0, -10), 26, 1.0, Color(0.85, 0.95, 1.0))
				game.popup(global_position + Vector2(0, -70), G.t("cp_saved"))
				var l := Art.make_light(Color(1.0, 0.75, 0.4), 260.0, 0.9)
				l.position = Vector2(0, -10)
				add_child(l)
		Kind.FLAKE:
			if cooldown <= 0.0:
				b.snow = b.max_snow
				b.grow_coat(50.0)
				cooldown = 10.0
				Sfx.play("pickup", 1.2)
				game.puff(global_position, 10, 0.7)
		Kind.MARIE:
			if unlocked:
				game.win()

func _process(delta: float) -> void:
	t += delta
	if act_t >= 0.0:
		act_t += delta
	if joy_t >= 0.0:
		joy_t += delta
	cooldown = maxf(0.0, cooldown - delta)
	queue_redraw()

func _draw() -> void:
	match kind:
		Kind.SIGN:
			pass
		Kind.CHECKPOINT:
			var st := Art.tex("snowman_on" if active else "snowman")
			if st:
				var hop := 0.0
				if act_t >= 0.0 and act_t < 1.2:
					hop = -absf(sin(act_t * 7.85)) * 14.0
				hop = roundf(hop / 2.0) * 2.0
				if active:
					_snowman_arms(hop)
				Art.sprite2x(self, st, Vector2(0, 16 + hop), 1.0)
				if active:
					_snowman_lights(hop)
		Kind.FLAKE:
			if cooldown <= 0.0:
				var y := roundf(sin(t * 3.0) * 2.0) * 2.0
				Art.pixel_flake(self, Vector2(0, y), Color(1, 1, 1), int(t * 2.0) % 2 == 0)
		Kind.MARIE:
			if game and game.chapter == 3 and not unlocked and Art.frames("cage") > 0:
				Art.sprite2x(self, Art.frame("cage", int(t * 3.0) % 3), Vector2(0, 22), 1.0)
				return
			if Art.frames("marie") > 0:
				var jy := 0.0
				if joy_t >= 0.0:
					jy = -roundf(absf(sin(joy_t * 8.0)) * 9.0) * 2.0
					if int(joy_t * 2.0) % 2 == 0:
						for i in 3:
							var hp := Vector2(-18 + i * 18, -58 - fmod(joy_t * 40.0 + i * 12.0, 40.0))
							_heart((hp / 2.0).floor() * 2.0)
				if joy_t >= 0.0 and Art.frames("marie_joy") > 0:
					Art.sprite2x(self, Art.frame("marie_joy", int(joy_t * 7.0) % 4), Vector2(0, 22), 1.0)
				else:
					Art.marie(self, Vector2(0, jy), 1.0, int(t * 3.0) % 3 if not unlocked else 7)
				if unlocked:
					draw_circle(Vector2(0, -6), 34.0 + sin(t * 4.0) * 3.0, Color(1.0, 0.9, 0.5, 0.15))
				return
			Art.marie(self, Vector2.ZERO, 1.0, 0)
			if not unlocked:
				for x in range(-24, 25, 8):
					draw_line(Vector2(x, -40), Vector2(x, 24), Color(0.6, 0.6, 0.65), 2.0)
				draw_rect(Rect2(-26, -44, 52, 6), Color(0.45, 0.45, 0.5))
				draw_rect(Rect2(-26, 22, 52, 4), Color(0.45, 0.45, 0.5))
			else:
				draw_circle(Vector2(0, -6), 34.0 + sin(t * 4.0) * 3.0, Color(1.0, 0.9, 0.5, 0.15))

func _snowman_arms(hop: float) -> void:
	var wave := roundf(sin(t * 6.0) * 2.0) * 2.0
	var c := Color(0.42, 0.26, 0.16)
	for i in 6:
		draw_rect(Rect2(10 + i * 2, -6 + hop - i * 2 - (wave if i > 3 else 0.0), 2, 2), c)
		draw_rect(Rect2(-12 - i * 2, -6 + hop - i * 2, 2, 2), c)
	draw_rect(Rect2(20, -18 + hop - wave, 2, 2), c)
	draw_rect(Rect2(-22, -18 + hop, 2, 2), c)

func _snowman_lights(hop: float) -> void:
	var cols := [Color(1, 0.3, 0.25), Color(1, 0.85, 0.3), Color(0.4, 1, 0.5), Color(0.4, 0.7, 1)]
	for i in 7:
		var x := -12 + i * 4
		var y := 4 + hop + absf(i - 3) * -1.0 * 2.0 + 6.0
		var on := (int(t * 4.0) + i) % 2 == 0
		var col: Color = cols[i % 4]
		if not on:
			col = col.darkened(0.6)
		draw_rect(Rect2(x, roundf(y / 2.0) * 2.0 - 6.0, 2, 2), col)
	if act_t >= 0.0 and act_t < 1.0:
		for i in 10:
			var a := i * TAU / 10.0
			var r := act_t * 90.0
			var p := (Vector2(cos(a), sin(a)) * r + Vector2(0, -8)) / 2.0
			draw_rect(Rect2(p.floor() * 2.0, Vector2(4, 4)), Color(1, 0.95, 0.6, 1.0 - act_t))

func _heart(p: Vector2) -> void:
	var c := Color(1.0, 0.35, 0.45)
	draw_rect(Rect2(p + Vector2(-4, 0), Vector2(4, 4)), c)
	draw_rect(Rect2(p + Vector2(2, 0), Vector2(4, 4)), c)
	draw_rect(Rect2(p + Vector2(-4, 2), Vector2(10, 4)), c)
	draw_rect(Rect2(p + Vector2(-2, 6), Vector2(6, 2)), c)
	draw_rect(Rect2(p + Vector2(0, 8), Vector2(2, 2)), c)
