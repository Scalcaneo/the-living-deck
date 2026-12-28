extends RefCounted
## Lio's exposure sheet. Each plate stores
## ticks, pelvis x/y, spine + skull angle, far/near boot x/y/angle,
## far/near palm x/y, scarf-tip x/y (neck-relative). Feet stay at y=0.

const Curves := preload("res://art/cast/curves.gd")

const CLIPS := {
	"idle": [
		[9,0,-24,4,-2, 5,0,0,-6,0,0, 14,-28,6,-24, -20,6],
		[7,0,-24.5,5,-2, 5,0,0,-6,0,0, 14,-28,6,-24, -20,7],
		[6,0,-25,5,-1, 5,0,0,-6,0,0, 15,-29,6,-25, -19,8],
		[5,0,-25,5,0, 5,0,0,-6,0,0, 15,-29,6,-25, -18,8],
		[5,0,-24.8,4,0, 5,0,0,-6,0,0, 14,-29,6,-25, -19,7],
		[7,-0.5,-24.3,4,-1, 5,0,0,-6,0,0, 14,-28,6,-24, -19,6],
		[9,-0.5,-23.8,4,-2, 5,0,0,-6,0,0, 13,-27,5,-24, -20,5],
		[8,0,-23.8,4,-3, 5,0,0,-6,0,0, 13,-28,5,-24, -21,5],
	],
	"run": [
		[3,0,-21,19,6, 14,-1,-11,-14,-5,35, -10,-20,17,-33, -29,-3],
		[2,0,-19,20,8, 8,0,0,-16,-11,55, -12,-20,17,-31, -31,-5],
		[2,0,-22,18,5, 3,0,0,-10,-15,52, 0,-19,10,-26, -31,-2],
		[3,0,-24,17,2, -1.667,0,0,3,-11,22, 13,-26,-9,-21, -30,2],
		[3,0,-25,16,3, -8.917,0,0,13,-6,3, 18,-32,-14,-23, -28,3],
		[3,0,-21,18,5, -14,-5,35,14,-1,-11, 20,-34,-12,-20, -29,0],
		[2,0,-19,21,8, -16,-11,55,8,0,0, 19,-31,-11,-18, -31,-4],
		[2,0,-22,20,6, -10,-15,52,3,0,0, 12,-26,-6,-20, -32,-2],
		[3,0,-24,16,4, 3,-11,22,-1.667,0,0, -7,-22,10,-27, -31,2],
		[3,0,-25,16,3, 13,-6,3,-8.917,0,0, -14,-24,15,-32, -29,2],
	],
	"rise": [
		[2,0,-19,22,1, 7,0,0,-5,0,0, -6,-17,8,-24, -25,-3],
		[3,0,-26,13,-11, 8,-3,10,-5,-2,14, -9,-18,14,-42, -23,3],
		[4,0,-24,9,-17, 9,-10,19,-9,-2,25, -10,-25,15,-49, -22,10],
		[5,0,-23,6,-10, 9,-13,21,-10,-6,33, -11,-28,16,-48, -19,17],
	],
	"fall": [
		[4,0,-23,7,4, 10,-8,15,-9,-7,40, -12,-37,17,-43, -26,0],
		[6,0,-24,12,13, 11,-4,4,-8,-5,32, -14,-41,18,-36, -21,-12],
		[9,0,-24,12,17, 11,-2,-6,-6,-3,20, -13,-45,19,-37, -18,-17],
	],
	"land": [
		[1,0,-20,14,13, 9,0,0,-6,0,0, -10,-31,18,-24, -24,-10],
		[2,1,-15,29,19, 9,0,0,-6,0,0, -6,-22,15,-11, -30,-6],
		[2,1,-16,30,14, 9,0,0,-6,0,0, -4,-19,12,-11, -26,6],
		[2,0,-22,12,2, 9,0,0,-6,0,0, 6,-22,9,-17, -22,12],
		[2,0,-24,5,-2, 7,0,0,-6,0,0, 12,-27,7,-22, -21,10],
	],
	"dash": [
		[1,0,-20,31,11, 10,0,0,-8,0,0, -9,-14,17,-23, -27,-1],
		[1,0,-17.5,47,18, 13,0,0,-14,-3,22, -7,-17,26,-27, -33,-3],
		[2,-2,-15,62,22, 15,-2,3,-21,-4,39, -9,-18,33,-25, -41,-2],
		[2,-2,-15,61,19, 14,-3,7,-23,-6,40, -9,-19,32,-25, -39,1],
		[2,-1,-18,44,13, 12,-1,5,-19,-4,35, -8,-17,26,-26, -36,3],
		[1,0,-21,26,6, 11,0,0,-14,-3,23, -11,-18,17,-28, -32,1],
	],
	"act": [
		[2,1,-20,23,3, 9,0,0,-9,0,0, 4,-28,26,-24, -25,0],
		[2,2,-19,29,6, 9,0,0,-9,0,0, 7,-29,28,-23, -28,2],
		[2,2,-20,28,7, 9,0,0,-9,0,0, 8,-28,27,-21, -27,4],
		[3,1,-22,18,3, 9,0,0,-9,0,0, 10,-27,20,-20, -24,8],
		[4,0,-23,9,-2, 9,0,0,-9,0,0, 13,-27,11,-22, -21,9],
		[4,0,-24,4,-4, 9,0,0,-9,0,0, 15,-29,4,-28, -20,7],
		[4,-1,-24,0,-6, 9,0,0,-9,0,0, 14,-29,-4,-33, -19,6],
		[3,-2,-22,-7,-3, 9,0,0,-9,0,0, 14,-27,-12,-34, -18,8],
	],
	"hurt": [
		[2,-3,-23,-24,-17, 6,-1,-6,-9,0,0, 10,-39,-2,-24, -8,17],
		[3,-4,-22,-18,-16, 8,-1,-5,-9,0,0, 9,-38,2,-30, -11,14],
		[4,-3,-20,-6,1, 8,0,0,-9,0,0, 10,-35,4,-30, -16,11],
		[5,-2,-20,11,13, 8,0,0,-9,0,0, 11,-31,6,-25, -20,5],
	],
	"defeat": [
		[3,-4,-22,-19,-14, 8,0,0,-9,0,0, 10,-38,1,-30, -11,11],
		[4,-2,-17,0,1, 8,0,0,-9,0,0, 12,-25,3,-23, -13,9],
		[4,-1,-13,11,16, 8,0,0,-9,0,0, 14,-19,7,-15, -15,6],
		[3,0,-10,19,25, 10,0,0,-11,-3,40, 17,-13,10,-10, -16,7],
		[2,0,-9,29,32, 10,0,0,-11,-3,40, 17,-11,11,-5, -19,6],
		[3,0,-8,46,42, 10,0,0,-11,-3,40, 18,-7,14,-2, -18,9],
		[4,0,-7,55,56, 10,0,0,-11,-3,40, 19,-4,14,-2, -18,11],
		[5,0,-8,47,48, 10,0,0,-11,-3,40, 18,-6,14,-2, -16,12],
		[6,0,-8,49,52, 10,0,0,-11,-3,40, 18,-6,14,-2, -15,13],
		[9,0,-8,52,58, 10,0,0,-11,-3,40, 18,-6,14,-2, -15,14],
	],
	"relief": [
		[7,0,-21,16,12, 5,0,0,-6,0,0, 10,-22,6,-19, -18,9],
		[8,0,-23,7,4, 5,0,0,-6,0,0, 13,-28,6,-26, -18,8],
		[9,0,-25,2,-11, 5,0,0,-6,0,0, 15,-30,8,-34, -21,7],
		[9,0,-24,3,-5, 5,0,0,-6,0,0, 14,-29,7,-31, -22,5],
		[12,0,-23,6,2, 5,0,0,-6,0,0, 15,-28,7,-22, -20,6],
	],
	"reunion": [
		[5,0,-23,7,11, 8,0,0,-6,0,0, 10,-25,8,-24, -21,6],
		[5,0,-19,18,16, 12,0,0,-8,-1,12, 13,-21,10,-21, -24,4],
		[5,0,-14,24,16, 13,0,0,-10,-3,31, 13,-17,18,-18, -25,5],
		[5,0,-11,23,12, 13,0,0,-12,-4,42, 13,-15,25,-17, -23,8],
		[5,0,-11,20,9, 13,0,0,-12,-4,42, 13,-15,29,-18, -21,10],
		[5,0,-11,20,9, 13,0,0,-12,-4,42, 13,-15,30,-18, -20,10],
		[5,0,-11,20,7, 13,0,0,-12,-4,42, 13,-15,31,-19, -19,11],
		[5,0,-11,20,6, 13,0,0,-12,-4,42, 13,-15,31,-19, -19,10],
		[5,0,-11,21,6, 13,0,0,-12,-4,42, 13,-15,31,-19, -20,9],
		[5,0,-11,22,8, 13,0,0,-12,-4,42, 13,-15,31,-18.5, -21,9],
		[5,0,-10.5,23,10, 13,0,0,-12,-4,42, 13,-15,31,-18, -21,8],
		[5,0,-10.5,23,11, 13,0,0,-12,-4,42, 13,-15,31,-18, -22,8],
		[5,0,-11,22,11, 13,0,0,-12,-4,42, 13,-15,30.5,-18.5, -22,9],
		[5,0,-11.5,21,8, 13,0,0,-12,-4,42, 13,-15,30,-19, -21,10],
		[5,0,-11.5,20,6, 13,0,0,-12,-4,42, 13,-15,30,-19, -20,11],
		[5,0,-11,21,7, 13,0,0,-12,-4,42, 13,-15,30,-18.5, -20,10],
	],
}


