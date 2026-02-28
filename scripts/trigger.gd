extends Area2D

@export var objective_index := 0
@export var advance_to := -1
@export var one_shot := true
@export var hint_text := "Presiona E para inspeccionar"
@export var diary_text := ""
@export var grants_key_id := ""
@export var requires_key_id := ""
@export var unlock_door_id := ""
@export var locked_diary_text := "La puerta esta cerrada."
@export var inventory_item_id := ""
@export var inventory_item_name := ""
@export_multiline var inventory_item_description := ""
@export var hide_node_paths: Array[NodePath] = []

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if not (body is CharacterBody2D):
		return
	var manager := _get_manager()
	if manager and manager.has_method("set_current_trigger"):
		manager.set_current_trigger(self)

func _on_body_exited(body: Node) -> void:
	if not (body is CharacterBody2D):
		return
	var manager := _get_manager()
	if manager and manager.has_method("clear_current_trigger"):
		manager.clear_current_trigger(self)

func _get_manager() -> Node:
	return get_tree().get_first_node_in_group("objective_manager")

func can_interact(current_objective: int) -> bool:
	return current_objective == objective_index

func activate(manager: Node) -> void:
	if not manager or not manager.has_method("advance_if_match"):
		return
	if not manager.has_method("get_objective_index"):
		return
	if requires_key_id != "":
		if not manager.has_method("has_key") or not manager.has_key(requires_key_id):
			if locked_diary_text != "" and manager.has_method("show_diary"):
				manager.show_diary(locked_diary_text)
			return
	var current_index: int = manager.get_objective_index()
	if not can_interact(current_index):
		return
	if grants_key_id != "" and manager.has_method("grant_key"):
		manager.grant_key(grants_key_id)
	if unlock_door_id != "" and manager.has_method("unlock_door"):
		manager.unlock_door(unlock_door_id)
	if inventory_item_id != "" and manager.has_method("add_inventory_item"):
		manager.add_inventory_item(inventory_item_id, inventory_item_name, inventory_item_description)
	_hide_nodes()
	manager.advance_if_match(objective_index, advance_to, hint_text)
	var entry_text := _build_diary_with_next_hint(manager, current_index)
	if entry_text != "" and manager.has_method("show_diary"):
		manager.show_diary(entry_text)
	if one_shot:
		if manager.has_method("clear_current_trigger"):
			manager.clear_current_trigger(self)
		set_deferred("monitoring", false)

func _hide_nodes() -> void:
	for path in hide_node_paths:
		var target := get_node_or_null(path)
		if target == null:
			continue
		_hide_node_recursive(target)

func _hide_node_recursive(node: Node) -> void:
	if node is CanvasItem:
		(node as CanvasItem).visible = false
	if node is CollisionShape2D:
		(node as CollisionShape2D).set_deferred("disabled", true)
	if node is Area2D:
		(node as Area2D).set_deferred("monitoring", false)
	for child in node.get_children():
		_hide_node_recursive(child)

func _build_diary_with_next_hint(manager: Node, current_index: int) -> String:
	var text := diary_text
	if not manager or not manager.has_method("get_objective_link_text"):
		return text
	var next_hint := str(manager.get_objective_link_text(current_index))
	if next_hint == "":
		return text
	if text == "":
		return "Siguiente pista: " + next_hint
	return text + "\n\nSiguiente pista: " + next_hint
