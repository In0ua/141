extends Node2D

const TILE := 32
const LEVELS := [preload("res://scripts/level_data.gd"), preload("res://scripts/level_data2.gd"), preload("res://scripts/level_data3.gd")]
const THEMES := [
	{"modulate": Color(0.66, 0.62, 0.7), "top": "tile_chest_top", "inner": "tile_chest", "bg": "bg_room", "house": false, "toy": true},
	{"modulate": Color(0.6, 0.64, 0.82), "top": "tile_roof_top", "inner": "tile_brick", "bg": "bg_town", "house": false},
	{"modulate": Color(0.64, 0.58, 0.64), "top": "tile_castle_top", "inner": "tile_castle", "bg": "bg_castle", "house": false},
]
var chapter := 1
var theme: Dictionary
const MAX_BLOCKS := 6

var map: Array = []
var map_w := 0
var map_h := 0
var player: Player
var camera: Camera2D
var respawn_point := Vector2.ZERO
var blocks: Array = []
var boss: MouseKing
var marie: Trigger
var time_spent := 0.0
var shake_amount := 0.0
var game_over := false

const NUTS_PER_LIFE := 100
var CROWNS_TOTAL := 0
var has_krakatuk := false
var lives := 3
var nuts := 0
var nuts_total := 0
var crowns := 0
var krakatuk := false
var exit_x := 0.0
var wall_broken := false

var hud_layer: CanvasLayer
var hud: Control
var hint_panel: PanelContainer
var hint_label: Label
var hint_key := ""
var hint_timer := 0.0
var time_label: Label
var boss_label: Label
var overlay: Control
var overlay_title: Label
var overlay_sub: Label
var overlay_box: VBoxContainer
var snow_flash := 0.0

var wind := 0.0
var blizzard := false
var wind_dir := 1
var wind_phase := 0
var wind_timer := 9.0
var snowfx: CPUParticles2D
var storm_label: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_load_map()
	_build_world()
	_build_hud()
	_build_touch()
	G.language_changed.connect(_refresh_texts)
	if chapter > 1:
		show_hint("title_ch%d" % chapter)
		hint_timer = 3.5
	if chapter <= 2:
		var cs := preload("res://scripts/chapter_start.gd").new()
		add_child(cs)
		cs.setup(self, chapter, respawn_point)
	Sfx.play_track(["carol", "jingle", "march"][chapter - 1])


func _load_map() -> void:
	chapter = clampi(G.chapter, 1, LEVELS.size())
	theme = THEMES[chapter - 1]
	var rows: Array = LEVELS[chapter - 1].MAP
	for row in rows:
		map_w = maxi(map_w, row.length())
	for row in rows:
		map.append(row.rpad(map_w))
	map_h = map.size()

func tile_at(x: int, y: int) -> String:
	if y < 0 or y >= map_h or x < 0 or x >= map_w:
		return " "
	return map[y][x]

func is_solid(ch: String) -> bool:
	return ch in ["#", "S", "I"]

func world_bottom() -> float:
	return map_h * TILE + 200.0

func _build_world() -> void:
	var cm := CanvasModulate.new()
	cm.color = theme.modulate
	add_child(cm)
	var para := ParallaxBackground.new()
	para.layer = -50
	add_child(para)
	var pl := ParallaxLayer.new()
	pl.motion_scale = Vector2(0.35, 0.6)
	para.add_child(pl)
	var far := FarArt.new()
	far.width = map_w * TILE
	far.bg = Art.tex(theme.bg) if theme.bg != "" else null
	if theme.get("toy", false):
		far.modulate = Color(0.78, 0.78, 0.86)
	pl.add_child(far)
	exit_x = (map_w - 1) * TILE
	var bg := WorldArt.new()
	bg.game = self
	add_child(bg)
	_build_decor()
	for y in map_h:
		var x := 0
		while x < map_w:
			var ch := tile_at(x, y)
			if is_solid(ch):
				var x2 := x
				while x2 + 1 < map_w and tile_at(x2 + 1, y) == ch:
					x2 += 1
				var body := StaticBody2D.new()
				body.collision_layer = 1
				body.collision_mask = 0
				body.set_meta("ground", ch)
				var cs := CollisionShape2D.new()
				var r := RectangleShape2D.new()
				r.size = Vector2((x2 - x + 1) * TILE, TILE)
				cs.shape = r
				body.position = Vector2((x + x2 + 1) * TILE * 0.5, (y + 0.5) * TILE)
				body.add_child(cs)
				add_child(body)
				x = x2 + 1
			else:
				x += 1
	for x in map_w:
		var y := 0
		while y < map_h:
			if tile_at(x, y) == "D":
				var y2 := y
				while tile_at(x, y2 + 1) == "D":
					y2 += 1
				var d := Drift.new()
				d.game = self
				d.setup(y2 - y + 1)
				d.position = Vector2((x + 0.5) * TILE, (y2 + 1) * TILE)
				add_child(d)
				y = y2 + 1
			else:
				y += 1
	for y in map_h:
		var x := 0
		while x < map_w:
			if tile_at(x, y) == "W" and tile_at(x, y - 1) != "W":
				var x2 := x
				while tile_at(x2 + 1, y) == "W" and tile_at(x2 + 1, y - 1) != "W":
					x2 += 1
				var d := 1
				while tile_at(x, y + d) == "W":
					d += 1
				var w := Water.new()
				w.game = self
				w.tar = chapter == 3
				w.setup(x2 - x + 1, d)
				w.position = Vector2(x * TILE, y * TILE)
				add_child(w)
				x = x2 + 1
			else:
				x += 1
	for y in map_h:
		for x in map_w:
			var ch := tile_at(x, y)
			var pos := Vector2((x + 0.5) * TILE, (y + 1) * TILE)
			match ch:
				"P":
					respawn_point = pos + Vector2(0, -24)
				"M":
					spawn_mouse(pos + Vector2(0, -12), -1)
				"T":
					var tm := spawn_mouse(pos + Vector2(0, -12), -1)
					tm.skin = "tmouse"
					tm.torch = true
				"B":
					spawn_bat(pos + Vector2(0, -40))
				"C":
					var c := Candle.new()
					c.skin = ["candle_big", "lamp", "brazier"][chapter - 1]
					c.position = pos + Vector2(0, -16)
					add_child(c)
				"F":
					var f := Fireplace.new()
					f.skin = ["hearth", "chimney", "cauldron"][chapter - 1]
					f.game = self
					f.position = Vector2((x + 1) * TILE, (y + 1.5) * TILE)
					add_child(f)
				"K":
					boss = MouseKing.new()
					boss.kind = chapter
					boss.game = self
					boss.position = pos + Vector2(0, -36)
					boss.arena_x = (x - 12) * TILE
					boss.defeated.connect(_on_boss_defeated)
					boss.hp_changed.connect(_update_boss_label)
					add_child(boss)
				"R":
					marie = _make_trigger(Trigger.Kind.MARIE, pos + Vector2(0, -22), "")
				"X":
					_make_trigger(Trigger.Kind.CHECKPOINT, pos + Vector2(0, -16), "")
				"o":
					spawn_pickup("nut", pos + Vector2(0, -16))
				"G":
					spawn_pickup("krakatuk", pos + Vector2(0, -16))
					has_krakatuk = true
				"Q":
					spawn_pickup("crown", pos + Vector2(0, -16))
					CROWNS_TOTAL += 1
				"*":
					_make_trigger(Trigger.Kind.FLAKE, pos + Vector2(0, -16), "")
				_:
					if (ch >= "1" and ch <= "9") or (ch >= "a" and ch <= "e"):
						_make_trigger(Trigger.Kind.SIGN, pos + Vector2(0, -16), ("hint" if chapter == 1 else "h%d_" % chapter) + ch)
	if boss:
		CROWNS_TOTAL += 1
	player = Player.new()
	player.game = self
	player.position = respawn_point
	player.died.connect(_on_player_died)
	player.hp_changed.connect(func(): hud.queue_redraw())
	add_child(player)
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = -TILE * 2
	camera.limit_right = map_w * TILE
	camera.limit_bottom = map_h * TILE
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	camera.drag_horizontal_enabled = true
	camera.drag_left_margin = 0.1
	camera.drag_right_margin = 0.1
	camera.offset = Vector2(0, -40)
	camera.zoom = Vector2(1.5, 1.5)
	player.add_child(camera)
	snowfx = CPUParticles2D.new()
	snowfx.amount = 260
	snowfx.lifetime = 6.0
	snowfx.preprocess = 6.0
	snowfx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	snowfx.emission_rect_extents = Vector2(900, 10)
	snowfx.position = Vector2(0, -420)
	snowfx.direction = Vector2(0.2, 1)
	snowfx.spread = 15.0
	snowfx.gravity = Vector2(0, 20)
	snowfx.initial_velocity_min = 40.0
	snowfx.initial_velocity_max = 80.0
	snowfx.scale_amount_min = 1.5
	snowfx.scale_amount_max = 3.5
	snowfx.color = Color(0.85, 0.9, 1.0, 0.7)
	snowfx.local_coords = false
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	snowfx.material = unshaded
	snowfx.emission_rect_extents = Vector2(1300, 10)
	camera.add_child(snowfx)

