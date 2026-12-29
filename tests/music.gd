extends SceneTree

const Music = preload("res://sound/music.gd")
var failures = 0

func check(value,description):
	if not value:
		push_error(description)
		failures+=1

func _init():
	run.call_deferred()

func run():
	var score = Music.new()
	root.add_child(score)
	score.set_process(false)
	var rules = preload("res://rules/game.gd").new()
	check(score.scene("cover",rules.s)=="cover" and score.scene("intro",rules.s)=="intro","Journal cues")
	for phase in ["plan","route","torn","camp","duel","lost","won"]:
		rules.s.phase=phase
		check(score.scene("game",rules.s)==phase,"Missing cue "+phase)
	rules.s.phase="duel"
	rules.s.delayed=true
	check(score.scene("game",rules.s)=="delayed","Second phase")
	rules.s.boss=1
	check(score.scene("game",rules.s)=="tempest","Bell storm")
	rules.s.delayed=false
	check(score.scene("game",rules.s)=="vesper","Bell keeper")
	var later = ["brine","flint","loom","prism","typhoon"]
	for index in later.size():
		rules.s.boss = index+2
		for storm in [false, true]:
			rules.s.delayed = storm
			check(score.scene("game",rules.s)==later[index],"Battle cue "+later[index])
		check(score.channels[later[index]].stream.get_length()>30,"Complete phrase "+later[index])
	for phase in range(1,15):
		rules.practice(phase)
		check(score.scene("game",rules.s)=="practice","Practice part %d"%phase)
	check(Music.CUES.size()==18,"Each scene has an assigned loop")
	for id in Music.CUES:
		var track = score.channels[id].stream
		check(track.loop and track.get_length()>9,"Loop and length "+id)
		score.mix(id,.15,.6,false)
		check(score.channels[id].playing,"Entrance "+id)
		score.mix(id,1,.6,false)
		check(is_equal_approx(score.channels[id].volume_linear,.6),"Playback volume "+id)
		for other in Music.CUES:
			if other!=id: check(not score.channels[other].playing,"Crossfade release "+other)
	score.mix("camp",.4,.6,false)
	var total = 0.0
	for voice in score.channels.values():
		total+=voice.volume_linear**2
	check(abs(total-.36)<.0001,"Equal power at overlap")
	score.mix("camp",.5,.6,true)
	check(score.channels.camp.volume_linear<.20,"Pause ducks the music")
	for kind in ["warn","signal","counter"]:
		score.mix("camp",1,.6,false)
		score.accent(kind)
		score.mix("camp",.12,.6,false)
		check(score.channels.camp.volume_linear<.43,"Leave space for "+kind)
	score.mix("camp",1,0,false)
	check(is_zero_approx(score.channels.camp.volume_linear),"Mute")
	for voice in score.channels.values():
		voice.stop()
	score.free()
	await create_timer(.2).timeout
	print("Score • ",Music.CUES.size()," local loops, cue selection, crossfades, ducking, mute. Failures ",failures)
	quit(1 if failures else 0)
