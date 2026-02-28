extends Node2D

@onready var objective_title: Label = $HUD/ObjectivePanel/MarginContainer/VBoxContainer/ObjectiveTitle
@onready var objective_text: Label = $HUD/ObjectivePanel/MarginContainer/VBoxContainer/ObjectiveText
@onready var objective_panel: PanelContainer = $HUD/ObjectivePanel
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
@onready var hud_layer: CanvasLayer = $HUD
@onready var global_mood: CanvasModulate = $GlobalMood
@onready var player: CharacterBody2D = $Player
@onready var player_camera: Camera2D = $Player/Camera2D

@export var debug_controls := false
@export var diary_duration := 6.0
@export var diary_page_size := 6
@export var ending_fade_duration := 5.0
@export var ending_text := "Amanecio, pero no para mi.\nNo desperte para salvarme: desperte para devolverle una vida a quien le robe la suya."
@export var credits_text_fade_duration := 0.5
@export var cinematic_shot_duration := 2.6
@export var cinematic_shot_pause := 0.35
@export var intro_fade_duration := 1.6
@export var credits_auto_return_delay := 10.0
@export var guidance_enabled := true
@export var guidance_refresh_seconds := 0.2
@export var post_fx_enabled := true
@export var extreme_visuals := true
@export_multiline var credits_text := "EL SUJETO\n\nGuion y direccion\nAlex\n\nDesarrollo\nGodot + GDScript\n\nGracias por jugar."

const AUTOSAVE_PATH := "user://autosave.json"
const AUTOSAVE_VERSION := 1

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
		"title": "Cinta I",
		"text": "Busca la grabadora y reproduce la cinta marcada con tu nombre."
	},
	{
		"title": "Sala cerrada",
		"text": "Encuentra la llave oxidada y abre la puerta al laboratorio."
	},
	{
		"title": "Registro Leteo",
		"text": "Revisa los registros del Proyecto Leteo y anota la hora del incidente."
	},
	{
		"title": "Paciente Cero",
		"text": "Busca en el archivo sellado y descubre a quien intentaban borrar."
	},
	{
		"title": "Carta Rota",
		"text": "Encuentra la carta sin enviar y completa el nombre que falta."
	},
	{
		"title": "Cinta II",
		"text": "Revisa el estante del despacho y escucha la segunda grabacion."
	},
	{
		"title": "Ventanal",
		"text": "Acercate al ventanal y deja que vuelva el recuerdo que evitabas."
	},
	{
		"title": "Ruptura",
		"text": "Reconstruye la discusion final con Valdes y asume tu parte."
	},
	{
		"title": "Confesion",
		"text": "Activa la consola y envia el informe, aunque destruya lo que queda de ti."
	},
	{
		"title": "Terminal Sigma",
		"text": "Vuelve al laboratorio y desbloquea el terminal oculto en Leteo."
	},
	{
		"title": "Archivo 17",
		"text": "Revisa el archivo cifrado y descubre quien eres realmente."
	},
	{
		"title": "La Mentira",
		"text": "Enfrenta el registro final: todo el recorrido que seguiste fue una trampa necesaria."
	},
	{
		"title": "Ala Oeste",
		"text": "Usa la credencial Sigma para abrir el ala oeste y recuperar la historia clinica completa."
	},
	{
		"title": "Anexo Este",
		"text": "Activa la autorizacion del ala oeste para entrar al anexo este."
	},
	{
		"title": "Sotano",
		"text": "Consigue la llave de mantenimiento y abre el acceso al sotano tecnico."
	},
	{
		"title": "Contencion",
		"text": "Tras restaurar energia en el sotano, entra a contencion y enfrenta la verdad fisica del caso."
	},
	{
		"title": "Ultima Nota",
		"text": "Lee la nota final antes de subir. Ya no pide perdon: pide que no vuelvas a repetirlo."
	},
	{
		"title": "Salida",
		"text": "Dirigete a la azotea. La verdad ya fue enviada, pero ahora sabes a quien pertenecia."
	}
]

const OBJECTIVE_LINKS: Array[String] = [
	"La nota menciona un rastro al norte. Sigue las huellas en el pasillo.",
	"Las huellas terminan en un mueble forzado. Revisa el archivador.",
	"El expediente apunta a una grabacion inicial. Busca la cinta I.",
	"En la cinta se menciona una sala cerrada. Necesitas la llave oxidada.",
	"Con la llave puedes abrir laboratorio. Entra y busca el registro de Leteo.",
	"El registro menciona un paciente oculto. Ve al archivo sellado.",
	"El expediente nombra una carta sin enviar. Busca la carta rota.",
	"La carta menciona una segunda grabacion. Ve al estante viejo.",
	"La cinta II menciona el reflejo y una frase clave. Acercate al ventanal.",
	"El recuerdo del ventanal apunta al choque con Valdes. Reconstruye la ruptura.",
	"La ruptura deja una sola salida: activar la consola y confesar.",
	"La consola revela un acceso oculto. Vuelve y abre Terminal Sigma.",
	"Sigma desbloquea identidad y origen. Revisa Archivo 17.",
	"Archivo 17 indica un cierre manipulado. Lee el registro final.",
	"El registro final ordena recuperar pruebas fisicas. Abre el ala oeste.",
	"En ala oeste recuperas autorizacion del anexo. Dirigete al anexo este.",
	"El anexo tiene la llave de mantenimiento. Abre el sotano.",
	"En sotano reactivas respaldo y energia. Eso habilita contencion.",
	"Contencion confirma la verdad de Elena. Ve por la ultima nota.",
	"La ultima nota indica subir sin negar quien eres. Sal a la azotea.",
	""
]

enum GameState {
	MENU,
	INTRO,
	PLAYING,
	ENDING,
	CREDITS
}

