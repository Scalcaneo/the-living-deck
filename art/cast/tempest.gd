extends "res://art/cast/keeper.gd"
## The old rain serpent. Segments follow three connected curves, with the
## brass spine leading and the mane, chin barbs and whiskers following.
const ORANGE := Color("e78e34")
const GOLD := Color("ffc958")
const LIGHT := Color("fff7bd")
const LEAF := Color("276f6b")
const NIGHT := Color("13364b")
const RED := Color("ba4937")
const SCALES := preload("res://assets/portraits/tempest.webp")
const CELL := 176.0
const PLATE := Rect2(-22,-22,44,44)


func paint() -> void:
	var roll := sin(seconds*2.45-.91)
	var head := Vector2(-29+4*breath+7*draw_back-16*strike+5*flinch,
		-106+4*roll-6*draw_back+8*strike+26*fall)
	var tilt := -7+2*breath+6*draw_back-9*strike+4*flinch-13*fall
	var crown := head+Vector2(22,-6).rotated(deg_to_rad(tilt))
	var curl := 4*breath-7*strike+5*draw_back
	var low := Vector2(-19,-22+2*roll)
	var waist := Vector2(33,-63+curl)
	var tail := Vector2(-74+4*roll,-36-6*breath-22*draw_back+11*fall)
	var upper := crown+Vector2(35+9*strike,-22+18*fall)
	var chain := [tail]
	_curve(chain,tail,tail+Vector2(19,13),Vector2(-45,-15),low,6)
	_curve(chain,low,Vector2(24,-33),Vector2(67,-17+roll*3),waist,8)
	_curve(chain,waist,Vector2(62,-101+curl),upper+Vector2(15,-13),upper,8)
	_curve(chain,upper,upper+Vector2(-29,5),crown+Vector2(17,-14),crown,4)
	_claw(Vector2(38,-51),1,roll)
	at(tail,5*roll+12*draw_back-25*strike+7*fall)
	cut([5,6,-13,2,-34,-11,-22,-13,-36,-36,-12,-22,-9,-26,1,-11],RED,2)
	cut([4,2,-14,-5,-10,-9,-28,-28,-7,-14],GOLD)
	ink([-5,-2,-19,-14],LIGHT,1.6)
	_coils(chain)
	_claw(Vector2(-14,-47),-1,roll)
	seal(SOCKET+Vector2(2*roll,curl*.39),GOLD,LEAF,5,
		[-10,1,3,-15,2,-4,11,-4,-4,15,-2,3])
	_mask(head,tilt)


func _curve(accum:Array,a:Vector2,b:Vector2,c:Vector2,d:Vector2,n:int) -> void:
	for i in range(1,n+1):
		accum.append(a.bezier_interpolate(b,c,d,i/float(n)))


func _coils(chain:Array) -> void:
	at()
	# Draw the continuous underbelly once. The last fifteen vertebrae
	# share the same diameter and can use a single pair of strokes.
	for i in range(1,12):
		band(chain[i-1],chain[i],(6.5+i*.87)*1.9,NIGHT,2.2)
	var spine := root * PackedVector2Array(chain.slice(11))
	canvas.draw_polyline(spine,NAVY,35.75*zoom,true)
	canvas.draw_polyline(spine,NIGHT,31.35*zoom,true)
	for i in range(1,chain.size()):
		_scale_plate(i,chain[i],0.0,0)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	for i in range(1,chain.size()):
		var center:Vector2 = chain[i]
		var angle:float = (chain[mini(i+1,chain.size()-1)]-chain[i-1]).angle()
		if i>11:
			at(center,rad_to_deg(angle))
			var height := 20+sin(i*1.44-seconds*3)*2.3+draw_back*3-strike*3
			cut([-6,8,-16,height,-5,height-5,-4,height+5,7,10],RED,1.3)
			ink([-4,12,-10,height-4,-4,height-9],ORANGE,1.9)
		_scale_plate(i,center,angle,1)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


func _scale_plate(i:int,center:Vector2,angle:float,layer:int) -> void:
	# production/tempest.py bakes eleven tapered scales and two full-width
	# plates. Each pivot still follows the instantaneous curve tangent.
	var n := i-1 if i<12 else (11 if i%3==0 else 12)
	var uv := Vector2(n%7,2*int(n>=7)+layer)*CELL
	canvas.draw_set_transform_matrix(root*Transform2D(angle,center))
	canvas.draw_texture_rect_region(SCALES,PLATE,Rect2(uv,Vector2.ONE*CELL))


