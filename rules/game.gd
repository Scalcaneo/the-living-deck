extends RefCounted
## The host calls tick once per 1/60 s. Everything needed to resume is in s.
## No nodes, real-time timers or device queries participate in the simulation.

const Tour := preload("res://rules/gauntlet.gd")
const VERSION := 1
const IDS := ["sedge", "purl", "knell"]
const HZ := 60
const STOP_TICKS := 4 * HZ
const FLOOR_Y := 310.0
const LEDGE_Y := 264.0
const HEARTS := 4
const INK_CAP := 5
const PIN_ORIGIN := Vector2(530, 232)
const QUILL_ORIGIN := Vector2(525, 202)
const TRACKS := [160, 470]
const CAUSES := {
	"pin": "Pin", "delayed": "Delayed pin", "crease": "Floor crease",
	"drop": "Falling pin", "quill": "Bronze quill", "feather": "Feather rain",
	"chime": "Bell wave", "bubble":"Bubble fan", "pearl":"Skipping pearl",
	"magma":"Magma jet", "cinder":"Cinder train", "coal":"Hot coal",
	"silk":"Silk curtain", "spindle":"Needle pair", "glass":"Mirror ray",
	"facet":"Glass shard", "bolt":"Reverse lightning", "thunder":"Storm fan"
}

var s: Dictionary


func _init() -> void:
	reset()


func reset(challenge := false, initial_seed := 1509) -> void:
	s = {
		"version": VERSION, "seed": initial_seed, "rng_state": 0,
		"ids": IDS.duplicate(), "stops": [1, 3, 5], "selected": 0,
		"challenge": challenge, "longer": false, "practice": 0, "boss": 0,
		"encounter": 0, "phase": "", "awards": {}, "pending": {},
		"mem": {}, "choice": {}, "events": [], "serial": 0
	}
	var rng := RandomNumberGenerator.new()
	rng.seed = initial_seed
	s.rng_state = rng.state
	for id in IDS:
		s.mem[id] = {"guard": 0, "explore": 0}
		s.choice[id] = "base"
	plan()


func plan() -> void:
	if s.phase != "torn":
		s.encounter += 1
	s.practice = 0
	s.route_ink = 1
	_spawn()
	s.phase = "plan"
	s.stitches = HEARTS
	s.stop = 0
	s.lap = 1


func place(index: int, stop: int) -> void:
	if s.phase != "plan" or index < 0 or index >= IDS.size() or stop < 0 or stop >= 6:
		return
	var occupied: int = s.stops.find(stop)
	if occupied != -1:
		s.stops[occupied] = s.stops[index]
	s.stops[index] = stop


func preview() -> Dictionary:
	var forecast := forecast_route()
	return {"ink":forecast.ink, "stitches":forecast.stitches}


func forecast_route() -> Dictionary:
	var result := {"ink": 1, "stitches": HEARTS, "visits":[0,0,0]}
	for visit in 12:
		_arrive(result, visit, false)
		if result.stitches == 0:
			break
	return result


func start_route() -> void:
	if s.phase == "plan":
		s.phase = "route"
		_arrive(s, 0, true)


func step_route() -> void:
	if s.phase == "route":
		s.t += STOP_TICKS - s.t % STOP_TICKS
		_next_stop()


func finish_route() -> void:
	while s.phase == "route":
		step_route()


func _next_stop() -> void:
	if s.t == 12 * STOP_TICKS:
		s.phase = "camp"
		s.route_ink = s.ink
		_bank()
		_event("camp")
		return
	var visit := int(s.t / STOP_TICKS)
	s.stop = visit % 6
	s.lap = 1 + int(visit / 6)
	_arrive(s, visit, true)
	if s.stitches <= 0:
		s.phase = "torn"
		_bank()


func _arrive(result: Dictionary, visit: int, live: bool) -> void:
	var index: int = s.stops.find(visit % 6)
	if not live and index >= 0:
		result.visits[index] += 1
	if visit % 2 == 0:
		if index >= 0:
			result.ink = mini(INK_CAP, result.ink + 1)
			if live:
				_event("forage", IDS[index])
	elif index == -1:
		result.stitches -= 1
		if live:
			_event("tear")
	elif live:
		_event("guard", IDS[index])
		_remember(IDS[index], "guard", "lap%d" % s.lap)


func _remember(id: String, track_name: String, source := "duel") -> void:
	if s.challenge or s.practice or s.mem[id][track_name] == 2:
		return
	var key := "%d/%s/%s/%s" % [s.encounter, id, source, track_name]
	if not s.awards.has(key) and not s.pending.has(key):
		s.pending[key] = {"id": id, "track": track_name}
		if source == "duel":
			_event("imprint", id)
			s.events.back().track = track_name


