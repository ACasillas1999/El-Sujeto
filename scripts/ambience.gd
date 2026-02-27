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

func _ready() -> void:
	randomize()
	if shadow:
		shadow_base = shadow.position
	if hum:
		_setup_hum()

func _process(delta: float) -> void:
	time += delta
	if lamp_a:
		lamp_a.modulate.a = 0.25 + 0.18 * abs(sin(time * 3.2))
	if lamp_b:
		lamp_b.modulate.a = 0.22 + 0.2 * abs(sin(time * 2.6 + 1.3))
	if emergency:
		emergency.modulate.a = 0.2 + 0.35 * abs(sin(time * 6.4))
	if shadow:
		shadow.position = shadow_base + Vector2(sin(time * 0.25) * 24.0, cos(time * 0.18) * 10.0)
	if fan:
		fan.rotation += delta * 2.4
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
	hum.volume_db = -18.0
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
		var base := sin(2.0 * PI * 60.0 * audio_phase) * 0.06
		var over := sin(2.0 * PI * 120.0 * audio_phase) * 0.03
		var noise := (randf() * 0.02) - 0.01
		var sample := base + over + noise
		playback.push_frame(Vector2(sample, sample))