func _claw(shoulder:Vector2,side:int,roll:float) -> void:
	var wrist := shoulder+Vector2(((24 if side<0 else 17)+2*roll+7*strike)*side,-16+5*breath-14*draw_back+7*fall)
	var elbow := hinge(shoulder,wrist,22,-side)
	at()
	band(shoulder,elbow,11,LEAF,2)
	band(elbow,wrist,9,ORANGE,1.6)
	at(elbow)
	rivet(0,0,6.2,RED)
	for i in 3:
		at(wrist,side*(-34+i*34+13*breath+21*strike),side)
		cut([0,-4,9,-6,15,-2,17,7,11,3,1,4],GOLD,1.5)
		cut([12,-2,16,4,11,1],SNOW)
	at(wrist)
	rivet(0,0,6.5,LEAF)


func _mask(p:Vector2,tilt:float) -> void:
	_horn(p+Vector2(-11,-17),tilt-14,false)
	# The five plates of the mane respond in sequence to the neck rolling.
	for i in 5:
		var root_point := p+Vector2(9,-16+i*9).rotated(deg_to_rad(tilt))
		var wave := 4*sin(seconds*4-.6*i)-17*strike+8*flinch
		at(root_point,tilt-26+14*i+wave)
		cut([-8,-12,9,-16,30,-11,49,-21,38,-5,49,-8,33,6,10,14],RED,1.9)
		cut([6,-11,30,-9,43,-17,31,-2,39,-3,29,2,8,7],ORANGE)
		ink([12,0,28,-4,35,-9],SUN,1.8)
	# The lower jaw opens from the hinge at the cheek.
	var jaw := p+Vector2(-6,9).rotated(deg_to_rad(tilt))
	at(jaw,tilt-9-18*draw_back-9*strike+3*breath)
	cut([10,-5,-40,0,-45,7,-39,13,-16,13,3,8],RED,1.8)
	cut([-40,9,-16,7,3,2,-9,12,-36,12],SUN)
	for x in [-38,-24]:
		cut([x,6,x,-3,x+6,6],SNOW,1)
	at(p,tilt)
	cut([-26,-11,-20,-27,-2,-24,7,-31,27,-19,30,5,17,18,4,26,
		-4,13,-27,17,-48,13,-54,5,-47,-4,-32,-4],GOLD,2.4)
	cut([-14,6,21,-19,21,-6,31,-11,21,14,6,22,11,11,-3,10],ORANGE)
	cut([-7,7,13,1,9,6,24,2,14,11,2,13],AUBURN)
	ink([-45,4,-31,2,-26,-4,-21,-5],SUN,3.2)
	cut([-38,10,-30,10,-35,20],LIGHT,1.1)
	cut([-58,6,-49,-6,-38,-1,-42,8,-52,10],LEAF,1.9)
	ink([-51,3,-49,0,-46,0],CYAN,1.8)
	cut([-33,-3,-32,-26,-23,-18,-21,-10],GOLD,1.6)
	var iris := p+Vector2(-9,-5).rotated(deg_to_rad(tilt))
	eye(iris,tilt,10.7,MINT)
	at(p,tilt)
	cut([-31,-29,-15,-19,-5,-17,22,-29,12,-14,-4,-9,-17,-12],LIGHT,1.8)
	cut([-28,-26,-14,-16,2,-16,-4,-12,-19,-14],ORANGE)
	ink([-19,3,-12,8,-1,6],LEAF,1.7)
	_horn(p+Vector2(11,-17).rotated(deg_to_rad(tilt)),tilt+13,true)
	# Paired whiskers trail the muzzle rather than moving as a single plate.
	var lip := p+Vector2(-42,8).rotated(deg_to_rad(tilt))
	for i in 2:
		var drag := 4*sin(seconds*3-i*.8)+6*strike
		at(lip,tilt+5*i)
		var side := -1 if i==0 else 1
		var thread := [-2,0,[-17,4*side,-21,22*side,-29,18*side],
			[-37,14*side,-39,29*side,-32,34*side+drag]]
		ink(thread,NAVY,3.6)
		ink(thread,SUN if not i else CYAN,1.6)
	at(lip)
	rivet(0,0,4,RED)


func _horn(p:Vector2,angle:float,near:bool) -> void:
	at(p,angle,1 if near else .8,1 if near else .77)
	cut([-7,4,-6,-14,6,-22,4,-37,12,-33,14,-25,24,-35,25,-49,31,-40,
		38,-51,37,-35,17,-12,31,-15,22,-5,8,-4,6,5],BRASS if near else LACQUER,1.8)
	cut([-3,-5,-3,-13,10,-19,7,-32,11,-23,28,-36,12,-14],LIGHT if near else BRASS)
	ink([25,-28,35,-41],SUN,2)
	rivet(1,-4,6.8,RED)
