extends Area2D

var escaping_monster: Monster

func _ready() -> void:
	escaping_monster = GameManager.wild_escaping_monster

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		print(escaping_monster)