func _build_decor() -> void:
	var decor := Decor.new()
	decor.z_index = -5
	add_child(decor)
	if chapter == 2:
		_decor_roofs(decor)
		return
	if chapter == 3:
		_decor_castle(decor)
		return
	_decor_toys(decor)

func _decor_toys(decor: Decor) -> void:
	var names := ["toy_horse", "toy_books", "toy_drum", "toy_cup", "toy_blocks", "toy_ornament", "toy_train", "toy_spool", "toy_gift", "toy_openbook", "toy_soldier"]
	var n := 0
	var last := -10
	for x in range(5, map_w - 4):
		var y := _surface_y(x)
		if y < 0 or not is_solid(tile_at(x, y + 1)) or x - last < 7:
			continue
		if (x * 7) % 11 != 3 or not _clear_above(x, y, 4) or not _clear_above(x + 1, y, 4) or not _clear_above(x - 1, y, 4):
			continue
		var busy := false
		for dx in range(-3, 4):
			var ch := tile_at(x + dx, y - 1)
			if ch != " " and ch != "o" and ch != "M":
				busy = true
		if busy:
			continue
		var foot := Vector2((x + 0.5) * TILE, y * TILE)
		var nm: String = names[n % names.size()]
		decor.items.append([nm, foot, 1.0])
		if nm == "toy_ornament" or nm == "toy_gift":
			_warm_light(foot + Vector2(0, -30), 140.0, 0.5)
		n += 1
		last = x

func _warm_light(pos: Vector2, radius: float, energy: float) -> void:
	var l := Art.make_light(Color(1.0, 0.72, 0.4), radius, energy)
	l.position = pos
	add_child(l)

func _xmas_tree(decor: Decor, foot: Vector2) -> void:
	decor.items.append(["tree", foot, 1.0])
	_warm_light(foot + Vector2(0, -70), 240.0, 0.9)

func _garlands(points: Array, max_gap: float, fir := false) -> void:
	var g := Garlands.new()
	g.fir = fir
	g.z_index = -4
	for i in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		if b.x - a.x < max_gap and absf(b.y - a.y) < 140.0:
			g.spans.append([a, b])
	add_child(g)

func _decor_roofs(decor: Decor) -> void:
	var lamps: Array = []
	for x in range(3, map_w - 3):
		var y := _surface_y(x)
		if y < 0:
			continue
		var foot := Vector2((x + 0.5) * TILE, y * TILE)
		var thick := is_solid(tile_at(x, y + 1)) and is_solid(tile_at(x, y + 2)) and is_solid(tile_at(x, y + 3))
		if x % 7 == 3 and thick and is_solid(tile_at(x - 1, y + 2)) and is_solid(tile_at(x + 1, y + 2)):
			decor.items.append(["window2", foot + Vector2(0, 104), 1.0])
			_warm_light(foot + Vector2(0, 70), 150.0, 0.7)
			decor.items.append(["wreath", foot + Vector2(0, 52), 1.0])
		if x % 13 == 6 and _clear_above(x, y, 3):
			decor.items.append(["lamp_on", foot, 1.0])
			_warm_light(foot + Vector2(0, -66), 260.0, 0.9)
			lamps.append(foot + Vector2(0, -70))
		elif x % 29 == 20 and _clear_above(x, y, 5) and _clear_above(x - 1, y, 5) and _clear_above(x + 1, y, 5) and is_solid(tile_at(x - 1, y + 1)) and is_solid(tile_at(x + 1, y + 1)):
			_xmas_tree(decor, foot)
		elif x % 17 == 11 and _clear_above(x, y, 2):
			decor.items.append(["gifts_a" if x % 2 == 0 else "gifts_b", foot, 1.0])
	_garlands(lamps, 520.0)

func _decor_castle(decor: Decor) -> void:
	var hooks: Array = []
	for x in range(3, map_w - 3):
		var y := _surface_y(x)
		if y < 0 or not is_solid(tile_at(x, y + 1)):
			continue
		var foot := Vector2((x + 0.5) * TILE, y * TILE)
		if x % 11 == 4 and _clear_above(x, y, 6):
			decor.items.append(["banner", foot + Vector2(0, -96), 1.0])
			decor.items.append(["bow_big", foot + Vector2(0, -146), 1.0])
		elif x % 11 == 1 and _clear_above(x, y, 6):
			decor.items.append(["wreath", foot + Vector2(0, -120), 1.0])
		elif x % 29 == 20 and x < map_w - 16 and _clear_above(x, y, 6) and _clear_above(x + 1, y, 6) and _clear_above(x - 1, y, 6):
			_xmas_tree(decor, foot)
			decor.items.append(["gifts_b", foot + Vector2(44, 0), 1.0])
		elif x % 11 == 9 and _clear_above(x, y, 6):
			decor.items.append(["lantern", foot + Vector2(0, -130), 1.0])
			_warm_light(foot + Vector2(0, -150), 260.0, 1.0)
			hooks.append(foot + Vector2(0, -170))
		elif x % 19 == 7 and _clear_above(x, y, 2):
			decor.items.append(["gifts_a" if x % 2 == 0 else "gifts_b", foot, 1.0])
		elif x % 23 == 15 and x < map_w - 30 and _clear_above(x, y, 3):
			var cg := SnowCage.new()
			cg.game = self
			cg.position = foot
			add_child(cg)
	_garlands(hooks, 420.0, true)
	var ty := _surface_y(map_w - 4)
	if ty > 0:
		decor.items.append(["throne", Vector2((map_w - 4) * TILE, ty * TILE), 1.0])
		_xmas_tree(decor, Vector2((map_w - 9) * TILE, ty * TILE))
		decor.items.append(["gifts_a", Vector2((map_w - 11) * TILE, ty * TILE), 1.0])
		decor.items.append(["gifts_b", Vector2((map_w - 7) * TILE, ty * TILE), 1.0])
	var sy := _surface_y(2)
	if sy > 0:
		decor.items.append(["gate_open", Vector2(2.5 * TILE, sy * TILE), 1.0])