var objective_index := 0
var current_trigger: Node = null
var diary_entries: Array[String] = []
var diary_log_visible := false
var diary_page_index := 0
var keys: Dictionary = {}
var ending_started := false
var ending_overlay: ColorRect
var ending_message: Label
var cinematic_caption: Label
var cinematic_camera: Camera2D
var start_menu: ColorRect
var start_load_button: Button
var start_status_label: Label
var credits_panel: PanelContainer
var pause_overlay: ColorRect
var pause_panel: PanelContainer
var pause_resume_button: Button
var pause_save_button: Button
var pause_load_button: Button
var pause_status_label: Label
var is_game_paused := false
var inventory_items: Array[Dictionary] = []
var inventory_panel: PanelContainer
var inventory_text: RichTextLabel
var inventory_visible := false
var guidance_panel: PanelContainer
var guidance_text: Label
var objective_marker: Polygon2D
var guidance_timer := 0.0
var post_fx_layer: CanvasLayer
var post_fx_rect: ColorRect
var post_fx_material: ShaderMaterial
var post_fx_time := 0.0
var post_fx_intensity := 0.0
var game_state := GameState.MENU

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_set_objective(0)
	_update_prompt()
	if diary_timer:
		diary_timer.timeout.connect(_on_diary_timeout)
	_setup_diary_audio()
	_setup_cinematic_caption()
	_setup_ending_overlay()
	_setup_credits_panel()
	_setup_start_menu()
	_setup_pause_menu()
	_setup_inventory_panel()
	_setup_guidance_panel()
	_setup_objective_marker()
	_setup_post_fx()
	_refresh_save_ui()
	_set_play_mode(false)

func _process(delta: float) -> void:
	_update_post_fx(delta)
	if not guidance_enabled:
		return
	guidance_timer += delta
	if guidance_timer < guidance_refresh_seconds:
		return
	guidance_timer = 0.0
	_update_guidance()

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if game_state == GameState.PLAYING and key_event.keycode == KEY_ESCAPE:
		if inventory_visible:
			_set_inventory_visible(false)
			return
		_toggle_pause()
		return
	if is_game_paused:
		return
	if game_state == GameState.MENU:
		if _is_confirm_key(key_event):
			_begin_game()
		return
	if game_state == GameState.CREDITS:
		if _is_confirm_key(key_event):
			_restart_to_menu()
		return
	if game_state != GameState.PLAYING:
		return
	if key_event.keycode == KEY_I:
		_toggle_inventory()
		return
	if inventory_visible:
		return
	if key_event.keycode == KEY_TAB:
		_toggle_diary_log()
		return
	if diary_log_visible:
		if key_event.keycode == KEY_PAGEUP:
			_change_diary_page(-1)
			return
		if key_event.keycode == KEY_PAGEDOWN:
			_change_diary_page(1)
			return
	if key_event.keycode == KEY_E:
		_try_interact()
		return
	# Debug: avanzar retroceder objetivos con teclas.
	if debug_controls:
		if key_event.keycode == KEY_O:
			_set_objective(min(objective_index + 1, OBJECTIVES.size() - 1))
		elif key_event.keycode == KEY_P:
			_set_objective(max(objective_index - 1, 0))

func _is_confirm_key(event: InputEventKey) -> bool:
	return event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER or event.keycode == KEY_SPACE or event.keycode == KEY_E

func _begin_game() -> void:
	if game_state != GameState.MENU:
		return
	_prepare_game_boot()
	_reset_runtime_state_for_new_game()
	game_state = GameState.INTRO
	_set_play_mode(false)
	await _play_intro_cinematic()
	game_state = GameState.PLAYING
	if player_camera:
		player_camera.make_current()
	if cinematic_camera:
		cinematic_camera.enabled = false
	_set_play_mode(true)
	_set_objective(0)

func _load_game_from_menu() -> void:
	if game_state != GameState.MENU:
		return
	if not _has_autosave():
		if start_status_label:
			start_status_label.text = "No hay partida guardada."
		return
	_prepare_game_boot()
	game_state = GameState.PLAYING
	if _try_load_autosave():
		_set_play_mode(true)
		_set_objective(objective_index)
		show_diary("Partida cargada. Continuas desde \"%s\"." % OBJECTIVES[objective_index]["title"])
	else:
		if start_status_label:
			start_status_label.text = "No se pudo cargar la partida."

func _prepare_game_boot() -> void:
	_set_pause(false)
	ending_started = false
	if start_menu:
		start_menu.visible = false
	if credits_panel:
		credits_panel.visible = false
	if ending_overlay:
		ending_overlay.visible = false
		ending_overlay.modulate.a = 0.0
	if ending_message:
		ending_message.visible = false
		ending_message.modulate.a = 0.0
	if cinematic_caption:
		cinematic_caption.visible = false
	if start_status_label:
		start_status_label.text = ""

func _reset_runtime_state_for_new_game() -> void:
	objective_index = 0
	keys.clear()
	inventory_items.clear()
	if inventory_text:
		_render_inventory()

func _restart_to_menu() -> void:
	_set_pause(false)
	get_tree().reload_current_scene()

func _set_play_mode(enabled: bool) -> void:
	current_trigger = null
	_set_inventory_visible(false)
	if not enabled:
		_set_pause(false)
	if player:
		player.velocity = Vector2.ZERO
		player.set_physics_process(enabled)
	if player_camera:
		player_camera.enabled = true
		if enabled:
			player_camera.make_current()
	if objective_panel:
		objective_panel.visible = enabled
	if prompt_panel:
		prompt_panel.visible = false
	if diary_panel:
		diary_panel.visible = false
	if diary_log_panel:
		diary_log_panel.visible = false
	diary_log_visible = false
	if guidance_panel:
		guidance_panel.visible = enabled and guidance_enabled
	if objective_marker:
		objective_marker.visible = false
	if enabled:
		call_deferred("_refresh_current_trigger")

