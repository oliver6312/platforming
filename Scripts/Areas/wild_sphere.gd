extends Area2D

var escaping_monster: Monster
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	escaping_monster = GameManager.wild_escaping_monster
	self.hide()
	collision_shape_2d.disabled = true
	if GameManager.monster_escaped:
		collision_shape_2d.disabled = false
		self.show()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.stay_at_home_monsters.append(escaping_monster)
		queue_free()
