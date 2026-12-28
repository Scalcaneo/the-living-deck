extends "res://art/fauna/brush.gd"
## The repaired forewing keeps its stepped notch as the stitch line turns.

const MIST := Color("#cbeec5")
const AQUA := Color("#8bdbbf")
const PEACOCK := Color("#338282")
const NIGHT := Color("#203f55")
const WAX := Color("#f2a64e")
const WOOL := Color("#f9dc92")
const LIFT := [0,2,6,10,7,4,1,3,6,4,1,-3,-5,-3,-1,-2]
const WING := [0.0,0.08,0.14,0.09,0.02,-0.12,-0.17,-0.03,0.08,0.19,0.02,-0.1,-0.05,0.04,0.07,0.02]
const COUNT := [0,1,0,1,3,6,1,6,2,0,3,6,4,3,2,1]
const TILT := [0.0,0.06,0.15,0.23,0.17,0.06,-0.02,-0.11,-0.18,-0.1,0.06,0.17,0.24,0.23,0.2,0.17]
const THREAD := [0.0,0.0,0.0,0.0,0.03,0.07,0.17,0.32,0.53,0.8,0.94,1.0,1.0,1.0,1.0,1.0]

func paint() -> void:
	var meet := pose == "reunion"
	var wrap := pose == "guard"
	var twist := pose == "explore"
	var lift := channel(LIFT) if meet else 4.0 * sin(3.2*t)
	# The final hold keeps the silk taut while the body floats over the cuff.
	if meet:
		lift += smoothstep(11.0,15.0,beat) * 1.7 * sin(3.2*t)
	var spread := channel(WING) if meet else 0.073 * sin(6.4*t+0.9)
	var count := channel(COUNT) if meet else 3.0 * sin(5.5*t)
	var tilt := channel(TILT) if meet else 0.046 * sin(3.2*t+0.72)
	var stitch := channel(THREAD) if meet else 0.0
	var local := Vector2(0.0, -87-lift)
	var palm := base * Vector2(32,-20)
	if twist:
		tilt += 0.28
	if wrap:
		spread += 0.36
	elif pose == "act":
		spread -= 0.28
	base *= Transform2D(-tilt*0.36, local)
	# Hind wings lag behind the front pair.
	var rear := spread + (channel(WING,0.4) - channel(WING) if meet else
		0.073 * (sin(6.4*t+0.42) - sin(6.4*t+0.9)))
	for side: int in [-1,1]:
		part(Vector2.ZERO,side*(rear*0.4-0.05),Vector2.ZERO,Vector2(side*(0.76 if wrap else 1.0),1))
		_hind()
	for side: int in [-1,1]:
		part(Vector2.ZERO,side*spread - tilt*0.5,Vector2.ZERO,Vector2(side*(0.82 if wrap else 1.0),1))
		_fore(side == -1)
	part(Vector2.ZERO,tilt)
	p([-10,2,[-19,16,-10,45,-1,55],[9,43,16,22,10,3]],GILT,3.2)
	p([3,13,[14,17,6,38,-1,48],[-5,39,2,37,3,13]],RUST,0)
	for i in 3:
		l([-10+i*2,22+i*9,[-7,28+i*9,3,28+i*9,10-i*2,22+i*9]],NIGHT,2.7)
	part()
	for side: int in [-1,1]:
		var tip := 32+count*side
		l([side*8,13,19*side,31,tip*side,25],INK,4.6)
		l([side*8,13,19*side,31,tip*side,25],WAX,1.75)
		l([side*8,20,13*side,39,18*side,43],NIGHT,3.8)
	# Forelegs find the missing loops, then catch the cuff.
	var claw := Vector2(27,16-2.0*count).lerp(Vector2(35,51+lift), stitch)
	l([-8,8,-26,13,-13,23+count],INK,4.6)
	l([-8,8,-26,13,-13,23+count],WOOL,1.6)
	l([9,11,25,21,claw.x,claw.y],INK,5.4)
	l([9,11,25,21,claw.x,claw.y],GILT,2)
	if meet and stitch > 0.0:
		# Keep the last loop in hand coordinates so the moth can hover.
		palm = base.affine_inverse() * palm
		var end := claw.lerp(palm,stitch)
		var spool := smoothstep(0.0,0.35,stitch)
		var tail := Vector2(-13,23+count).lerp(end,spool)
		l([claw.x,claw.y,[40+17*spool,47-35*spool,5+52*spool,lerpf(50,end.y+8,spool),tail.x,tail.y]],PALE.lerp(GILT,spool),1.8+spool*0.6)
		if spool>0.01:
			l([end.x,end.y,[end.x-15*spool,end.y-8*spool,end.x-7*spool,end.y-19*spool,end.x+9*spool,end.y-13*spool]],GILT,2.4)
	elif twist or pose == "act":
		l([claw.x,claw.y,[40,45,99,3,78,-19],[53,-46,30,-7,97,17]],GILT,2.8)
	else:
		l([claw.x,claw.y,[40,47,5,50,-13,23+count]],PALE,1.8)
	part(Vector2(4,-9),tilt*0.4)
	_head(count,meet)

