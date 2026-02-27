extends Node2D

@onready var objective_title: Label = $HUD/ObjectivePanel/MarginContainer/VBoxContainer/ObjectiveTitle
@onready var objective_text: Label = $HUD/ObjectivePanel/MarginContainer/VBoxContainer/ObjectiveText
@onready var prompt_panel: PanelContainer = $HUD/PromptPanel
@onready var prompt_text: Label = $HUD/PromptPanel/MarginContainer/PromptText
@onready var diary_panel: PanelContainer = $HUD/DiaryPanel
@onready var diary_text: Label = $HUD/DiaryPanel/MarginContainer/DiaryText
@onready var diary_timer: Timer = $HUD/DiaryTimer
@onready var diary_log_panel: PanelContainer = $HUD/DiaryLogPanel
@onready var diary_log_text: RichTextLabel = $HUD/DiaryLogPanel/MarginContainer/VBoxContainer/DiaryLogText
@onready var diary_page_label: Label = $HUD/DiaryLogPanel/MarginContainer/VBoxContainer/DiaryPageLabel
@onready var diary_hint_label: Label = $HUD/DiaryLogPanel/MarginContainer/VBoxContainer/DiaryHint
@onready var diary_sfx: AudioStreamPlayer = $HUD/DiarySfx

@export var debug_controls := false
@export var diary_duration := 6.0
@export var diary_page_size := 6

const OBJECTIVES: Array[Dictionary] = [
	{
		"title": "Despertar",
		"text": "Recorre el despacho y localiza la nota sobre la alfombra."
	},
	{
		"title": "Huellas",
		"text": "Sigue el pasillo central y ubica el rastro hacia el norte."
	},
	{
		"title": "Archivador",
		"text": "Inspecciona el mueble grande y encuentra el expediente faltante."
	},
	{
		"title": "Cinta",
		"text": "Busca la grabadora y reproduce la cinta marcada con tu nombre."
	},
	{
		"title": "Sala cerrada",
		"text": "Encuentra la llave oxidada y abre la puerta al laboratorio."
	},
	{
		"title": "Leteo",
		"text": "Revisa los registros del Proyecto Leteo y anota la hora del incidente."
	},
	{
		"title": "Ruptura",
		"text": "Reconstruye la discusion con Valdes usando las notas dispersas."
	},
	{
		"title": "Confesion",
		"text": "Activa la consola y envia el informe con las pruebas."
	},
	{
		"title": "Salida",
		"text": "Dirigete a la azotea y espera a que la sirena confirme la recepcion."
	}
]

var objective_index := 0
var current_trigger: Node = null
var diary_entries: Array[String] = []
var diary_log_visible := false
var diary_page_index := 0
var keys: Dictionary = {}

func _ready() -> void:
	_set_objective(0)
	_update_prompt()
	if diary_timer:
		diary_timer.timeout.connect(_on_diary_timeout)
	_setup_diary_audio()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_TAB:
			_toggle_diary_log()
			return
		if diary_log_visible:
			if event.keycode == KEY_PAGEUP:
				_change_diary_page(-1)
				return
			if event.keycode == KEY_PAGEDOWN:
				_change_diary_page(1)
				return
		if event.keycode == KEY_E:
			_try_interact()
			return
		# Debug: avanzar retroceder objetivos con teclas.
		if debug_controls:
			if event.keycode == KEY_O:
				_set_objective(min(objective_index + 1, OBJECTIVES.size() - 1))
			elif event.keycode == KEY_P:
				_set_objective(max(objective_index - 1, 0))

func _set_objective(index: int) -> void:
	objective_index = clamp(index, 0, OBJECTIVES.size() - 1)
	var data: Dictionary = OBJECTIVES[objective_index]
	objective_title.text = "OBJETIVO ACTUAL - " + data["title"]
	objective_text.text = data["text"]
	_update_prompt()

func advance_if_match(index: int, advance_to: int, _hint_text: String) -> void:
	if index != objective_index:
		return
	var next_index := advance_to if advance_to >= 0 else objective_index + 1
	if next_index >= OBJECTIVES.size():
		next_index = OBJECTIVES.size() - 1
	_set_objective(next_index)

func get_objective_index() -> int:
	return objective_index

