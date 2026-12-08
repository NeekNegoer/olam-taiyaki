class_name SkipRing
extends Control

var progress: float = 0.0:	
	set(value):
		progress = value
		queue_redraw()


func _draw() -> void:
	var center := get_size() * 0.5
	var initial_angle := -PI * 0.5
	var final_angle := initial_angle + progress * TAU
	var point_count := 48
	var radius := minf(size.x, size.y) * 0.5 - 4
	draw_arc(center, radius, initial_angle, final_angle, point_count, Color.WHITE, 4.0)
