extends RefCounted
## Small pen for the atlas plates. Each creature is drawn in a 200 unit box.
## A nested array is a cubic Bézier segment, a pair of numbers a line.

const Curves := preload("res://art/cast/curves.gd")
const INK := Color("#122839")
const GILT := Color("#f7bf59")
const PALE := Color("#fff2cc")
const SHINE := Color("#fffbe8")
const RUST := Color("#c45241")
const CLAY := Color("#85393a")
const SAGE := Color("#9cc579")
const DEEP := Color("#245451")
const TIDE := Color("#5eb8ad")

var canvas: CanvasItem
var base: Transform2D
var pose: String
var beat: float
var t: float
var small: bool
var black: bool

func start(c: CanvasItem, foot: Vector2, size: float, time: float, action: String, face: int, key: float) -> void:
	canvas = c
	base = Transform2D(0, Vector2(face, 1) * (size / 200.0), 0, foot)
	t = time
	pose = action
	beat = clampf(key - 1.0, 0.0, 15.0)
	small = size < 54.0
	black = action == "silhouette"
	part()

func channel(track: Array, lag := 0.0) -> float:
	return Curves.sample(track,beat - lag)

func part(origin := Vector2.ZERO, angle := 0.0, pivot := Vector2.ZERO, stretch := Vector2.ONE) -> void:
	var m := Transform2D(angle, stretch, 0, origin + pivot)
	canvas.draw_set_transform_matrix(base * m.translated_local(-pivot))

func path(coords: Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	var i := 0
	while i < coords.size():
		var segment = coords[i]
		if segment is Array:
			var a := result[-1]
			var b := Vector2(segment[0], segment[1])
			var c := Vector2(segment[2], segment[3])
			var d := Vector2(segment[4], segment[5])
			var n := 4 if small else 9
			for k in range(1, n):
				result.append(a.bezier_interpolate(b, c, d, k / float(n)))
			result.append(d)
			i += 1
		else:
			result.append(Vector2(segment,coords[i+1]))
			i += 2
	return result

func wash(points: PackedVector2Array, tint: Color, width: float, edge: Color) -> void:
	canvas.draw_colored_polygon(points, Color.BLACK if black else tint)
	points.append(points[0])
	if width > 0:
		canvas.draw_polyline(points, Color.BLACK if black else edge, width, true)
	elif not black and not small:
		canvas.draw_polyline(points, tint, .6, true)

func p(coords: Array, tint: Color, width := 3.2, edge := INK) -> void:
	if width == 0 and (black or (small and coords.size() < 4)):
		return
	wash(path(coords), tint, width, edge)

func l(coords: Array, tint := INK, width := 2.0) -> void:
	if (small or black) and width < 1.8:
		return
	canvas.draw_polyline(path(coords), Color.BLACK if black else tint, width, true)

func o(x: float, y: float, rx: float, ry: float, tint: Color, width := 0.0, angle := 0.0, edge := INK) -> void:
	if (small or black) and width == 0 and maxf(rx, ry) < 3:
		return
	var points := PackedVector2Array()
	var n := 12 if small else 24
	for i in n:
		var v := (Vector2.from_angle(i * TAU / n) * Vector2(rx, ry)).rotated(angle)
		points.append(Vector2(x,y) + v)
	wash(points, tint, width, edge)

func blink(delay: float) -> float:
	var phase := fmod(t + delay, 4.3)
	return clampf(absf(phase - 0.13) * 10.0, 0.1, 1.0)