func _bank() -> void:
	for key in s.pending:
		var gain: Dictionary = s.pending[key]
		if s.mem[gain.id][gain.track] < 2:
			s.awards[key] = true
			s.mem[gain.id][gain.track] += 1
			_event("memory", gain.id)
			s.events.back().track = gain.track
	s.pending.clear()


func choose(index: int, response: String) -> bool:
	if index < 0 or index >= IDS.size() or s.phase not in ["camp", "won", "lost"]:
		return false
	var id: String = IDS[index]
	if response != "base" and s.mem[id].get(response, 0) < 2:
		return false
	s.choice[id] = response
	return true


func retry() -> void:
	if s.phase == "duel":
		_bank()
	if s.phase in ["lost", "won", "duel"]:
		_spawn()
		s.phase = "camp"


func start_duel() -> void:
	if s.phase == "camp":
		_spawn()
		s.phase = "duel"


func advance_boss() -> bool:
	if s.practice or s.boss >= Tour.NAMES.size()-1 or s.phase != "won":
		return false
	# Keep the same expedition's supplies but give each boss its own
	# award budget. A retry still draws from the current encounter.
	s.boss += 1
	s.encounter += 1
	retry()
	return true


func practice(phase := 1) -> void:
	s.practice = clampi(phase, 1, Tour.DRILLS.size())
	s.boss = int((s.practice-1)/2)
	s.route_ink = INK_CAP
	_spawn()
	s.phase = "duel"


func _spawn() -> void:
	var enraged: bool = s.practice>0 and s.practice%2==0
	var hp:int = Tour.HP[s.boss]
	if enraged:
		hp = int(hp/2)
	s.merge({
		"t": 0, "seals":0, "rubs":0, "events": [], "pending": {}, "shots": [], "lanes": [],
		"x": 270.0, "y": FLOOR_Y, "facing": 1, "vx": 0.0, "vy": 0.0,
		"grounded": true, "grace": 0, "jump_buf": 0, "dash_buf": 0, "use_buf": 0, "act_buf": 0,
		"hearts": HEARTS, "ink": s.route_ink, "hp": hp,
		"push": 0, "invuln": 0, "dash": 0, "dash_cd": 0, "hits": 0, "last_hit": "",
		"act_cd": 0, "cd": [0, 0, 0], "shield": 0, "blocks": 0, "net": 0,
		"launch": 0, "double_jump": false, "healed": false,
		"barrier": 0, "bx": 0.0, "by": 0.0, "delayed": enraged,
		"target": Vector2(270, FLOOR_Y - 16), "pin_at": -1, "pinned": -1,
		"pin_left": 0, "borrowed": false, "print_x": -1
	}, true)


func tick(input := {}) -> void:
	if s.phase == "route":
		s.t += 1
		if s.t % STOP_TICKS == 0:
			_next_stop()
	elif s.phase == "duel":
		var timing := score()
		_controls(input)
		_counter(timing)
		_attack(timing)
		_motion()
		_damage(_contacts(), timing.open)
		if s.hp <= 0 or s.hearts <= 0:
			_bank()
			s.phase = "won" if s.hp <= 0 else "lost"
			_event(s.phase)
		_cleanup(timing)


func score() -> Dictionary:
	return Tour.read(s, _clock())


func _clock() -> Dictionary:
	var extra := 30 if s.longer else 0
	if s.boss>=2:
		return Tour.score(s,extra)
	if s.boss:
		return _rookery_score(extra)
	var cycle := 540 + extra * 2
	var beat: int = s.t % cycle
	# Teach the first opening in peace. Afterward Orra pins the place Lio
	# was standing as the plate opened, leaving time to step to either side.
	var warn := 300 + extra * 2 if s.t >= cycle or s.practice == 2 else -1
	var drop := warn + 60 + extra if warn >= 0 else -1
	return {
		"cycle": cycle, "beat": beat, "delayed": s.delayed,
		"pins": [60 + extra, 87 + extra, (156 if s.delayed else 114) + extra],
		"aim": s.delayed and beat >= 114 + extra and beat < 156 + extra,
		"target": s.target, "crouch": 180 + extra, "crease": 246 + extra * 2,
		"start": 300 + extra * 2, "end": 480 + extra * 2,
		"open": beat >= 300 + extra * 2 and beat < 480 + extra * 2,
		"warn": warn, "drop": drop, "rain": beat >= warn and beat < drop, "lanes": s.lanes
	}


