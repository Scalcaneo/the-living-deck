extends RefCounted
## All times are simulation ticks. Each seal is a live attack. Answer it with
## the indicated animal before impact to clear the field and unlock the core.
const NAMES := ["Orra","Vesper","Brine","Flint","Loom","Prism","Tempest"]
const AREAS := ["Reedbank","Rookery","Pearl Reef","Cinder Pass","Silkwood","Mirror Lake","Storm Spire"]
const HP := [15,18,17,18,20,21,23]
const DRILLS := ["First volley","Delayed pin","Vesper  ·  Quills","Vesper  ·  Storm",
	"Brine  ·  Tides","Brine  ·  Undertow","Flint  ·  Fissures","Flint  ·  Stampede",
	"Loom  ·  Shuttle","Loom  ·  Double weave","Prism  ·  Refraction","Prism  ·  Ricochet",
	"Tempest  ·  Vortex","Tempest  ·  Reversal"]
const ADVICE := [
	"Catch the golden swarm with Purl. Knell stops the late crush.",
	"Shield the crush with Knell. Sedge clears the rising tide.",
	"Pearls bob and rebound. Net them before the second bounce.",
	"Leave the hot seams. Jump over the racing cinders.",
	"Slip through the gaps in the thread, then watch your back.",
	"Shards split at the mirror. Watch both halves of the lake.",
	"Spirals turn back on the chime. Save a dash for the return."]
const VICTORY := ["The press falls silent","The bells take flight","A pearl of air","The mountain kneels",
	"An empty cocoon","The lake remembers","The first rain"]
const STORY := ["Orra unfastens the heron. The first tracks were their own.",
	"Vesper bows. Every bell answers with a pair of wings.",
	"Brine opens a chamber. A river map unfurls in the current.",
	"Flint strikes the basalt once. A buried spring answers.",
	"Purl counts the threads. Her brood has already flown ahead.",
	"Under the glass, a thousand prints point up into the clouds.",
	"Tempest uncoils. Rain finds the cistern. The valley stirs."]
const IMPACT := ["Rising tide","Golden swarm","Crushing wave"]
const CALL := ["Leap","Catch","Shield"]
const PATTERNS := [
	[[1],[2]], [[2],[0]], [[1,0],[1,2]], [[0,2],[2,0]],
	[[1,2,0],[0,1,2]], [[2,1,0],[1,0,2]], [[0,2,1],[2,0,1,2]]]
const BEATS := [[144],[162],[101,212],[96,196],[81,160,239],[78,150,222],[73,138,203,268]]
const SPANS := [0,0,141,132,124,117,114]
const WIDTH := [60,57,53,49,46,42,39]

static func read(s:Dictionary, timing:Dictionary) -> Dictionary:
	var boss:int = s.boss
	var extra := 30 if s.longer else 0
	var chain:Array = PATTERNS[boss][int(s.delayed)]
	var origin := int(s.t/timing.cycle) if boss >= 5 else 0
	var need := 0
	var current := -1
	var due := -1
	for i in chain.size():
		var slot := (i+origin)%chain.size()
		var animal:int = chain[slot]
		need |= 1<<i
		var stamp:int = BEATS[boss][i]+extra*(1+i)
		if due<0 and timing.beat<=stamp and not (s.seals & (1<<slot)):
			current = animal
			due = stamp
			timing.slot = slot
	timing.need = need
	timing.animal = current
	timing.due = due
	timing.width = WIDTH[boss]+int(extra*.6)
	timing.ready = due>=0 and due-timing.beat<timing.width
	timing.window = timing.open
	timing.open = timing.window and s.seals==need
	return timing

static func score(s:Dictionary, extra:int) -> Dictionary:
	var boss:int = s.boss
	var count:int = PATTERNS[boss][1].size()
	var start:int = BEATS[boss].back()+extra*count+34
	var end := start+int(SPANS[boss])
	var cycle := end+38
	var beat:int = s.t%cycle
	var warn := 22+extra
	var drop := warn+48+extra
	if boss==3 and beat>=start:
		warn = start
		drop = start+46+extra
	return {"cycle":cycle,"beat":beat,"delayed":s.delayed,"pins":[],
		"aim":false,"target":s.target,"start":start,"end":end,"crouch":start-34,
		"open":beat>=start and beat<end,"warn":warn,"drop":drop,
		"rain":boss==3 and beat>=warn and beat<drop,"lanes":s.lanes}

static func bullet(s:Dictionary,kind:String,x:float,y:float,vx:float,vy:float) -> void:
	s.shots.append({"kind":kind,"x":x,"y":y,"vx":vx,"vy":vy,"age":0})

static func fan(s:Dictionary,kind:String,source:Vector2,aim:Vector2,count:int,spread:float,speed:float) -> void:
	var angle := source.angle_to_point(aim)
	for i in count:
		var v := Vector2.from_angle(angle+spread*(i-(count-1)*.5))*speed
		bullet(s,kind,source.x,source.y,v.x,v.y)

