extends RefCounted
## Inking tools in unscaled character coordinates. Light comes from upper left.

const NAVY := Color("0a1e2f")
const CLOTH := Color("102e45")
const SLATE := Color("254560")
const BRASS := Color("e3a64b")
const CAMEL := Color("ac633c")
const AUBURN := Color("763b31")
const SUN := Color("ffe49d")
const CHALK := Color("ebf2da")
const SNOW := Color("fff5d3")
const JADE := Color("367a78")
const CYAN := Color("79bfb0")
const PALE := Color("c5ddbf")
const FERN := Color("9cc579")
const MADDER := Color("cd5356")
const SCARLET := Color("f27651")
const PLUM := Color("773443")
const ZERO := Vector2.ZERO
var canvas: CanvasItem
var root: Transform2D
var part: Transform2D
var zoom: float


func begin(c: CanvasItem, feet: Vector2, scale: float, face: int) -> void:
	canvas = c
	zoom = scale
	root = Transform2D(0.0, Vector2(face * scale, scale), 0.0, feet)
	at()


func at(joint := ZERO, degrees := 0.0, sx := 1.0, sy := 1.0) -> void:
	part = root * Transform2D(deg_to_rad(degrees), Vector2(sx, sy), 0.0, joint)


func end() -> void:
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	canvas = null


func path(coords: Array) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var i := 0
	while i < coords.size():
		if coords[i] is Array:
			var segment: Array = coords[i]
			var a := pts[-1]
			var b := part * Vector2(segment[0],segment[1])
			var c := part * Vector2(segment[2],segment[3])
			var d := part * Vector2(segment[4],segment[5])
			for j in range(1,7):
				pts.append(a.bezier_interpolate(b,c,d,j / 6.0))
			i += 1
		else:
			pts.append(part * Vector2(coords[i], coords[i + 1]))
			i += 2
	return pts


func cut(coords: Array, color: Color, width := 0.0, border := NAVY) -> void:
	var pts := path(coords)
	canvas.draw_colored_polygon(pts, color)
	pts.append(pts[0])
	canvas.draw_polyline(pts, border if width > 0 else color, width * zoom if width > 0 else .5, true)


func ink(coords: Array, color: Color, width := 0.5) -> void:
	canvas.draw_polyline(path(coords), color, width * zoom, true)


func dot(x: float, y: float, radius: float, color: Color, rim := 0.0, border := NAVY) -> void:
	if rim > 0:
		canvas.draw_circle(part * Vector2(x, y), (radius + rim) * zoom, border, true, -1.0, true)
	canvas.draw_circle(part * Vector2(x, y), radius * zoom, color, true, -1.0, true)


func band(a: Vector2, b: Vector2, width: float, color: Color, rim := 0.0) -> void:
	if rim > 0:
		canvas.draw_line(part * a, part * b, NAVY, (width + 2 * rim) * zoom, true)
	canvas.draw_line(part * a, part * b, color, width * zoom, true)


func taper(a: Vector2, b: Vector2, wa: float, wb: float, color: Color, rim := 0.0) -> void:
	var n := a.direction_to(b).orthogonal() * 0.5
	if n == ZERO:
		return
	var pts := part * PackedVector2Array([a + n * wa, a - n * wa, b - n * wb, b + n * wb])
	canvas.draw_colored_polygon(pts, color)
	if rim > 0:
		canvas.draw_polyline(PackedVector2Array([pts[0],pts[3]]), NAVY, rim * zoom, true)
		canvas.draw_polyline(PackedVector2Array([pts[1],pts[2]]), NAVY, rim * zoom, true)


func hinge(a: Vector2, b: Vector2, length: float, side: int) -> Vector2:
	# Keep the wrist/ankle on the socket while the knee/elbow folds.
	var delta := b - a
	var out := sqrt(maxf(length * length - delta.length_squared() * 0.25, 0.0))
	return a.lerp(b, 0.5) + delta.orthogonal().normalized() * side * out
