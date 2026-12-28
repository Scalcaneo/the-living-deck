extends RefCounted
## Animated field plates. Feet and stamp centers use caller canvas coordinates.

var _pen := preload("res://art/fauna/brush.gd").new()

func print_at(c: CanvasItem, id: String, center: Vector2, size: float, color: Color, angle: float = 0.0) -> void:
	_pen.start(c, center, size, 0, "", 1, 0)
	_pen.part(Vector2.ZERO, angle)
	match id:
		"sedge":
			for s in [-1, 1]:
				_pen.o(43*s, -32, 20, 53, color, 0, s*0.25)
				_pen.o(16*s, 69, 15, 22, color, 0, s*0.2)
		"purl":
			for s in [-1, 1]:
				_pen.part(Vector2.ZERO, angle, Vector2.ZERO, Vector2(s,1))
				_pen.p([10,13,[29,-69,127,-89,79,-14],[66,4,42,10,10,13]], color, 0)
				_pen.p([12,28,[78,2,77,77,49,74],[29,71,15,47,12,28]],color,0)
				_pen.o(15,-61,10,15,color,0,0.5)
		"knell":
			for s in [-1, 1]:
				_pen.part(Vector2.ZERO, angle, Vector2.ZERO, Vector2(s,1))
				_pen.p([12,-7,15,-74,36,-69,49,-40,60,-63,84,-56,76,-15,48,7],color,0)
				_pen.p([15,30,59,22,93,46,54,44,27,58],color,0)
				_pen.p([10,58,47,63,61,83,20,81],color,0)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)

var _species := {
	"knell":preload("res://art/fauna/knell.gd").new(),
	"purl":preload("res://art/fauna/purl.gd").new(),
	"sedge":preload("res://art/fauna/sedge.gd").new(),
}

func draw(c: CanvasItem, id: String, foot: Vector2, size: float, time: float, pose: String = "idle", face: int = 1, beat: float = 0.0) -> void:
	if not _species.has(id):
		print_at(c, id, foot - Vector2(0, size * 0.5), size, Color("#56a894"))
		return
	var animal = _species[id]
	animal.start(c, foot, size, time, pose, face, beat)
	animal.paint()
	c.draw_set_transform_matrix(Transform2D.IDENTITY)