func _rookery_score(extra: int) -> Dictionary:
	var cycle := 462 + extra * 3
	var beat: int = s.t % cycle
	var start := 282 + extra * 3
	var end := 420 + extra * 3
	# Vesper spreads three quills around the locked point. Show the actual
	# endpoints so a turned-away or jumping Lio can still read the fan.
	var center: Vector2 = s.target
	var span := 92 if s.delayed else 56
	var targets := [center, center - Vector2(span,0), center + Vector2(span,0)]
	var warn := 108 + extra
	var drop := 162 + extra * 2
	if s.delayed and beat >= start:
		warn = start + 18
		drop = warn + 54 + extra
	return {
		"cycle": cycle, "beat": beat, "delayed": s.delayed,
		"pins": [54 + extra, 78 + extra, 102 + extra], "aim": beat < 54 + extra,
		"target": center, "targets": targets, "crouch": 195 + extra * 2,
		"crease": 255 + extra * 3, "start": start, "end": end,
		"open": beat >= start and beat < end,
		"warn": warn, "drop": drop, "rain": beat >= warn and beat < drop, "lanes": s.lanes
	}


func _counter(timing: Dictionary) -> void:
	if not timing.ready:
		return
	var index:int = timing.animal
	var live:bool = [s.launch>0 and not s.grounded, s.net>0, s.shield>0][index]
	if live:
		s.seals |= 1 << timing.slot
		s.ink = mini(INK_CAP,s.ink+1)
		_remember(IDS[index],"guard")
		_event("counter",IDS[index])
		# The wave breaks into harmless ink. Keep the player's shots in flight.
		s.shots = s.shots.filter(func(shot): return shot.kind in ["mark","return"])
		if index==1 and s.choice.purl=="guard" and not s.healed:
			s.hearts = mini(HEARTS,s.hearts+1)
			s.healed = true
			_event("heal","purl")
	elif timing.beat==timing.due:
		_event("miss",IDS[index])
		if not s.invuln:
			_take_hit(Tour.IMPACT[index])


func _attack(timing: Dictionary) -> void:
	if s.boss>=2:
		var before:int = s.shots.size()
		Tour.volley(s,timing)
		if s.shots.size()>before:
			_event("volley",s.shots.back().kind)
		return
	if timing.beat == timing.drop:
		for x in timing.lanes:
			_fire("feather" if s.boss else "drop", x, 92, 0, 290)
	elif s.boss:
		var index: int = timing.pins.find(timing.beat)
		if index >= 0:
			var v := QUILL_ORIGIN.direction_to(timing.targets[index]) * (198 if s.delayed else 174)
			if v.is_zero_approx():
				v = Vector2.DOWN * 174
			_fire("quill", QUILL_ORIGIN.x, QUILL_ORIGIN.y, v.x, v.y)
		elif timing.beat == timing.crease:
			_fire("chime", 530, 300, -222 if s.delayed else -190, 0)
	elif timing.beat in timing.pins:
		var kind := "delayed" if s.delayed and timing.beat == timing.pins[2] else "pin"
		var v: Vector2 = PIN_ORIGIN.direction_to(s.target) * 130
		_fire(kind, PIN_ORIGIN.x, PIN_ORIGIN.y, v.x, v.y)
	elif timing.beat == timing.crease:
		_fire("crease", 530, 300, -150, 0)


func _lock_lanes() -> void:
	var x := roundi(s.x)
	s.lanes = [x]
	var flanks := (2 if s.delayed else 1) if s.boss else int(s.delayed)
	for i in range(1,flanks+1):
		for side in [-1,1]:
			var flank: int = x + side * i * (54 if s.boss else 66)
			if flank >= 24 and flank <= 616:
				s.lanes.append(flank)


func _fire(kind: String, x: float, y: float, vx: float, vy: float) -> void:
	s.shots.append({"kind": kind, "x": x, "y": y, "vx": vx, "vy": vy})
	_event(kind, "", x, y)


func _controls(input: Dictionary) -> void:
	if input.get("prev", false):
		s.selected = (s.selected + 2) % 3
	if input.get("next", false):
		s.selected = (s.selected + 1) % 3
	for button in ["jump", "dash", "use", "act"]:
		if input.get(button, false):
			s[button + "_buf"] = 7
	var direction := int(input.get("right", false)) - int(input.get("left", false))
	if s.dash == 0 and direction:
		s.facing = direction
	if s.dash_buf and not s.dash_cd:
		s.dash = 9
		s.dash_cd = 48
		s.dash_buf = 0
		s.vy = 0.0
		_event("dash")
	s.vx = s.facing * 360.0 if s.dash else direction * 145.0
	if s.jump_buf and not s.dash:
		if s.grounded or s.grace:
			_jump(330)
		elif s.double_jump:
			s.double_jump = false
			_jump(300)
	if s.use_buf and _use():
		s.use_buf = 0
	if s.act_buf and not s.act_cd:
		s.act_buf = 0
		s.act_cd = 16 if s.boss>=2 else 24
		_fire("mark", s.x, s.y - 24, s.facing * (352.0 if s.boss>=2 else 240.0), 0)


