extends Node

const NAMES := ["jump", "throw", "big_throw", "freeze", "hit", "hurt", "melt", "pickup",
	"charge", "extinguish", "boss_hit", "win", "lose", "clock", "crash", "laugh", "squeak"]
var sounds := {}
var players: Array[AudioStreamPlayer] = []
var music: AudioStreamPlayer
const TRACKS := ["carol", "jingle", "march", "boss", "boss2", "boss3"]
var tracks := {}
var track := "carol"
var wind: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in NAMES:
		sounds[n] = load("res://assets/sfx/%s.wav" % n)
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	music = AudioStreamPlayer.new()
	music.volume_db = -12.0
	add_child(music)
	for n in TRACKS:
		var st: AudioStreamWAV = load("res://assets/sfx/music_%s.wav" % n)
		st.loop_mode = AudioStreamWAV.LOOP_FORWARD
		st.loop_begin = 0
		st.loop_end = int(st.get_length() * st.mix_rate)
		tracks[n] = st
	music.stream = tracks["carol"]
	wind = AudioStreamPlayer.new()
	var ws: AudioStreamWAV = load("res://assets/sfx/wind.wav")
	ws.loop_mode = AudioStreamWAV.LOOP_FORWARD
	ws.loop_begin = 0
	ws.loop_end = int(ws.get_length() * ws.mix_rate)
	wind.stream = ws
	wind.volume_db = -40.0
	add_child(wind)

func set_wind(k: float) -> void:
	if not wind.playing:
		wind.play()
	wind.volume_db = lerpf(-22.0, -4.0, clampf(k, 0.0, 1.0))

func stop_wind() -> void:
	wind.stop()

func play(name: String, pitch := 1.0, vol_db := 0.0) -> void:
	if not sounds.has(name):
		return
	for p in players:
		if not p.playing:
			p.stream = sounds[name]
			p.pitch_scale = pitch
			p.volume_db = vol_db
			p.play()
			return

func stop(name: String) -> void:
	for p in players:
		if p.playing and p.stream == sounds.get(name):
			p.stop()

func play_track(name: String, vol_db := -12.0) -> void:
	music.volume_db = vol_db
	if name == track and music.playing:
		return
	track = name
	music.stream = tracks[name]
	if G.music_on:
		music.play()

func set_music(on: bool) -> void:
	G.music_on = on
	if on and not music.playing:
		music.play()
	elif not on:
		music.stop()
