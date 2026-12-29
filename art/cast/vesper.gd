extends "res://art/cast/ink.gd"
## Vesper, the bell keeper. Coordinates in the 170-high drawing, from the
## midpoint of the planted talons. The shoulder clocks drive five flight
## feathers apiece. The keeper carries a broken right escapement.

const INDIGO := Color("373754")
const IRIS := Color("56568a")
const AZURE := Color("7f88b7")
const ROYAL := Color("262a48")
const PEACH := Color("f5ad65")
const COPPER := Color("c16a3c")
const CRACKLE := Color("b1c8c4")
const LIME := Color("d6fa87")
const THROAT := Vector2(-25,-108)
const HEART := Vector2(0,-55)
const POSES := ["idle","quill","rain","chime","open","hurt","close","defeat"]


## Warp only the three windups. A longer warning never drags a release,
## recovery or follow-through out of time with the collision logic.
static func phase(beat:float, extra:int) -> Array:
	var b := maxf(0,beat)
	if b<108+extra:
		return ["quill", (b*54/(54+extra) if b<54+extra else b-extra)/108.0]
	b -= 108+extra
	if b<87+extra:
		return ["rain", (b*54/(54+extra) if b<54+extra else b-extra)/87.0]
	b -= 87+extra
	if b<87+extra:
		return ["chime", (b*60/(60+extra) if b<60+extra else b-extra)/87.0]
	b -= 87+extra
	if b<138:
		return ["open", b/138.0]
	return ["close",clampf((b-138)/42.0,0.0,1.0)]


static func accent(t:float, start:float, peak:float, finish:float) -> float:
	return smoothstep(start,peak,t)*(1.0-smoothstep(peak,finish,t))


static func joints(pose:String, time:float, progress:float) -> Dictionary:
	var t := clampf(progress,0,1)
	var breath := sin(time*2.5)
	var curl := sin(time*2.5-.8)
	var arch := 0.0
	var spill := 0.0
	var draw_back := 0.0
	var cast := 0.0
	var bow := 0.0
	var toll := 0.0
	var recoil := 0.0
	var spread := 0.0
	var free := 0.0
	var ring := 0.0
	match pose:
		"quill":
			# Volley at 54, 78 and 102. The beak drives each quill, then
			# releases it without breaking the fixed projectile socket.
			draw_back = smoothstep(0,.39,t)*(1.0-smoothstep(.83,1,t))
			cast = accent(t,.39,54.0/108,.625)+accent(t,.625,78.0/108,.84)+accent(t,.84,102.0/108,1)
		"rain":
			arch = smoothstep(.02,.41,t)*(1.0-smoothstep(.59,.97,t))
			spill = accent(t,.37,.61,.99)
		"chime":
			bow = accent(t,0,.33,.55)
			toll = accent(t,.47,60.0/87,.92)
			spread = smoothstep(.73,1,t)
		"open","hurt":
			spread = 1.0
			if pose=="hurt": recoil = accent(t,0,.32,1)
		"close":
			spread = 1.0-smoothstep(0,.91,t)
		"defeat":
			ring = accent(t,0,.18,.52)
			free = smoothstep(.24,.83,t)
			spread = 1.0-smoothstep(.17,.68,t)
	var shift := Vector2(2*spread + 3*draw_back - 5*cast + 5*recoil - 4*toll + ring,
		breath*1.2 - 3*arch + 9*bow + 14*toll - 3*spread + 2*recoil + 10*free)
	var head := Vector2(-6,-122+curl*1.3) + shift
	head += Vector2(-6*cast + 6*arch + 6*recoil - 6*free,
		-5*draw_back - 5*arch + 5*toll + 4*bow + 4*recoil - 6*ring + 15*free)
	var tilt := -4 + curl*2 - 12*draw_back + 15*cast + 17*arch - 10*toll + 8*recoil - 13*free
	var sweep := Vector2(10+curl*2,13+breath*2)
	sweep += Vector2(74,54)*spread + Vector2(8,-10)*recoil + Vector2(10,22)*free
	sweep += Vector2(36,6)*draw_back + Vector2(21,9)*cast + Vector2(126,27)*arch + Vector2(-28,28)*spill
	sweep += Vector2(111,104)*bow + Vector2(9,10)*toll + Vector2(17,16)*ring
	var fan := .08+.68*arch+.27*spill+.4*cast+.5*bow+.72*spread+.12*free
	var swing := 4*curl + 9*cast + 11*recoil - 23*toll + 26*sin(t*PI*5)*ring
	var sleep := maxf(1.0-clampf(absf(fposmod(time+1.6,4.2)-.15)*11,0,1), free)
	return {"body":shift, "head":head, "tilt":tilt, "sweep":sweep, "fan":fan,
		"lid":maxf(sleep,maxf(.77*recoil,.6*toll)), "beak":cast+.45*arch+.7*toll+ring,
		"charge":draw_back, "storm":arch, "knock":toll, "recoil":recoil, "swing":swing,
		"spread":spread, "free":free, "bell":HEART+shift*.53}


