extends Node2D

var velocity := Vector2.ZERO
var tex: Texture2D
var life := 1.6
var flip := false

func _physics_process(delta: float) -> void:
	velocity.y += 1100.0 * delta
	position += velocity * delta
	rotation += 8.0 * delta * (1.0 if velocity.x > 0.0 else -1.0)
	life -= delta
	modulate.a = clampf(life / 0.5, 0.0, 1.0)
	if life <= 0.0:
		queue_free()

func _draw() -> void:
	if tex:
		Art.sprite2x(self, tex, Vector2(0, tex.get_height()), 1.0, flip)
