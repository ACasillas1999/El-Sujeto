extends Node2D

@onready var lamp_a: Polygon2D = $LampGlowA
@onready var lamp_b: Polygon2D = $LampGlowB
@onready var emergency: Polygon2D = $EmergencyGlow
@onready var shadow: Polygon2D = $Shadow
@onready var fan: Node2D = $Fan
@onready var hum: AudioStreamPlayer = $HumPlayer

var time := 0.0
var shadow_base := Vector2.ZERO
var audio_phase := 0.0
var lamp_a_dropout := 0.0
var lamp_b_dropout := 0.0
var fog_layers: Array[Polygon2D] = []
var fog_base_positions: Array[Vector2] = []
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 871233
	if shadow:
		shadow_base = shadow.position
	_setup_fog_layers()
	if hum:
		_setup_hum()

func _process(delta: float) -> void:
	time += delta
	_update_light_dropout(delta)
	if lamp_a:
		var base_a: float = 0.25 + 0.18 * absf(sin(time * 3.2))
		lamp_a.modulate.a = clampf(base_a - lamp_a_dropout, 0.05, 0.55)
	if lamp_b:
		var base_b: float = 0.22 + 0.2 * absf(sin(time * 2.6 + 1.3))
		lamp_b.modulate.a = clampf(base_b - lamp_b_dropout, 0.04, 0.55)
	if emergency:
		emergency.modulate.a = 0.2 + 0.35 * absf(sin(time * 6.4))
	if shadow:
		shadow.position = shadow_base + Vector2(sin(time * 0.25) * 24.0, cos(time * 0.18) * 10.0)
	if fan:
		fan.rotation += delta * 2.4
	_update_fog_layers()
	_fill_hum()

func _setup_hum() -> void:
	if not hum:
		return
	if hum.stream:
		return
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 44100
	gen.buffer_length = 0.5
	hum.stream = gen
	hum.volume_db = -17.0
	hum.play()

func _fill_hum() -> void:
	if not hum:
		return
	var playback := hum.get_stream_playback()
	if playback == null:
		return
	var gen := hum.stream as AudioStreamGenerator
	if not gen:
		return
	var mix_rate := float(gen.mix_rate)
	var frames: int = playback.get_frames_available()
	for i in range(frames):
		audio_phase += 1.0 / mix_rate
		var drift: float = sin(audio_phase * 0.11) * 1.8
		var base := sin(2.0 * PI * (58.0 + drift) * audio_phase) * 0.055
		var over := sin(2.0 * PI * 120.0 * audio_phase) * 0.026
		var hiss := sin(2.0 * PI * 860.0 * audio_phase) * 0.004
		var noise := (rng.randf() * 0.02) - 0.01
		var sample := base + over + noise
		sample += hiss
		playback.push_frame(Vector2(sample, sample))
	hum.volume_db = lerpf(hum.volume_db, -17.0 + sin(time * 0.12) * 1.1, 0.06)

func _update_light_dropout(delta: float) -> void:
	if rng.randf() < delta * 0.22:
		lamp_a_dropout = maxf(lamp_a_dropout, rng.randf_range(0.16, 0.28))
	if rng.randf() < delta * 0.18:
		lamp_b_dropout = maxf(lamp_b_dropout, rng.randf_range(0.14, 0.24))
	lamp_a_dropout = maxf(0.0, lamp_a_dropout - delta * 1.2)
	lamp_b_dropout = maxf(0.0, lamp_b_dropout - delta * 1.0)

func _setup_fog_layers() -> void:
	var fog_data := [
		{"size": Vector2(2200, 560), "alpha": 0.05, "speed": Vector2(7.0, 2.4)},
		{"size": Vector2(1800, 460), "alpha": 0.035, "speed": Vector2(-5.0, 1.8)},
		{"size": Vector2(2400, 620), "alpha": 0.026, "speed": Vector2(3.5, -2.2)}
	]
	for i in range(fog_data.size()):
		var data: Dictionary = fog_data[i]
		var sz: Vector2 = data["size"]
		var fog := Polygon2D.new()
		fog.name = "FogLayer%d" % i
		fog.polygon = PackedVector2Array([
			Vector2(-sz.x * 0.5, -sz.y * 0.5),
			Vector2(sz.x * 0.5, -sz.y * 0.5),
			Vector2(sz.x * 0.5, sz.y * 0.5),
			Vector2(-sz.x * 0.5, sz.y * 0.5)
		])
		fog.color = Color(0.34, 0.37, 0.42, float(data["alpha"]))
		fog.z_index = 35 + i
		fog.position = Vector2(rng.randf_range(-320.0, 320.0), rng.randf_range(-760.0, 760.0))
		add_child(fog)
		fog_layers.append(fog)
		fog_base_positions.append(fog.position)

func _update_fog_layers() -> void:
	for i in range(fog_layers.size()):
		var fog := fog_layers[i]
		if not fog:
			continue
		var base_pos: Vector2 = fog_base_positions[i]
		var drift_x := sin(time * (0.08 + i * 0.03)) * (80.0 + i * 24.0)
		var drift_y := cos(time * (0.06 + i * 0.02)) * (44.0 + i * 18.0)
		fog.position = base_pos + Vector2(drift_x, drift_y)
		var pulse := 0.9 + 0.1 * absf(sin(time * (0.21 + i * 0.09)))
		fog.modulate.a = fog.color.a * pulse