func _surface_y(x: int) -> int:
	for y in range(1, map_h):
		if is_solid(tile_at(x, y)) and not is_solid(tile_at(x, y - 1)):
			return y
	return -1

func _clear_above(x: int, y: int, n: int) -> bool:
	for k in range(1, n + 1):
		var ch := tile_at(x, y - k)
		if is_solid(ch) or ch == "D" or ch == "F":
			return false
	return true

func _make_trigger(kind: Trigger.Kind, pos: Vector2, key: String) -> Trigger:
	var tr := Trigger.new()
	tr.kind = kind
	tr.key = key
	tr.game = self
	tr.position = pos
	add_child(tr)
	return tr

func spawn_mouse(pos: Vector2, dir: int) -> Mouse:
	var m := Mouse.new()
	m.game = self
	m.dir = dir
	m.position = pos
	if chapter == 3:
		m.skin = "guard"
	add_child(m)
	return m

func spawn_bat(pos: Vector2) -> void:
	var b := Bat.new()
	b.game = self
	b.position = pos
	add_child(b)

func spawn_small_ball(pos: Vector2, facing: int, carry_vx: float) -> void:
	var b := SnowBall.new()
	b.game = self
	b.position = pos
	b.velocity = Vector2(facing * 560.0 + carry_vx * 0.3, -40.0)
	add_child(b)

func spawn_big_ball(pos: Vector2, facing: int, size: float) -> void:
	var b := BigBall.new()
	b.game = self
	b.setup(size, facing)
	b.position = pos
	add_child(b)

func spawn_block(pos: Vector2) -> void:
	var half := SnowBlock.SIZE * 0.5
	var prect := Rect2(player.global_position + Vector2(-12, -30), Vector2(24, 54))
	var q := PhysicsShapeQueryParameters2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(SnowBlock.SIZE - 8, SnowBlock.SIZE - 8)
	q.shape = shape
	q.transform = Transform2D(0, pos)
	q.collision_mask = 1
	if prect.intersects(Rect2(pos - Vector2(half, half), Vector2(half, half) * 2)) or not get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty():
		puff(pos, 18, 1.0)
		return
	var blk := SnowBlock.new()
	blk.game = self
	blk.position = pos
	add_child(blk)
	blocks = blocks.filter(func(b): return is_instance_valid(b))
	blocks.append(blk)
	while blocks.size() > MAX_BLOCKS:
		var old = blocks.pop_front()
		if is_instance_valid(old):
			puff(old.global_position, 10, 0.8)
			old.queue_free()

func puff(pos: Vector2, amount: int, scale_f: float, col := Color(1, 1, 1)) -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.emitting = true
	p.amount = amount
	p.lifetime = 0.6
	p.explosiveness = 0.9
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.gravity = Vector2(0, 400)
	p.initial_velocity_min = 60.0 * scale_f
	p.initial_velocity_max = 160.0 * scale_f
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0 * scale_f
	p.color = col
	p.position = pos
	add_child(p)
	get_tree().create_timer(1.2).timeout.connect(p.queue_free)

func hitstop(sec: float, scale_t := 0.05) -> void:
	Engine.time_scale = scale_t
	await get_tree().create_timer(sec, true, false, true).timeout
	Engine.time_scale = 1.0

func final_blow(at: Vector2) -> void:
	puff(at, 50, 1.8, Color(1.0, 0.95, 0.8))
	shake(18.0)
	var z := camera.zoom
	camera.zoom = z * 1.3
	hitstop(1.2, 0.25)
	await get_tree().create_timer(1.1, true, false, true).timeout
	camera.zoom = z

func shake(amount: float) -> void:
	shake_amount = maxf(shake_amount, amount)


func _physics_process(delta: float) -> void:
	if game_over:
		return
	time_spent += delta
	_update_wind(delta)
	var heats := get_tree().get_nodes_in_group("heat")
	var melts := get_tree().get_nodes_in_group("melts")
	for h in heats:
		if not h.is_hot():
			continue
		for m in melts:
			if is_instance_valid(m) and m.global_position.distance_to(h.global_position) < h.radius:
				m.heat(delta)
		if player.global_position.distance_to(h.global_position) < h.radius:
			player.in_heat = true
	if player.global_position.y > map_h * TILE + 64:
		_on_player_died()

func _process(delta: float) -> void:
	if shake_amount > 0.1:
		camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_amount + Vector2(0, -40)
		shake_amount = move_toward(shake_amount, 0.0, 40.0 * delta)
	else:
		camera.offset = Vector2(0, -40)
	if hint_timer > 0.0:
		hint_timer -= delta
		if hint_timer <= 0.0:
			hint_panel.visible = false
	snow_flash = maxf(0.0, snow_flash - delta)
	time_label.text = "%s: %d:%02d" % [G.t("time"), int(time_spent) / 60, int(time_spent) % 60]
	hud.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not game_over:
		if get_tree().paused:
			_resume()
		else:
			_show_overlay("paused", "", ["resume", "checkpoint", "menu"])
			get_tree().paused = true

func _update_wind(delta: float) -> void:
	wind_timer -= delta
	if wind_timer <= 0.0:
		wind_phase = (wind_phase + 1) % 3
		match wind_phase:
			0:
				wind_timer = randf_range(8.0, 12.0)
			1:
				wind_dir = -1 if randf() < 0.6 else 1
				wind_timer = 1.6
			2:
				wind_timer = randf_range(3.5, 5.0)
	var target := 0.0
	if wind_phase == 2:
		target = wind_dir * 260.0
	elif wind_phase == 1:
		target = wind_dir * 40.0
	wind = move_toward(wind, target, 400.0 * delta)
	blizzard = wind_phase == 2
	snowfx.direction = Vector2(wind / 120.0 + 0.15, 1.0).normalized()
	snowfx.gravity = Vector2(wind * 1.2, 20)
	snowfx.initial_velocity_max = 80.0 + absf(wind) * 0.9
	Sfx.set_wind(absf(wind) / 260.0)
	storm_label.visible = wind_phase != 0
	storm_label.modulate.a = 0.6 + 0.4 * sin(time_spent * 8.0) if wind_phase == 1 else 1.0
	storm_label.text = (G.t("storm_soon") if wind_phase == 1 else G.t("storm")) + ("  >>>" if wind_dir > 0 else "  <<<")

func popup(pos: Vector2, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", Color(0.8, 0.92, 1.0))
	l.position = pos - Vector2(20, 0)
	l.z_index = 20
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	l.material = m
	add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "position:y", pos.y - 50.0, 0.9)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.9)
	tw.tween_callback(l.queue_free)


func show_hint(key: String) -> void:
	hint_key = key
	hint_label.text = G.t(key)
	hint_panel.visible = true
	hint_timer = 9.0

