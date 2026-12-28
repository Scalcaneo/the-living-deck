extends "res://art/fauna/brush.gd"
## Ceramic carapace. Four jointed supports plant before the key changes hands.

const GLAZE := Color("#fff0c7")
const SHADOW := Color("#89bbba")
const BLUE := Color("#31527a")
const COPPER := Color("#ee804f")
const LACQUER := Color("#d9493d")
const CORAL := Color("#ffb276")
const ENAMEL := Color("#376187")
const PEAK := [0,1,0,-2,-4,-3,-1,2,4,5,3,2,1,0,1,2]
const TIP := [0.0,-0.04,-0.1,-0.08,0.0,0.04,0.06,0.11,0.16,0.19,0.23,0.26,0.24,0.21,0.18,0.17]
const SPREAD := [0.0,0.0,0.0,0.08,0.15,0.37,0.64,0.89,1.0,1.0,1.0,1.0,1.0,1.0,1.0,1.0]
const OFFER := [0.0,0.0,0.02,0.0,0.02,0.05,0.18,0.39,0.61,0.82,0.94,1.0,1.0,1.0,1.0,1.0]
const RELEASE := [0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.12,0.31,0.60,0.88,1.0]

func paint() -> void:
	var meet := pose == "reunion"
	var stack := pose == "guard" or pose == "act"
	var slide := pose == "explore"
	var peak := channel(PEAK) if meet else sin(3*t)*1.85
	var tip := channel(TIP) if meet else sin(3*t+0.7)*0.027
	var spread := channel(SPREAD) if meet else 0.0
	var give := channel(OFFER) if meet else 0.0
	var release := channel(RELEASE) if meet else 0.0
	if meet:
		peak += 0.95 * sin(t*3.0) * smoothstep(11.0,15.0,beat)
	var twitch := sin(t*4.6)
	if slide:
		tip += 0.28
		peak += 2.5
	for side: int in [-1,1]:
		for front in [false, true]:
			part(Vector2.ZERO,0,Vector2.ZERO,Vector2(side,1))
			_support(front, spread, peak+tip*side*28)
	part(Vector2(0,peak),tip,Vector2(0,-60))
	_shell()
	_face(twitch,give)
	# Each shoulder stays underneath the shell rim.
	part()
	var big := Vector2(-66,-51+peak+twitch*1.7).lerp(Vector2(-52,-39),give)
	var little := Vector2(62,-55+peak-twitch*1.4).lerp(Vector2(56,-39),give)
	little.x -= release*13
	var cock := -0.15+twitch*0.06-give*0.12
	var aim := 0.04-0.11*twitch+give*0.63
	if stack:
		big = Vector2(-47,-33)
		little = Vector2(-41,-66)
		cock = -1.39
		aim = -1.45
	elif slide:
		big.y -= 13
		little.y += 12
	for side: int in [-1,1]:
		var wrist := little if side == 1 else big
		var line := [side*21,-40+peak,side*47,-28+peak,wrist.x,wrist.y]
		l(line,INK,16)
		l(line,RUST,10)
		o(side*47,-28+peak,7.5,7.5,COPPER,2.5)
		o(side*46,-31+peak,3,2,CORAL)
	part(big,cock)
	_claw(false,0.07)
	part(little,aim,Vector2.ZERO,Vector2(-0.8,0.8))
	_claw(true,release*0.21)
	if stack:
		part(Vector2(-66,-61),3.72)
	else:
		# The key follows the turning wrist, then rests on the palm as the claw opens.
		var hold := little + Vector2(2,-18).rotated(aim)
		hold = hold.lerp(Vector2(71,-29),smoothstep(0.6,1.0,give))
		part(hold,lerpf(-0.35+sin(t*4.6)*0.09,0.41,give))
	_key()

func _support(front: bool, spread: float, drop: float) -> void:
	var toe := (28 if front else 58)+spread*(10 if front else 12)
	var knee := (25 if front else 57)+spread*6
	var joint := -25.0+drop*0.5
	var color := RUST if front else CLAY
	p([12,-41+drop,knee+3,joint-10,knee+7,joint+1,toe+2,-1,toe-5,-4,knee-7,joint+4,8,-28+drop],color,3.3)
	o(knee,joint,7,6,COPPER if front else RUST,2.2)
	l([knee-3,joint-4,knee+2,joint-4],CORAL,1.8)
	l([toe-3,-10,toe+2,-11],GILT,2)