static func barrage_tick(boss:int, beat:int, extra:int) -> int:
	var t := beat
	# Extra anticipation buys time for the next call. Projectiles in flight
	# continue moving, but the enemies cannot fire extra volleys in that time.
	if extra:
		for i in BEATS[boss].size():
			var rest:int = 0 if i==0 else BEATS[boss][i-1]+1
			if t<rest:
				break
			if t<rest+extra:
				return -1
			t-=extra
	return t

static func shuttle(t:int,late:int,n:int) -> Dictionary:
	var pace := 67-late*9
	var pass_id := int(t/pace)+n
	return {"west":pass_id%2==1,"gap":[246,293,210,268][pass_id%4]}

static func volley(s:Dictionary, timing:Dictionary) -> void:
	var extra := 30 if s.longer else 0
	var b:int = timing.beat
	var late:int = int(s.delayed)
	var t := barrage_tick(s.boss,b,extra)
	var n:int = s.t/timing.cycle
	var origin := Vector2(515,224)
	var eye := Vector2(s.x,s.y-16)
	# Keep the final recovery clear. Existing projectiles continue to travel.
	if b>=timing.end-16:
		return
	if s.boss==3 and b==timing.drop:
		for x in s.lanes:
			for i in 4:
				bullet(s,"magma",x,308,0,-248-69*i)
	if t<0:
		return
	match s.boss:
		2:
			# Rows of buoyant pearls fall back under gravity and skip along the reef.
			if t>=19 and t%(36-late*6)==19:
				for j in 4+late:
					bullet(s,"pearl",515,220,-205-j*36,-225+j*83)
			if t%89==50:
				fan(s,"bubble",origin,eye,5+late*2,.21,242+late*35)
		3:
			# Faults fire from below, while a low train rolls through the landing.
			if t%80==32:
				for i in 4+late*2:
					bullet(s,"cinder",533+i*15,301-i*6,-329-i*12,0)
			if t%107==63:
				fan(s,"coal",origin,eye,5+2*late,.165,314)
			if s.delayed and t%84==27:
				fan(s,"coal",Vector2(8,142),eye,3,.24,277)
		4:
			# A shuttle alternates the side of the loom. Each woven curtain
			# leaves a different opening, with an aimed weft between curtains.
			var pace := 67-late*9
			if t%pace==26:
				var pass_info := shuttle(t,late,n)
				var west:bool = pass_info.west
				var gap:float = pass_info.gap
				for i in 11:
					var y := 108+20*i
					if absf(y-gap)>36:
						bullet(s,"silk",6 if west else 634,y,329+late*44 if west else -329-late*44,0)
			if t%77==46:
				for sign_x in [-1,1]:
					fan(s,"spindle",Vector2(320+sign_x*162,104),eye,3,.26,268+late*39)
		5:
			# Glass crosses a fixed refraction plane and cleaves into a pair.
			if t%(32-late*7)==20:
				for i in 3:
					var y := 144+i*65+28*sin(t*.04)
					bullet(s,"glass",607,y,-356-late*58,(eye.y-y)*.86)
			if t%84==40:
				fan(s,"facet",Vector2(6,177),eye,4+late,.26,319+late*43)
			if s.delayed and t%97==56:
				fan(s,"facet",Vector2(460,114),eye,4,.33,312)
		6:
			# The storm's moving eye draws an Archimedean spiral. Older sparks
			# stop at their zenith and reverse along their own trajectories.
			if t>=24 and t%(9-late*2)==3:
				var angle := t*.052+n*1.31
				for i in 5+late:
					var v := Vector2.from_angle(angle+i*TAU/(5+late))*(250+late*38)
					bullet(s,"bolt",325+135*sin(t*.027),186,v.x,v.y)
			if t%82==32:
				fan(s,"thunder",origin,eye,7+late*2,.17,356+late*32)
			if s.delayed and t%101==61:
				fan(s,"thunder",Vector2(12,126),eye,5,.26,336)

static func shape(s:Dictionary) -> void:
	# Splinters first move on the tick after the split. The incident ray
	# continues through the mirror and becomes the other half of the pair.
	var split := []
	for shot in s.shots:
		if not shot.has("age"):
			continue
		shot.age += 1
		match shot.kind:
			"pearl":
				shot.vy += 7.8
				if shot.y>=304 and shot.vy>0:
					shot.y = 304
					shot.vy = -maxf(145,shot.vy*.81)
			"glass":
				if shot.x<=320:
					shot.kind = "facet"
					shot.vy -= 116
					split.append(shot)
			"facet":
				if (shot.y>=303 and shot.vy>0) or (shot.y<=103 and shot.vy<0):
					shot.vy *= -1
			"bolt":
				if shot.age==33:
					shot.vx *= -1.4
					shot.vy *= -1.4
	for shard in split:
		bullet(s,"facet",shard.x,shard.y,shard.vx,shard.vy+232)