func set_checkpoint(pos: Vector2) -> void:
	respawn_point = pos
	if player.coat < 1:
		player.coat = 1
	player.hp_changed.emit()

func flash_snow_meter() -> void:
	snow_flash = 0.6

# Сцена превращения Короля в Семиглавого (глава 3): кадр замирает, игрок ждёт.
func boss_reveal_begin() -> void:
	player.frozen_controls = true
	player.velocity.x = 0.0
	letterbox(true)
	if boss:
		var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(camera, "position", Vector2((boss.global_position.x - player.global_position.x) * 0.6, 0.0), 0.9)
		tw.parallel().tween_property(camera, "zoom", Vector2(1.9, 1.9), 0.9)
	Sfx.stop_wind()
	Sfx.play("laugh", 0.8, 0.0)

func boss_reveal_burst(at: Vector2) -> void:
	puff(at, 60, 2.2, Color(0.35, 0.2, 0.45))
	puff(at, 30, 1.4, Color(0.75, 0.9, 1.0))
	shake(16.0)
	hitstop(0.25, 0.1)
	Sfx.play("crash", 0.7, 0.0)
	Sfx.play("laugh", 0.55, 2.0)
	var l := Label.new()
	l.text = G.t("true_form")
	l.add_theme_font_size_override("font_size", 40)
	l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
	l.add_theme_color_override("font_outline_color", Color(0.12, 0.04, 0.1))
	l.add_theme_constant_override("outline_size", 10)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.anchor_right = 1.0
	l.anchor_top = 1.0
	l.anchor_bottom = 1.0
	l.offset_top = -150.0
	l.modulate.a = 0.0
	l.scale = Vector2(1, 1)
	hud_layer.add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 0.25)
	tw.tween_interval(1.6)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)

func boss_reveal_end() -> void:
	letterbox(false)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(camera, "position", Vector2.ZERO, 0.7)
	tw.parallel().tween_property(camera, "zoom", Vector2(1.5, 1.5), 0.7)
	player.frozen_controls = false

func boss_started(_b: MouseKing) -> void:
	Sfx.play_track(["boss", "boss2", "boss3"][chapter - 1], -10.0)
	boss_label.visible = true
	_update_boss_label()

func _update_boss_label() -> void:
	if boss:
		boss_label.text = G.t("boss") if chapter == 1 else G.t("boss%d" % chapter)

func _on_boss_defeated() -> void:
	boss_label.visible = false
	Sfx.play_track(["carol", "jingle", "march"][chapter - 1], -17.0)
	Sfx.play("win", 0.8)
	for m in get_tree().get_nodes_in_group("mice"):
		m.knock(1.0)

func spawn_pickup(kind: String, pos: Vector2) -> Pickup:
	if kind == "nut":
		nuts_total += 1
	var pk := Pickup.new()
	pk.kind = kind
	pk.game = self
	pk.position = pos
	add_child(pk)
	return pk

func collect(kind: String, pos: Vector2) -> void:
	match kind:
		"nut":
			nuts += 1
			Sfx.play("pickup", 1.5 + (nuts % 5) * 0.05, -8.0)
			if nuts % NUTS_PER_LIFE == 0:
				lives += 1
				Sfx.play("win", 1.4, -4.0)
				popup(pos + Vector2(0, -30), G.t("life_up"))
		"crown":
			crowns += 1
			Sfx.play("win", 1.2, -2.0)
			popup(pos + Vector2(0, -30), "%s %d/%d" % [G.t("crowns"), crowns, CROWNS_TOTAL])
			puff(pos, 14, 0.8, Color(1.0, 0.85, 0.4))
		"krakatuk":
			krakatuk = true
			Sfx.play("win", 1.0)
			popup(pos + Vector2(0, -30), G.t("krakatuk_found"))
			puff(pos, 24, 1.0, Color(1.0, 0.85, 0.4))
	hud.queue_redraw()

func _on_player_died() -> void:
	if game_over:
		return
	lives -= 1
	Sfx.play("lose", 1.2, -4.0)
	if lives <= 0:
		game_over = true
		player.frozen_controls = true
		await get_tree().create_timer(0.8).timeout
		_show_overlay("lose", "lose_sub", ["retry", "menu"])
		return
	puff(player.global_position, 20, 1.0)
	player.global_position = respawn_point
	player.velocity = Vector2.ZERO
	player.coat = 1
	player.coat_fill = 0.0
	player.snow = maxf(player.snow, 40.0)
	player.invuln = 1.5
	hud.queue_redraw()

var lb_rects: Array = []

func letterbox(on: bool) -> void:
	if not on:
		for r in lb_rects:
			var tw0 := create_tween()
			tw0.tween_property(r, "modulate:a", 0.0, 0.5)
			tw0.tween_callback(r.queue_free)
		lb_rects.clear()
		return
	for i in 2:
		var r := ColorRect.new()
		r.color = Color.BLACK
		r.anchor_right = 1.0
		r.anchor_top = 0.0 if i == 0 else 1.0
		r.anchor_bottom = r.anchor_top
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud_layer.add_child(r)
		lb_rects.append(r)
		var tw := create_tween()
		if i == 0:
			tw.tween_property(r, "offset_bottom", 80.0 if on else 0.0, 0.6)
		else:
			tw.tween_property(r, "offset_top", -80.0 if on else 0.0, 0.6)
	boss_label.visible = false
	hint_panel.visible = false
	hint_timer = 0.0

func king_escape_started() -> void:
	player.frozen_controls = true
	letterbox(true)
	popup(boss.global_position + Vector2(0, -90), G.t("king_flees"))
	camera.reparent(boss)
	camera.position = Vector2.ZERO
	camera.limit_right = int(exit_x) + 640

func break_wall() -> void:
	if wall_broken:
		return
	wall_broken = true
	var x := map_w - 1
	var floor_y := map_h - 1
	for y in map_h:
		if is_solid(tile_at(x - 1, y)):
			floor_y = y
			break
	for y in range(floor_y - 4, floor_y):
		var row: String = map[y]
		row[x] = " "
		map[y] = row
		for c in get_children():
			if c is StaticBody2D and c.has_meta("ground") and absf(c.position.x - (x + 0.5) * TILE) < 1.0 and absf(c.position.y - (y + 0.5) * TILE) < 1.0:
				c.queue_free()
		puff(Vector2((x + 0.5) * TILE, (y + 0.5) * TILE), 20, 1.6, Color(0.7, 0.85, 1.0) if theme.get("toy", false) else Color(0.6, 0.55, 0.55))
	for c in get_children():
		if c is WorldArt:
			c.queue_redraw()
	Sfx.play("boss_hit", 0.7)
	Sfx.play("crash", 0.9)
	if theme.get("toy", false):
		var gs := preload("res://scripts/glass_shards.gd").new()
		gs.position = Vector2((x + 0.5) * TILE, floor_y * TILE)
		add_child(gs)
	shake(16.0)
	hitstop(0.9, 0.3)
	wind_phase = 2
	wind_dir = 1
	wind_timer = 100.0

func chapter_done() -> void:
	if game_over:
		return
	game_over = true
	player.frozen_controls = true
	await get_tree().create_timer(0.6).timeout
	Sfx.stop_wind()
	_show_overlay("chapter_done", "teaser%d" % chapter, ["next", "retry", "menu"])

