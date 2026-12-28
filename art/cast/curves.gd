extends RefCounted
## Monotone cubic segments through hand-keyed controls. Match the velocity on
## both sides of a key and come to rest at extremes and deliberate holds.
static func tangent(left: float, right: float) -> float:
	if left * right <= 0.0:
		return 0.0
	return 2.0 * left * right / (left + right)


static func segment(a: float, b: float, c: float, d: float, u: float,
		before := 1.0, span := 1.0, after := 1.0) -> float:
	if b == c or u == 0.0:
		return b
	var speed := (c - b) / span
	var start := tangent((b - a) / before, speed) * span
	var end := tangent(speed, (d - c) / after) * span
	var v := 1.0 - u
	return b + (c - b) * u * u * (3.0 - 2.0 * u) + u * v * (start * v - end * u)


static func sample(track: Array, phase: float) -> float:
	var last := track.size() - 1
	var t := clampf(phase,0.0,last)
	var i := floori(t)
	if i == last:
		return track[i]
	return segment(track[maxi(i - 1,0)],track[i],track[i + 1],track[mini(i + 2,last)],t - i)
