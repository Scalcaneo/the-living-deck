extends "res://art/cast/keeper.gd"
## Brine drifts under the weight of a lacquered tide chart. Six arms carry
## porcelain suckers. The long pair unfurls as the siphon expels its volley.
const TIDE := Color("2e9390")
const DEEP := Color("1d505f")
const PEARL := Color("fac79c")
const PEACH := Color("f49370")
const CORAL := Color("b04247")


func paint() -> void:
	var lift := 3*breath-8*draw_back+10*strike+9*fall
	var mantle := Vector2(1+4*draw_back-6*strike+4*flinch,-77+lift)
	var head := mantle+Vector2(-38-5*strike+6*fall,-8-4*draw_back+6*fall)
	for i in [5,4,3]: _arm(mantle,i)
	at(mantle)
	cut([-53,6,-29,-28,30,-32,53,5,28,32,8,41,-17,33,-38,18],CORAL,2)
	cut([10,30,[36,21,40,8,48,-4],61,-10,56,3,64,1,47,24,32,29],PEACH,1.5)
	_shell(mantle+Vector2(10,-29-7*fall))
	for i in [2,1,0]: _arm(mantle,i)
	at(head,-4+7*breath-11*draw_back+17*strike-12*fall)
	cut([-18,13,-26,-2,[-21,-24,-5,-25,15,-29],28,-4,22,17,3,24],PEACH,2.1)
	cut([-2,14,21,2,14,16,3,22,-12,16],CORAL)
	cut([-21,-2,-34,-8,-19,-14,[-14,-24,4,-32,19,-32],16,-22,-2,-10],PEARL,1.7)
	cut([-23,-8,-16,-12,-10,-8,-18,-6],CORAL)
	ink([-18,-15,-9,-19,2,-19,12,-24],SCARLET,2)
	ink([-9,-24,-2,-25,2,-22,10,-26],SUN,2)
	# The trumpet fits under the mantle rather than following the shell.
	at(head+Vector2(-9,13),-4+10*breath-15*draw_back+12*strike,1+strike*.42)
	cut([9,-8,-10,-6,-24,-10,-26,9,-11,6,9,9],PEACH,1.6)
	cut([6,7,-14,4,-19,6,-18,1,6,1],CORAL)
	cut([-18,-10,-29,-11,-31,1,-28,11,-18,9],BRASS,1.8)
	cut([-25,-8,-29,-2,-27,8,-24,6,-22,-5],SUN.lerp(SCARLET,draw_back),1)
	ink([-15,-6,-16,7],AUBURN,1.2)
	at(head)
	rivet(0,0,15,DEEP)
	eye(head,-3,10.5,SUN)
	at(head,9*draw_back)
	ink([-15,-10,-7,-14,4,-15,12,-12],PEARL,2.1)
	seal(SOCKET+(mantle-Vector2(1,-77))*.38,TIDE,DEEP,7,
		[0,-14,9,-2,9,5,5,11,-5,11,-10,5,-9,-2])


func _shell(center:Vector2) -> void:
	var spin := -18+breath*4-24*draw_back+29*strike+31*fall
	at(center,spin)
	dot(0,0,57,DEEP,2.7)
	for i in 12:
		var a := float(i*30)+spin
		at(center,a)
		cut([-13,-53,-14,-60,-6,-57,1,-65,9,-58,16,-58,14,-49],
			BRASS if i%3 else PEACH,1.6)
		cut([-4,-56,1,-62,6,-56],SUN)
		cut([-15,-54,-3,-57,14,-54,5,-37,-8,-33,-15,-39],
			PEARL if i%3 else PEACH,1.5)
		cut([-14,-53,-9,-52,-5,-45,4,-43,-8,-35,-13,-39],CORAL)
		ink([9,-53,6,-48,0,-45],SNOW,2)
	at(center)
	dot(0,0,39,DEEP,1.4)
	dot(0,0,34,TIDE,1.4,BRASS)
	# Continuous counterclockwise whorl with scored chamber walls.
	var curve := PackedVector2Array()
	for i in 73:
		var r := 4+.5*i
		var a := deg_to_rad(spin+9*i)
		var pt := Vector2.from_angle(a)*r
		curve.append(part*pt)
		if i%4==0 and i>=12:
			var inner := Vector2.from_angle(a-.37)*maxf(0,r-18)
			band(inner,pt,1.6,DEEP)
			dot(pt.x*.77,pt.y*.77,1.15,CHALK)
	canvas.draw_polyline(curve,NAVY,7*zoom,true)
	canvas.draw_polyline(curve,BRASS,4.4*zoom,true)
	canvas.draw_polyline(curve,SUN,1.1*zoom,true)
	rivet(0,0,5.4,PEACH)


func _arm(base:Vector2,i:int) -> void:
	var far := i>=3
	var side := -1 if i%2==0 else 1
	var curl := sin(seconds*2.9-i*1.25)
	var reach:float = [93,67,51,62,75,44][i]
	var a := base+Vector2(-15+5*i,6)
	var b := a+Vector2(8*side,34)
	var c := base+Vector2(side*(reach-12),65+6*curl+3*i)
	var d := base+Vector2(side*reach,32+6*curl+i*4)
	if i==0 or i==3:
		c.y -= 14*draw_back+22*strike
		d.x += side*(21*strike-23*draw_back)
		d.y -= 28*strike+9*draw_back
	if i==2: d.y += 14
	if i==3: d.x = minf(d.x,81)
	d.y = minf(d.y,-6)
	c.y = minf(c.y,-4)
	at()
	var from := a
	var suckers := []
	for j in range(1,12):
		var pt := a.bezier_interpolate(b,c,d,j/11.0)
		var thick := 14-j*.91
		band(from,pt,thick,CORAL if far else SCARLET,1.35)
		dot(pt.x,pt.y,thick*.52,CORAL if far else SCARLET)
		var edge := from.direction_to(pt).orthogonal()*side*(thick*.5)
		if j%2 and j<10:
			suckers.append([pt-edge,thick*.23])
		from = pt
	for spot in suckers:
		dot(spot[0].x,spot[0].y,spot[1],PEARL,.7)
	rivet(d.x,d.y,3.4,TIDE)