func free_marie() -> void:
	if marie:
		marie.unlocked = true
		puff(marie.global_position, 30, 1.2, Color(1.0, 0.9, 0.5))
		Sfx.play("win", 1.1)
		popup(marie.global_position + Vector2(0, -60), G.t("go_marie"))

func win() -> void:
	if game_over:
		return
	game_over = true
	player.frozen_controls = true
	player.celebrate = true
	player.global_position.x = marie.global_position.x - 60.0
	player.facing = 1
	marie.joy_t = 0.0
	hint_panel.visible = false
	Sfx.play("win")
	var fw := Fireworks.new()
	fw.game = self
	var sc := camera.get_screen_center_position()
	fw.center = Vector2(sc.x, sc.y - 130.0)
	add_child(fw)
	popup(marie.global_position + Vector2(-20, -90), G.t("hooray"))
	await get_tree().create_timer(4.5).timeout
	Sfx.stop_wind()
	# финал: камера выезжает из снежного шара под ёлкой Мари (scenes/outro.tscn)
	G.outro_stats = "%s: %d:%02d     %s: %d/%d     %s: %d/%d" % [
		G.t("time"), int(time_spent) / 60, int(time_spent) % 60,
		G.t("nuts"), nuts, nuts_total, G.t("crowns"), crowns, CROWNS_TOTAL]
	if has_krakatuk:
		G.outro_stats += "     %s: %s" % [G.t("krakatuk"), G.t("yes") if krakatuk else "—"]
	get_tree().change_scene_to_file("res://scenes/outro.tscn")


func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.layer = 10
	add_child(hud_layer)
	hud = HudDraw.new()
	hud.game = self
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(hud)
	var vig := TextureRect.new()
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0))
	g.set_color(1, Color(0.0, 0.01, 0.04, 0.85))
	g.add_point(0.55, Color(0, 0, 0, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.05, 0.5)
	vig.texture = gt
	vig.stretch_mode = TextureRect.STRETCH_SCALE
	vig.set_anchors_preset(Control.PRESET_FULL_RECT)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(vig)
	hud_layer.move_child(vig, 0)
	storm_label = Label.new()
	storm_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	storm_label.position = Vector2(-200, 14)
	storm_label.custom_minimum_size = Vector2(400, 0)
	storm_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	storm_label.add_theme_font_size_override("font_size", 24)
	storm_label.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
	storm_label.visible = false
	hud_layer.add_child(storm_label)

	hint_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.04, 0.08, 0.88)
	sb.border_color = Color(0.45, 0.55, 0.7)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(14)
	hint_panel.add_theme_stylebox_override("panel", sb)
	hint_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	hint_panel.position = Vector2(-380, 110)
	hint_panel.custom_minimum_size = Vector2(760, 0)
	hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_label = Label.new()
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 22)
	hint_panel.add_child(hint_label)
	hint_panel.visible = false
	hud_layer.add_child(hint_panel)

	time_label = Label.new()
	time_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	time_label.position = Vector2(-200, 14)
	time_label.add_theme_font_size_override("font_size", 22)
	hud_layer.add_child(time_label)

	boss_label = Label.new()
	boss_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	boss_label.position = Vector2(-200, -78)
	boss_label.custom_minimum_size = Vector2(400, 0)
	boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_label.add_theme_font_size_override("font_size", 26)
	boss_label.add_theme_color_override("font_color", Color(0.95, 0.45, 0.4))
	boss_label.visible = false
	hud_layer.add_child(boss_label)

	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.01, 0.03, 0.82)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	overlay_box = VBoxContainer.new()
	overlay_box.add_theme_constant_override("separation", 14)
	center.add_child(overlay_box)
	overlay_title = Label.new()
	overlay_title.add_theme_font_size_override("font_size", 56)
	overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_box.add_child(overlay_title)
	overlay_sub = Label.new()
	overlay_sub.add_theme_font_size_override("font_size", 24)
	overlay_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_sub.custom_minimum_size = Vector2(900, 0)
	overlay_sub.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	overlay_box.add_child(overlay_sub)
	hud_layer.add_child(overlay)

func _show_overlay(title_key: String, sub_key: String, buttons: Array) -> void:
	overlay_title.text = G.t(title_key)
	var sub := G.t(sub_key) if sub_key != "" else ""
	if title_key == "chapter_done":
		overlay_title.text = G.t("chapter_done").replace("1", str(chapter))
	if title_key in ["chapter_done", "story_done"]:
		sub += "\n\n%s: %d:%02d     %s: %d/%d     %s: %d/%d" % [
			G.t("time"), int(time_spent) / 60, int(time_spent) % 60,
			G.t("nuts"), nuts, nuts_total, G.t("crowns"), crowns, CROWNS_TOTAL]
		if has_krakatuk:
			sub += "     %s: %s" % [G.t("krakatuk"), G.t("yes") if krakatuk else "—"]
	overlay_sub.text = sub
	overlay_sub.visible = sub != ""
	for c in overlay_box.get_children():
		if c is Button:
			c.queue_free()
	var first: Button
	for key in buttons:
		var b := Button.new()
		b.text = G.t(key)
		b.custom_minimum_size = Vector2(320, 56)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.add_theme_font_size_override("font_size", 26)
		b.pressed.connect(_on_overlay_button.bind(key))
		overlay_box.add_child(b)
		if first == null:
			first = b
	overlay.visible = true
	first.call_deferred("grab_focus")

func _on_overlay_button(key: String) -> void:
	match key:
		"resume":
			_resume()
		"checkpoint":
			player.global_position = respawn_point
			player.velocity = Vector2.ZERO
			_resume()
		"retry":
			get_tree().paused = false
			get_tree().reload_current_scene()
		"next":
			get_tree().paused = false
			if chapter == 2:
				# катсцена: санки по крышам к замку
				get_tree().change_scene_to_file("res://scenes/sled.tscn")
				return
			G.chapter = chapter + 1
			get_tree().reload_current_scene()
		"menu":
			get_tree().paused = false
			get_tree().change_scene_to_file("res://scenes/menu.tscn")

func _resume() -> void:
	overlay.visible = false
	get_tree().paused = false

func _refresh_texts() -> void:
	if hint_panel.visible:
		hint_label.text = G.t(hint_key)


func _build_touch() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 9
	add_child(layer)
	var ctl := TouchControls.new()
	layer.add_child(ctl)


