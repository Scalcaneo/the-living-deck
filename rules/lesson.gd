extends "res://rules/game.gd"
## A safe page of the journal. The same controls, ink, collision volumes,
## throws and jump arc as the duel, with no effect on the player's save slot.
const PRINT_X := 320
const POST := 513
enum { WALK, LEAP, THROW, NET, JUMP, READY }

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

func _next():
	s.lesson += 1
	s.since = 0
	s.shots.clear()
	s.act_buf = 0
	s.use_buf = 0
	s.jump_buf = 0
	_event("confirm")

func play(input:Dictionary) -> bool:
	if input.get("dash") or (s.lesson==READY and input.get("use")):
		return true
	var buttons = {"left":input.get("left",false),"right":input.get("right",false)}
	match s.lesson:
		WALK:
			buttons.use = input.get("use",false) and can_borrow()
		THROW:
			buttons.act = input.get("act",false)
		NET:
			buttons.next = input.get("next",false)
			buttons.prev = input.get("prev",false)
			buttons.use = input.get("use",false) and s.selected==1 and not (buttons.next or buttons.prev)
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
					_next()
	# Cooldowns run normally. The page has no boss clock.
	_cleanup({})
	return false
