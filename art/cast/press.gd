extends "res://art/cast/ink.gd"
## The director and her folding heron press. All joints in 160-high local space.

const COPPER := Color("d8834a")
const ENAMEL := Color("f5e7c3")
const FOG := Color("b2cec3")
const STEEL := Color("58838b")
const ROSE := Color("ecb387")
const VELVET := Color("472d46")
const BEACON := Color("d6fa87")
# Reference sheet sample counts. The live rig samples continuous curves.
const BEATS := {
	"idle": 12, "breath": 12, "fire": 6, "delay": 9, "delayed_fire": 5,
	"recover": 9, "crease": 14, "slam": 11, "open": 36, "hurt": 4, "close": 12, "defeat": 25,
}


static func settle(t: float) -> float:
	return smoothstep(0.0,1.0,t)


static func pulse(t: float, peak: float, end: float) -> float:
	return smoothstep(0,peak,t) * (1.0-smoothstep(peak,end,t))


static func joints(pose: String, time: float, progress: float) -> Dictionary:
	var t := clampf(progress,0.0,1.0)
	var air := sin(time * 2.88)
	var shift := Vector2(0,air * 1.2)
	var head := Vector2(-12,-147 + air * 2)
	var tilt := -3.0 + air * 3
	var dip := 0.0
	var wing := 2 + air * 2
	var fan := 0.0
	var lower := Vector2(-26,-56 + air * 2)
	var upper := Vector2(-16,-65 + air)
	var fingers := 0.15
	var open := 0.0
	var aperture := 0.0
	var split := 0.0
	var latch := 0.0
	var jaw := 0.0
	var reach := 0.0
	var wrist := 0.0
	match pose:
		"breath","fire","delay","delayed_fire","recover":
			# All five segments pass through the same loaded pose. The blades
			# trail the impact and the index finger alone holds the last pin.
			var breath := t if pose=="breath" else 1.0
			var inhale := settle(breath/0.8)
			var align := settle(breath*2.5)
			var spread := settle((breath-0.34)/0.66)
			var tension := 1.0
			var recoil := 0.0
			var held := 0.0
			if pose=="fire" or pose=="delayed_fire":
				recoil = pulse(t,0.23,0.84)
				fan = pulse(t,0.38,0.88)
			if pose=="delay":
				held = settle(t*4.0)
			elif pose=="delayed_fire":
				held = 1.0-settle(t*4.0)
				tension = 1.0-smoothstep(0.28,0.84,t)
			elif pose=="recover":
				tension = 1.0-settle(t)
			shift += Vector2(3+recoil*3,-4)*inhale*tension
			head += Vector2(3-recoil*8,-5+recoil*5)*inhale*tension
			tilt += (8-recoil*13-held*17)*inhale*tension
			wing -= (20*inhale+fan*7)*tension
			dip += (8*inhale-recoil*5)*tension
			lower = lower.lerp(Vector2(-22,-67),align*tension)
			upper = upper.lerp(Vector2(-22,-79),align*tension)
			lower += (Vector2(-5,3)*spread + recoil*Vector2(5,5))*tension
			upper += (Vector2(-7,-3)*spread - recoil*Vector2(9,-3))*tension
			upper = upper.lerp(Vector2(-36,-78),held)
			fingers = lerpf(fingers+(0.85*spread-0.65*recoil)*tension,0.08,held)
			split = held
			jaw = (spread*5+recoil*8+held*3)*tension
		"crease","slam":
			# The last part of the windup covers the distance to the floor,
			# so the palms have made contact on the exact crease tick.
			var down := t if pose=="crease" else 1.0
			var up := t if pose=="slam" else 0.0
			var crouch := settle(down*1.4)
			var brace := smoothstep(0.5,0.84,down)
			var strike := smoothstep(0.87,1.0,down)
			var release := smoothstep(0.13,0.96,up)
			var squat := 1.0-release
			shift += Vector2(-7*crouch-3*strike,22*crouch+10*strike)*squat
			head += Vector2(-14*crouch-2*strike,24*crouch+25*strike)*squat
			tilt -= 15*(crouch+strike)*squat
			dip -= (17*crouch+8*strike)*squat
			wing -= (30*crouch+17*strike)*squat
			fan = pulse(up,0.11,0.51)
			var low := Vector2(-25,-30)+Vector2(-8,-12)*brace
			var high := Vector2(-24,-40)+Vector2(-8,-12)*brace
			lower = lower.lerp(low.lerp(Vector2(-26,-7),strike),crouch*squat)
			upper = upper.lerp(high.lerp(Vector2(-25,-16),strike),crouch*squat)
			fingers = lerpf(fingers,0.4*(1.0-brace)+0.1*strike,crouch*squat)
			wrist = crouch*squat
			reach = strike
		"defeat":
			var turn := settle((t-0.3) / 0.25)
			var release := settle((t-0.55) / 0.45)
			reach = settle(t / 0.34)
			latch = turn
			open = 1.0 - reach + release
			aperture = open
			dip = 5-28*reach+release*11
			shift += Vector2(4,-2).lerp(Vector2(-2,5),reach) + Vector2(-7,18)*release
			head += Vector2(10,-2).lerp(Vector2(8,3),reach) + Vector2(18,29)*release
			tilt += 13*(1.0-reach)-12*turn-11*release
			wing -= 20*(1.0-reach)-34*release
			upper = Vector2(24,-49+air).lerp(Vector2(0,-57),reach) + Vector2(1,1)*turn + Vector2(16,22)*release
			lower = Vector2(-24,-47+air*2).lerp(Vector2(-15,-62),reach) + Vector2(-4,5)*turn + Vector2(-11,21)*release
			fingers = 0.72 - reach * 0.67 + release * 0.35
	# The hands and shoulder hinges clear the armor before the vulnerable
	# window. The bright center still switches on and off at the rule boundary.
	if pose in ["slam","open","hurt","close"]:
		var clear := 1.0
		var flinch := pulse(t,0.19,1.0) if pose=="hurt" else 0.0
		if pose=="slam":
			clear = smoothstep(0.57,1.0,t)
			aperture = smoothstep(0.81,1.0,t)
		elif pose=="close":
			clear = 1.0-smoothstep(0.08,0.76,t)
			aperture = 1.0-smoothstep(0.0,0.19,t)
		else:
			open = 1.0
			aperture = 1.0
		dip += (5+8*flinch)*clear
		shift += Vector2(4+flinch*4,-2+flinch*2)*clear
		head += Vector2(10+flinch*9,-2)*clear
		tilt += (13+flinch*8)*clear
		wing -= (20-flinch*9)*clear
		upper = upper.lerp(Vector2(24+flinch*4,-49+air),clear)
		lower = lower.lerp(Vector2(-24,-47+air*2),clear)
		fingers = lerpf(fingers,0.72,clear)
	return {"shift":shift,"head":head,"tilt":tilt,"dip":dip,"wing":wing,"fan":fan,
		"lower":lower,"upper":upper,"fingers":fingers,"open":open,"aperture":aperture,
		"latch":latch,"reach":reach,"wrist":wrist,"split":split,"jaw":jaw}