static func _clip_tick(time: float, duration: float, progress: float, loop: bool) -> float:
	var tick := progress * duration if progress>=0 else time * 60.0
	# Round before wrapping. A clock a few ulps short of the seam must
	# sample the first pose, even after hundreds of repeats.
	if absf(tick - roundf(tick)) < 0.00001:
		tick = roundf(tick)
	return fposmod(tick,duration) if progress < 0 and loop else tick


static func phase(pose: String, time: float, beat: float, progress: float) -> float:
	if pose=="reunion":
		return clampf(beat - 1.0,0.0,15.0)
	var clip: Array = CLIPS[pose]
	var duration := 0.0
	for row in clip:
		duration += row[0]
	var tick := _clip_tick(time,duration,progress,pose in ["idle","run"])
	for i in clip.size():
		var span: float = clip[i][0]
		if tick < span:
			return i + maxf(0.0,tick) / span
		tick -= span
	return clip.size()-1


static func frame(pose: String, time: float, beat: float, progress: float) -> int:
	return floori(phase(pose,time,beat,progress))


static func sample(pose: String, cursor: float) -> Array:
	# Honor each exposure length. The two looping clips also share the tangent
	# across the seam, so the scarf never hesitates before an identical stride.
	var rows: Array = CLIPS[pose]
	var last := rows.size()-1
	var loop := pose in ["idle","run"]
	var i := floori(cursor)
	var value: Array = rows[i].duplicate()
	var u := cursor - i
	if u==0.0 or (i==last and not loop):
		return value
	var a: Array = rows[i-1 if i or loop else 0]
	var b: Array = rows[i]
	var c: Array = rows[(i+1)%rows.size()]
	var d: Array = rows[(i+2)%rows.size() if loop else mini(i+2,last)]
	for j in range(1,b.size()):
		value[j] = Curves.segment(a[j],b[j],c[j],d[j],u,a[0],b[0],c[0])
	return value


static func run_key(time: float, progress := -1.0) -> Array:
	# Anchor the sole at contact. The moving foot takes the trajectory in the
	# key drawing and the planted one travels backwards exactly at ground speed.
	var key := sample("run",phase("run",time,0,progress))
	var tick := _clip_tick(time,26.0,progress,true)
	var step := fposmod(tick,13.0)
	if step >= 3.0 and step <= 10.0:
		var boot := 5 if tick < 13.0 else 8
		key[boot] = 8.0 - (step - 3.0) * 145.0 / 60.0
		key[boot+1] = 0.0
		key[boot+2] = 0.0
	return key


static func blend(key: Array, to: Array, weight: float) -> void:
	for j in range(1,key.size()):
		key[j] = lerpf(key[j],to[j],weight)


static func airborne(pose: String, time: float, progress: float) -> Array:
	var current := sample(pose,phase(pose,time,0,progress))
	if pose=="fall" and progress>=0.0:
		# Carry the head, curled leg and ribbon over the apex before gravity
		# opens the arms. The feet remain pinned to the simulated root.
		blend(current,CLIPS.rise.back(),1.0-smoothstep(0.0,0.22,progress))
	return current