class Garlands extends Node2D:
	var spans: Array = []
	var fir := false
	var t := 0.0
	const COLS := [Color(1.0, 0.35, 0.3), Color(1.0, 0.85, 0.35), Color(0.45, 1.0, 0.5), Color(0.5, 0.75, 1.0)]

	func _ready() -> void:
		var m := CanvasItemMaterial.new()
		m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		material = m

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var n := 0
		for sp in spans:
			var a: Vector2 = sp[0]
			var b: Vector2 = sp[1]
			var steps := int((b.x - a.x) / 8.0)
			for i in steps:
				var f := float(i) / steps
				var p := a.lerp(b, f) + Vector2(0, sin(f * PI) * 46.0)
				p = (p / 2.0).floor() * 2.0
				if fir:
					# еловая гирлянда: пушистые лапы с ягодами остролиста
					var j := float((i * 7) % 3) * 2.0
					draw_rect(Rect2(p + Vector2(-4, -4 + j * 0.5), Vector2(10, 10)), Color(0.06, 0.2, 0.12))
					draw_rect(Rect2(p + Vector2(-2, -2), Vector2(6, 4)), Color(0.12, 0.34, 0.18))
					draw_rect(Rect2(p + Vector2(-6 + j, 4), Vector2(2, 4)), Color(0.08, 0.26, 0.14))
					draw_rect(Rect2(p + Vector2(4 - j, -6), Vector2(2, 2)), Color(0.2, 0.45, 0.24))
					if i % 6 == 3:
						draw_rect(Rect2(p + Vector2(0, 2), Vector2(4, 4)), Color(0.8, 0.12, 0.16))
						draw_rect(Rect2(p + Vector2(0, 2), Vector2(2, 2)), Color(1.0, 0.45, 0.4))
				else:
					draw_rect(Rect2(p, Vector2(4, 2)), Color(0.12, 0.25, 0.14))
				if i % 4 == 2:
					var c: Color = COLS[n % 4]
					if (int(t * 2.0) + n) % 3 == 0:
						c = c.darkened(0.55)
					else:
						draw_rect(Rect2(p + Vector2(-3, -1), Vector2(10, 10)), Color(c.r, c.g, c.b, 0.18))
					draw_rect(Rect2(p + Vector2(0, 2), Vector2(4, 4)), c)
					n += 1
		if fir:
			var bt := Art.tex("bow_big")
			if bt:
				for sp in spans:
					Art.sprite2x(self, bt, sp[0] + Vector2(0, 18), 1.0)
					Art.sprite2x(self, bt, sp[1] + Vector2(0, 18), 1.0)


class Decor extends Node2D:
	var items: Array = []
	var lights: Array = []
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		for i in lights.size():
			lights[i].energy = 0.85 + sin(t * 3.0 + i * 1.7) * 0.12
		queue_redraw()

	func _draw() -> void:
		for it in items:
			var tx := Art.tex(it[0])
			if tx:
				Art.sprite2x(self, tx, it[1], it[2])
		for it in items:
			if it[0] == "tree":
				for k in 10:
					var p: Vector2 = it[1] + Vector2(sin(k * 2.4) * (40.0 - (k % 4) * 8.0), -30.0 - (k % 5) * 24.0)
					p = (p * 0.5).floor() * 2.0
					var on := int(t * 2.5 + k * 0.7) % 3 != 0
					if on:
						draw_rect(Rect2(p, Vector2(4, 4)), [Color(1.0, 0.85, 0.4), Color(1.0, 0.4, 0.3), Color(1.0, 0.95, 0.7)][k % 3])


class GarlandGlow extends Node2D:
	const ROWS := [70.0, 250.0]
	const SPAN := 300.0
	var width := 8000.0
	var t := 0.0
	var game
	var spans: Array = []

	func _ready() -> void:
		var m := CanvasItemMaterial.new()
		m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		material = m
		for r in ROWS.size():
			var x := 40.0 + r * SPAN * 0.5
			while x + SPAN < width:
				if _free(x, ROWS[r]):
					spans.append(Vector2(x, ROWS[r]))
					if spans.size() % 2 == 0:
						var l := Art.make_light(Color(1.0, 0.72, 0.4), 340.0, 0.55)
						l.position = Vector2(x + SPAN * 0.5, ROWS[r] + 40.0)
						add_child(l)
				x += SPAN

	func _free(x: float, y: float) -> bool:
		var T: float = game.TILE
		for k in 7:
			var px := x + SPAN * k / 6.0
			for dy in [0.0, 40.0]:
				if game.is_solid(game.tile_at(int(px / T), int((y + dy) / T))):
					return false
		return true

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var span := SPAN
		var n := 0
		var cols := [Color(1.0, 0.78, 0.35), Color(1.0, 0.35, 0.25), Color(0.5, 0.9, 0.5), Color(1.0, 0.95, 0.75)]
		for sp in spans:
			var a: Vector2 = sp
			var b := a + Vector2(span, 0)
			var pts := PackedVector2Array()
			for k in 13:
				var f := k / 12.0
				pts.append(a.lerp(b, f) + Vector2(0, sin(f * PI) * 38.0))
			for k in 12:
				var q0 := (pts[k] * 0.5).floor() * 2.0
				var q1 := (pts[k + 1] * 0.5).floor() * 2.0
				var steps := int(q0.distance_to(q1) / 2.0) + 1
				for j in steps:
					draw_rect(Rect2((q0.lerp(q1, float(j) / steps) * 0.5).floor() * 2.0, Vector2(4, 4)), Color(0.12, 0.24, 0.13))
			for k in range(1, 12):
				var c: Color = cols[(k + n) % 4]
				var on := int(t * 2.0 + k * 0.37 + n) % 4 != 0
				var p := (pts[k] * 0.5).floor() * 2.0 + Vector2(-2, 4)
				if on:
					draw_rect(Rect2(p - Vector2(8, 8), Vector2(20, 22)), Color(c.r, c.g, c.b, 0.12))
					draw_rect(Rect2(p - Vector2(4, 4), Vector2(12, 14)), Color(c.r, c.g, c.b, 0.2))
					draw_rect(Rect2(p, Vector2(4, 6)), c)
				else:
					draw_rect(Rect2(p, Vector2(4, 6)), c.darkened(0.6))
			var ornament: String = ["orn_red", "orn_gold", "orn_star", "bow"][n % 4]
			var ot := Art.tex(ornament)
			if ot:
				Art.sprite2x(self, ot, a + Vector2(0, 30), 1.0, false, Color(0.75, 0.7, 0.7))
			n += 1


class FarArt extends Node2D:
	var width := 8000.0
	var bg: Texture2D

	func _draw() -> void:
		if bg:
			var img := bg.get_image()
			var top := img.get_pixel(2, 2)
			var bottom := img.get_pixel(2, img.get_height() - 2)
			var bw := bg.get_width() * 4.0
			var bh := bg.get_height() * 4.0
			draw_rect(Rect2(-2000, -1500, width + 6000, 1500 + 60), top)
			draw_rect(Rect2(-2000, 60 + bh - 4, width + 6000, 2000), bottom)
			var bx := -bw
			while bx < width * 0.5 + 2000:
				draw_texture_rect(bg, Rect2(bx, 60, bw, bh), false)
				bx += bw
			return
		draw_rect(Rect2(-2000, -1500, width + 6000, 3500), Color(0.03, 0.035, 0.06))
		var i := 0
		var x := -300.0
		while x < width * 0.5 + 1600:
			var k := i % 4
			var c := Color(0.055, 0.06, 0.09)
			match k:
				0:
					draw_rect(Rect2(x, 140, 70, 420), c)
					draw_circle(Vector2(x + 35, 200), 28, Color(0.08, 0.085, 0.12))
					draw_line(Vector2(x + 35, 200), Vector2(x + 35, 180), c, 3)
				1:
					draw_rect(Rect2(x, 200, 160, 360), c)
					for sy in range(230, 560, 60):
						draw_line(Vector2(x + 6, sy), Vector2(x + 154, sy), Color(0.07, 0.075, 0.11), 4)
				2:
					for t in 4:
						var w := 90.0 - t * 18.0
						var y := 520.0 - t * 80.0
						draw_colored_polygon(PackedVector2Array([Vector2(x - w + 80, y), Vector2(x + w + 80, y), Vector2(x + 80, y - 110)]), c)
				3:
					draw_rect(Rect2(x, 120, 140, 300), Color(0.07, 0.08, 0.13))
					draw_rect(Rect2(x + 8, 128, 124, 284), Color(0.11, 0.14, 0.22))
					draw_line(Vector2(x + 70, 128), Vector2(x + 70, 412), c, 6)
					draw_line(Vector2(x + 8, 270), Vector2(x + 132, 270), c, 6)
			x += 260.0 + (i * 97) % 140
			i += 1


