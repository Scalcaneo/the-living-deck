extends "res://art/cast/ink.gd"
## Reference studies, separate from the gameplay drawings. Position the
## asymmetrical equipment against the anatomy before adapting another view.

const Fauna = preload("res://art/animals.gd")
const Actors = preload("res://art/actors.gd")
const Press = Actors.Press
const SERIF = preload("res://assets/fonts/CormorantGaramond.ttf")
const SANS = preload("res://assets/fonts/AlegreyaSans-Medium.ttf")
const LABEL = preload("res://assets/fonts/AlegreyaSans-Bold.ttf")
const LIO := ["Field illustrator","62 units","24 × 10 hat   •   11 × 10 atlas","Right hand throws and offers. The reed sits on the right brim.",
	"Spine    −24° to 62°      /      head    −17° to 58°","Boots plant for seven ticks per stride. The scarf trails the collar."]
const ORRA := ["Museum director","160 units","60 × 11 bill   •   36 × 44 plate","The right glove braces. The left turns the catch on the breastplate.",
	"Beak    −36° to 21°      /      latch    0° to 70°","The folded printing blades slide into sockets above the floor."]
const EMOTIONS := ["Fear","Anger","Exhaustion","Confidence","Surprise","Relief"]
const PARCHMENT := Color("faf1d4")
const GUIDE := Color("bbbd9e")
var lead := Actors.new()
var fauna := Fauna.new()
var press := Press.new()


func _type(s: String, x: float, y: float, n: int, font := SANS, color := CLOTH) -> void:
	canvas.draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,color)


func draw(c: CanvasItem, id: String) -> void:
	if id == "companions":
		_companions(c)
		return
	var is_lio := id == "lio"
	var notes := LIO if is_lio else ORRA
	c.draw_rect(Rect2(0,0,1920,1120),PARCHMENT)
	begin(c,ZERO,1,1)
	_type("THE LIVING DECK     /     ACTOR STUDY      "+("01" if is_lio else "02"),54,51,19,LABEL,AUBURN)
	_type(id.capitalize(),54,133,82,SERIF)
	_type(notes[0]+"    /    "+notes[1],273,122,26,SANS)
	_type("Light from upper left",1535,66,23,LABEL)
	_type("Measured in game units",1535,99,22)
	ink([1480,37,1517,78,1502,77],CLOTH,3)
	ink([1517,78,1518,62],CLOTH,3)
	ink([54,160,1866,160],CLOTH,2)
	var height := 370.0
	var scale := height / (62 if is_lio else 160)
	var views := ["Front","Three-quarter","Side","Back"]
	for y in [0,20,38,62] if is_lio else [0,52,98,160]:
		var line: float = 570 - scale*y
		ink([54,line,1866,line],GUIDE,1)
		_type(str(y),55,line-6,17)
	for i in 4:
		var center := Vector2(284 + i * 441,570)
		var rear := i == 3
		var turn := 0.58 if i == 1 else 0.0
		_type(views[i],center.x-44,618,24,LABEL)
		if i == 2:
			if is_lio:
				lead.lio(c,center,height,0.0)
			else:
				lead.orra(c,center,height,0.0)
		else:
			begin(c,center,scale,1)
			if is_lio:
				_lio_view(rear,turn)
			else:
				_orra_view(rear,turn)
	begin(c,ZERO,1,1)
	ink([54,646,1866,646],GUIDE,1.8)
	_type("Expression keys",54,704,35,SERIF)
	for i in 6:
		var p := Vector2(167+185*i,906)
		_type(EMOTIONS[i],p.x-47,948,23,LABEL)
		begin(c,p,6.2 if is_lio else 4.4,1)
		var tilt: float = [-7,7,12,0,-6,5][i]
		if is_lio:
			_face(false,0.18,i,tilt)
		else:
			_woman(false,-0.2,i,tilt)
	begin(c,ZERO,1,1)
	_type("Equipment & motion",1218,704,35,SERIF)
	_type(notes[2],1218,763,24,LABEL)
	_type(notes[3],1218,811,21)
	_type(notes[4],1218,858,22,LABEL)
	_type(notes[5],1218,901,21)
	ink([54,994,1866,994],GUIDE,1.8)
	var colors := [NAVY,CLOTH,JADE,PALE,CHALK,FERN,BRASS,MADDER]
	for i in colors.size():
		var x := 56+157*i
		c.draw_rect(Rect2(x,1039,36,36),colors[i])
		c.draw_rect(Rect2(x,1039,36,36),GUIDE,false,1)
		_type("#"+colors[i].to_html(false).to_upper(),x+49,1064,18)
	_type("Folding Marsh      /      Plate  "+("I" if is_lio else "II"),1490,1065,25,SERIF)
	end()


