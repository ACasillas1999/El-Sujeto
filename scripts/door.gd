extends StaticBody2D

@export var door_id := ""
@export var locked := true

@onready var collider: CollisionShape2D = $CollisionShape2D
@onready var visual: Polygon2D = $DoorVisual

func _ready() -> void:
	_apply_state()

func unlock() -> void:
	locked = false
	_apply_state()

func lock() -> void:
	locked = true
	_apply_state()

func _apply_state() -> void:
	if collider:
		collider.disabled = not locked
	if visual:
		if locked:
			visual.color = Color(0.35, 0.12, 0.12, 1)
		else:
			visual.color = Color(0.15, 0.35, 0.2, 1)