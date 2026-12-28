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
	print("PASS • continuous position across 200 fractional frames and a discontinuous restart")
	quit()
