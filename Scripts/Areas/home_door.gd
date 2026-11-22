extends Area2D

var player_in_door_zone = false 
@onready var canvas_layer: CanvasLayer = $CanvasLayer

@onready var options_parent: Control = $CanvasLayer/Panel/HBoxContainer/VBoxContainer/Control
@onready var v_box_container: VBoxContainer = $CanvasLayer/Panel/HBoxContainer/VBoxContainer


func _ready() -> void:
	canvas_layer.hide()

# Called when the node enters the scene tree for the first time.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("attack") and player_in_door_zone:
		print("home door activated")
		open_monster_home_menu()
		

func open_monster_home_menu():
	canvas_layer.show()
	var i: int = 0
	print("stay_at_home_monsters")
	print(GameManager.stay_at_home_monsters.size())
	print(GameManager.stay_at_home_monsters)
	for mon in GameManager.stay_at_home_monsters:
		var button = Button.new()
		v_box_container.add_child(button)
		button.text = str(GameManager.stay_at_home_monsters[i].nickname)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		i += 1


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_door_zone = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_door_zone = false
		canvas_layer.hide()
