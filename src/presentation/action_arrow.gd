class_name ActionArrow
extends Line2D

const STEPS := 24

@onready var head: Polygon2D = $Head



func point_to(from: Vector2, to: Vector2, color: Color, until: float = 1.0) -> void:
	var height := from.distance_to(to) * 0.5
	var top := (from + to)/2.0 - Vector2(0, height)
	clear_points()
	var p1 := from
	var p2 := top
	for i in STEPS + 1:
		var t := (i / float(STEPS)) * until
		p1 = from.lerp(top, t)
		p2 = top.lerp(to, t)
		var p_curve := p1.lerp(p2, t)
		add_point(p_curve)
	default_color = color
	head.color = color
	head.position = points[-1]
	head.rotation = (p2 - p1).angle()