func _shell() -> void:
	p([-55,-71,[-54,-107,-33,-121,-8,-120],[19,-125,49,-104,54,-74],[59,-40,-47,-35,-55,-71]],GLAZE,4.2)
	p([-52,-73,[-53,-95,-38,-110,-25,-111],[-42,-83,-5,-91,11,-92],[30,-92,39,-93,46,-92],52,-73,[-7,-53,-29,-68,-52,-73]],SHADOW,0)
	p([-44,-95,[-22,-109,27,-108,43,-94],44,-88,[-3,-101,-23,-95,-44,-89]],BLUE,0)
	l([-38,-103,[-20,-113,13,-114,32,-104]],BLUE,2.5)
	# Cobalt marsh buds fired into the porcelain.
	for i in 5:
		var x := (i-2)*15
		var y := -84+absf(x)*0.19
		o(x,y,3.6,7,ENAMEL,0,-0.28)
		o(x+5,y+1,1.7,4.8,BLUE,0,0.5)
		o(x-5,y+2,1.7,4.8,BLUE,0,-0.7)
		o(x,y-10,1.5,1.5,GLAZE)
	o(-19,-110,11,2.5,SHINE,0,-0.28)
	p([-12,-116,-9,-123,-14,-129,[-11,-135,7,-135,12,-130],7,-123,9,-116],BLUE,2.8)
	l([-10,-129,4,-130],TIDE,2)
	o(-2,-116,14,4,GILT,2.1)
	# Repaired rim, one bright seam.
	l([24,-111,20,-104,28,-100,22,-90,28,-82],GILT,2.3)
	p([-54,-82,[-33,-65,28,-67,53,-82],58,-79,57,-70,48,-63,[-17,-43,-52,-60,-59,-71],-59,-78],GILT,3)
	l([-55,-77,[-33,-62,30,-63,53,-77]],PALE,2.8)
	l([-44,-65,[-18,-57,23,-57,46,-66]],CLAY,1.8)

func _face(twitch: float, give: float) -> void:
	p([-45,-56,[-46,-73,41,-74,43,-55],38,-44,[25,-27,-31,-27,-40,-41]],LACQUER,3.7)
	p([-32,-50,[-18,-62,25,-64,37,-49],[15,-28,-16,-34,-32,-50]],COPPER,0)
	p([-19,-39,[3,-29,19,-38,26,-40],17,-31,[10,-27,-7,-26,-16,-33]],GLAZE,2.4)
	l([-11,-34,11,-34],BLUE,1.6)
	for side: int in [-1,1]:
		var x := 5+side*16+twitch*2+give*6
		var y := -69-side*1.6+give*5
		l([x-side*3,-50,x,y],INK,13)
		l([x-side*3,-50,x,y],COPPER,7.5)
		var h := 0.35+0.65*blink(2.3+side*0.025)
		o(x,y,11.6,12.5*h,GILT,2.8)
		o(x+0.6,y,8.4,9.6*h,INK)
		if h>0.5:
			o(x+3+give,y-3+give*4,3,3,SHINE)
			o(x-1+give,y+3,1.4,1.4,TIDE)
		for j in 3:
			o(side*(19+j*4),-49+absf(1-j)*2,1.4,1.4,CLAY)
	l([1,-49,5,-47,10,-49],INK,1.65)

func _claw(small_claw: bool, opening: float) -> void:
	p([-19,8,[-29,6,-32,-19,-30,-30],-26,-35,-3,-35,2,-29,-7,-25,-6,-17,-2,-12,11,-10,17,-15,24,-13,26,0,16,10,7,13],LACQUER,3.8)
	p([-26,-29,-22,-32,-7,-32,-10,-26,-12,-14,-2,-7,18,-6,12,1,-16,2,-24,-7],COPPER,0)
	l([-24,-22,-21,-28,-13,-28],CORAL,3.4)
	p([-18,3,11,5,21,0,14,8,5,11,-15,7],CLAY,0)
	for i in 3:
		l([-16+6*i,-4,-13+6*i,0],RUST,1.7)
	var arc := opening*29
	p([4,-11,8+arc,-29,13+arc,-37,24+arc,-37,27+arc,-28,21+arc,-11,15,0],LACQUER,3)
	p([11+arc,-31,17+arc,-35,23+arc,-32,18+arc,-27,11+arc,-20],CORAL,0)
	l([-5,-29,-3,-25],PALE,1.8)
	if not small_claw:
		l([-25,-14,-23,-9],CORAL,2.2)

func _key() -> void:
	p([-2,-4,22,-4,22,8,17,8,17,4,13,4,13,8,9,8,9,2,-2,2],GILT,2.3)
	o(-2,-1,8,8,GILT,2.7)
	o(-2,-1,3.8,3.8,CLAY,1.5)
	l([8,-2,20,-2],PALE,1.3)
	o(-5,-6,2,1.3,SHINE)
