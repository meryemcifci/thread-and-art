class_name AudioManager
extends Node

## Lightweight procedural sound effect & cozy melody synthesizer using AudioStreamWAV.
## Zero external audio file dependencies — works reliably offline on Windows & Android.

const SAMPLE_RATE := 22050

var sound_enabled: bool = true
var music_enabled: bool = false
var vibration_enabled: bool = true

var _sfx_players: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer
var _streams: Dictionary = {}


func _ready() -> void:
	for i in range(6):
		var p := AudioStreamPlayer.new()
		p.volume_db = -2.0
		add_child(p)
		_sfx_players.append(p)

	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = -18.0
	add_child(_music_player)

	_streams["click"] = _make_tone_wav([520.0, 680.0], 0.06, 0.35, false)
	_streams["wind"] = _make_tone_wav([390.0, 460.0], 0.045, 0.16, false)
	_streams["star_pop"] = _make_tone_wav([660.0, 880.0, 1175.0], 0.16, 0.35, false)
	_streams["merge"] = _make_tone_wav([440.0, 554.0, 659.0, 880.0], 0.28, 0.38, false)
	_streams["error"] = _make_tone_wav([220.0, 170.0], 0.16, 0.35, false)
	_streams["firework"] = _make_firework_wav()
	_streams["music"] = _make_cozy_loop_wav()
	_music_player.stream = _streams["music"]


func apply_settings(p_sound: bool, p_music: bool, p_vib: bool) -> void:
	sound_enabled = p_sound
	music_enabled = p_music
	vibration_enabled = p_vib
	if music_enabled and _music_player != null:
		if not _music_player.playing:
			_music_player.play()
	elif _music_player != null and _music_player.playing:
		_music_player.stop()


func play_sfx(sfx_name: String) -> void:
	if not sound_enabled or not _streams.has(sfx_name):
		return
	for p in _sfx_players:
		if not p.playing:
			p.stream = _streams[sfx_name]
			p.play()
			return
	if not _sfx_players.is_empty():
		_sfx_players[0].stream = _streams[sfx_name]
		_sfx_players[0].play()


func vibrate(ms: int = 25) -> void:
	if vibration_enabled and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)


func _make_tone_wav(freqs: Array, duration: float, amp: float, loop: bool) -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(maxi(1, count))
		var seg := mini(freqs.size() - 1, int(t * float(freqs.size())))
		var f := float(freqs[seg])
		phase += TAU * f / float(SAMPLE_RATE)
		var env := sin(minf(1.0, t * 8.0) * PI * 0.5) * pow(1.0 - t, 1.4)
		var sample := int(clampf(sin(phase) * env * amp, -1.0, 1.0) * 32767.0)
		data[i * 2] = sample & 0xFF
		data[i * 2 + 1] = (sample >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.data = data
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = count
	return wav


func _make_firework_wav() -> AudioStreamWAV:
	var duration := 0.72
	var count := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var notes := [523.25, 659.25, 783.99, 1046.5]
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		# Crisp firework crackle burst + joyful victory chime
		var burst_env := pow(1.0 - minf(1.0, t * 2.4), 2.0) * 0.35
		var noise := rng.randf_range(-1.0, 1.0) * burst_env
		var n_idx := mini(notes.size() - 1, int(t * float(notes.size())))
		phase += TAU * float(notes[n_idx]) / float(SAMPLE_RATE)
		var chime := sin(phase) * pow(1.0 - t, 0.8) * 0.32
		var sample := int(clampf(noise + chime, -1.0, 1.0) * 32767.0)
		data[i * 2] = sample & 0xFF
		data[i * 2 + 1] = (sample >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.data = data
	return wav


func _make_cozy_loop_wav() -> AudioStreamWAV:
	var notes := [261.63, 329.63, 392.0, 329.63, 293.66, 349.23, 440.0, 349.23]
	var note_dur := 0.42
	var total_dur := note_dur * float(notes.size())
	var count := int(SAMPLE_RATE * total_dur)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var sec := float(i) / float(SAMPLE_RATE)
		var idx := mini(notes.size() - 1, int(sec / note_dur))
		var local_t := fmod(sec, note_dur) / note_dur
		phase += TAU * float(notes[idx]) / float(SAMPLE_RATE)
		var env := sin(minf(1.0, local_t * 6.0) * PI * 0.5) * (1.0 - local_t * 0.65)
		var sample := int(clampf(sin(phase) * env * 0.22, -1.0, 1.0) * 32767.0)
		data[i * 2] = sample & 0xFF
		data[i * 2 + 1] = (sample >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.data = data
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = count
	return wav
