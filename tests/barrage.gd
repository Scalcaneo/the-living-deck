extends SceneTree
## Test one isolated cycle without player collisions. Count projectile births,
## including split shards, even when the parent later leaves the viewport.
const Game := preload("res://rules/game.gd")
var failures := 0

func check(ok:bool, message:String):
	if not ok:
		push_error(message)
		failures+=1

func births(phase:int, long_tell:bool) -> int:
	var g:=Game.new()
	g.s.longer=long_tell
	g.practice(phase)
	var total:=0
	var s:=g.s
	for t in g.score().cycle:
		s.t=t
		var before:int=s.shots.size()
		var timing:=g.score()
		if t==timing.warn:
			g._lock_lanes()
		Game.Tour.volley(s,timing)
		g._motion()
		total+=s.shots.size()-before
		s.shots=s.shots.filter(func(b): return b.x>=0 and b.x<=640 and b.y>=0 and b.y<=320)
	return total

func _init():
	for phase in range(5,15):
		var normal:=births(phase,false)
		var assisted:=births(phase,true)
		check(normal>=50 and assisted==normal,"Unexpected barrage density in phase %d"%phase)
	for phase in range(11,15):
		var g:=Game.new()
		g.practice(phase)
		var first:=g.score()
		var animal:int=first.animal
		g.s.seals=first.need-1
		g.s.t=first.cycle
		check(g.score().animal==animal and g.score().slot==0, "Rotation lost an unpaid seal")
		g.s.t+=g.score().due
		g.s.selected=animal
		g.tick({"use":true})
		check(g.s.seals==first.need,"Rotated counter did not complete chain")
	for phase in range(1,15):
		var g:=Game.new()
		g.practice(phase)
		var m:=g.score()
		g.s.t=m.start
		g.s.ink=0
		for i in 3:
			g.s.shots=[{"kind":"mark","x":540,"y":265,"vx":240,"vy":0}]
			g.tick()
		check(g.s.hits==0 and g.s.ink==1,"Closed armor must give ink and take no damage")
		g.practice(phase)
		m=g.score()
		g.s.t=m.due
		g.s.selected=(m.animal+1)%3
		g.tick({"use":true})
		check(g.s.hearts==3 and g.s.seals==0 and g.s.last_hit==Game.Tour.IMPACT[m.animal],
			"Wrong animal bypassed seal in phase %d"%phase)
		g.practice(phase)
		m=g.score()
		g.s.t=m.due
		g.s.selected=m.animal
		g.s.shots=[{"kind":"pin","x":270,"y":294,"vx":-140,"vy":0}]
		g.tick({"use":true})
		check(g.s.hearts==4 and g.s.seals==1 and g.s.ink==5 and g.s.shots.is_empty(),
			"Counter did not erase incoming bullet and refund ink")
	print("Barrage • 14 phases, closed armor, rotations, ability timing, clear and refill. Failures ",failures)
	quit(int(failures>0))
