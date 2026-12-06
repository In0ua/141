class_name EyeGlow
extends Node2D

func _ready() -> void:
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m
	z_index = 1

func _process(_d: float) -> void:
	queue_redraw()

func _draw() -> void:
	for e in get_parent().eye_points():
		Art.glow_eye(self, e[0], e[1])