func _set_objective(index: int) -> void:
	objective_index = clamp(index, 0, OBJECTIVES.size() - 1)
	var data: Dictionary = OBJECTIVES[objective_index]
	objective_title.text = "OBJETIVO ACTUAL - " + data["title"]
	objective_text.text = data["text"]
	_update_prompt()
	if game_state == GameState.PLAYING:
		call_deferred("_refresh_current_trigger")

func advance_if_match(index: int, advance_to: int, _hint_text: String) -> void:
	if index != objective_index:
		return
	var previous_index := objective_index
	var next_index := advance_to if advance_to >= 0 else objective_index + 1
	if next_index >= OBJECTIVES.size():
		next_index = OBJECTIVES.size() - 1
	_set_objective(next_index)
	if objective_index != previous_index or index == OBJECTIVES.size() - 1:
		_save_autosave()
	if index == OBJECTIVES.size() - 1:
		await _start_sad_ending()

func get_objective_index() -> int:
	return objective_index

func get_objective_link_text(index: int) -> String:
	if index < 0 or index >= OBJECTIVE_LINKS.size():
		return ""
	return OBJECTIVE_LINKS[index]

func set_current_trigger(trigger: Node) -> void:
	if game_state != GameState.PLAYING:
		return
	current_trigger = trigger
	_update_prompt()

func clear_current_trigger(trigger: Node) -> void:
	if current_trigger == trigger:
		current_trigger = null
	_update_prompt()

func _try_interact() -> void:
	if game_state != GameState.PLAYING:
		return
	if current_trigger and current_trigger.has_method("activate"):
		current_trigger.activate(self)

func _update_prompt() -> void:
	if not prompt_panel or not prompt_text:
		return
	if game_state != GameState.PLAYING:
		prompt_panel.visible = false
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
	if game_state != GameState.PLAYING:
		return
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

func _refresh_current_trigger() -> void:
	if game_state != GameState.PLAYING:
		return
	if not player:
		return
	var trigger_root := get_node_or_null("Triggers")
	if not trigger_root:
		return
	for child in trigger_root.get_children():
		var area := child as Area2D
		if not area:
			continue
		if not area.monitoring:
			continue
		if not area.has_method("can_interact"):
			continue
		if not area.call("can_interact", objective_index):
			continue
		var bodies := area.get_overlapping_bodies()
		if bodies.has(player):
			set_current_trigger(area)
			return

func _toggle_inventory() -> void:
	_set_inventory_visible(not inventory_visible)

func _set_inventory_visible(visible: bool) -> void:
	inventory_visible = visible and game_state == GameState.PLAYING and not is_game_paused
	if inventory_panel:
		inventory_panel.visible = inventory_visible
	if inventory_visible and prompt_panel:
		prompt_panel.visible = false
	if inventory_visible:
		_render_inventory()

func add_inventory_item(item_id: String, item_name: String, item_description: String) -> void:
	if item_id == "":
		return
	for entry in inventory_items:
		if str(entry.get("id", "")) == item_id:
			return
	var new_entry := {
		"id": item_id,
		"name": item_name if item_name != "" else item_id,
		"description": item_description
	}
	inventory_items.append(new_entry)
	_render_inventory()

func _render_inventory() -> void:
	if not inventory_text:
		return
	inventory_text.clear()
	if inventory_items.is_empty():
		inventory_text.append_text("(Inventario vacio)\n")
		return
	for i in range(inventory_items.size()):
		var entry: Dictionary = inventory_items[i]
		var title := str(entry.get("name", "Item"))
		var desc := str(entry.get("description", ""))
		inventory_text.append_text(str(i + 1) + ". " + title + "\n")
		if desc != "":
			inventory_text.append_text("   " + desc + "\n")

func _setup_inventory_panel() -> void:
	if not hud_layer:
		return
	inventory_panel = PanelContainer.new()
	inventory_panel.name = "InventoryPanel"
	inventory_panel.visible = false
	inventory_panel.z_index = 70
	inventory_panel.anchor_left = 1.0
	inventory_panel.anchor_top = 1.0
	inventory_panel.anchor_right = 1.0
	inventory_panel.anchor_bottom = 1.0
	inventory_panel.offset_left = -500.0
	inventory_panel.offset_top = -280.0
	inventory_panel.offset_right = -16.0
	inventory_panel.offset_bottom = -16.0
	hud_layer.add_child(inventory_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 10)
	inventory_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "INVENTARIO (I)"
	title.add_theme_font_size_override("font_size", 16)
	title.modulate = Color(0.86, 0.86, 0.9, 1)
	vbox.add_child(title)

	inventory_text = RichTextLabel.new()
	inventory_text.bbcode_enabled = false
	inventory_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inventory_text.scroll_active = true
	inventory_text.fit_content = false
	inventory_text.custom_minimum_size = Vector2(0, 180)
	inventory_text.add_theme_font_size_override("font_size", 15)
	inventory_text.modulate = Color(0.95, 0.95, 0.98, 1)
	vbox.add_child(inventory_text)