func _jump(speed: float) -> void:
	s.jump_buf = 0
	s.grace = 0
	s.grounded = false
	s.vy = -speed
	s.dash = 0
	_event("jump")


func _motion() -> void:
	# A pin can push Lio off a perch. Movement still steers and a dash can recover.
	if s.push and not s.dash:
		s.vx += 33.0 * HZ / 78.0 * s.push
		s.push -= signi(s.push)
	s.x = clampf(s.x + s.vx / HZ, 24, 616)
	var floor_y := FLOOR_Y
	if s.y <= LEDGE_Y and ((s.x >= 120 and s.x <= 220) or (s.x >= 420 and s.x <= 520)):
		floor_y = LEDGE_Y
	if s.dash == 0:
		s.vy += 900.0 / HZ
	s.y += s.vy / HZ
	var was_grounded: bool = s.grounded
	s.grounded = s.y >= floor_y
	if s.grounded:
		if not was_grounded:
			_event("land")
		s.y = floor_y
		s.vy = 0.0
	elif was_grounded:
		s.grace = 6
	for shot in s.shots:
		shot.x += shot.vx / HZ
		shot.y += shot.vy / HZ

	if s.boss>=2:
		Tour.shape(s)


func tracks() -> Array:
	if not s.boss:
		return TRACKS
	var offset := roundi(36.0 * sin(TAU * (s.t % 300) / 300.0))
	return [TRACKS[0] + offset, TRACKS[1] - offset]


func track() -> int:
	for location in tracks():
		if absf(s.x - location) <= 32:
			return location
	return -1


func can_borrow() -> bool:
	return s.pinned >= 0 and not s.borrowed and track() == s.print_x


func _use() -> bool:
	var free := can_borrow()
	if free and s.phase=="duel" and s.selected!=s.pinned:
		var timing := score()
		if timing.ready and timing.animal==s.selected:
			free = false
	var index: int = s.pinned if free else s.selected
	var id: String = IDS[index]
	var rescue:bool = index==s.pinned and not s.borrowed and not free
	var cost := 2 if rescue else 1
	if free:
		s.borrowed = true
		_event("borrow", id)
	elif s.ink < cost or s.cd[index]:
		return false
	else:
		if rescue:
			s.borrowed = true
			_event("rescue",id)
		s.ink -= cost
		_event("use", id)
	s.cd[index] = 300
	if track() >= 0:
		_remember(id, "explore")
	var response: String = s.choice[id]
	match id:
		"sedge":
			s.launch = 60
			s.double_jump = response == "explore"
			if response == "guard":
				s.barrier = 60
				s.bx = s.x
				s.by = s.y
			_jump(410)
		"purl":
			s.net = 60
		"knell":
			s.shield = 72
			s.blocks = 2 if response == "guard" else 1
			if response == "explore":
				s.x = clampf(s.x + s.facing * 72, 24, 616)
	return true


func _contacts() -> Array:
	var remaining := []
	var contacts := []
	for shot in s.shots:
		if shot.x < 0 or shot.x > 640 or shot.y < 0 or shot.y > 320:
			continue
		if shot.kind in ["mark", "return"]:
			if absf(shot.x - 550) <= 16 and shot.y >= 216 and shot.y <= FLOOR_Y:
				contacts.append(shot)
				continue
		elif _threat(shot, remaining, contacts):
			continue
		remaining.append(shot)
	s.shots = remaining
	return contacts


