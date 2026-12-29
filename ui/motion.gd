extends RefCounted
## Interpolate only drawing coordinates. Timing, contacts, save data and input
## always use the most recent complete rules tick.
var previous := Vector2.ZERO
var older := Vector2.ZERO
var time_back := 0.0
var sampled := false

func record(was_duel:bool,tick:int,feet:Vector2,state:Dictionary):
	if not was_duel or state.phase not in ["duel","lesson"] or state.t<tick or state.t>tick+1:
		sampled = false
		return
	if state.t==tick:
		return
	older = previous if sampled else feet
	previous = feet
	sampled = true

func phase(fraction:float,slow:bool,quarter:int):
	# The slow clock advances on callbacks 1, 2 and 3, then holds on 4.
	# Carry its fractional remainder across the hold instead of repeating a pose.
	time_back = (1.0-fraction)*.75+quarter*.25 if slow else 1.0-fraction

func position(now:Vector2) -> Vector2:
	if not sampled:
		return now
	if time_back>1.0:
		return previous.lerp(older,time_back-1.0)
	return now.lerp(previous,time_back)

## Unit positions on the six-stop ring. Keep the shortest arc across 5 → 0
## and retarget from the current drawing if another input arrives mid-move.
class Orbit:
	var start := 0.0
	var finish := 0.0
	var began := -1.0
	var progress := 1.0

	func follow(stop:float, now:float, snap:bool) -> float:
		if snap or began<0 or now<began-1.5:
			start = stop
			finish = stop
			began = now
		progress = 1.0 if start==finish else clampf((now-began)/12.0,0.0,1.0)
		var pos = lerpf(start,finish,smoothstep(0.0,1.0,progress))
		var change = wrapf(stop-finish,-3.0,3.0)
		if not is_zero_approx(change):
			start = pos
			finish += change
			began = now
			progress = 0
		return pos
