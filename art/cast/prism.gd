extends "res://art/cast/keeper.gd"
## Prism balances a faceted hand mirror under four independently beating
## wings. Its articulated abdomen follows the thorax a segment at a time.
const INDIGO := Color("334277")
const GLASS := Color("4c97c6")
const SKY := Color("89d6ef")
const ICE := Color("e1fffc")
const IRIS := Color("9486d4")
const AMETHYST := Color("594592")
const BERRY := Color("dc6294")


func paint() -> void:
	var tide := 4*breath+1.3*sin(seconds*5.4)
	var joint := Vector2(-7+3*sin(seconds*1.65)+5*draw_back-9*strike+4*flinch,
		-92+tide-4*draw_back+7*strike+11*fall)
	_tail(joint)
	for i in 4: _wing(joint,i)
	at(joint)
	cut([-25,-8,-17,-20,5,-21,23,-13,29,2,13,24,2,39,-15,21],INDIGO,2.1)
	cut([-17,1,-6,-14,16,-11,22,3,13,18,0,24],GLASS)
	for side in [-1,1]:
		at(joint,0,side)
		cut([1,22,19,-2,14,18,7,26],SKY)
		rivet(15,-7,7,AMETHYST)
		for n in 3: _limb(joint,side,n)
	seal(SOCKET+Vector2(-3*strike,tide*.55+5*fall),SKY,INDIGO,4,
		[0,-15,11,0,0,15,-11,0])
	_head(joint+Vector2(-21-3*strike,-10-4*draw_back+9*fall))


func _tail(base:Vector2) -> void:
	var p := base+Vector2(12,-4)
	for i in 9:
		var delay := sin(seconds*3.8-i*.45)
		var flexion := cos(i*.28)
		var angle := 6+i*16+14*delay+15*fall+6*draw_back-10*strike
		var width := 1-i*.062
		at(p,angle,1,width)
		cut([-6,-8,5,-10,14,-6,16,3,8,9,-4,8],INDIGO,1.6)
		cut([-5,-4,5,-8,12,-4,11,1,0,3],GLASS if i%2 else IRIS)
		ink([-1,-4,6,-6,10,-4],ICE,1.5)
		ink([3,8,8,6,12,1],BRASS,1.4)
		p += Vector2(8.25+flexion*1.85,0).rotated(deg_to_rad(angle))
		p.y = minf(-17,p.y)
	at(p,131+6*breath+8*fall)
	cut([-4,-4,4,-11,17,0,2,10,-5,3],IRIS,1.7)
	cut([0,-4,5,-7,13,0,3,4],SKY)
	ink([2,-3,6,-3,12,0],ICE,1.3)


func _wing(base:Vector2,i:int) -> void:
	var near := i>=2
	var upper := i%2==0
	var side := -1 if near else 1
	var origin := base+Vector2(10*side,-4 if upper else 2)
	var sway := sin(seconds*11.3+i*.71)
	var angle := 37.0 if upper else 5.0
	angle += (7.5 if upper else 5.2)*sway+(4 if upper else 12)*draw_back-16*strike-36*fall
	var span := .975 if near else .674
	if not upper: span *= .85
	at(origin,-side*angle,side*span,1.05 if upper else .86)
	# A small leaded outline holds every transparent pane in its frame.
	cut([-3,-1,16,-10,46,-18,82,-20,106,-14,112,-4,101,9,74,15,
		39,11,22,4,1,6],Color("3d6b98be"),1.9)
	var panes := [
		[2,1,26,-10,34,2,17,2],
		[29,-11,48,-17,58,-9,37,1],
		[50,-17,80,-19,71,-5,61,-8],
		[84,-18,104,-13,90,-6,75,-5],
		[105,-12,110,-4,101,6,92,-5],
		[100,7,76,13,75,-3,90,-5],
		[72,13,53,11,61,-6,70,-3],
		[35,5,58,-6,49,10]
	]
	var colors := [GLASS,SKY,ICE,IRIS,SKY,GLASS,IRIS,SKY]
	for j in panes.size():
		var color:Color = colors[(j+int(upper)*2)%colors.size()]
		var glint := pow(maxf(0,sin(seconds*6-j*.6+i)),9)
		cut(panes[j],Color(color.lerp(ICE,glint),.84),.75,INDIGO)
	ink([1,-3,27,-12,46,-17,80,-20,103,-14],ICE,1.9)
	ink([3,2,36,3,59,-7,74,-4,91,-6,105,-13],BRASS,1.1)
	cut([76,-9,85,-14,91,-8,83,-3],BERRY,1.2)
	ink([81,-9,85,-12],SNOW,1.4)


func _limb(base:Vector2,side:int,i:int) -> void:
	var root_joint := base+Vector2(10*side,5+i*4)
	var bend := root_joint+Vector2((28-5*i)*side,15-6*i+sin(seconds*4+i)*3)
	var tip := bend+Vector2((19-9*i)*side,13+5*i-5*draw_back+6*strike)
	at()
	band(root_joint,bend,4,GLASS,1)
	taper(bend,tip,5,1.8,IRIS,1.7)
	at(bend)
	rivet(0,0,3.7,INDIGO)
	at(tip,-6*breath+22*draw_back-16*strike,side)
	cut([-4,-2,0,-5,4,0,-3,11],BRASS,1.2)


func _head(p:Vector2) -> void:
	var angle := -10+breath*4-10*draw_back+11*strike-7*fall
	for side in [-1,1]:
		at(p,angle-side*(3*breath+8*strike),side)
		ink([10,-9,15,-30,30,-37],NAVY,3.8)
		ink([10,-9,15,-30,30,-37],BRASS,1.5)
		cut([23,-33,27,-40,36,-40,31,-34],SKY,1.6)
	at(p,angle)
	cut([-29,1,-23,-16,-5,-23,16,-24,32,-5,16,15,-5,23,-22,14],INDIGO,2)
	cut([-22,8,-2,-5,24,4,16,14,-4,20],SKY)
	for side in [-1,1]:
		var q := p+Vector2(side*16-4,-2).rotated(deg_to_rad(angle))
		at(q,angle,side)
		cut([-8,-14,5,-19,14,-11,17,1,9,13,-4,14,-13,4],AMETHYST,1.6)
		dot(0,0,13,IRIS,1.3,BRASS)
		eye(q,angle,11 if side>0 else 9.5,ICE)
		at(q,angle,side)
		for j in 3:
			var a := -.5+j*.5
			dot(12.5*cos(a),12.5*sin(a),1.4,SKY)
	at(p,angle)
	cut([-17,-13,-4,-32,10,-18,1,-9,-4,9],BRASS,1.5)
	cut([-12,-15,-4,-28,4,-17,-4,-6],BERRY,1)
	ink([-10,-15,-5,-23,-5,-14],ICE,1.4)
	cut([-13,14,-6,10,3,14,-4,24],ICE,1.6)
	ink([-8,15,-4,18,0,15],GLASS,1)