func _setup_guidance_panel() -> void:
	if not hud_layer:
		return
	guidance_panel = PanelContainer.new()
	guidance_panel.name = "GuidancePanel"
	guidance_panel.visible = false
	guidance_panel.z_index = 60
	guidance_panel.anchor_left = 0.5
	guidance_panel.anchor_top = 0.0
	guidance_panel.anchor_right = 0.5
	guidance_panel.anchor_bottom = 0.0
	guidance_panel.offset_left = -280.0
	guidance_panel.offset_top = 16.0
	guidance_panel.offset_right = 280.0
	guidance_panel.offset_bottom = 56.0
	hud_layer.add_child(guidance_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 6)
	guidance_panel.add_child(margin)

	guidance_text = Label.new()
	guidance_text.text = "Siguiente pista: -"
	guidance_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guidance_text.add_theme_font_size_override("font_size", 14)
	guidance_text.modulate = Color(0.9, 0.9, 0.95, 1)
	margin.add_child(guidance_text)

func _setup_objective_marker() -> void:
	objective_marker = Polygon2D.new()
	objective_marker.name = "ObjectiveMarker"
	objective_marker.visible = false
	objective_marker.z_index = 50
	objective_marker.polygon = PackedVector2Array([
		Vector2(0, -20),
		Vector2(12, -6),
		Vector2(0, 8),
		Vector2(-12, -6)
	])
	objective_marker.color = Color(0.95, 0.78, 0.2, 0.9)
	add_child(objective_marker)

func _setup_post_fx() -> void:
	if not post_fx_enabled:
		return
	post_fx_layer = CanvasLayer.new()
	post_fx_layer.name = "PostFxLayer"
	post_fx_layer.layer = 9
	add_child(post_fx_layer)

	post_fx_rect = ColorRect.new()
	post_fx_rect.name = "PostFxRect"
	post_fx_rect.color = Color(1, 1, 1, 1)
	post_fx_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post_fx_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	post_fx_rect.z_index = 200
	post_fx_layer.add_child(post_fx_rect)

	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 viewport_size = vec2(1920.0, 1080.0);
uniform float grain_strength : hint_range(0.0, 0.3) = 0.04;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.62;
uniform float desaturate : hint_range(0.0, 1.0) = 0.22;
uniform float aberration : hint_range(0.0, 0.02) = 0.0018;
uniform float pulse : hint_range(0.0, 1.0) = 0.4;
uniform float tint_mix : hint_range(0.0, 1.0) = 0.2;
uniform float distortion : hint_range(0.0, 0.4) = 0.08;
uniform float scanline_strength : hint_range(0.0, 0.3) = 0.06;
uniform float scratch_strength : hint_range(0.0, 0.3) = 0.03;
uniform float sharpen_strength : hint_range(0.0, 2.0) = 0.7;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = 1.0 / max(viewport_size, vec2(1.0));
	vec2 center = uv - vec2(0.5);
	float r2 = dot(center, center);
	vec2 warped_uv = uv + center * r2 * distortion * (1.0 + pulse * 0.35);
	warped_uv = clamp(warped_uv, vec2(0.0), vec2(1.0));
	float dist = length(center * vec2(1.0, 1.18));
	vec2 shift = center * aberration * (1.0 + 0.9 * pulse);

	vec4 base = texture(screen_texture, warped_uv);
	vec4 red = texture(screen_texture, warped_uv + shift);
	vec4 blue = texture(screen_texture, warped_uv - shift);
	vec3 col = vec3(red.r, base.g, blue.b);

	vec3 blur = (
		texture(screen_texture, warped_uv + vec2(px.x, 0.0)).rgb +
		texture(screen_texture, warped_uv - vec2(px.x, 0.0)).rgb +
		texture(screen_texture, warped_uv + vec2(0.0, px.y)).rgb +
		texture(screen_texture, warped_uv - vec2(0.0, px.y)).rgb
	) * 0.25;
	col += (col - blur) * sharpen_strength;

	float luma = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(col, vec3(luma), desaturate);

	float grain = hash(uv * vec2(1920.0, 1080.0) + vec2(TIME * 60.0, TIME * 23.0)) - 0.5;
	col += grain * grain_strength;

	float scan = sin((uv.y * viewport_size.y * 0.85) + TIME * 26.0) * 0.5 + 0.5;
	col -= scan * scanline_strength * (0.4 + pulse * 0.6);
	float scratch_seed = hash(vec2(floor(TIME * 9.0), floor(uv.y * viewport_size.y * 0.7)));
	float scratch = step(0.996, scratch_seed);
	col += scratch * scratch_strength;

	float vignette = smoothstep(0.3, 1.0, dist);
	col *= 1.0 - vignette * vignette_strength;

	vec3 cold_tint = col * vec3(0.9, 0.95, 1.05);
	col = mix(col, cold_tint, tint_mix);

	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
