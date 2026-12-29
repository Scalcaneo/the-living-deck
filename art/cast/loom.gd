extends "res://art/cast/keeper.gd"
## An eight-legged tapestry engine. Counterweighted shuttles climb on two
## strands drawn between the front spurs. The other six feet stay planted.
const MULBERRY := Color("3a2348")
const HEATHER := Color("744070")
const ORCHID := Color("a36095")
const BLUSH := Color("ff99a5")
const SILK := Color("f6d8c2")


func paint() -> void:
	var body := Vector2(-5-5*strike+3*flinch,-64+breath*2-6*draw_back+6*strike+12*fall)
	var head := body+Vector2(-26+6*draw_back-8*strike,-33+3*breath+5*fall)
	_lace(body)
	for i in [0,1,2,3]:
		_leg(body,i)
	_abdomen(body+Vector2(17,-39))
	at(body)
	cut([-33,-17,-8,-31,26,-25,40,1,21,32,-5,35,-30,12],MULBERRY,2.4)
	for i in [4,5,6,7]:
		_leg(body,i)
	_face(head)
	seal(SOCKET+Vector2(2*breath,breath+2*strike),ORCHID,MULBERRY,8,
		[0,-15,4,-4,13,-1,5,4,0,14,-5,4,-13,-1,-4,-4])


func _lace(body:Vector2) -> void:
	# Two silk scallops hang behind the walking legs. Their sag follows
	# the breathing abdomen, and the strand twitches as the loom snaps.
	at()
	for side in [-1,1]:
		var x := 42 if side>0 else 50
		for i in 2:
			var low := body.y+21+draw_back*3+9*i
			var s := float(side)
			ink([s*18,body.y+6,s*32,low-7,s*x,low,s*(x+13),low-2,s*(x+26),low-10],
				BLUSH if i else SILK,.86)
			dot(s*x,low,1.5,SILK)


func _abdomen(p:Vector2) -> void:
	var tilt := 14+4*breath-13*draw_back+6*strike+6*fall
	at(p,tilt)
	cut([0,-69,8,-54,19,-54,22,-45,33,-43,39,-31,47,-10,
		42,11,31,23,22,23,4,39,-18,30,-38,14,-43,-8,-41,-29,-34,-47,-21,-45,-15,-57,-9,-54],MULBERRY,2.4)
	cut([-38,-21,-34,-43,-18,-40,-14,-51,-7,-49,0,-62,10,-41,
		18,-47,28,-37,36,-36,32,-15,4,13,-23,11],ORCHID)
	cut([0,-58,6,-36,15,-27,28,-19,18,-4,0,9,-21,-7,-32,-25,-10,-36],HEATHER)
	# An hourglass remains upright inside the pivoting embroidery hoop.
	at(p+Vector2(5,-12),-5*breath)
	dot(0,0,31,MULBERRY,2)
	dot(0,0,27,HEATHER,1.6,BRASS)
	cut([-18,-19,18,-19,2,0,17,18,-17,18,-2,0],BLUSH,1.4)
	cut([-7,-12,7,-12,0,-3],SILK)
	cut([0,7,9,14,-9,14],SILK)
	ink([-16,-19,17,-19],SUN,2.3)
	for i in 8:
		at(p+Vector2(5,-12),-5*breath+i*45)
		cut([0,-24,4,-30,0,-37,-4,-30],SILK,1)
		dot(0,-30,1.7,ORCHID)


func _leg(body:Vector2,i:int) -> void:
	var left := i%2==0
	var raised := i>=6
	var near := i>=4
	var side := -1 if left else 1
	var phase := sin(seconds*3.1+.6*i)
	var hip := body+Vector2(13*side,3*i-8)
	var span:float = [41,37,66,56,88,79,82,66][i]
	var toe := Vector2(span*side,-1)
	var lift := 0.0
	if raised:
		lift = 48+phase*6+40*draw_back-24*strike-17*fall
		toe.y = minf(toe.y-lift,-26)
		toe.x += side*(5*phase-8*draw_back+(23 if left else 7)*strike)
	var knee := Vector2(side*(span-10+2*phase),-75+i*4+2*phase-7*draw_back+8*fall)
	if raised:
		knee.y = -121+6*phase-13*draw_back+23*strike+17*fall
		knee.x += side*(5*draw_back+3*phase)
	var ankle := toe.lerp(knee,.42)+Vector2(6*side,3*phase)
	var foil := ORCHID if near else HEATHER
	var edge := BLUSH if near else ORCHID
	at()
	taper(hip,knee,8,6,foil,2.4)
	taper(knee,ankle,10,5,foil,2.2)
	taper(knee,ankle.lerp(knee,.35),4,1,edge)
	taper(ankle,toe,8,1.1,MULBERRY,2)
	taper(ankle.lerp(toe,.4),toe,3,.8,BRASS if near else edge)
	if raised:
		var shuttle := toe+Vector2(5*phase,12-6*draw_back)
		var guide := hip+Vector2(0,6*phase)
		band(guide,toe,.95,SILK)
		band(toe,shuttle,1,SILK)
		at(shuttle,phase*12)
		cut([0,-9,5,-1,0,10,-5,0],BRASS,1.6)
		cut([0,-6,3,0,0,5,-2,0],SNOW)
		at(toe)
		rivet(0,0,4.3,HEATHER)
	at(ankle)
	rivet(0,0,4.5,foil)
	at(knee)
	rivet(0,0,6,MULBERRY)
	if raised:
		at(knee,phase*5,side)
		cut([-6,-2,0,-20,9,-31,7,-15,15,-19,6,-1],BLUSH,1.6)
		ink([3,-16,7,-26],SILK,1.3)


func _face(p:Vector2) -> void:
	var angle := breath*5-8*draw_back+11*strike-11*fall
	for side in [-1,1]:
		var tusk := p+Vector2(8*side,13).rotated(deg_to_rad(angle))
		at(tusk,angle-side*(draw_back*19-10*strike),side)
		cut([-5,0,9,-2,12,10,8,17,-5,24,0,15],SILK,1.8)
		cut([2,15,9,9,8,14,-2,20],BRASS)
	at(p,angle)
	cut([-30,-7,-34,-24,-20,-23,-10,-33,2,-26,16,-31,26,-19,32,-21,29,8,
		18,20,-4,23,-21,17,-31,5],HEATHER,2.2)
	cut([-28,-21,-18,-18,-9,-28,0,-22,16,-26,18,-16,26,-16,
		25,6,16,14,4,18,-5,16,-17,18,-29,4],SILK)
	cut([-22,-12,-12,-17,1,-14,11,-18,23,-11,22,3,-1,14,-23,9],MULBERRY)
	for i in [-1,1]:
		var center := p+Vector2(i*11-3,1).rotated(deg_to_rad(angle))
		eye(center,angle,8 if i<0 else 10,SUN)
		at(p,angle,i)
		dot(23,-4,3.4,BLUSH,1)
		dot(20,-13,2.4,BLUSH,1)
		dot(10,-17,2.8,BLUSH,1)
		ink([16,-20,21,-18,24,-13],BRASS,1.6)
	at(p,angle)
	cut([-9,-24,-1,-32,6,-23,-3,-12],BRASS,1.5)
	cut([-6,-24,-2,-28,2,-23,-3,-19],BLUSH)
