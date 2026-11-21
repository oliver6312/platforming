extends Area2D

@export var difficulty: int
@export var biome: String

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

@onready var wild_sphere: Area2D = $WildSphere


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#50% chance to not work
	collision_shape_2d.disabled = true
	wild_sphere.hide()
	if GameManager.monster_escaped:
		wild_sphere.show()
	await get_tree().create_timer(2.2).timeout
	collision_shape_2d.disabled = false

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Events.request_challenge_npc.emit(true)