func _lio_view(rear: bool, turn: float) -> void:
	for side in [-1,1]:
		at(Vector2(side * (5 - turn),0),0,side,1)
		cut([-5,-25,4,-25,4,-13,2,-4,-3,-4,-4,-14],JADE,0.8)
		cut([-4,-24,0,-17,-3,-10],CLOTH)
		if turn > 0 and side == -1:
			at(Vector2(side*4,0))
		cut([-3,-10,3,-10,3,-4,6,-2,6,0,-4,0],AUBURN,0.7)
		ink([-3,-8,3,-8],BRASS,1.1)
		ink([-3,-1,5,-1],SUN,0.6)
	at(Vector2(turn,-24),5.0*turn,1-turn*0.15,1)
	cut([-8,-15,0,-18,8,-15,7,-7,10,3,1,2,-1,1,-10,3,-7,-6],Actors.OCHRE,1)
	cut([-8,-14,-6,-16,-1,-4,-9,1],Actors.COPPER)
	ink([-8,-3,8,-3],AUBURN,2.7)
	ink([-8,-4,8,-4],BRASS,0.5)
	at(Vector2(0,-24),-8*turn,-1 if rear else 1,1)
	ink([6,-16,-8,-4],AUBURN,2.3)
	ink([5,-16,-8,-5],SUN,0.5)
	cut([-13,-6,-3,-5,-4,5,-14,4],AUBURN,0.9)
	cut([-13,-5,-3,-4,-4,4,-14,3],JADE,0.6)
	ink([-12,-4,-5,-3,-6,2,-13,1,-12,-4],CYAN,0.6)
	cut([-10,-3,-8,-1,-10,1,-11,-1],SUN)
	for side in [-1,1]:
		at(Vector2(side * (7-turn*4),-38),-34*turn if side == 1 else -17*turn,side,1)
		cut([-3,-1,0,-4,4,-2,7,7,4,12,-1,11,-2,6],SNOW,0.85)
		cut([2,0,2,6,5,8,0,6,-2,0],PALE)
		ink([-1,9,5,10],JADE,1)
		dot(1,-1,1.6,JADE,0.5)
		cut([0,11,4,11,5,17,4,20,1,20,-1,17],Actors.SKIN,0.65)
		ink([0,15,5,15],AUBURN,1.5)
	at(Vector2(turn,-42))
	cut([-9,0,-3,-2,8,-1,7,3,1,5,-7,3],MADDER,0.8)
	if rear:
		cut([-2,1,0,1,6,11,2,9,0,13],PLUM,0.6)
		cut([-1,1,2,1,-3,13,-4,10,-7,11],SCARLET,0.7)
	at(Vector2.ZERO)
	_face(rear,turn,3,0,Vector2(0,-42))


