extends Node

# All voices are baked once at startup. The mixer resamples the loops while driving.
const RATE := 22050
var diesel: AudioStreamPlayer
var load_voice: AudioStreamPlayer
var road: AudioStreamPlayer
var horns: AudioStreamPlayer
var valve: AudioStreamPlayer
var relay: AudioStreamPlayer
var pitch := 0.58
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 271447
	var motor := PackedFloat32Array()
	var exhaust := PackedFloat32Array()
	var tyres := PackedFloat32Array()
	var horn := PackedFloat32Array()
	var air := PackedFloat32Array()
	var click := PackedFloat32Array()
	var bass := 0.0
	var mid := 0.0
	for i in RATE:
		var t := float(i) / RATE
		var cycle := TAU * 10.0 * t   # Two crank revolutions at 1200 rpm
		var phase := cycle * 6.0 + 0.07 * sin(cycle) + 0.04 * sin(TAU * t * 3)
		var noise := rng.randf_range(-1, 1)
		bass += (noise - bass) * 0.075
		mid += (noise - mid) * 0.42
		var pulse := pow(0.5 + 0.5 * cos(phase), 6.0)
		var body := 0.32 * sin(phase) + 0.24 * sin(phase * 2.0 + 0.3)
		body += 0.13 * sin(phase * 3.0) + 0.085 * sin(cycle * 4.0)
		motor.append(body + pulse * (0.25 * mid + 0.1 * sin(phase * 7.0)))
		exhaust.append(tanh(1.7 * body + pulse * (0.65 * mid + 0.4 * sin(phase * 5.0))) + 0.035 * sin(phase * 15.0))
		tyres.append(1.55 * bass + 0.15 * mid + 0.035 * sin(TAU * 157.0 * t))
		var note := 0.0
		for hz in [294, 370]:
			var a: float = TAU * hz * t
			note += 0.24 * sin(a) + 0.12 * sin(2 * a) + 0.065 * sin(3 * a) + 0.04 * sin(5 * a)
		horn.append(note)
		if t < 0.75:
			air.append((noise - bass) * minf(t * 55, 1) * exp(-5.4 * t) * (0.82 + 0.15 * sin(t * 41.0)))
		if t < 0.065:
			click.append(exp(-105 * t) * (0.4 * sin(TAU * 1240 * t) + 0.46 * noise))
	diesel = _voice(motor, true)
	load_voice = _voice(exhaust, true)
	road = _voice(tyres, true)
	horns = _voice(horn, true)
	valve = _voice(air, false)
	relay = _voice(click, false)

func _voice(samples: PackedFloat32Array, looping: bool) -> AudioStreamPlayer:
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1, 1) * 32767))
	clip.data = bytes
	if looping:
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
		clip.loop_end = samples.size()
	var player := AudioStreamPlayer.new()
	player.stream = clip
	player.volume_db = -80 if looping else -12
	add_child(player)
	if looping:
		player.play()
	return player

func _level(player: AudioStreamPlayer, gain: float, fade: float) -> void:
	var amplitude := lerpf(db_to_linear(player.volume_db), gain, fade)
	player.volume_db = linear_to_db(maxf(amplitude, 0.0001))

func update_sound(rpm: float, throttle: float, speed_mps: float, engine: bool, horn: bool, dt: float) -> void:
	var fade := 1.0 - exp(-11 * dt)
	var speed := clampf(absf(speed_mps) / 22, 0, 1.3)
	var gas := clampf(throttle, 0, 1)
	pitch = lerpf(pitch, clampf(rpm / 1200.0, 0.4, 2.3), fade)
	diesel.pitch_scale = pitch
	load_voice.pitch_scale = pitch
	road.pitch_scale = 0.58 + 0.7 * speed
	_level(diesel, (0.25 - 0.11 * gas) if engine else 0.0, fade)
	_level(load_voice, 0.25 * gas if engine else 0.0, fade)
	_level(road, 0.18 * speed, fade)
	_level(horns, 0.44 if horn else 0.0, 1.0 - exp(-36 * dt))

func hiss() -> void:
	valve.pitch_scale = rng.randf_range(0.83, 1.06)
	valve.play()

func tick() -> void:
	relay.pitch_scale = 0.83 if relay.pitch_scale > 0.9 else 1.0
	relay.play()

func _exit_tree():
	for child in get_children():
		if child is AudioStreamPlayer:
			child.stop()
			child.stream=null
