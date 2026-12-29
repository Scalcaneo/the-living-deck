extends SceneTree

class GlintProbe extends "res://ui/pen.gd":
	var shapes := 0
	var failed := 0

	func cut(points, _color):
		shapes += 1
		if Geometry2D.triangulate_polygon(PackedVector2Array(points)).is_empty():
			failed += 1


func _init():
	# Exercise both fading ends of the paired flashes on the cover cards.
	var probe = GlintProbe.new()
	for i in range(1, 10001):
		var f = i / 1000000.0
		for x in [-100, 100]:
			for phase in [f, 1 - f]:
				probe.glint(x, lerpf(-129, 129, phase), 5.5 * sin(PI * phase))
	var count = probe.shapes
	var failed = probe.failed
	probe.free()
	if count == 0 or failed != 0:
		push_error("Cover glints failed triangulation for %d of %d shapes" % [failed, count])
		quit(1)
		return
	print("PASS • both edges of 40,000 fading glints")
	var draw = preload("res://ui/motion.gd").new()
	for slow in [false,true]:
		var state = {"phase":"duel","t":0}
		for step in range(1,26):
			var old_tick = state.t
			var feet = Vector2(old_tick*3.0,264)
			if not slow or step%4!=0:
				state.t+=1
			draw.record(true,old_tick,feet,state)
			for sub in 4:
				var fraction = sub*.25
				draw.phase(fraction,slow,step%4)
				var expected = (step-1+fraction)*(.75 if slow else 1.0)
				var p = draw.position(Vector2(state.t*3,264))
				assert(abs(p.x-expected*3)<.0001 and p.y==264)
			assert(state.t==ceili(step*(.75 if slow else 1.0)))
		draw.record(false,0,Vector2.ZERO,state)
		assert(draw.position(Vector2(270,310))==Vector2(270,310))
	var path = preload("res://ui/motion.gd").Orbit.new()
	assert(path.follow(5,0,true)==5)
	assert(path.follow(0,1,false)==5)
	assert(path.follow(0,7,false)==5.5)
	assert(path.follow(4,7,false)==5.5)
	assert(path.follow(4,19,false)==4)
	assert(path.follow(0,20,true)==0)
	print("PASS • continuous position across 200 fractional frames and a discontinuous restart")
	quit()