class WorldArt extends Node2D:
	var game

	func _ready() -> void:
		z_index = -10

	func _draw() -> void:
		var T: int = game.TILE
		var w: float = game.map_w * T
		var h: float = game.map_h * T
		if not game.theme.house:
			_draw_tiles(T)
			if game.theme.get("toy", false):
				_draw_outside(T, w)
				_draw_window(T)
			return
		var bgt := Art.tex("bg_wall")
		if bgt:
			var bw := (h + 264.0) * bgt.get_width() / float(bgt.get_height())
			var bx := 0.0
			while bx < w:
				draw_texture_rect(bgt, Rect2(bx, -264, bw, h + 264), false)
				bx += bw
			_draw_tiles(T)
			return
		draw_rect(Rect2(0, -200, w, h + 400), Color(0.12, 0.13, 0.18, 0.55))
		for i in range(0, int(w), 48):
			draw_rect(Rect2(i, -200, 6, h + 200), Color(0.15, 0.16, 0.22, 0.5))
		for i in range(0, int(w), 640):
			var x := float(i) + 200.0
			draw_rect(Rect2(x - 6, 114, 132, 182), Color(0.1, 0.08, 0.07))
			draw_rect(Rect2(x + 6, 126, 108, 158), Color(0.2, 0.26, 0.38))
			for k in 7:
				var sx := x + 10 + fmod(k * 37.0, 100.0)
				draw_line(Vector2(sx, 130 + k * 20), Vector2(sx + 18, 136 + k * 20), Color(0.75, 0.8, 0.9, 0.6), 2)
			draw_line(Vector2(x + 60, 126), Vector2(x + 60, 284), Color(0.1, 0.08, 0.07), 6)
			draw_line(Vector2(x + 6, 205), Vector2(x + 114, 205), Color(0.1, 0.08, 0.07), 6)
			draw_polyline(PackedVector2Array([Vector2(x + 20, 140), Vector2(x + 34, 160), Vector2(x + 28, 178), Vector2(x + 44, 196)]), Color(0.85, 0.9, 1.0, 0.7), 1.5)
			draw_colored_polygon(PackedVector2Array([Vector2(x + 6, 284), Vector2(x + 50, 284), Vector2(x + 6, 240)]), Color(0.8, 0.88, 1.0, 0.5))
			draw_colored_polygon(PackedVector2Array([Vector2(x + 114, 284), Vector2(x + 74, 284), Vector2(x + 114, 250)]), Color(0.8, 0.88, 1.0, 0.5))
			draw_rect(Rect2(x - 10, 292, 140, 8), Color(0.85, 0.9, 1.0))
			draw_rect(Rect2(x + 330, 150, 90, 110), Color(0.28, 0.2, 0.1))
			draw_rect(Rect2(x + 338, 158, 74, 94), Color(0.12, 0.11, 0.13))
			draw_line(Vector2(x + 350, 170), Vector2(x + 400, 240), Color(0.3, 0.28, 0.3), 2)
		_draw_tiles(T)
		_draw_outside(T, w)

	func _draw_outside(T: int, w: float) -> void:
		var floor_y: int = game.map_h - 1
		for y in game.map_h:
			if game.is_solid(game.tile_at(game.map_w - 2, y)):
				floor_y = y
				break
		draw_rect(Rect2(w, -400, 1400, floor_y * T + 400), Color(0.05, 0.07, 0.13))
		var town := Art.tex("bg_town")
		if town and game.theme.get("toy", false):
			var th := town.get_height() * 4.0
			draw_texture_rect(town, Rect2(w, floor_y * T - th + 40.0, town.get_width() * 4.0, th), false)
		for i in 40:
			var sx := w + 20.0 + (i * 97) % 1300
			var sy := -300.0 + float((i * 53) % (floor_y * T + 260))
			draw_rect(Rect2(floorf(sx / 2) * 2, floorf(sy / 2) * 2, 2, 2), Color(0.8, 0.85, 1.0, 0.6))
		var top := Art.tex("tile_snow_m")
		var stone := Art.tex("tile_stone")
		var x := w
		while x < w + 1400:
			if top:
				draw_texture_rect(top, Rect2(x, floor_y * T, T, T), false)
			for y in range(floor_y + 1, game.map_h):
				if stone:
					draw_texture_rect(stone, Rect2(x, y * T, T, T), false, Color(0.72, 0.72, 0.8))
			x += T
		if game.theme.get("toy", false):
			return
		var cx := w + 160.0
		var base := floor_y * T - 40.0
		var c := Color(0.16, 0.12, 0.22)
		draw_rect(Rect2(cx, base - 120, 260, 120), c)
		for k in 4:
			var tx := cx + k * 80.0 - 10.0
			var th := 170.0 + (k % 2) * 50.0
			draw_rect(Rect2(tx, base - th, 40, th), c)
			for j in 5:
				draw_rect(Rect2(tx + 4 + j * 8, base - th - 8, 4, 8), c)
			draw_rect(Rect2(tx + 4, base - th - 20, 8, 12), c)
			draw_rect(Rect2(tx + 28, base - th - 20, 8, 12), c)
			draw_rect(Rect2(tx + 16, base - th + 30, 8, 12), Color(1.0, 0.75, 0.3))
		draw_rect(Rect2(cx + 110, base - 50, 40, 50), Color(0.08, 0.05, 0.1))
		draw_rect(Rect2(w + 520, 80, 48, 48), Color(0.9, 0.92, 0.85))
		draw_rect(Rect2(w + 528, 72, 32, 64), Color(0.9, 0.92, 0.85))
		draw_rect(Rect2(w + 512, 88, 64, 32), Color(0.9, 0.92, 0.85))
	func _draw_window(T: int) -> void:
		var x: int = game.map_w - 1
		var fy: int = game.map_h - 1
		for y in game.map_h:
			if game.is_solid(game.tile_at(x - 1, y)):
				fy = y
				break
		var r := Rect2(x * T - 24, (fy - 5) * T, T + 48, 5 * T)
		var frame := Color(0.3, 0.18, 0.12)
		var wt := Art.tex("window_broken" if game.wall_broken else "window_big")
		if wt:
			Art.sprite2x(self, wt, Vector2(x * T + T * 0.5, fy * T), 1.0)
			return
		if not game.wall_broken:
			draw_rect(r.grow(6), Color(0.18, 0.1, 0.08))
			draw_rect(r, Color(0.16, 0.24, 0.42))
			for i in 14:
				var p := r.position + Vector2(fmod(i * 37.0, r.size.x - 4), fmod(i * 53.0, r.size.y - 4))
				draw_rect(Rect2((p / 2.0).floor() * 2.0, Vector2(2, 2)), Color(0.85, 0.9, 1.0, 0.7))
			draw_rect(Rect2(r.position.x + 8, r.position.y + 10, 18, 18), Color(0.9, 0.92, 0.85, 0.85))
			draw_rect(Rect2(r.position.x, r.end.y - 18, r.size.x, 18), Color(0.85, 0.9, 1.0, 0.8))
			draw_rect(Rect2(r.position.x + r.size.x * 0.5 - 3, r.position.y, 6, r.size.y), frame)
			for k in 4:
				draw_rect(Rect2(r.position.x, r.position.y + (k + 1) * r.size.y / 5.0 - 3, r.size.x, 6), frame)
		else:
			for k in 6:
				var sx := r.position.x + (k % 2) * (r.size.x - 10)
				var sy := r.position.y + k * 26.0
				draw_colored_polygon(PackedVector2Array([Vector2(sx, sy), Vector2(sx + 10, sy + 6), Vector2(sx, sy + 22)]), Color(0.7, 0.8, 1.0, 0.7))
		draw_rect(Rect2(r.position.x - 10, r.end.y, r.size.x + 20, 8), frame)

	func _wall(x: int, y: int) -> bool:
		for yy in range(0, y + 1):
			if not game.is_solid(game.tile_at(x, yy)):
				return false
		return true

	func _shelf(x: int, y: int) -> bool:
		return game.tile_at(x, y) == "#" and not game.is_solid(game.tile_at(x, y - 1)) and not game.is_solid(game.tile_at(x, y + 1)) and y < ground - 1

	func _draw_shelf(x: int, y: int, T: int) -> void:
		var l := not _shelf(x - 1, y)
		var rr := not _shelf(x + 1, y)
		var p := Vector2(x * T, y * T - 2)
		var tl := Art.tex("shelf_l")
		var tm := Art.tex("shelf_m")
		var tr := Art.tex("shelf_r")
		if not tm:
			return
		var h := tm.get_height() * 2.0
		if l and tl:
			draw_texture_rect(tl, Rect2(p, Vector2(32, h)), false)
		elif rr and tr:
			draw_texture_rect(tr, Rect2(p, Vector2(32, h)), false)
		else:
			draw_texture_rect(tm, Rect2(p, Vector2(32, h)), false)

	var toy := false
	var ground := 999

	func _draw_tiles(T: int) -> void:
		toy = game.theme.get("toy", false)
		if toy:
			ground = game.map_h
			for yy in game.map_h:
				if game.is_solid(game.tile_at(1, yy)):
					ground = yy
					break
		var stone := Art.tex(game.theme.inner)
		var stone_top := Art.tex(game.theme.top)
		for y in game.map_h:
			for x in game.map_w:
				var ch: String = game.tile_at(x, y)
				if not game.is_solid(ch):
					continue
				var r := Rect2(x * T, y * T, T, T)
				var top: bool = not game.is_solid(game.tile_at(x, y - 1))
				var tt: Texture2D = stone
				if toy and ch == "#" and _shelf(x, y):
					_draw_shelf(x, y, T)
					continue
				if toy and y >= ground and ch == "#":
					tt = Art.tex("tile_floor_top" if top else "tile_floor")
				elif toy and _wall(x, y):
					tt = Art.tex("tile_brick")
				elif top and ch == "#":
					tt = stone_top
				elif top:
					var base := "tile_snow_" if ch == "S" else "tile_ice_"
					var lo: bool = game.tile_at(x - 1, y) != ch or game.is_solid(game.tile_at(x - 1, y - 1))
					var ro: bool = game.tile_at(x + 1, y) != ch or game.is_solid(game.tile_at(x + 1, y - 1))
					var suf := "s" if lo and ro else ("l" if lo else ("r" if ro else "m"))
					tt = Art.tex(base + suf)
				var depth := 0
				for d in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
					if game.is_solid(game.tile_at(x + d.x, y + d.y)) or y + d.y >= game.map_h:
						depth += 1
				var mod := Color.WHITE if depth < 4 else Color(0.72, 0.72, 0.8)
				if tt:
					draw_texture_rect(tt, r, false, mod)
				if y + 1 < game.map_h and not game.is_solid(game.tile_at(x, y + 1)) and (x * 7 + y * 3) % 3 == 0:
					var ix: float = x * T + 8 + ((x * 13) % 4) * 4
					var il: int = 3 + (x * 31 + y * 17) % 4
					for k in il:
						var w := 6.0 if k < il / 2 else 2.0
						draw_rect(Rect2(ix - w * 0.5 + 1, y * T + T + k * 2, w, 2), Color(0.78, 0.9, 1.0, 0.9))


