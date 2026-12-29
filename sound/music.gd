extends Node
## One looping cue per scene, with a separate rehearsal and a faster second phase.
## Playback time never affects simulation or stretches with accessibility speed.
const CUES = {
	"cover": preload("res://sound/music/cover.ogg"),
	"intro": preload("res://sound/music/intro.ogg"),
	"plan": preload("res://sound/music/plan.ogg"),
	"route": preload("res://sound/music/route.ogg"),
	"torn": preload("res://sound/music/torn.ogg"),
	"camp": preload("res://sound/music/camp.ogg"),
	"practice": preload("res://sound/music/practice.ogg"),
	"duel": preload("res://sound/music/duel.ogg"),
	"delayed": preload("res://sound/music/delayed.ogg"),
	"vesper": preload("res://sound/music/vesper.ogg"),
	"tempest": preload("res://sound/music/tempest.ogg"),
	"lost": preload("res://sound/music/lost.ogg"),
	"won": preload("res://sound/music/won.ogg")
}
var current := ""
var channels:Dictionary = {}
var levels:Dictionary = {}
var attenuation := 1.0
var emphasis := 0.0

static func scene(book:String, state:Dictionary) -> String:
	if book != "game":
		return book
	if state.phase != "duel":
		return state.phase
	if state.practice:
		return "practice"
	if state.boss:
		return "tempest" if state.delayed else "vesper"
	return "delayed" if state.delayed else "duel"

func _ready():
	for name_id in CUES:
		var voice := AudioStreamPlayer.new()
		voice.stream = CUES[name_id]
		voice.volume_linear = 0.0
		add_child(voice)
		channels[name_id] = voice
		levels[name_id] = 0.0

func accent(kind:String):
	if kind in ["warn","open","hit","pin_card","borrow","unpin"]:
		emphasis = 0.52

func _process(delta:float):
	var host = get_parent()
	mix(scene(host.book,host.s),delta,host.prefs.music*.01,host.menu!="" and host.book!="cover")

func mix(next:String,dt:float,volume:float,paused:bool):
	if current != next:
		current = next
		if not channels[next].playing:
			channels[next].play()
	# Breath, hits and tearing paper get a moment of clear space in the mix.
	emphasis = maxf(0,emphasis-dt)
	var target := .27 if paused else 1.0 - .36*smoothstep(0.0,.28,emphasis)
	attenuation = move_toward(attenuation,target,dt*(7.5 if target<attenuation else 1.8))
	var duration := .36 if current in ["won","lost","torn","duel","delayed","vesper","tempest"] else .80
	var power := 0.0
	for id in channels:
		levels[id] = move_toward(levels[id],1.0 if current==id else 0.0,dt/duration)
		power += pow(sin(levels[id]*PI*.5),2)
	var gain := volume * attenuation / sqrt(maxf(1.0,power))
	for id in channels:
		var voice:AudioStreamPlayer = channels[id]
		if not voice.playing:
			continue
		voice.volume_linear = gain*sin(levels[id]*PI*.5)
		if not levels[id] and current!=id:
			voice.stop()
