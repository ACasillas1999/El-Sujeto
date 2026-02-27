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
	manager.advance_if_match(objective_index, advance_to, hint_text)
	if diary_text != "" and manager.has_method("show_diary"):
		manager.show_diary(diary_text)
	if one_shot:
		if manager.has_method("clear_current_trigger"):
			manager.clear_current_trigger(self)
		set_deferred("monitoring", false)