func _face(rear: bool, turn: float, emotion: int, angle: float, offset := ZERO) -> void:
	at(offset,angle)
	cut([-7,-13,7,-14,9,-4,7,-5,8,-1,2,-2,-1,0,-6,-1,-9,-3,-7,-6,-9,-6],CLOTH,0.85)
	if not rear:
		at(offset+Vector2(turn*5,0),angle,1-turn*0.15)
		cut([-7,-12,6,-12,6,-6,[6,1,-4,1,-6,-5]],Actors.SKIN,0.8)
		cut([-8,-11,-2,-12,3,-10,1,-10,-1,-8,-3,-10,-5,-6,-7,-7],NAVY)
		for side in [-1,1]:
			var eye: float = side * (3 - turn*0.7) + turn
			var closed := emotion in [2,5]
			dot(eye,-6.6,2.47,SUN,0.55)
			dot(eye,-6.6,2.0,Actors.SKIN)
			if closed:
				ink([eye-1,-6.4,eye,-6.1,eye+1,-6.4],NAVY,0.65)
			else:
				dot(eye+turn,-6.55,1.22 if emotion in [0,4] else 0.95,NAVY)
				dot(eye+turn-0.3,-6.8,0.3,CHALK)
			var slope: float = [0.9,-1.3,0.3,0.0,0.7,-0.6][emotion]
			ink([eye-side*1.2,-9.5-slope*0.5,eye+side*1.5,-9.5+slope*0.5],NAVY,0.65)
		ink([-0.8+turn,-6.9,0.8+turn,-6.9],NAVY,0.6)
		_mouth(Vector2(turn,-2.9),emotion,1)
	else:
		for x in [-5,-2,1,4]:
			ink([x,-8,x-1,-5,x+0.5,-3],JADE,0.6)
	at(offset,angle,-1 if rear else 1,1)
	cut([-12,-10,-8,-13,-7,-17,[-6,-21,6,-21,7,-17],8,-13,12,-10,[8,-11,-5,-11,-12,-10]],Actors.OCHRE,0.9)
	cut([-8,-15,[-6,-16,5,-16,8,-15],8,-12,-8,-12],JADE,0.6)
	ink([-10,-10.7,-5,-11.8,4,-11.8,10,-10.7],SNOW,0.65)
	cut([-6,-13,-13,-19,-9,-19,-7,-17],FERN,0.45)
	dot(-6,-13.5,1.45,MADDER,0.5)
	dot(-6.3,-13.7,0.5,SUN)


func _mouth(at_point: Vector2, emotion: int, scale: float) -> void:
	var x := at_point.x
	var y := at_point.y
	if emotion in [0,4]:
		dot(x,y,scale * (1.1 if emotion == 4 else 0.65),AUBURN)
	else:
		var rise: float = [0,-0.4,-0.3,0.25,0,0.8][emotion]
		ink([x-scale*1.4,y,x,y+rise*scale,x+scale*1.4,y],AUBURN,scale*0.6)


func _orra_view(rear: bool, turn: float) -> void:
	press.begin(canvas,root.origin,zoom,1)
	press._legs(ZERO)
	press._coat(ZERO)
	for side in [-1,1]:
		press.begin(canvas,root.origin,zoom,side)
		press._wing(Vector2(15 + turn * 5,-81),-9.0 - turn*side*30,0.0)
	press.begin(canvas,root.origin,zoom,1)
	press._plate(Vector2(-turn*9,-62),0,0,false)
	for side in [-1,1]:
		at(Vector2((19-5*turn)*side,-75),turn*44 if side == 1 else 4*turn,side,1)
		cut([-4,-5,5,-5,12,18,10,33,1,31,1,17],PLUM,1.3)
		cut([3,23,10,25,10,31,11,38,8,43,4,39],BRASS,1.4)
		dot(6,15,5,JADE,1.6)
		dot(6,15,2,SUN)
		cut([-9,2,-9,-6,0,-10,8,-5,10,5,3,2,2,7],SNOW,1.6)
		dot(0,-2,4,JADE,1.2)
	if rear:
		at(Vector2(0,-78))
		cut([-19,-12,16,-11,12,25,1,38,-15,26],CLOTH,1.6)
		for y in range(-9,24,7):
			ink([-11,y,0,y+6,11,y],Press.FOG,1.7)
	_woman(rear,-turn,3,0,Vector2(-turn * 6,-88))
	at()
	var side_rail := -1 if rear else 1
	var pivot := Vector2(25 * side_rail,-126)
	var crown := Vector2(-turn * 26,-148)
	taper(Vector2(18 * side_rail,-86),pivot,14,11,Press.FOG,1.6)
	taper(pivot,crown,12,9,Press.ENAMEL,1.6)
	press.at()
	press._bolt(pivot.x,pivot.y,7)
	at(crown)
	cut([-11,-4,-6,-11,5,-11,12,-3,8,7,0,10,-9,7],SNOW,1.5)
	if rear:
		cut([-9,-5,-1,-10,12,-3,7,-3,11,7,4,4,-2,15,-4,5,-10,8],Press.FOG,1.3)
	else:
		for side in [-1,1]:
			dot(side*7,0,3,MADDER,1)
			dot(side*7,0,1,SUN)
		cut([-4,2,0,-3,5,2,-turn*58,18],BRASS,1.4)
		ink([0,-1,-turn*54,16],CAMEL,1)
	press.end()


