extends "res://rules/game.gd"
## A safe page of the journal. The same controls, ink, collision volumes,
## throws and jump arc as the duel, with no effect on the player's save slot.
const PRINT_X := 320
const POST := 513
enum { WALK, LEAP, THROW, NET, JUMP, READY, SHIELD }
const WINDUP := 48
const SIGNAL_TICKS := 60

func begin():
	reset()
	s.phase = "lesson"
	s.x = 140.0
	s.pinned = 0
	s.print_x = PRINT_X
	s.hp = 3
	s.ink = 0
	s.lesson = WALK
	s.since = 0
	s.misses = 0

func track() -> int:
	return PRINT_X if absf(s.x-PRINT_X)<=32 else -1

func _next(step := -1):
	s.lesson = step if step>=0 else s.lesson+1
	s.since = 0
	s.shots.clear()
	s.act_buf = 0
	s.use_buf = 0
	s.jump_buf = 0
	_event("confirm")

func on_gold() -> bool:
	return s.lesson==SHIELD and s.selected==2 and s.since>=WINDUP

func _shield_step(changed:bool):
	# The first call is untimed until the player has found Knell.
	if changed or s.selected!=2:
		s.since = 0
		s.shots.clear()
		return
	if s.since==1:
		# Fire from the far side of the page so Knell never appears to attack.
		var origin = 131 if s.x>=260 else 442
		var speed = (s.x+15*sign(origin-s.x)-origin)*HZ/float(WINDUP+SIGNAL_TICKS)
		for row in [-1,0,1]:
			_fire("pin",origin,s.y-24+row*17,speed,0)
	if s.shield:
		# A real call spends ink. The same counter as in the duel restores it,
		# breaks the seal and clears all three shots.
		_counter({"ready":true,"animal":2,"slot":0,"beat":s.since-1,"due":WINDUP+SIGNAL_TICKS-1})
		_next(READY)
	elif s.since==WINDUP:
		_event("signal","knell")
	elif s.since>=WINDUP+SIGNAL_TICKS:
		s.since = 0
		s.misses += 1
		s.shots.clear()
		_event("miss","knell")

func play(input:Dictionary) -> bool:
	if input.get("dash") or (s.lesson==READY and input.get("use")):
		return true
	var buttons = {"left":input.get("left",false),"right":input.get("right",false)}
	var previous_card = s.selected
	match s.lesson:
		WALK:
			buttons.use = input.get("use",false) and can_borrow()
		THROW:
			buttons.act = input.get("act",false)
		NET,SHIELD:
			buttons.next = input.get("next",false)
			buttons.prev = input.get("prev",false)
			if input.get("use",false) and not (buttons.next or buttons.prev):
				buttons.use = s.selected==1 if s.lesson==NET else on_gold()
				if s.lesson==SHIELD and s.selected==2 and not buttons.use:
					_event("early","knell")
		JUMP:
			buttons.jump = input.get("jump",false)
	_controls(buttons)
	_motion()
	s.x = clampf(s.x,115,405)
	s.since += 1
	match s.lesson:
		WALK:
			if s.borrowed:
				_next()
		LEAP:
			if s.grounded:
				s.pinned = -1
				s.facing = 1
				_next()
		THROW:
			var hits = []
			for shot in s.shots.duplicate():
				if shot.x>=POST:
					hits.append(shot)
					s.shots.erase(shot)
				elif shot.x<85:
					s.shots.erase(shot)
			_damage(hits,true)
			if s.hp<=0:
				_next()
		NET:
			# The pin is caught on a thread. It can't hit Lio or escape the net.
			if s.shots.is_empty():
				_fire("pin",s.x+65,s.y-19,0,0)
			var pin = s.shots.front()
			pin.x = s.x+65
			_contacts()
			if s.shots.is_empty():
				_next()
		JUMP:
			if s.shots.is_empty() and s.since>=30:
				_fire("crease",POST,300,-150,0)
			if not s.shots.is_empty():
				if not _contacts().is_empty():
					s.misses += 1
					s.since = 0
					_event("dust","",s.x,s.y-8)
				elif s.shots[0].x<s.x-14:
					s.ink = 1
					s.misses = 0
					_next(SHIELD)
		SHIELD:
			_shield_step(s.selected!=previous_card)
	# Cooldowns run normally. The page has no boss clock.
	_cleanup({})
	return false
