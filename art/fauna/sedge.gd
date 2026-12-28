extends "res://art/fauna/brush.gd"
## Reed-backed hare. The near heel pivots at the hock, the far toe stays planted.

const FUR := Color("#da8144")
const FLANK := Color("#b15339")
const LIGHT := Color("#f3b45c")
const CHEST := Color("#f9dfad")
const LEAF := Color("#457961")
const PINK := Color("#f09770")
const JOINT := Vector2(-17, -36)
const LEAN := [0.0,-0.02,-0.04,-0.06,-0.05,-0.01,0.07,0.22,0.41,0.61,0.79,0.94,1.0,0.99,0.97,0.99]
const FOLD := [0.0,0.04,0.08,0.06,0.01,0.18,0.55,0.82,0.9,0.94,1.0,0.97,0.93,0.84,0.82,0.83]
const STEP := [0.0,0.0,0.0,0.0,0.05,0.09,0.17,0.32,0.56,0.77,0.9,0.99,1.0,1.0,0.99,0.98]

func paint() -> void:
	var breath := sin(3.9*t)
	var lean := 0.02 * breath
	var fold := 0.055 * sin(4.2*t)
	var stride := 0.0
	var brace := pose == "guard"
	var cock := pose == "explore"
	if pose == "reunion":
		lean = channel(LEAN)
		fold = channel(FOLD)
		stride = channel(STEP)
	elif brace:
		lean += 0.36
		fold += 0.37
	elif cock:
		lean -= 0.05
		fold += 0.14
	elif pose == "act":
		fold += 0.6
		lean += 0.25
		cock = true

	var home := base
	# Hocks and whiskers move before the center of mass.
	part(Vector2(-65+5*stride,-36), -0.2 + 0.12*sin(t*4.0))
	p([18,-1,[-23,18,-24,-21,-21,-28],-14,-23,[-17,-34,16,-28,18,-1]],CHEST)
	p([-14,-16,[-8,-23,1,-19,6,-9],-5,-14,-3,-10],SHINE,0)
	part(Vector2(-4,-6), -0.12 if brace else 0.0)
	p([-23,-19,22,-11,[39,-16,53,-12,48,-3],[-6,2,-31,3,-23,-19]],FLANK)
	part(Vector2(10*stride,-1.3*breath), lean*0.59, JOINT)
	base = _torso(Vector2(10*stride,-1.3*breath), lean*0.59)
	part()
	_reeds(fold)
	part()
	part(Vector2.ZERO,-1.42*stride -0.24*float(brace),Vector2(28,-60))
	p([23,-79,[49,-81,52,-52,46,-34],49,-23,60,-19,[69,-12,60,-7,49,-8],37,-11,23,-47],FLANK)
	part()
	p([-51,-23,[-73,-54,-48,-80,-20,-79],[-3,-81,-3,-99,21,-97],[46,-92,55,-58,40,-36],[24,-7,-21,-6,-51,-23]],FUR,3.8)
	p([-51,-56,[-49,-70,-34,-78,-19,-77],[-1,-74,4,-79,14,-87],[-5,-55,-27,-73,-51,-56]],LIGHT,0)
	p([14,-81,35,-85,[60,-46,30,-22,11,-22],14,-33,[18,-47,5,-55,4,-63],10,-60],CHEST,0)
	p([15,-73,32,-77,[45,-64,41,-49,38,-46],36,-52,33,-46,[32,-58,22,-56,15,-73]],SHINE,0)
	# Forearm reaches out, then settles onto the cuff.
	part(Vector2(22,-55),-1.99*stride - 0.3*float(brace))
	p([-9,-2,[-17,12,-8,22,-3,31],2,45,[3,53,32,57,26,46],[25,41,19,40,14,40],11,25,[16,17,11,5,9,2]],FUR)
	p([-1,31,11,29,14,41,22,43,[32,52,16,53,4,49]],CHEST,0)
	l([16,45,18,51],FLANK,1.5)
	l([20,44,23,50],FLANK,1.5)
	l([-10,12,-5,19,-6,12,0,21],FLANK,1.4)
	part()
	# Madder collar and the brass canal token.
	p([-9,-85,[6,-71,31,-71,44,-81],44,-72,[26,-58,5,-65,-10,-75]],RUST,2.3)
	l([-6,-81,[9,-69,25,-69,42,-76]],PINK,1.6)
	o(34,-68,6,7,GILT,2)
	l([31,-67,34,-71,37,-67],CLAY,1.4)
	part(Vector2(12,-93), -0.048*breath+0.13*lean)
	base *= Transform2D(-0.048*breath+0.13*lean,Vector2(12,-93))
	_face(fold, breath)
	base = home
	_leg(stride, cock, brace)

func _torso(shift: Vector2, angle: float) -> Transform2D:
	return base * Transform2D(angle, shift+JOINT).translated_local(-JOINT)

