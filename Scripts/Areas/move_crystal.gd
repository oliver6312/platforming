extends Area2D

@export var unlocks: Array[Resource]
const DAMAGE_LABEL = preload("uid://3t3j40l1nvf2")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.unlock_moves(unlocks)
		float_unlocked_label()
		

func float_unlocked_label():
	var label_start_position: Vector2 = Vector2(-30, -30)

	for resource in unlocks:
		var new_move_label = DAMAGE_LABEL.instantiate() as Label
		new_move_label.add_theme_color_override("font_color", Color.DARK_SLATE_GRAY)
		new_move_label.text = resource.name
		new_move_label.global_position = global_position + label_start_position
		get_tree().current_scene.add_child(new_move_label)
		var timer = get_tree().create_timer(0.2)
		await timer.timeout
		print("Timer finished")
		print("goop")
	self.queue_free()
