extends "res://art/cast/keeper.gd"
## Flint raises a cloven pick, then strikes it against a buried seam. The two
## back hooves anchor the animal throughout the stamp. The near horn is split.
const BASALT := Color("39344a")
const SHALE := Color("605064")
const SLAG := Color("936570")
const CINDER := Color("d74a37")
const EMBER := Color("ff823b")
const LAVA := Color("ffcc69")


func paint() -> void:
	var hips := Vector2(37,-53+breath+5*strike+9*fall)
	var withers := Vector2(-9+6*draw_back-6*strike+4*flinch,
		-66+2*breath-10*draw_back+15*strike+15*fall)
	var neck := withers+Vector2(-8-5*strike,-29-3*breath+7*fall)
	var head := neck+Vector2(-26+8*draw_back-7*strike+2*flinch,
		-1+2*breath-3*draw_back+5*strike+10*fall)
	var angle := -6+2*breath+12*draw_back+13*flinch-18*strike-17*fall
	_leg(hips+Vector2(-8,2),Vector2(29,-7),false,false)
	var step := draw_back*(1-strike)
	_leg(withers+Vector2(17,4),Vector2(5,-7)+Vector2(-12,-21)*step,true,false)
	# The tail opens like a banked flame.
	at(hips+Vector2(13,-14),15*breath-20*strike+34*fall)
	cut([-3,-3,10,-16,13,-11,23,-17,20,-4,14,3,4,6],SLAG,2)
	cut([1,1,9,-8,11,-3,21,-13,17,-4,12,2],EMBER)
	at(hips)
	cut([-30,-18,-9,-30,11,-28,23,-16,20,9,11,22,-9,18,-28,4],SHALE,2)
	at()
	band(withers,hips,44,BASALT,2)
	band(withers,neck,48,BASALT,2)
	dot(withers.x,withers.y,24,BASALT,1.4)
	band(neck,head,36,SHALE,2)
	at(withers)
	cut([-26,-14,-9,-21,2,-16,14,-23,23,-9,7,7,-7,14,-24,5],BASALT,1.5)
	ink([-22,-12,-7,-14,3,-7,14,-16,21,-12],EMBER,2)
	var back := withers.direction_to(hips)
	at(withers,rad_to_deg(back.angle()),withers.distance_to(hips)/46,1)
	cut([-9,-14,8,-29,14,-24,25,-30,30,-26,46,-27,57,-18,45,-11,32,-14,21,-5,12,-12],SHALE,1.5)
	cut([1,-19,7,-27,13,-20,28,-26,31,-22,46,-24,52,-20,34,-18,23,-15,17,-17],SLAG)
	ink([5,-12,16,-9,22,-13,28,-9,40,-16],EMBER,2.2)
	ink([7,5,17,-1,25,4,32,0,43,9],CINDER,3)
	at(neck,-15+angle*.4)
	cut([-25,-12,-12,-22,2,-41,11,-28,21,-35,17,-19,29,-22,23,-7,30,-3,23,13,14,28,-20,14],BASALT,2)
	cut([-9,-6,-1,-35,7,-21,16,-29,15,-14,25,-17,19,-9,22,-1,14,14],CINDER)
	cut([1,-27,5,-13,14,-21,11,-9,18,-10,14,-5,11,5,3,-6],EMBER)
	ink([16,0,8,2,-1,-8],LAVA,1.8)
	_leg(hips+Vector2(8,2),Vector2(56,-7),false,true)
	_leg(withers+Vector2(-6,7),Vector2(-35,-7)+Vector2(-27,-37)*step,true,true)
	seal(SOCKET+Vector2(0,2*breath+4*fall),EMBER,AUBURN,6,
		[-12,9,-3,1,-7,0,2,-14,11,3,6,2,8,10,0,13])
	_head(head,angle)