func draw(c: CanvasItem, foot: Vector2, size: float, time: float, pose: String, progress: float) -> void:
	begin(c,foot,size / 160.0,1)
	var j := joints(pose,time,progress)
	var body: Vector2 = j.shift
	var mount := Vector2(19,-80) + body
	var plate := Vector2(-3,-62) + body
	var open: float = j.open
	var released: bool = pose == "defeat"
	_mantle(body)
	_wing(mount,j.wing,j.fan)
	_legs(body)
	_heron(mount,j.head,j.tilt,j.jaw,j.latch)
	if not released:
		_arm(body + Vector2(-12,-79),j.lower,false,j,pose)
	_coat(body)
	_director(body + Vector2(-7,-88),j.dip,pose,time)
	_plate(plate,j.aperture,j.latch,open>=1.0 and not released)
	if released:
		# The far hand braces the shell while the near hand removes the catch.
		_arm(body + Vector2(-12,-79),j.lower,false,j,pose)
		if j.latch >= 1.0:
			var ring: Vector2 = j.upper + Vector2(-4,-5).lerp(Vector2(-14,-11),open)
			at(ring,70)
			_clasp()
			ink([2,0,12,-7],NAVY,4)
			ink([2,0,12,-7],BRASS,2.3)
	_arm(body + Vector2(13,-80),j.upper,true,j,pose)
	end()


