extends Area2D

@export var difficulty: int
@export var biome: String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#50% chance to not work
	pass # Replace with function body.

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Events.request_challenge_npc.emit(true)