func _woman(rear: bool, turn: float, emotion: int, angle: float, offset := ZERO) -> void:
	at(offset,angle)
	dot(2,-22,8,Press.FOG,1.3)
	dot(0,-13,12,Press.STEEL,1.3)
	cut([-12,-12,[-13,-29,12,-31,12,-12],6,-14,1,-19,-6,-13],SNOW,1.3)
	if rear:
		dot(3,-17,9,Press.FOG,1.2)
		ink([-3,-20,4,-11,8,-8],Press.STEEL,1.5)
	else:
		cut([-9,-13,-2,-19,9,-14,8,-6,1,0,-3,0,-8,-5],Press.ROSE,1.2)
		for side in [-1,1]:
			var eye: float = side * 4 + turn*3
			var raised: float = [1,-2,1,-0.5,1.5,0][emotion]
			ink([eye-side*2,-13-raised,eye+side*2,-13.1+raised],NAVY,1.1)
			ink([eye-side*2,-10,eye+side*3,-11],NAVY,1.3)
			if emotion not in [2,5]:
				dot(eye,-10,1.05,NAVY)
			dot(side*10,-6,1.9,BRASS,0.7)
			cut([side*10,-4,side*12,0,side*10,3,side*8,0],SCARLET,0.7)
		ink([turn*4,-11,turn*4-1,-7,turn*4+1,-7],CAMEL,0.8)
		_mouth(Vector2(turn*3,-3.8),emotion,1.5)
	if rear:
		at(offset,angle,-1,1)
	ink([4,-18,14,-32],BRASS,1.4)
	cut([9,-26,12,-32,17,-34,14,-28],MADDER,1.1)


func _companions(c: CanvasItem) -> void:
	var ids := ["sedge","purl","knell"]
	var names := ["Reed-backed hare","Rafter moth","Ceramic crab"]
	var notes := [
		["Heel braces on the ground.","The ears flatten before contact."],
		["The forewing has a sewn notch.","The forelegs count stitches."],
		["One square claw bears the load.","Four legs spread before the gift."],
	]
	var response := [
		["Brace both heels.","Cock one heel.","Test the open hand."],
		["Fold the wings.","Cast the thread.","Catch the cuff."],
		["Stack both claws.","Tip the shell.","Let go of the key."],
	]
	c.draw_rect(Rect2(0,0,1920,1120),PARCHMENT)
	begin(c,ZERO,1,1)
	_type("THE LIVING DECK     /     COMPANION STUDY      01",54,51,19,LABEL,AUBURN)
	_type("Tracks & postures",54,133,72,SERIF)
	_type("Light from upper left",1535,64,23,LABEL)
	_type("Contact at drawing twelve",1535,99,22)
	ink([1480,37,1517,78,1502,77],CLOTH,3)
	ink([1517,78,1518,62],CLOTH,3)
	ink([54,160,1866,160],CLOTH,2)
	for i in 5:
		var x: int = [60,463,820,1182,1515][i]
		_type(["Field note","At rest","Guard","Explore","Reunion"][i],x,214,28,LABEL)
	for i in 3:
		var y := 230 + 275*i
		var id: String = ids[i]
		ink([54,y,1866,y],GUIDE,1)
		_type(id.capitalize(),58,y+70,56,SERIF)
		_type(names[i],58,y+106,21,LABEL,AUBURN)
		_type(notes[i][0],58,y+158,22)
		_type(notes[i][1],58,y+193,22)
		fauna.draw(c,id,Vector2(547,y+232),208,0.38)
		fauna.print_at(c,id,Vector2(707,y+91),58,CLOTH)
		fauna.draw(c,id,Vector2(707,y+193),54,0.38,"silhouette")
		fauna.draw(c,id,Vector2(900,y+212),192,0.21,"guard")
		fauna.draw(c,id,Vector2(1256,y+212),192,0.21,"explore")
		var contact := Vector2(1533,y+216)
		var palm := contact + lead.palm(12) * 2.85
		lead.lio(c,contact,62*2.85,1.0,"reunion",1,12)
		var margin: Vector2 = [Vector2(0.4,0.17),Vector2(0.16,0.10),Vector2(0.43,0.11)][i]
		fauna.draw(c,id,palm + margin*142,142,1.0,"reunion",-1,12)
		for group in 3:
			_type(response[i][group],820+group*354,y+247,22,SANS,AUBURN)
	ink([54,1055,1866,1055],CLOTH,1.5)
	_type("Folding Marsh      /      Plate III",1490,1092,25,SERIF)
	end()
