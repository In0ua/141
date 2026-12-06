class_name TouchControls
extends Control

var buttons := {}

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = G.is_touch()
	_add("left", "left", 56)
	_add("right", "right", 56)
	_add("jump", "jump", 64)
	_add("throw", "throw", 64)
	_add("pause", "pause", 34)
	get_viewport().size_changed.connect(_layout)
	_layout()

func _make_tex(r: int, label_col: Color) -> ImageTexture:
	var img := Image.create(r * 2, r * 2, false, Image.FORMAT_RGBA8)
	for y in r * 2:
		for x in r * 2:
			var d := Vector2(x - r, y - r).length()
			if d < r:
				var a := 0.35 if d < r - 3 else 0.7
				img.set_pixel(x, y, Color(label_col.r, label_col.g, label_col.b, a))
	return ImageTexture.create_from_image(img)

func _add(action: String, text: String, r: int) -> void:
	var b := TouchScreenButton.new()
	b.texture_normal = _make_tex(r, Color(1, 1, 1))
	b.texture_pressed = _make_tex(r, Color(0.6, 0.85, 1.0))
	b.action = action
	b.passby_press = action in ["left", "right"]
	var icon := Icon.new()
	icon.kind = text
	icon.position = Vector2(r, r)
	icon.r = r
	b.add_child(icon)
	add_child(b)
	buttons[action] = [b, r]

func _layout() -> void:
	var s := get_viewport().get_visible_rect().size
	_place("left", Vector2(76, s.y - 76))
	_place("right", Vector2(204, s.y - 76))
	_place("throw", Vector2(s.x - 216, s.y - 76))
	_place("jump", Vector2(s.x - 80, s.y - 140))
	_place("pause", Vector2(s.x - 60, 110))

func _place(action: String, center: Vector2) -> void:
	var b: TouchScreenButton = buttons[action][0]
	var r: int = buttons[action][1]
	b.position = center - Vector2(r, r)


class Icon extends Node2D:
	var kind := ""
	var r := 40.0

	func _draw() -> void:
		var c := Color(1, 1, 1, 0.9)
		var k := r * 0.4
		match kind:
			"left":
				draw_colored_polygon(PackedVector2Array([Vector2(-k, 0), Vector2(k * 0.6, -k), Vector2(k * 0.6, k)]), c)
			"right":
				draw_colored_polygon(PackedVector2Array([Vector2(k, 0), Vector2(-k * 0.6, -k), Vector2(-k * 0.6, k)]), c)
			"jump":
				draw_colored_polygon(PackedVector2Array([Vector2(0, -k), Vector2(-k, k * 0.6), Vector2(k, k * 0.6)]), c)
			"throw":
				Art.snowflake(self, Vector2.ZERO, k, 0.0, c)
			"pause":
				draw_rect(Rect2(-k * 0.7, -k, k * 0.5, k * 2), c)
				draw_rect(Rect2(k * 0.2, -k, k * 0.5, k * 2), c)
