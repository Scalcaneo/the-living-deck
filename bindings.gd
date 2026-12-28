extends RefCounted

const BUTTONS = ["A","B","X","Y","View","Home","Menu","LS","RS","LB","RB","Up","Down","Left","Right"]
const NAMES = {"left":"Move left","right":"Move right","up":"Up","down":"Down","jump":"Jump","dash":"Dash","act":"Charcoal","use":"Interact","prev":"Previous card","next":"Next card","pause":"Pause"}
var factory := {}
var pad := false

func _init():
	for action in NAMES:
		factory[action] = InputMap.action_get_events(action)

func apply(map:Dictionary):
	for action in NAMES:
		InputMap.action_erase_events(action)
		for i in factory[action].size():
			var ev = factory[action][i].duplicate()
			var tag = action+str(i)
			if i == 0 and map.has(tag):
				ev.physical_keycode = map[tag]
			elif i == 1 and map.has(tag):
				ev.button_index = map[tag]
			if i >= 2 and ev is InputEventKey:
				if map.values().has(ev.physical_keycode):
					continue
			ev.device = -1
			InputMap.action_add_event(action,ev)

func bind(map:Dictionary,action:String,ev:InputEvent) -> bool:
	var keyboard = ev is InputEventKey
	if not keyboard and not ev is InputEventJoypadButton:
		return false
	var code = ev.physical_keycode if keyboard else ev.button_index
	if code in [KEY_F3,KEY_F11] or (not keyboard and code==JOY_BUTTON_BACK):
		return false
	var i := 0 if keyboard else 1
	var tag = action+str(i)
	var old = InputMap.action_get_events(action)[i]
	for other in NAMES:
		var prev = InputMap.action_get_events(other)[i]
		if (prev.physical_keycode if keyboard else prev.button_index)==code:
			map[other+str(i)] = old.physical_keycode if keyboard else old.button_index
	map[tag] = code
	apply(map)
	return true

func label(action:String, controller=pad) -> String:
	var events = InputMap.action_get_events(action)
	if controller:
		var btn = events[1].button_index
		return BUTTONS[btn] if btn<BUTTONS.size() else "B"+str(btn)
	return OS.get_keycode_string(events[0].physical_keycode).replace("Escape","Esc")