func draw(c:CanvasItem, foot:Vector2, size:float, time:float, pose:String, progress:float) -> void:
	begin(c,foot,size/170.0,1)
	var j := joints(pose,time,progress)
	_feet(j.body)
	_body(j.body)
	_wing(j,1)
	_wing(j,-1)
	_bell(j,pose in ["open","hurt"])
	at(j.body)
	cut([-26,-96,23,-98,19,-83,11,-86,8,-81,-2,-83,-10,-78,-14,-83,-21,-81],
		CRACKLE,1.8)
	cut([-21,-92,19,-96,15,-86,8,-89,4,-84,-5,-87,-10,-81,-13,-85,-19,-84],SNOW)
	_face(j,time,pose,progress)
	end()


func _feet(shift:Vector2) -> void:
	for side in [-1,1]:
		var x := 18.0*float(side)
		var shin := Vector2(x+shift.x,-32+shift.y)
		var heel := Vector2(x,-8)
		var knee := hinge(shin,heel,16,1)
		at()
		band(shin,knee,8,SLATE,2)
		band(knee,heel,5,BRASS,1.7)
		at(knee)
		dot(0,0,4.2,COPPER,1.4)
		at(heel)
		cut([-4,-5,5,-3,8,3,5,7,-14,7,-13,3],BRASS,1.6)
		for i in 3:
			var dx := -13+i*6
			cut([dx,1,dx+4,3,dx+3,6,dx-3,7],SUN,1.0)


func _body(shift:Vector2) -> void:
	at(Vector2(shift.x,0),0,1,(94.0-shift.y)/94.0)
	cut([-2,-111,28,-95,43,-61,29,-21,12,-24,1,-12,-15,-26,-26,-20,-36,-59,-30,-93],
		INDIGO,2.7)
	cut([-28,-66,28,-66,17,-35,1,-19,-18,-34],IRIS)
	ink([-18,-35,0,-20,18,-35],BRASS,1.9)
	cut([-8,-32,0,-24,8,-32,4,-21,0,-15,-4,-21],SUN,1.2)
	for side in [-1,1]:
		var x := 19.0*float(side)
		cut([x-8,-89,x+9,-92,x+6,-63,x,-33,x-7,-60],PEACH,1.6)