func _bolt(x: float, y: float, r: float, accent := JADE) -> void:
	dot(x,y,r,BRASS,1.1)
	dot(x,y,r * 0.72,accent,0.45)
	cut([x,y-r*0.6,x+r*0.4,y,x,y+r*0.6,x-r*0.4,y],SUN)


func _mantle(body: Vector2) -> void:
	at(body + Vector2(4,-81),0,1,(81.0 - body.y)/81.0)
	cut([-12,0,16,-1,[31,17,30,64,50,77],27,74,29,79,0,75,-23,78,-17,56],VELVET,1.7)
	cut([8,21,23,29,[26,54,32,69,44,75],20,70],PLUM)
	ink([26,51,34,68,42,74],MADDER,1.3)


func _wing(mount: Vector2, angle: float, fan: float) -> void:
	# Nested, independently pinned printing blades.
	for i in range(7):
		var pivot := mount + Vector2(2,-7).rotated(deg_to_rad(angle))
		var blade_angle := angle + 3 - i * (7+0.8*fan)
		var tip := Vector2(24,68).rotated(deg_to_rad(blade_angle))
		# Retract the printing blade into its socket before it reaches the ground.
		var scale := minf(1.0 - i * 0.063, (-pivot.y - 3.0) / maxf(1.0,tip.y))
		at(pivot,blade_angle,scale,scale)
		cut([-9,-2,-8,22,[0,42,11,56,24,68],[29,46,23,12,10,1]],FOG if i % 2 else ENAMEL,1.4)
		cut([-7,16,8,24,23,65,[11,54,2,40,-7,16]],STEEL)
		cut([10,16,17,20,22,51,19,45],SNOW)
		ink([9,24,18,43,19,39],NAVY,0.85)
		ink([11,31,19,48,20,44],BRASS,1.3)
		cut([5,8,16,12,18,19,7,17],MADDER,0.6)
	at(mount,angle)
	cut([-7,-20,10,-22,[25,-15,32,5,35,17],24,9,25,20,14,11,11,22,-5,10],ENAMEL,1.5)
	cut([11,-18,21,-11,29,7,17,-3],FOG)
	cut([-7,-9,6,-12,14,5,11,17,5,8,-5,5],STEEL)
	ink([4,-19,14,-8,21,8],BRASS,1.4)
	_bolt(4,-6,6.5)


func _legs(body: Vector2) -> void:
	for side in [-1,1]:
		at()
		var heel := Vector2(side * 13,-6)
		var hip := Vector2(side * 6,-48) + body
		var knee := hinge(hip,heel,23,-1)
		knee.y = minf(knee.y,-7.0)
		taper(hip,knee,14,10,SLATE,1.7)
		taper(knee,heel,9,5,FOG,1.6)
		_bolt(knee.x,knee.y,5)
		at(heel)
		cut([-4,-6,3,-6,5,5,-12,5,-8,2,-4,1],CLOTH,1.5)
		cut([-4,-5,2,-5,1,-2,-4,-2],BRASS)
		ink([-10,4,4,4],SUN,1)


func _heron(mount: Vector2, head: Vector2, tilt: float, jaw: float, latch: float) -> void:
	# The neck remains attached at both pivots as the shoulders sink.
	at()
	var nape := head + Vector2(14,0).rotated(deg_to_rad(tilt))
	var elbow := mount.lerp(nape,0.53) + Vector2(25 + 4 * latch,-4)
	taper(mount,elbow,21,13,FOG,1.8)
	taper(mount + Vector2(-5,0),elbow + Vector2(-3,0),8,4,STEEL)
	taper(elbow,nape,15,8,ENAMEL,1.8)
	taper(elbow + Vector2(-1,3),nape + Vector2(0,2),6,3,STEEL)
	band(elbow.lerp(nape,0.26),elbow.lerp(nape,0.4),13,BRASS,0.6)
	band(elbow.lerp(mount,0.37),elbow.lerp(mount,0.46),16,MADDER,0.6)
	_bolt(elbow.x,elbow.y,8)
	_bolt(nape.x,nape.y,5.5)
	at(head,tilt-jaw)
	cut([-56,5,-10,4,5,2,-7,8,-17,7],CAMEL,1.3)
	ink([-44,5,-15,5],BRASS,1)
	at(head,tilt)
	cut([-15,0,[-9,-13,2,-13,12,-8],[25,-7,30,-13,46,-14],29,-8,43,-8,23,-4,30,0,15,-1,8,6,-7,8],ENAMEL,1.6)
	cut([0,-9,10,-7,20,-5,12,-4,15,-2,2,-4],FOG)
	cut([-13,0,-3,-4,12,-2,6,3,-9,4],CLOTH)
	cut([-60,5,-16,-3,-7,0,-13,4],BRASS,1.2)
	cut([-55,4,-16,-2,-13,0],SUN)
	ink([-22,-1,-19,1],CAMEL,1)
	ink([-19,-1,-16,1],CAMEL,1)
	dot(-4,-1,3.9,MADDER,1)
	dot(-5,-1,1.75,SUN)
	dot(-5,-1,0.9,NAVY)
	ink([-12,0,1,-6,10,-6],SNOW,1.5)