func _hind() -> void:
	p([3,0,62,-4,[83,5,76,32,61,38],57,35,[50,50,44,45,39,54],[27,67,49,68,39,78],[19,67,22,50,25,41],[10,40,5,26,3,0]],NIGHT,3.6)
	p([9,4,68,2,[73,9,71,24,61,29],54,26,[52,37,46,40,40,39],[28,43,31,60,32,64],[24,57,32,40,30,34],[18,36,14,23,9,4]],TIDE,0)
	p([11,0,67,3,56,18,48,17,45,24,35,21,30,29,24,27],MIST,0)
	l([10,7,36,30,34,43],PEACOCK,2.1)
	l([23,4,49,21,51,29],PEACOCK,1.8)
	for i in 3:
		o(49+i*9,40-i*6,2,3.2,GILT,0,0.45)
	o(35,23,8,10,INK,1.8,-0.6,PALE)
	o(35,23,4.5,6,WAX,0,-0.6)
	o(34,22,2,3,PALE,0,-0.6)
	l([34,46,[23,66,40,67,39,74]],GILT,1.7)

func _fore(repaired: bool) -> void:
	var border := [4,7,[-2,-27,50,-72,91,-67],[97,-61,97,-54,95,-48]]
	if repaired:
		border.append_array([84,-42,90,-39,84,-32,92,-27])
	border.append_array([[90,-4,86,0,75,10],70,7,[58,17,44,20,38,12],25,16,17,11,11,14])
	p(border,NIGHT,3.6)
	p([7,4,[3,-19,46,-61,87,-62],[82,-48,77,-33,78,-15],65,-3,55,-4,49,1,31,-1,26,5],MIST,0)
	p([14,-12,[27,-40,67,-55,85,-59],69,-40,70,-23,57,-11,51,-14,33,-6],TIDE,0)
	p([17,-6,[36,-20,53,-50,84,-57],70,-43,66,-22,61,-17,44,-13],PEACOCK,0)
	p([16,2,31,-1,43,2,53,0,55,3,68,1,80,-12,74,2,64,6,58,5,48,10,42,7,27,10],AQUA,0)
	l([13,-11,[34,-44,72,-55,88,-60]],PALE,2.4)
	l([20,-8,69,-43,77,-45],NIGHT,1.8)
	l([16,-4,61,-17,73,-16],PEACOCK,1.8)
	l([26,1,50,-8,65,-3],PEACOCK,1.8)
	for i in 5:
		o(34+10*i,12-i*1.8,1.6,2.5,PALE,0,-0.44)
	for i in 3:
		l([76+i*3,-35-i*7,80+i*3,-34-i*7],PALE,1.6)
	# A bright crescent in each dark eyespot.
	o(49,-25,16,19,NIGHT,2.4,0.9,MIST)
	o(49,-25,13.4,16.5,GILT,0,0.9)
	o(50,-24,10.3,13.4,RUST,0,0.9)
	o(52,-25,8.5,10.5,INK,0,0.9)
	o(55,-26,4.5,3.2,PALE,0,-0.7)
	o(46,-22,1.7,1.7,TIDE)
	if repaired:
		p([89,-25,85,-13,74,-4,61,-7,64,-27,73,-38,82,-37,78,-30],RUST,2.2)
		p([65,-13,66,-24,75,-31,79,-19,72,-11],WAX,0)
		for i in 3:
			l([59+i,-9-i*7,67+i,-8-i*7],PALE,2.1)
			l([65+i*7,-10,66+i*7,-2-i*2],PALE,1.8)
		l([65,-35,71,-30],PALE,2)
		l([72,-41,75,-33],PALE,2)
	else:
		p([83,-41,86,-22,81,-12,80,-25],GILT,0)
		o(87,-49,1.8,3.6,GILT)

func _head(count: float, meet: bool) -> void:
	for side: int in [-1,1]:
		var lean := 2*sin(t*4.0+side)
		l([side*6,-13,[side*9,-39,side*16+lean,-63,side*33+lean,-61]],INK,3.5)
		l([side*6,-13,[side*9,-39,side*16+lean,-63,side*33+lean,-61]],GILT,1.5)
		for j in 5:
			var a := side*(14+j*3)+lean
			var b := -42-j*4
			l([a+5*side,b+5,a,b,a-3*side,b-8+j],GILT,1.8)
		o(side*33+lean,-61,3,3,GILT,1.3)
	p([-18,3,-24,0,-22,12,-27,15,-15,20,-14,25,-9,23,-4,29,1,24,8,26,15,18,24,14,20,7,24,2,17,-1,10,-7,-13,-7],WAX,3)
	p([-14,3,-17,12,-10,10,-7,19,-4,14,1,19,9,15,12,12,19,10,15,3],WOOL,0)
	p([-10,6,[-23,4,-19,-22,-10,-20],-6,-26,-2,-23,6,-27,7,-22,[21,-24,25,1,14,7],[4,14,-4,12,-10,6]],NIGHT,2.9)
	p([-11,-14,-7,-18,-5,-16,3,-21,4,-16,8,-18,13,-14,7,-14,1,-9,-4,-14],PALE,0)
	for side: int in [-1,1]:
		var x := 2+10*side
		var h := blink(0.5)
		if meet:
			h = lerpf(h,0.28,smoothstep(4.1,6.0,count))
		o(x,-3,6,7.6*h,GILT,1.7)
		o(x+1,-3,4.4,6.8*h,INK)
		if h>0.5:
			o(x+2,-6,2,2,SHINE)
	l([0,3,2,6,4,3],WOOL,1.6)