func _wing(j:Dictionary, side:int) -> void:
	var angle:float = j.sweep.x if side<0 else j.sweep.y
	var fan:float = j.fan
	var far := side>0
	var stretch := .69 if far else 1.0
	var joint:Vector2 = j.body + Vector2(22 if far else -26,-83)
	var shoulder := joint + Vector2(side*10*stretch*cos(deg_to_rad(angle*.62)),4)
	var elbow := shoulder + Vector2(side*stretch*sin(deg_to_rad(angle*.93+8)),
		cos(deg_to_rad(angle*.93+8))) * 16
	# The folding upper arm keeps the tips clear of the floor on impact.
	var unfold := smoothstep(14,81,angle)
	var length := 1.0-maxf(0.0,j.body.y-1.0)*.021
	length *= lerpf(.93,.78,unfold) if far else 1.0+.30*unfold
	var wrist := elbow + Vector2(side*stretch*sin(deg_to_rad(angle)),
		cos(deg_to_rad(angle))) * 9
	at()
	band(joint,shoulder,16,AZURE,2)
	band(shoulder,wrist,20,ROYAL,1.8)
	for i in 5:
		var a := angle+(i-2)*(11+8*fan)
		var pivot := wrist+Vector2(side*(i-2)*1.1,0).rotated(-side*deg_to_rad(angle))
		var span:float = [34,43,47,44,37][i]*length
		at(pivot,-side*a,side*(.95 if far else 1.07+unfold*.18),span/47.0)
		var color:Color = [INDIGO,IRIS,AZURE,IRIS,INDIGO][i]
		if not far and i==2: color = color.lerp(PEACH,j.charge)
		if not far and i in [0,4]: color = color.lerp(BRASS,j.storm)
		cut([-8,-1,7,-2,9,21,6,36,0,47,-7,32,-9,13],color,1.7)
		cut([-8,2,-1,4,0,43,-6,30],ROYAL)
		cut([-7,19,-1,25,8,17,6,24,0,33,-6,27],SUN if i%2==0 else CRACKLE)
		ink([0,12,0,41],BRASS,1)
		if i in [0,4]:
			ink([6,15,5,31,1,44],BRASS,1.3)
	# The trailing edge bends after the primary fan has lifted.
	at(elbow,-side*(angle*.81+6),side,.83 if far else 1.0)
	cut([-9,-12,10,-14,16,-5,14,16,9,13,4,24,-2,18,-9,23,-15,7],INDIGO,1.8)
	cut([-14,1,-7,7,-2,4,3,8,12,1,12,10,5,16,-1,12,-6,16],CRACKLE)
	ink([-14,3,-7,8,-1,5,4,10,13,2],BRASS,1.3)
	at(shoulder,-side*angle*.53,side)
	cut([-16,-6,-10,-12,[2,-21,20,-13,17,3],12,15,7,10,1,17,-4,11,-13,13],IRIS,2)
	cut([-13,-6,-9,-10,[1,-19,16,-12,16,2],9,-2,6,2,4,-3,-8,3],AZURE)
	dot(1,-1,10.5,BRASS,1.7)
	dot(1,-1,7,ROYAL,1)
	dot(1,-1,3.5,MADDER if far else SUN)
	ink([-1,-3,2,0],SNOW,1.3)

func _bell(j:Dictionary, bright:bool) -> void:
	var swing:float = j.swing
	var aperture:float = j.spread
	var p:Vector2 = j.bell
	at(p)
	dot(0,0,27,ROYAL,2.2)
	dot(0,0,24,JADE if bright else INDIGO,1.6,BRASS)
	if bright:
		dot(0,0,20,LIME)
		dot(0,0,18,JADE)
		for i in 8:
			at(p,45.0*i)
			cut([0,-23,1.5,-20,0,-17,-1.5,-20],SUN)
	var hinge_point := p-Vector2(0,15)
	at(hinge_point,swing)
	dot(0,3,3.6,BRASS,1.4)
	var clapper := hinge_point+Vector2(0,27).rotated(deg_to_rad(swing*1.65))
	at(clapper)
	dot(0,0,4.6,SUN if bright else COPPER,1.4)
	at(hinge_point,swing)
	cut([-16,25,-11,20,-9,11,[-6,2,6,2,9,11],11,20,16,25],
		LIME if bright else CAMEL,1.9)
	cut([0,5,7,10,10,20,13,23,3,21,3,12],FERN if bright else COPPER)
	ink([-7,17,-5,11,-2,8],SNOW if bright else SUN,2.5)
	ink([-13,22,13,22],NAVY,1.4)
	ink([-14,24,14,24],SUN,1.6)
	# Overlapping indigo shutters slide apart to reveal the striker.
	if aperture<1.0:
		for side in [-1,1]:
			at(p+Vector2(side*20*aperture,0),0,side*(1.0-aperture*.65),1.0-.95*smoothstep(.73,1,aperture))
			cut([0,-23,13,-20,22,-7,20,13,8,22,0,23],INDIGO,1.5)
			cut([2,-21,13,-18,19,-7,16,9,6,17,3,11],IRIS)
			ink([18,-5,9,2,4,2],BRASS,1.6)
			cut([0,-10,8,0,0,10],COPPER,1.2)
			cut([0,-6,4,0,0,6],MADDER)
		if aperture<.02:
			at(p)
			band(Vector2(0,-5),Vector2(0,4),2.4,PEACH,1)