func set_current_trigger(trigger: Node) -> void:
	current_trigger = trigger
	_update_prompt()

func clear_current_trigger(trigger: Node) -> void:
	if current_trigger == trigger:
		current_trigger = null
	_update_prompt()

func _try_interact() -> void:
	if current_trigger and current_trigger.has_method("activate"):
		current_trigger.activate(self)

func _update_prompt() -> void:
	if not prompt_panel or not prompt_text:
		return
	if current_trigger and current_trigger.has_method("can_interact"):
		var can: bool = current_trigger.can_interact(objective_index)
		if can:
			var text: String = "Presiona E para inspeccionar"
			var hint: Variant = null
			if current_trigger.has_method("get"):
				hint = current_trigger.get("hint_text")
			if typeof(hint) == TYPE_STRING and hint != "":
				text = hint
			prompt_text.text = text
			prompt_panel.visible = true
			return
	prompt_panel.visible = false

func show_diary(text: String) -> void:
	if text == "":
		return
	_append_diary_entry(text)
	if diary_text:
		diary_text.text = text
	if diary_panel:
		diary_panel.visible = true
	if diary_timer:
		diary_timer.stop()
		diary_timer.wait_time = max(2.0, diary_duration)
		diary_timer.start()
	_play_diary_sfx()

func _on_diary_timeout() -> void:
	if diary_panel:
		diary_panel.visible = false

func _toggle_diary_log() -> void:
	diary_log_visible = not diary_log_visible
	if diary_log_panel:
		diary_log_panel.visible = diary_log_visible
	if diary_log_visible:
		_render_diary_page()

func _append_diary_entry(text: String) -> void:
	diary_entries.append(text)
	_render_diary_page()

func _change_diary_page(direction: int) -> void:
	var total := _get_total_pages()
	diary_page_index = clamp(diary_page_index + direction, 0, total - 1)
	_render_diary_page()

func _render_diary_page() -> void:
	var total := _get_total_pages()
	if diary_page_index > total - 1:
		diary_page_index = max(0, total - 1)
	if diary_log_text:
		diary_log_text.clear()
		var start: int = diary_page_index * diary_page_size
		var end: int = min(start + diary_page_size, diary_entries.size())
		for i in range(start, end):
			diary_log_text.append_text(str(i + 1) + ". " + diary_entries[i] + "\n")
		if diary_entries.is_empty():
			diary_log_text.append_text("(Sin entradas)\n")
		diary_log_text.scroll_to_line(max(0, diary_log_text.get_line_count() - 1))
	if diary_page_label:
		diary_page_label.text = "Pagina " + str(diary_page_index + 1) + " / " + str(total)
	if diary_hint_label:
		diary_hint_label.text = "TAB: cerrar | PageUp/PageDown: pagina"

func _get_total_pages() -> int:
	if diary_entries.is_empty():
		return 1
	return int(ceil(float(diary_entries.size()) / float(diary_page_size)))

func _setup_diary_audio() -> void:
	if not diary_sfx:
		return
	if diary_sfx.stream:
		return
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 44100
	gen.buffer_length = 0.2
	diary_sfx.stream = gen

func _play_diary_sfx() -> void:
	if not diary_sfx:
		return
	if not diary_sfx.stream:
		_setup_diary_audio()
	var playback := diary_sfx.get_stream_playback()
	if playback == null:
		diary_sfx.play()
		playback = diary_sfx.get_stream_playback()
	if playback == null:
		return
	var gen := diary_sfx.stream as AudioStreamGenerator
	if not gen:
		return
	var mix_rate := float(gen.mix_rate)
	var frames := int(mix_rate * 0.08)
	for i in range(frames):
		var t := float(i) / mix_rate
		var sample := sin(2.0 * PI * 880.0 * t) * 0.18
		playback.push_frame(Vector2(sample, sample))

func has_key(key_id: String) -> bool:
	return keys.get(key_id, false)

func grant_key(key_id: String) -> void:
	if key_id == "":
		return
	keys[key_id] = true

func unlock_door(door_id: String) -> void:
	if door_id == "":
		return
	var doors := get_tree().get_nodes_in_group("doors")
	for door in doors:
		if door.has_method("get") and door.get("door_id") == door_id:
			if door.has_method("unlock"):
				door.unlock()