func _coat(body: Vector2) -> void:
	at(body)
	cut([-9,-92,8,-93,19,-79,13,-53,19,-37,0,-35,-19,-35,-12,-58,-19,-82],CLOTH,1.8)
	cut([-5,-86,13,-88,13,-61,5,-45,-15,-55,-15,-78],MADDER)
	cut([4,-83,11,-87,8,-59,6,-53,-7,-65],PLUM)
	ink([-16,-80,-5,-77,8,-81,14,-86],SUN,1.6)
	for side in [-1,1]:
		at(body + Vector2(side * 4,-47),0,side,(47.0 - body.y)/47.0)
		cut([-5,2,12,-6,18,11,18,27,26,37,16,35,19,41,-4,35],PLUM,1.6)
		cut([-4,4,7,1,7,23,14,37,-3,33],MADDER)
		cut([9,3,14,8,16,26,23,35,14,29],STEEL)
		ink([-3,4,-1,31,10,35],BRASS,1.3)
		ink([6,8,3,26,9,31],SCARLET,1.1)
		cut([4,21,7,27,5,29,3,26],SUN)
	at(body)
	cut([-17,-45,-10,-53,10,-53,16,-43,0,-39],ENAMEL,1.2)
	ink([-15,-44,0,-48,12,-44],BRASS,2)
	# Stiff upright collar.
	cut([-17,-91,-4,-84,15,-99,12,-85,6,-78,-9,-77],VELVET,1.5)
	ink([-15,-89,-4,-83,13,-97],BRASS,1.6)


func _director(chin: Vector2, angle: float, pose: String, time: float) -> void:
	at(chin,angle)
	dot(11,-19,8.1,FOG,1.2)
	ink([9,-25,13,-22,15,-17],STEEL,1)
	cut([-9,-16,-3,-23,9,-21,15,-16,9,-8,7,-3,5,5,-1,5,1,-6],STEEL,1.2)
	cut([-10,-15,-3,-20,6,-16,6,-7,0,-2,-2,0,-7,-1,-8,-6,-12,-7,-10,-10],ROSE,1.15)
	cut([1,-14,5,-12,4,-7,0,-2,-6,-1,-2,-4],COPPER)
	ink([-9,-13,-4,-14,-1,-13],NAVY,1.15)
	ink([-9,-10,-4,-11,-2,-12],NAVY,1.35)
	if pose not in ["hurt","defeat"] and fmod(time,3.2) > 0.09:
		dot(-7.5,-9.8,1.1,NAVY)
		dot(-7.8,-10.1,0.32,SUN)
	ink([-9,-7,-6,-7.3],CAMEL,0.7)
	ink([-7.8,-4,-4.7,-4],PLUM,1.2)
	cut([-11,-14,[-12,-23,-3,-28,7,-23],13,-17,9,-7,5,-10,4,-14,[0,-14,-4,-15,-5,-18]],ENAMEL,1.1)
	cut([-4,-20,4,-23,11,-18,9,-11,5,-16],FOG)
	ink([-9,-18,-4,-21,3,-19,8,-15],STEEL,0.9)
	ink([7,-16,15,-29],BRASS,1.6)
	cut([12,-25,14,-32,19,-34,17,-28],MADDER,1)
	dot(5,-7,1.9,BRASS,0.7)
	cut([5,-6,8,-2,5,3,3,-2],SCARLET,0.85)


