extends Area2D

var player_in_door_zone = false 

# Called when the node enters the scene tree for the first time.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("attack") and player_in_door_zone:
		print("home door activated")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_door_zone = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_door_zone = false