"""
	post_fx_material = ShaderMaterial.new()
	post_fx_material.shader = shader
	post_fx_rect.material = post_fx_material

func _update_post_fx(delta: float) -> void:
	if not post_fx_enabled or not post_fx_material:
		return
	post_fx_time += delta

	var progress := float(objective_index) / float(maxi(1, OBJECTIVES.size() - 1))
	var intensity := 0.2 + progress * 0.75
	if game_state == GameState.MENU:
		intensity = 0.3
	elif game_state == GameState.INTRO:
		intensity = 0.48
	elif game_state == GameState.ENDING:
		intensity = 0.95
	elif game_state == GameState.CREDITS:
		intensity = 0.7

	if is_game_paused:
		intensity *= 0.55

	post_fx_intensity = lerpf(post_fx_intensity, intensity, minf(1.0, delta * 3.2))
	intensity = post_fx_intensity
	var extreme_scale := 1.0 if extreme_visuals else 0.55
	var pulse := 0.5 + 0.5 * absf(sin(post_fx_time * 1.2))
	var view_size := get_viewport().get_visible_rect().size
	post_fx_material.set_shader_parameter("viewport_size", view_size)
	post_fx_material.set_shader_parameter("grain_strength", lerpf(0.018, 0.11, intensity) * extreme_scale)
	post_fx_material.set_shader_parameter("vignette_strength", lerpf(0.44, 0.86, intensity * extreme_scale))
	post_fx_material.set_shader_parameter("desaturate", lerpf(0.04, 0.45, intensity) * extreme_scale)
	post_fx_material.set_shader_parameter("aberration", lerpf(0.0007, 0.0042, intensity) * extreme_scale)
	post_fx_material.set_shader_parameter("pulse", pulse * intensity)
	post_fx_material.set_shader_parameter("tint_mix", lerpf(0.08, 0.4, intensity) * extreme_scale)
	post_fx_material.set_shader_parameter("distortion", lerpf(0.01, 0.14, intensity) * extreme_scale)
	post_fx_material.set_shader_parameter("scanline_strength", lerpf(0.01, 0.09, intensity) * extreme_scale)
	post_fx_material.set_shader_parameter("scratch_strength", lerpf(0.0, 0.05, intensity) * extreme_scale)
	post_fx_material.set_shader_parameter("sharpen_strength", lerpf(0.28, 0.95, intensity if extreme_visuals else 0.35))
	if global_mood:
		var cool := lerpf(0.95, 0.84, intensity * extreme_scale)
		var green := lerpf(0.97, 0.86, intensity * extreme_scale)
		var blue := lerpf(1.0, 0.92, intensity * extreme_scale)
		global_mood.color = Color(cool, green, blue, 1.0)

func _update_guidance() -> void:
	if game_state != GameState.PLAYING or is_game_paused or inventory_visible:
		if guidance_panel:
			guidance_panel.visible = false
		if objective_marker:
			objective_marker.visible = false
		return
	var target := _find_guidance_target()
	if not target:
		if guidance_panel:
			guidance_panel.visible = false
		if objective_marker:
			objective_marker.visible = false
		return
	if guidance_panel:
		guidance_panel.visible = true
	var delta := target.global_position - player.global_position
	var distance := int(round(delta.length()))
	var direction := _cardinal_direction(delta)
	var hint := str(target.get("hint_text"))
	if hint == "":
		hint = "Sigue la pista"
	if guidance_text:
		guidance_text.text = "Siguiente pista: %s | %s | %dm" % [hint, direction, distance]
	if objective_marker:
		objective_marker.visible = true
		objective_marker.global_position = target.global_position + Vector2(0, -38)
		var pulse: float = 0.78 + 0.22 * absf(sin(float(Time.get_ticks_msec()) / 280.0))
		objective_marker.modulate = Color(1, 1, 1, pulse)

func _find_guidance_target() -> Area2D:
	var trigger_root := get_node_or_null("Triggers")
	if not trigger_root or not player:
		return null
	var best_open: Area2D = null
	var best_open_dist := INF
	var best_blocked: Area2D = null
	var best_blocked_dist := INF
	for child in trigger_root.get_children():
		var area := child as Area2D
		if not area or not area.monitoring:
			continue
		if not area.has_method("can_interact"):
			continue
		if not area.call("can_interact", objective_index):
			continue
		var dist := player.global_position.distance_to(area.global_position)
		var requires_key_id := str(area.get("requires_key_id"))
		var blocked := requires_key_id != "" and not has_key(requires_key_id)
		if blocked:
			if dist < best_blocked_dist:
				best_blocked_dist = dist
				best_blocked = area
		else:
			if dist < best_open_dist:
				best_open_dist = dist
				best_open = area
	if best_open:
		return best_open
	return best_blocked

func _cardinal_direction(delta: Vector2) -> String:
	if abs(delta.x) >= abs(delta.y):
		return "Este" if delta.x >= 0.0 else "Oeste"
	return "Sur" if delta.y >= 0.0 else "Norte"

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

func _refresh_save_ui() -> void:
	var has_save := _has_autosave()
	if start_load_button:
		start_load_button.disabled = not has_save
	if pause_load_button:
		pause_load_button.disabled = not has_save

func _has_autosave() -> bool:
	var data := _read_autosave_data()
	if data.is_empty():
		return false
	var loaded_index := int(data.get("objective_index", 0))
	return loaded_index > 0

func _read_autosave_data() -> Dictionary:
	if not FileAccess.file_exists(AUTOSAVE_PATH):
		return {}
	var file := FileAccess.open(AUTOSAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed as Dictionary

func _save_autosave() -> void:
	var player_pos := player.global_position if player else Vector2.ZERO
	var save_data := {
		"version": AUTOSAVE_VERSION,
		"objective_index": objective_index,
		"keys": keys.duplicate(true),
		"inventory_items": inventory_items.duplicate(true),
		"unlocked_doors": _get_unlocked_door_ids(),
		"player_position": [player_pos.x, player_pos.y],
		"saved_at_unix": Time.get_unix_time_from_system()
	}
	var file := FileAccess.open(AUTOSAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(save_data))
	_refresh_save_ui()

func _try_load_autosave() -> bool:
	var data := _read_autosave_data()
	if data.is_empty():
		return false
	var loaded_index := int(data.get("objective_index", 0))
	if loaded_index <= 0:
		return false
	objective_index = clamp(loaded_index, 0, OBJECTIVES.size() - 1)
	keys = _variant_to_dictionary(data.get("keys", {}))
	inventory_items = _variant_to_dictionary_array(data.get("inventory_items", []))
	if player:
		player.global_position = _variant_to_vector2(data.get("player_position", []), player.global_position)
	_restore_unlocked_doors(data.get("unlocked_doors", []))
	_restore_collected_items_visuals()
	_refresh_save_ui()
	return true

func _get_unlocked_door_ids() -> Array[String]:
	var unlocked: Array[String] = []
	var doors := get_tree().get_nodes_in_group("doors")
	for door in doors:
		if not door.has_method("get"):
			continue
		var door_id := str(door.get("door_id"))
		if door_id == "":
			continue
		var locked := bool(door.get("locked"))
		if not locked:
			unlocked.append(door_id)
	return unlocked

func _restore_unlocked_doors(unlocked_door_ids_variant: Variant) -> void:
	var unlocked_map: Dictionary = {}
	if unlocked_door_ids_variant is Array:
		for door_id_variant in unlocked_door_ids_variant:
			var door_id := str(door_id_variant)
			if door_id != "":
				unlocked_map[door_id] = true
	var doors := get_tree().get_nodes_in_group("doors")
	for door in doors:
		if not door.has_method("get"):
			continue
		var door_id := str(door.get("door_id"))
		if door_id == "":
			continue
		if unlocked_map.get(door_id, false):
			if door.has_method("unlock"):
				door.unlock()
		else:
			if door.has_method("lock"):
				door.lock()

func _restore_collected_items_visuals() -> void:
	var collected: Dictionary = {}
	for entry in inventory_items:
		var item_id := str(entry.get("id", ""))
		if item_id != "":
			collected[item_id] = true
	var trigger_root := get_node_or_null("Triggers")
	if not trigger_root:
		return
	for child in trigger_root.get_children():
		if not child.has_method("get"):
			continue
		var item_id := str(child.get("inventory_item_id"))
		if item_id == "" or not collected.get(item_id, false):
			continue
		if child.has_method("_hide_nodes"):
			child.call("_hide_nodes")
		var one_shot := bool(child.get("one_shot"))
		if one_shot and child is Area2D:
			(child as Area2D).set_deferred("monitoring", false)

func _variant_to_dictionary(value: Variant) -> Dictionary:
	if typeof(value) == TYPE_DICTIONARY:
		return (value as Dictionary).duplicate(true)
	return {}

func _variant_to_dictionary_array(value: Variant) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if value is Array:
		for entry in value:
			if typeof(entry) == TYPE_DICTIONARY:
				result.append((entry as Dictionary).duplicate(true))
	return result

func _variant_to_vector2(value: Variant, fallback: Vector2) -> Vector2:
	if value is Array:
		var arr := value as Array
		if arr.size() >= 2:
			return Vector2(float(arr[0]), float(arr[1]))
	return fallback

func _setup_cinematic_caption() -> void:
	if not hud_layer:
		return
	cinematic_caption = Label.new()
	cinematic_caption.name = "CinematicCaption"
	cinematic_caption.text = ""
	cinematic_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cinematic_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cinematic_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cinematic_caption.add_theme_font_size_override("font_size", 26)
	cinematic_caption.modulate = Color(0.9, 0.9, 0.92, 1)
	cinematic_caption.visible = false
	cinematic_caption.z_index = 90
	cinematic_caption.anchor_left = 0.0
	cinematic_caption.anchor_top = 1.0
	cinematic_caption.anchor_right = 1.0
	cinematic_caption.anchor_bottom = 1.0
	cinematic_caption.offset_left = 100.0
	cinematic_caption.offset_top = -180.0
	cinematic_caption.offset_right = -100.0
	cinematic_caption.offset_bottom = -80.0
	hud_layer.add_child(cinematic_caption)

func _setup_ending_overlay() -> void:
	if not hud_layer:
		return
	ending_overlay = ColorRect.new()
	ending_overlay.name = "EndingOverlay"
	ending_overlay.color = Color(0, 0, 0, 1)
	ending_overlay.modulate = Color(1, 1, 1, 0)
	ending_overlay.visible = false
	ending_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ending_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	ending_overlay.z_index = 100
	hud_layer.add_child(ending_overlay)

	ending_message = Label.new()
	ending_message.name = "EndingMessage"
	ending_message.text = ending_text
	ending_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ending_message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ending_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ending_message.add_theme_font_size_override("font_size", 34)
	ending_message.modulate = Color(0.88, 0.88, 0.92, 0)
	ending_message.visible = false
	ending_message.set_anchors_preset(Control.PRESET_FULL_RECT)
	ending_message.z_index = 101
	ending_message.offset_left = 140.0
	ending_message.offset_top = 80.0
	ending_message.offset_right = -140.0
	ending_message.offset_bottom = -80.0
	hud_layer.add_child(ending_message)

func _setup_credits_panel() -> void:
	if not hud_layer:
		return
	credits_panel = PanelContainer.new()
	credits_panel.name = "CreditsPanel"
	credits_panel.visible = false
	credits_panel.z_index = 110
	credits_panel.anchor_left = 0.5
	credits_panel.anchor_top = 0.5
	credits_panel.anchor_right = 0.5
	credits_panel.anchor_bottom = 0.5
	credits_panel.offset_left = -360.0
	credits_panel.offset_top = -220.0
	credits_panel.offset_right = 360.0
	credits_panel.offset_bottom = 220.0
	hud_layer.add_child(credits_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	credits_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "CREDITOS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.modulate = Color(0.92, 0.92, 0.96, 1)
	vbox.add_child(title)

	var body := RichTextLabel.new()
	body.bbcode_enabled = false
	body.fit_content = true
	body.scroll_active = false
	body.text = credits_text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 18)
	body.modulate = Color(0.88, 0.88, 0.92, 1)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(body)

	var hint := Label.new()
	hint.name = "CreditsHint"
	hint.text = "Presiona ENTER o E para volver al inicio"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	hint.modulate = Color(0.68, 0.68, 0.74, 1)
	vbox.add_child(hint)

func _setup_start_menu() -> void:
	if not hud_layer:
		return
	start_menu = ColorRect.new()
	start_menu.name = "StartMenu"
	start_menu.color = Color(0.03, 0.03, 0.04, 0.96)
	start_menu.z_index = 120
	start_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_layer.add_child(start_menu)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	start_menu.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 300)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "EL SUJETO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	title.modulate = Color(0.94, 0.94, 0.98, 1)
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "La verdad no te va a perdonar."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.modulate = Color(0.78, 0.78, 0.84, 1)
	vbox.add_child(subtitle)

	var start_button := Button.new()
	start_button.text = "Comenzar"
	start_button.custom_minimum_size = Vector2(0, 46)
	start_button.pressed.connect(_begin_game)
	vbox.add_child(start_button)

	start_load_button = Button.new()
	start_load_button.text = "Cargar partida"
	start_load_button.custom_minimum_size = Vector2(0, 46)
	start_load_button.pressed.connect(_load_game_from_menu)
	vbox.add_child(start_load_button)

	var hint := Label.new()
	hint.text = "ENTER/ESPACIO/E: nueva partida"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	hint.modulate = Color(0.68, 0.68, 0.74, 1)
	vbox.add_child(hint)

	start_status_label = Label.new()
	start_status_label.text = ""
	start_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	start_status_label.add_theme_font_size_override("font_size", 13)
	start_status_label.modulate = Color(0.74, 0.9, 0.78, 1)
	vbox.add_child(start_status_label)

func _setup_pause_menu() -> void:
	if not hud_layer:
		return
	pause_overlay = ColorRect.new()
	pause_overlay.name = "PauseOverlay"
	pause_overlay.color = Color(0.02, 0.02, 0.03, 0.82)
	pause_overlay.visible = false
	pause_overlay.z_index = 115
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_overlay.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	pause_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_layer.add_child(pause_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(center)

	pause_panel = PanelContainer.new()
	pause_panel.custom_minimum_size = Vector2(520, 320)
	pause_panel.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	center.add_child(pause_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	pause_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "PAUSA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.modulate = Color(0.94, 0.94, 0.98, 1)
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Elige una opcion"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.modulate = Color(0.74, 0.74, 0.8, 1)
	vbox.add_child(subtitle)

	pause_resume_button = Button.new()
	pause_resume_button.text = "Reanudar"
	pause_resume_button.custom_minimum_size = Vector2(0, 44)
	pause_resume_button.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	pause_resume_button.pressed.connect(_on_pause_resume_pressed)
	vbox.add_child(pause_resume_button)

	pause_save_button = Button.new()
	pause_save_button.text = "Guardar partida"
	pause_save_button.custom_minimum_size = Vector2(0, 44)
	pause_save_button.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	pause_save_button.pressed.connect(_on_pause_save_pressed)
	vbox.add_child(pause_save_button)

	pause_load_button = Button.new()
	pause_load_button.text = "Cargar partida"
	pause_load_button.custom_minimum_size = Vector2(0, 44)
	pause_load_button.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	pause_load_button.pressed.connect(_on_pause_load_pressed)
	vbox.add_child(pause_load_button)

	var menu_button := Button.new()
	menu_button.text = "Menu principal"
	menu_button.custom_minimum_size = Vector2(0, 44)
	menu_button.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	menu_button.pressed.connect(_on_pause_menu_pressed)
	vbox.add_child(menu_button)

	var quit_button := Button.new()
	quit_button.text = "Salir del juego"
	quit_button.custom_minimum_size = Vector2(0, 44)
	quit_button.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	quit_button.pressed.connect(_on_pause_quit_pressed)
	vbox.add_child(quit_button)

	var hint := Label.new()
	hint.text = "ESC: reanudar"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	hint.modulate = Color(0.68, 0.68, 0.74, 1)
	vbox.add_child(hint)

	pause_status_label = Label.new()
	pause_status_label.text = ""
	pause_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_status_label.add_theme_font_size_override("font_size", 13)
	pause_status_label.modulate = Color(0.74, 0.9, 0.78, 1)
	vbox.add_child(pause_status_label)

func _toggle_pause() -> void:
	_set_pause(not is_game_paused)

func _set_pause(paused: bool) -> void:
	if paused and game_state != GameState.PLAYING:
		return
	is_game_paused = paused
	get_tree().paused = paused
	if paused:
		_set_inventory_visible(false)
	if pause_overlay:
		pause_overlay.visible = paused
	if pause_panel:
		pause_panel.visible = paused
	if paused:
		if pause_status_label:
			pause_status_label.text = ""
		_refresh_save_ui()
		if prompt_panel:
			prompt_panel.visible = false
		if diary_panel:
			diary_panel.visible = false
		if diary_log_panel:
			diary_log_panel.visible = false
		diary_log_visible = false
		if pause_resume_button:
			pause_resume_button.grab_focus()

func _on_pause_resume_pressed() -> void:
	_set_pause(false)

func _on_pause_save_pressed() -> void:
	_save_autosave()
	_refresh_save_ui()
	if pause_status_label:
		pause_status_label.text = "Partida guardada."
	if pause_save_button:
		pause_save_button.grab_focus()

func _on_pause_load_pressed() -> void:
	if not _has_autosave():
		if pause_status_label:
			pause_status_label.text = "No hay partida guardada."
		return
	var was_paused := is_game_paused
	_set_pause(false)
	game_state = GameState.PLAYING
	if _try_load_autosave():
		_set_play_mode(true)
		_set_objective(objective_index)
		show_diary("Partida cargada. Continuas desde \"%s\"." % OBJECTIVES[objective_index]["title"])
	else:
		if was_paused:
			_set_pause(true)
		if pause_status_label:
			pause_status_label.text = "No se pudo cargar la partida."

func _on_pause_menu_pressed() -> void:
	_set_pause(false)
	_restart_to_menu()

func _on_pause_quit_pressed() -> void:
	_set_pause(false)
	get_tree().quit()

func _ensure_cinematic_camera() -> Camera2D:
	if cinematic_camera and is_instance_valid(cinematic_camera):
		return cinematic_camera
	cinematic_camera = Camera2D.new()
	cinematic_camera.name = "CinematicCamera"
	cinematic_camera.enabled = false
	add_child(cinematic_camera)
	return cinematic_camera

func _start_sad_ending() -> void:
	if ending_started or game_state != GameState.PLAYING:
		return
	ending_started = true
	game_state = GameState.ENDING
	_set_play_mode(false)
	if diary_timer:
		diary_timer.stop()
	await _play_ending_cinematic()
	await _show_ending_message()
	await _show_credits()

func _play_intro_cinematic() -> void:
	var cam := _ensure_cinematic_camera()
	cam.enabled = true
	cam.zoom = Vector2.ONE
	cam.global_position = Vector2(0, 0)
	cam.make_current()

	if ending_overlay:
		ending_overlay.visible = true
		ending_overlay.modulate.a = 1.0

	if cinematic_caption:
		cinematic_caption.visible = true

	var fade_tween := create_tween()
	if ending_overlay:
		fade_tween.tween_property(ending_overlay, "modulate:a", 0.0, intro_fade_duration)
	await fade_tween.finished
	if ending_overlay:
		ending_overlay.visible = false

	var shots: Array[Dictionary] = [
		{
			"pos": Vector2(0, 0),
			"zoom": Vector2(1.12, 1.12),
			"text": "Despiertas en tu despacho. El edificio esta en silencio y no recuerdas como llegaste aqui."
		},
		{
			"pos": Vector2(840, -520),
			"zoom": Vector2(1.08, 1.08),
			"text": "Las luces de emergencia siguen encendidas. Algo se interrumpio en mitad de la noche."
		},
		{
			"pos": Vector2(-920, 520),
			"zoom": Vector2(1.14, 1.14),
			"text": "Hay objetos fuera de lugar, notas incompletas y rastros que no deberian estar ahi."
		},
		{
			"pos": Vector2(0, -180),
			"zoom": Vector2(1.0, 1.0),
			"text": "Empieza por lo simple: explora, sigue las pistas y reconstruye que paso."
		}
	]

	for shot in shots:
		if cinematic_caption:
			cinematic_caption.text = shot["text"]
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(cam, "global_position", shot["pos"], cinematic_shot_duration)
		tween.tween_property(cam, "zoom", shot["zoom"], cinematic_shot_duration)
		await tween.finished
		await get_tree().create_timer(cinematic_shot_pause).timeout

	if cinematic_caption:
		cinematic_caption.visible = false

func _play_ending_cinematic() -> void:
	var cam := _ensure_cinematic_camera()
	cam.enabled = true
	cam.zoom = Vector2.ONE
	if player:
		cam.global_position = player.global_position
	cam.make_current()

	var shots: Array[Dictionary] = [
		{
			"pos": Vector2(-920, 520),
			"zoom": Vector2(1.2, 1.2),
			"text": "La primera cinta no era una guia: era una llave para abrir una memoria que no era mia."
		},
		{
			"pos": Vector2(800, -560),
			"zoom": Vector2(1.15, 1.15),
			"text": "En Leteo no desperto Adrian. Desperto el Perfil 17: cuerpo de Adrian, memoria fragmentada de Elena."
		},
		{
			"pos": Vector2(0, 120),
			"zoom": Vector2(1.08, 1.08),
			"text": "Valdes murio en mis manos y Elena quedo sin retorno. La confesion no absuelve: solo rompe el encubrimiento."
		},
		{
			"pos": Vector2(0, -740),
			"zoom": Vector2(1.0, 1.0),
			"text": "Subi para despedirme de Adrian. Las sirenas vienen por su nombre, y yo por fin vuelvo al mio."
		}
	]

	for shot in shots:
		if cinematic_caption:
			cinematic_caption.text = shot["text"]
			cinematic_caption.visible = true
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(cam, "global_position", shot["pos"], cinematic_shot_duration)
		tween.tween_property(cam, "zoom", shot["zoom"], cinematic_shot_duration)
		await tween.finished
		await get_tree().create_timer(cinematic_shot_pause).timeout

	if cinematic_caption:
		cinematic_caption.visible = false

func _show_ending_message() -> void:
	if ending_overlay:
		ending_overlay.modulate.a = 0.0
		ending_overlay.visible = true
	if ending_message:
		ending_message.text = ending_text
		ending_message.modulate.a = 0.0
		ending_message.visible = true
	var tween := create_tween()
	tween.set_parallel(true)
	if ending_overlay:
		tween.tween_property(ending_overlay, "modulate:a", 1.0, ending_fade_duration)
	if ending_message:
		tween.tween_property(ending_message, "modulate:a", 1.0, ending_fade_duration * 0.55).set_delay(ending_fade_duration * 0.45)
	await tween.finished
	await get_tree().create_timer(2.2).timeout

func _show_credits() -> void:
	var fade_tween := create_tween()
	fade_tween.set_parallel(true)
	if cinematic_caption:
		fade_tween.tween_property(cinematic_caption, "modulate:a", 0.0, max(0.1, credits_text_fade_duration))
	if ending_message:
		fade_tween.tween_property(ending_message, "modulate:a", 0.0, max(0.1, credits_text_fade_duration))
	await fade_tween.finished
	if cinematic_caption:
		cinematic_caption.visible = false
	if ending_message:
		ending_message.visible = false
	game_state = GameState.CREDITS
	if credits_panel:
		credits_panel.visible = true
	get_tree().create_timer(max(3.0, credits_auto_return_delay)).timeout.connect(_restart_to_menu, CONNECT_ONE_SHOT)