class HudDraw extends Control:
	var game

	func _draw() -> void:
		var p: Player = game.player
		var font := get_theme_default_font()
		var head := Art.frame("nut", 0)
		if head:
			Art.sprite2x(self, head, Vector2(36, 46), 1.0)
		draw_string(font, Vector2(62, 40), "× %d" % game.lives, HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
		for i in Player.COAT_MAX:
			var on := i < p.coat
			Art.pixel_flake(self, Vector2(132 + i * 26, 30), Color(1, 1, 1) if on else Color(0.3, 0.33, 0.45))
		if p.coat < Player.COAT_MAX:
			draw_rect(Rect2(120, 46, 76, 4), Color(0.2, 0.22, 0.3))
			draw_rect(Rect2(120, 46, 76 * p.coat_fill / 100.0, 4), Color(0.7, 0.85, 1.0))
		var rx := size.x - 330.0
		var nut := Art.tex("walnut")
		if nut:
			draw_texture_rect(nut, Rect2(rx, 52, 24, 24), false)
		draw_string(font, Vector2(rx + 30, 72), "%d" % game.nuts, HORIZONTAL_ALIGNMENT_LEFT, -1, 22)
		var cr := Art.tex("crown_pickup")
		if cr:
			draw_texture_rect(cr, Rect2(rx + 100, 54, 30, 24), false)
		draw_string(font, Vector2(rx + 136, 72), "%d/%d" % [game.crowns, game.CROWNS_TOTAL], HORIZONTAL_ALIGNMENT_LEFT, -1, 22)
		var kr := Art.tex("krakatuk")
		if kr and game.has_krakatuk:
			draw_texture_rect(kr, Rect2(rx + 214, 48, 36, 36), false, Color.WHITE if game.krakatuk else Color(0.15, 0.15, 0.2, 0.8))
		var bar := Rect2(20, 66, 220, 18)
		var col := Color(0.3, 0.3, 0.45) if game.snow_flash <= 0.0 or int(game.snow_flash * 10) % 2 == 0 else Color(0.9, 0.2, 0.2)
		draw_rect(bar.grow(3), col)
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * p.snow / p.max_snow, bar.size.y)), Art.SNOW)
		for c in [Player.SMALL_COST, Player.SMALL_COST + Player.BIG_EXTRA_COST]:
			var x: float = bar.position.x + bar.size.x * c / p.max_snow
			draw_line(Vector2(x, bar.position.y), Vector2(x, bar.end.y), Color(0.4, 0.55, 0.85), 2)
		if game.boss and game.boss_label.visible:
			var bw := 360.0
			var br := Rect2(size.x * 0.5 - bw * 0.5, size.y - 34, bw, 14)
			draw_rect(br.grow(3), Color(0.2, 0.1, 0.25))
			draw_rect(Rect2(br.position, Vector2(bw * maxf(game.boss.hp, 0) / game.boss.max_hp, 14)), Color(0.75, 0.1, 0.12))
		draw_string(font, Vector2(252, 83), G.t("snow"), HORIZONTAL_ALIGNMENT_LEFT, -1, 20)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
