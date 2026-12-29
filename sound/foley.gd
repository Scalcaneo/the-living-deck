extends Node
## All effects use pre-rendered local PCM. The simulation never waits for a sound.

const ALIASES := {
	"volley":"pin", "signal":"warn", "counter":"open", "refill":"water", "rescue":"unpin",
	"quill": "pin", "feather": "delayed", "drop": "pin", "chime": "crease",
	"forage": "water", "guard": "block", "camp": "page", "memory": "water",
	"heal": "water", "return": "catch"
}
const STROKES := [
	"sedge", "purl", "knell", "mark", "jump", "land", "dash", "catch", "block",
	"damage", "hit", "dust", "open", "warn", "pin", "delayed", "crease", "pin_card",
	"unpin", "turn", "confirm", "cancel", "page", "water", "tear", "lost", "won"
]
const POOL_SIZE := 10
var marsh := AudioStreamPlayer.new()
var voices: Array[AudioStreamPlayer] = []
var samples := {}
var _last_frame := {}
var _cursor := 0
var _effects := 0.85
var _ambience := 0.65


func _ready() -> void:
	for stroke in STROKES:
		samples[stroke] = load("res://sound/strokes/%s.wav" % stroke)
	for index in POOL_SIZE:
		var voice := AudioStreamPlayer.new()
		voices.append(voice)
		add_child(voice)
	add_child(marsh)
	marsh.stream = preload("res://sound/strokes/marsh.wav")
	levels(_effects, _ambience)
	marsh.play()


func levels(effects: float, ambience: float) -> void:
	_effects = clampf(effects, 0, 1)
	for voice in voices:
		voice.volume_linear = _effects
	_ambience = clampf(ambience, 0, 1)
	marsh.volume_linear = _ambience


func cue(kind: String, id: String = "") -> void:
	if kind in ["use", "borrow"]:
		if kind == "borrow":
			_play("water")
		_play(id)
	else:
		_play(ALIASES.get(kind, kind))


func _play(stroke: String) -> void:
	if _effects <= 0 or not samples.has(stroke):
		return
	# Instant route resolution may award multiple memories on the same frame.
	# Stacking identical samples would produce a clipping spike.
	var frame := Engine.get_physics_frames()
	if _last_frame.get(stroke, -1) == frame:
		return
	_last_frame[stroke] = frame
	var voice := voices[_cursor]
	_cursor = (_cursor + 1) % POOL_SIZE
	voice.stream = samples[stroke]
	voice.pitch_scale = [1.0, 0.965, 1.03][_cursor % 3] if stroke in ["mark", "land", "turn"] else 1.0
	voice.play()
