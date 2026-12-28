extends Node2D

func _draw() -> void:
	draw_circle(Vector2(0, 7), 32, Color("#061c22"))
	draw_circle(Vector2.ZERO, 31, Color("#63d9b7"))
	draw_circle(Vector2(-5, -7), 24, Color("#a8ffe4"))
	draw_ellipse(Vector2(-9, -15), Vector2(8, 4), Color(1, 1, 1, 0.72))
	draw_circle(Vector2(-10, 2), 3.2, Color("#173d49"))
	draw_circle(Vector2(10, 2), 3.2, Color("#173d49"))
	draw_circle(Vector2(-19, 10), 5, Color(1.0, 0.48, 0.55, 0.7))
	draw_circle(Vector2(19, 10), 5, Color(1.0, 0.48, 0.55, 0.7))
	draw_arc(Rect2(-7, 5, 14, 11), 0.15, PI - 0.3, 16, Color("#173d49"), 2.0)
