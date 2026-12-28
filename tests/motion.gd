extends SceneTree

func _init():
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
