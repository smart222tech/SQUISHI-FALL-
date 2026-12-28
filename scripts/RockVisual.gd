extends Node2D

@export var rock_radius := 30.0

func _draw() -> void:
	var r := rock_radius
	var shape := PackedVector2Array([
		Vector2(-r * 0.9, r * 0.25), Vector2(-r * 0.65, -r * 0.45),
		Vector2(-r * 0.12, -r * 0.82), Vector2(r * 0.58, -r * 0.55),
		Vector2(r * 0.95, r * 0.12), Vector2(r * 0.55, r * 0.72),
		Vector2(-r * 0.35, r * 0.82)
	])
	draw_colored_polygon(shape, Color("#526b70"))
	draw_polyline(shape, Color("#a5c1b9"), 3.0, true)
	draw_line(Vector2(-r * 0.3, -r * 0.35), Vector2(r * 0.25, -r * 0.48), Color("#c1d5ca"), 3.0)
