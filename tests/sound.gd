extends SceneTree

const Foley := preload("res://sound/foley.gd")
var checks := 0
var failures := 0


func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		push_error(label)
		failures += 1


func _init() -> void:
	run.call_deferred()


func run() -> void:
	var player := Foley.new()
	root.add_child(player)
	var air := player.marsh.stream as AudioStreamWAV
	verify(player.marsh.playing and air.stereo, "marsh stereo playback")
	verify(air.loop_mode == AudioStreamWAV.LOOP_FORWARD and air.loop_end == 13 * 22050 - 1, "13 s seamless loop")
	for stroke in player.samples:
		var sample := player.samples[stroke] as AudioStreamWAV
		verify(sample != null and sample.get_length() > 0.06, stroke + " loaded")
		if sample == null:
			continue
		var pcm := sample.data
		var peak := 0
		for i in range(0, pcm.size(), 2):
			peak = maxi(peak, absi(pcm.decode_s16(i)))
		verify(sample.format == AudioStreamWAV.FORMAT_16_BITS and peak > 2500 and peak < 30000, stroke + " headroom")
		verify(pcm.decode_s16(0) == 0 and absi(pcm.decode_s16(pcm.size() - 2)) < 10, stroke + " clean boundaries")
	for id in ["sedge", "purl", "knell"]:
		player.cue("use", id)
		var played := false
		for voice in player.voices:
			if voice.playing and voice.stream == player.samples[id]:
				played = true
		verify(played, "unique " + id + " graphite rhythm")
	player.levels(0.0, 1.0)
	verify(is_zero_approx(player.voices[0].volume_linear) and is_equal_approx(player.marsh.volume_linear, 1.0), "mute effects")
	player.levels(0.6, 0.0)
	verify(is_zero_approx(player.marsh.volume_linear) and is_equal_approx(player.voices[0].volume_linear, .6), "mute habitat")
	for i in 6:
		player.cue("memory")
	var drops := 0
	for voice in player.voices:
		if voice.stream == player.samples.water:
			drops += 1
	verify(drops == 1, "coalesce simultaneous rewards")
	print("Sound checks: %d passed, %d failed" % [checks - failures, failures])
	player.free()
	await create_timer(.15).timeout
	quit(int(failures > 0))