func _face(j:Dictionary,time:float,pose:String,t:float) -> void:
	var head:Vector2 = j.head
	var tilt:float = j.tilt
	at(head,tilt)
	# A broken brass escapement on the near side of the porcelain ruff.
	dot(27,-9,18,BRASS,1.7)
	dot(27,-9,14,INDIGO,1.2)
	for i in 7:
		at(head+Vector2(27,-9).rotated(deg_to_rad(tilt)),tilt+clock_angle(time)+i*45)
		cut([-3,-14,-3,-21,3,-21,3,-14],BRASS,1.2)
	at(head,tilt)
	cut([-29,-16,-43,-36,-20,-30,2,-33,28,-28,38,-39,36,-13,
		[48,12,27,33,0,41],[-22,34,-46,11,-38,-13]],INDIGO,2.3)
	cut([-40,-32,-20,-26,-9,-19,-29,-21],AZURE)
	cut([26,-23,36,-34,29,-14],BRASS)
	# The longest hand of the clock serves as a crest.
	cut([-9,-23,4,-40,31,-46,17,-38,25,-38,9,-31,3,-22],BRASS,1.6)
	cut([-5,-26,5,-38,24,-44,9,-36],SUN)
	ink([-5,-22,-1,-33,-4,-37],PEACH,1.7)
	cut([-4,-19,[-29,-39,-42,-14,-35,2],[-31,18,-19,25,-3,35],
		[15,29,32,17,35,-3],[39,-30,11,-32,-4,-19]],PEACH,1.5)
	cut([-4,-16,[-24,-35,-40,-12,-32,2],[-26,20,-12,22,-3,32],
		[11,22,28,17,32,-3],[34,-22,17,-32,-4,-16]],SNOW)
	cut([26,-16,[38,1,19,20,-2,31],11,20,7,20,18,13,14,12,25,6],CRACKLE)
	cut([-5,-15,-1,-9,-5,4,-8,-10],BRASS)
	for i in 3:
		var x := 11+i*4
		var y := 19-i*3
		ink([x-3,y-2,x,y],CAMEL,1.4)
	# Etched lines and a split seam over the repaired right cheek.
	ink([31,-7,26,-2,29,4,23,7],COPPER,1.2)
	ink([-28,5,-24,10,-19,11],BRASS,1.4)
	_eye(head,tilt,-1,j)
	_eye(head,tilt,1,j)
	at(head,tilt)
	cut([-12,5,-3,7,-6,16+j.beak*6,-11,17+j.beak*5],COPPER,1.4)
	cut([-15,14,-14,8,-7,0,0,6,-6,9,-12,17],BRASS,1.5)
	cut([-13,9,-7,1,-3,5,-10,8,-12,13],SUN)
	var socket := smoothstep(.18,.41,t)*(1.0-smoothstep(.95,1.0,t)) if pose=="quill" else 0.0
	if socket>.06:
		# The quill is fetched under the chin, then driven from the throat.
		var q:float = socket
		var tip := (head+Vector2(-12,17).rotated(deg_to_rad(tilt))).lerp(THROAT,q)
		at(tip,-12,q,q)
		cut([-17,0,-7,-4,4,-2,1,0,3,2,-6,4],PEACH,1.2)
		ink([-15,0,0,0],SUN,1.2)


func _eye(head:Vector2, tilt:float, side:int, j:Dictionary) -> void:
	var far := side<0
	var p := head+Vector2(-4+16*side,-4).rotated(deg_to_rad(tilt))
	var lid:float = j.lid
	var radius := 7.7 if far else 9.4
	at(p,tilt)
	if not far:
		dot(0,0,12,BRASS,1.2)
		dot(0,0,10.3,COPPER)
	dot(0,0,radius,NAVY,1)
	if lid<.96:
		at(p,tilt,1.0,1.0-lid)
		var lamp := SUN.lerp(SCARLET,j.charge)
		cut([-7,0,[-7,-8,6,-9,6,-1],[6,8,-7,8,-7,0]],lamp)
		cut([-6,0,[-6,-6,2,-6,2,0],[2,5,-6,6,-6,0]],NAVY)
		cut([-6,-3,-4,-5,-2,-3,-4,-1],SNOW)
	else:
		ink([-6,-2,-2,1,2,1,6,-2],SUN,1.5)
	at(p,tilt,side)
	var low:float = 1.4*j.charge + 2.8*j.knock - 3*j.storm
	cut([-11,-3+low,-8,-10+low,2,-13,14,-12,7,-8,0,-9,-7,-6+low],INDIGO)
	ink([-10,-6+low,0,-11,8,-11],BRASS,1.1)


static func clock_angle(time:float) -> float:
	return fposmod(time,16.0)*22.5