func _face(fold: float, breath: float) -> void:
	for side in [1,-1]:
		var ear := Vector2(17,-20) if side > 0 else Vector2(0,-17)
		var angle := -0.02 if side > 0 else -0.67
		# The far ear feels the wrist first, the nearer ear folds a little later.
		var bend := channel(FOLD,0.28) if side < 0 and pose=="reunion" else fold
		var twitch := maxf(0.0,sin(5*t))**14 if side < 0 else 0.0
		part(ear, angle-bend*1.18 + 0.032*sin(5*t+side) + 0.13*twitch)
		p([1,10,[-19,-18,-20,-64,-2,-82],[15,-72,21,-34,1,10]], FUR if side<0 else FLANK,3.6)
		p([-12,-55,[-10,-68,-6,-76,-2,-82],[7,-75,10,-65,12,-52],5,-58,0,-50,-5,-59],INK,0)
		p([0,0,[-12,-27,-9,-56,-2,-68],[6,-58,14,-33,0,0]],PINK if side<0 else RUST,1.8)
		p([0,-10,[-8,-28,-3,-52,0,-53],[-1,-40,8,-43,0,-10]],RUST if side<0 else CLAY,0)
		l([-10,-49,[-14,-25,-7,-11,-3,-6]],LIGHT,2)
	part()
	# Both cheeks share the same snout profile in every pose.
	p([-21,-5,[-15,-43,28,-45,39,-22],48,-10,56,-7,[58,5,48,14,37,14],[31,23,0,23,-8,16],-18,18,-15,12,-29,9,-20,2,-26,0],FUR,3.4)
	p([-17,-9,[-9,-32,19,-43,32,-24],25,-28,23,-24,14,-27,[6,-22,-1,-26,-17,-9]],LIGHT,0)
	p([-16,8,[8,10,19,5,30,0],[42,-11,51,-5,55,-4],[52,8,49,10,36,12],[23,22,5,19,-5,15],0,13],CHEST,0)
	p([29,7,[34,-4,49,-6,51,-3],[48,3,45,10,31,11]],SHINE,0)
	l([40,4,44,6,48,5,49,1],INK,1.7)
	p([47,-7,56,-8,55,-3,51,0,47,-3],INK,1.8)
	o(50,-5,1.6,0.9,PINK)
	o(10,-9,13,10,LIGHT,0,-0.28)
	var open := blink(1.5)
	if pose == "reunion" and beat >= 11:
		open = Curves.sample([1.0,0.85,0.39,0.09,0.15],beat - 11.0)
	o(13,-10,8.6,9*open,INK,0,-0.12)
	if open>0.5:
		o(15,-7,5,3*open,FLANK)
		o(15,-10,5.3,6.3*open,INK)
		o(17,-13,2.6,2.4,SHINE)
		o(11,-8,1.4,1.5,PALE)
	l([1,-12,[4,-12-9*open,16,-12-10*open,20,-12]],INK,2.4)
	l([1,-21,[5,-25,9,-25,13,-25]],PALE,2.5)
	for i in 3:
		l([-12+5*i,1,-8+5*i,3],FLANK,1.45)
		o(31+5*i,4-i*2,1,1,FLANK)
		var jitter := sin(t*7+i)*2.0 + breath
		l([37+i,3+i*2,[48,1+i*3,60,-2+i*8,70+2*i,-3+i*11+jitter]],INK,1.28)
		if not small:
			l([46,4+i*2,68,1+i*8+jitter],PALE,0.73)

func _leg(stride: float, cock: bool, brace: bool) -> void:
	part(Vector2(7*stride,0))
	p([-38,-11,[-68,-11,-70,-49,-51,-62],[-32,-76,-4,-68,-1,-42],[4,-27,-21,-22,-26,-15],-18,-9],FUR,3.4)
	p([-54,-51,[-34,-79,-2,-61,-4,-40],[-22,-60,-40,-49,-54,-51]],LIGHT,0)
	p([-53,-19,[-25,-20,-18,-42,-16,-50],[-6,-24,-35,-23,-28,-13]],FLANK,0)
	for i in 5:
		l([-53+i*4,-38-i*2,-48+i*4,-42-i*2],FLANK,1.25)
	part(Vector2.ZERO,-0.36 if cock else 0.0,Vector2(-47,-10))
	p([-56,-17,[-35,-11,-15,-17,6,-14],[28,-18,38,-8,30,-3],[21,0,-48,0,-52,-4],[-58,-7,-59,-14,-56,-17]],FUR,3.2)
	p([2,-13,[14,-11,26,-17,31,-7],29,-4,2,-3],CHEST,0)
	l([20,-9,22,-2,26,-4],FLANK,1.6)
	l([26,-9,29,-5],FLANK,1.6)
	for i in 5:
		l([-44+i*9,-11,-42+i*9,-5 if i%2==0 else -7],CLAY,1.6)
	if brace:
		l([-62,-2,-54,-2],GILT,2.5)
		l([-64,-13,-60,-9],GILT,2.5)

func _reeds(fold: float) -> void:
	part(Vector2(-22,-65), -0.19*fold + 0.045*sin(3.2*t))
	p([-10,5,[-28,-29,-63,-36,-66,-35],[-54,-16,-54,-8,-10,5]],LEAF,2.7)
	l([-18,1,-60,-31],SAGE,1.7)
	p([-13,2,[-20,-39,-38,-58,-50,-59],[-43,-45,-49,-20,-13,2]],SAGE,2.7)
	p([-17,-4,-46,-53,[-28,-31,-21,-22,-17,-4]],LEAF,0)
	p([-9,1,[-3,-15,-8,-38,-20,-48],[-23,-33,-24,-17,-9,1]],LEAF,2.7)
	l([-10,-5,-19,-41],SAGE,1.8)
	l([-6,-1,[-17,-19,-28,-36,-36,-59]],DEEP,3.8)
	o(-39,-65,4.4,13,GILT,2.6,-0.39)
	l([-43,-71,-41,-66],PALE,1.7)
	o(-36,-60,2.3,3.6,FUR,0,-0.3)