func _plate(center: Vector2, opened: float, latch: float, live: bool) -> void:
	at(center)
	cut([-17,-15,-1,-23,17,-15,20,3,13,17,0,24,-15,15,-19,-2],CLOTH,1.6)
	dot(0,0,16,STEEL,1)
	if live:
		dot(0,0,22,Color("d6fa8733"))
		dot(0,0,16,BEACON,1)
		dot(0,0,13,CLOTH)
		dot(0,0,10,JADE)
		cut([0,-11,7,0,0,11,-7,0],BEACON,1.2)
		cut([0,-9,5,0,0,7,0,1,-5,0],SNOW)
		for side in [-1,1]:
			at(center,0,1,side)
			cut([-5,18,5,18,0,14],BEACON)
	for side in [-1,1]:
		at(center + Vector2(side * 15 * opened,4 * latch),side * (-15 * opened - 8 * latch),side,1)
		cut([-0.3,-19,10,-17,17,-10,18,5,13,14,0,22],FOG,1.45)
		cut([1,-15,7,-14,14,-8,9,-3,1,4],ENAMEL)
		cut([3,17,5,6,17,-3,14,6],STEEL)
		ink([2,9,11,-1,14,-6],BRASS,1.4)
		ink([2,13,11,3],NAVY,0.8)
		dot(9,-9,1.6,BRASS,0.45)
	if opened < 0.72 and latch < 1:
		at(center,latch * 70)
		_clasp()


func _clasp() -> void:
	_bolt(0,0,6,MADDER)
	ink([-8,0,8,0],NAVY,2.4)
	ink([-7,0,7,0],BRASS,1.5)


func _arm(shoulder: Vector2, hand: Vector2, near: bool, j: Dictionary, pose: String) -> void:
	var elbow := hinge(shoulder,hand,21,1)
	var outside := smoothstep(-10.0,12.0,hand.x)
	elbow = elbow.lerp(shoulder.lerp(hand,0.55) + Vector2(9,2),outside)
	if pose == "defeat" and near:
		elbow += Vector2(10,-4)*j.reach
	if pose == "defeat" and not near:
		elbow = elbow.lerp(shoulder.lerp(hand,0.5) + Vector2(-12,-2),j.reach)
	var joint := elbow.lerp(hand,0.78)
	at()
	taper(shoulder,elbow,13,10,VELVET if near else CLOTH,1.4)
	taper(elbow,hand,11,6,MADDER if near else PLUM,1.5)
	band(joint,hand,9,FOG,1.1)
	_bolt(elbow.x,elbow.y,6,PLUM if near else JADE)
	at(shoulder)
	cut([-11,0,-5,-8,4,-10,11,-4,16,5,8,3,8,10,1,4,-4,5],ENAMEL if near else STEEL,1.3)
	_bolt(1,-2,4.8)
	var tilt := lerpf(7.0 if near else -16.0,65.0,outside)
	if pose=="defeat":
		tilt = lerpf(tilt,48*j.latch if near else -180.0,j.reach)
	elif pose in ["crease","slam"]:
		tilt = lerpf(tilt,-32*(1.0-j.reach),j.wrist)
	var skin := SUN if near else BRASS
	at(hand,tilt)
	cut([4,-3,-4,-5,-8,-2,-6,4,2,4],skin,1.2)
	ink([3,-3,2,3],CAMEL,1.2)
	for i in 4:
		var offset := (i - 1.5) * 1.9
		var angle: float = tilt - (i - 1.5) * 24 * j.fingers
		var held: bool = i == 0 and near and j.split > 0
		if held:
			angle += 53 * j.split
		var length: float = 6 + j.fingers * 4 - absf(i - 1.5)
		if held:
			length += 10 * j.split
		at(hand + Vector2(-5,offset).rotated(deg_to_rad(tilt)),angle)
		cut([0,-1.2,-length,-1.4,-length-1,-0.3,-length,1,0,1.2],SCARLET if held else skin,0.75)
		if held:
			dot(-length-1,0,3,MADDER,1,SUN)
			dot(-length-1.5,-0.5,1.15,SUN)