func _threat(shot: Dictionary, remaining: Array, contacts: Array) -> bool:
	var point := Vector2(shot.x, shot.y)
	var center := Vector2(s.x, s.y - 16)
	if shot.kind in ["crease", "chime"]:
		if absf(s.x - shot.x) > 14:
			return false
		if s.y <= FLOOR_Y - 20:
			if s.launch:
				_remember("sedge", "guard")
			return false
	else:
		if s.barrier and point.distance_to(Vector2(s.bx, s.by - 16)) <= 26:
			s.barrier = 0
			_remember("sedge", "guard")
			_event("block", "sedge", shot.x, shot.y)
			return true
		if s.net and point.distance_to(center) <= 88:
			_remember("purl", "guard")
			_event("catch", "purl", shot.x, shot.y)
			if s.choice.purl == "guard" and not s.healed:
				s.hearts = mini(HEARTS, s.hearts + 1)
				s.healed = true
				_event("heal", "purl")
			elif s.choice.purl == "explore":
				var v := point.direction_to(Vector2(550, 263)) * 240
				remaining.append({"kind": "return", "x": shot.x, "y": shot.y, "vx": v.x, "vy": v.y})
			return true
		if absf(point.x - center.x) > 11 or absf(point.y - center.y) > 19:
			return false
	if s.shield and s.blocks:
		s.blocks -= 1
		if s.blocks == 0:
			s.shield = 0
		_remember("knell", "guard")
		_event("block", "knell", shot.x, shot.y)
	else:
		contacts.append(shot)
	return true


func _damage(contacts: Array, vulnerable: bool) -> void:
	# All interceptions resolve before any damage. Test victory only after both
	# sides have been processed, so projectile insertion order cannot decide a tie.
	for shot in contacts:
		if shot.kind in ["mark","return"] and not vulnerable and not (shot.kind=="return" and s.seals==score().need):
			_event("dust", "", shot.x, shot.y)
			if shot.kind=="mark":
				_rub()
		elif shot.kind in ["mark", "return"]:
			s.hp = maxi(0, s.hp - 1)
			_event("damage", "", shot.x, shot.y)
			if shot.kind == "mark":
				s.hits += 1
				_rub()
		elif s.invuln == 0:
			_take_hit(CAUSES[shot.kind])
			if shot.kind not in ["crease","chime"]:
				s.push = -12 if shot.vx <= 0 else 12


func _rub() -> void:
	s.rubs += 1
	if s.rubs==3:
		s.ink = mini(INK_CAP,s.ink+1)
		s.rubs = 0
		_event("refill")


func _take_hit(cause:String) -> void:
	s.hearts -= 1
	s.invuln = 72
	s.last_hit = cause
	_event("hit",cause)


func _cleanup(timing: Dictionary) -> void:
	for key in ["invuln", "dash", "dash_cd", "act_cd", "shield", "net", "launch", "barrier",
				"grace", "jump_buf", "dash_buf", "use_buf", "act_buf"]:
		if s[key] > 0:
			s[key] -= 1
	for i in 3:
		s.cd[i] = maxi(0, s.cd[i] - 1)
	if not s.shield:
		s.blocks = 0
	if not s.launch:
		s.double_jump = false
	s.t += 1
	if s.phase != "duel":
		return
	var beat: int = s.t % timing.cycle
	if beat == 0:
		s.delayed = s.hp <= int(Tour.HP[s.boss]/2)
		# Retain partial progress after a miss. A completed opening spends
		# its seals. A phase change always starts the new pattern afresh.
		if s.seals==timing.need or s.delayed!=timing.delayed:
			s.seals = 0
		s.ink = maxi(s.ink,1)
	if beat == 0 or (not s.boss and s.delayed and beat == timing.pins[2] - 42):
		s.target = Vector2(s.x, s.y - 16)
	var cue := score()
	if cue.ready and cue.due-beat==cue.width-1:
		s.cd[cue.animal] = 0
		_event("signal",IDS[cue.animal])
	if s.boss in [0,1,3] and beat == timing.warn:
		_lock_lanes()
	elif beat == timing.drop + 1:
		s.lanes = []
	if s.pin_left > 0:
		if s.boss:
			s.print_x = tracks()[int(s.print_x > 320)]
		s.pin_left -= 1
		if not s.pin_left:
			_event("unpin", IDS[s.pinned])
			s.pinned = -1
	elif beat == timing.end and s.pin_at < 0:
		s.pin_at = s.t
		s.pin_left = timing.cycle
		s.pinned = s.selected
		var rng := RandomNumberGenerator.new()
		rng.seed = s.seed
		rng.state = s.rng_state
		s.print_x = tracks()[rng.randi_range(0, 1)]
		s.rng_state = rng.state
		_event("pin_card", IDS[s.pinned], s.print_x, FLOOR_Y)


func _event(kind: String, id := "", x := -1.0, y := -1.0) -> void:
	s.serial += 1
	s.events.append({"tick": s.t, "kind": kind, "id": id, "serial": s.serial,
		"x": s.x if x == -1 else x, "y": s.y if y == -1 else y})
	if s.events.size() > 96:
		s.events.pop_front()