func _leg(top:Vector2,heel:Vector2,front:bool,near:bool) -> void:
	var bend := hinge(top,heel,30,1 if front else -1)
	bend.x += -4 if front else 8
	var dark := SHALE if near else BASALT
	var light := SLAG if near else SHALE
	at()
	band(top,bend,16,dark,2)
	taper(top,bend,24,15,dark,1.8)
	taper(bend,heel,11,7,BASALT,1.8)
	var to_heel := bend.direction_to(heel)
	taper(bend+to_heel*4,heel,4,2,EMBER if near else MADDER)
	at(bend)
	rivet(0,0,7,light)
	at(heel,-20*draw_back*(1-strike) if front else 0.0)
	cut([-5,-6,5,-6,8,6,-3,6,-4,2,-7,6,-15,6,-12,0],BASALT,2)
	cut([-4,-5,5,-5,4,0,-3,-1,-10,2],EMBER if near else CINDER)
	ink([-13,4,-8,4],LAVA,1.8)
	ink([0,4,6,4],LAVA,1.8)


func _horn(base:Vector2,angle:float,near:bool) -> void:
	var length := 1.0 if near else .77
	at(base,angle,length,length)
	cut([-11,1,[-23,-34,1,-65,35,-64],[57,-65,75,-55,83,-40],
		65,-44,72,-37,51,-44,[24,-51,9,-23,9,2]],BASALT,2.4)
	cut([-11,-15,[-13,-44,8,-62,37,-62],55,-59,
		35,-55,[15,-52,-2,-38,-11,-15]],LAVA if near else EMBER)
	cut([-8,3,[-11,-32,15,-55,43,-55],61,-49,42,-49,
		[18,-49,3,-22,5,0]],EMBER if near else CINDER)
	for i in 7:
		var a := Vector2(-1,-7).bezier_interpolate(Vector2(-3,-42),Vector2(29,-67),Vector2(65,-48),i/7.2)
		var tangent := Vector2.from_angle(deg_to_rad(-15+i*19))
		var outer := a-tangent*(10-i*.66)
		var inner := a+tangent*(10-i*.66)
		taper(outer,inner,5,2,BRASS if near else LACQUER,1.2)
		dot(outer.x,outer.y,2,SUN if near else EMBER)
	if near:
		ink([60,-57,53,-50,61,-48,57,-43],NAVY,2)
		ink([77,-45,67,-51],SUN,1.3)


func _head(p:Vector2,angle:float) -> void:
	_horn(p+Vector2(-10,-12).rotated(deg_to_rad(angle)),angle-26,false)
	at(p,angle)
	# The ear swivels independently while the beard follows the chin.
	cut([-22,-10,-41,-20,-36,-7,-24,-2,-10,-2],SHALE,1.8)
	cut([-22,-12,-14,-24,4,-25,22,-16,20,10,9,17,-15,18,-28,33,-43,26,-40,15],SLAG,2)
	cut([-21,-14,-12,-22,4,-22,17,-16,5,-6,-13,2,-18,14,-37,21],SNOW)
	cut([-23,-5,-16,-15,-19,4,-29,16],BRASS)
	cut([2,5,18,-11,17,9,8,15,-7,15,-21,25,-16,12],BASALT)
	cut([-42,16,-28,18,-21,27,-29,34,-45,28],BASALT,1.5)
	ink([-39,26,-30,27,-26,25],EMBER,1.9)
	dot(-36,21,2,NAVY)
	var chin := p+Vector2(-26,28).rotated(deg_to_rad(angle))
	at(chin,breath*5+14*draw_back-24*strike)
	cut([-5,1,5,-5,12,-10,10,4,3,9,-2,22,-9,10,-7,5],AUBURN,1.5)
	cut([-4,6,6,0,-2,17],EMBER)
	eye(p+Vector2(-7,-1).rotated(deg_to_rad(angle)),angle,7.4,LAVA)
	at(p,angle)
	cut([-25,-16,-8,-10,7,-16,-5,-6,-16,-6],BASALT)
	ink([-23,-17,-8,-12,6,-16],EMBER,1.7)
	var ear := p+Vector2(12,-6).rotated(deg_to_rad(angle))
	at(ear,angle-10*breath)
	cut([0,-6,16,-10,30,-6,17,5,3,4],SNOW,1.9)
	cut([5,0,12,-5,22,-5,15,0],SCARLET)
	_horn(p+Vector2(6,-14).rotated(deg_to_rad(angle)),angle+9,true)
	at(p,angle)
	rivet(6,-13,10,BASALT)
	cut([6,-19,10,-14,6,-7,2,-14],EMBER)
