extends Area2D

var player_in_door_zone = false 
var shows_mons: bool = true
@onready var canvas_layer: CanvasLayer = $CanvasLayer

@onready var v_box_container_left: VBoxContainer = $CanvasLayer/Panel/HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer
@onready var v_box_container_middle: VBoxContainer = $CanvasLayer/Panel/HBoxContainer/MiddlePanel/VBoxContainer
@onready var v_box_container_right: VBoxContainer = $CanvasLayer/Panel/HBoxContainer/RightPanel/VBoxContainer
@onready var move_switch: Button = $CanvasLayer/Panel/HBoxContainer/LeftPanel/MoveSwitch
@onready var label_move_info: RichTextLabel = $CanvasLayer/Panel/HBoxContainer/RightPanel/LabelMoveInfo
@export var move_info: RichTextLabel

func _ready() -> void:
	Events.update_home_menu.connect(instantiate_home_monster_buttons)
	Events.update_home_menu.connect(instantiate_adventure_monster_buttons)
	Events.request_swap_adventure_monster.connect(instantiate_adventure_monster_moves_buttons)
	canvas_layer.hide()
	instantiate_home_monster_buttons()
	instantiate_adventure_monster_buttons()

# Called when the node enters the scene tree for the first time.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("attack") and player_in_door_zone:
		print("home door activated")
		open_monster_home_menu()
		GameManager.heal_player_monster()

func open_monster_home_menu():
	SaveManager.save_game()
	if GameManager.player_monsters["player_monster_1"] == null:
		GameManager.set_player_monster()
	canvas_layer.show()

func instantiate_home_monster_buttons():
	for node in v_box_container_left.get_children():
		v_box_container_left.remove_child(node)
		node.queue_free()
	var n: int = 0
	for mon in GameManager.stay_at_home_monsters:
		var button = Button.new()
		v_box_container_left.add_child(button)
		button.text = str(GameManager.stay_at_home_monsters[n].name)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.icon = mon.image
		button.pressed.connect(func(): Events.request_swap_home_monster.emit(GameManager.stay_at_home_monsters[n]))
		n += 1

func instantiate_adventure_monster_buttons():
	for node in v_box_container_middle.get_children():
		v_box_container_middle.remove_child(node)
		node.queue_free()
	for mon in GameManager.player_monsters:
		if GameManager.player_monsters[mon] != null:
			var button = Button.new()
			v_box_container_middle.add_child(button)
			button.text = str(GameManager.player_monsters[mon].name)
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.icon = GameManager.player_monsters[mon].image
			button.pressed.connect(func(): Events.request_swap_adventure_monster.emit(GameManager.player_monsters[mon]))

func instantiate_unlocked_moves_buttons():
	for node in v_box_container_left.get_children():
		v_box_container_left.remove_child(node)
		node.queue_free()
	var n: int = 0
	for move in GameManager.unlocked_moves:
		var button = Button.new()
		v_box_container_left.add_child(button)
		button.text = str(GameManager.unlocked_moves[n].name)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		print(GameManager.unlocked_moves[n])
		print(GameManager.unlocked_moves[n].name)
		button.pressed.connect(func(): Events.request_swap_home_move.emit(GameManager.unlocked_moves[n]))
		if GameManager.swap_eligible_adventure_monster:
			if !GameManager.swap_eligible_adventure_monster.species.move_pool.has(GameManager.unlocked_moves[n].resource):
				button.disabled = true
		n += 1

func instantiate_adventure_monster_moves_buttons(monster: Monster):
	for node in v_box_container_right.get_children():
		v_box_container_right.remove_child(node)
		node.queue_free()
	var n: int = 0
	for move in monster.moves:
		var button = Button.new()
		v_box_container_right.add_child(button)
		button.text = str(monster.moves[n].name)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		print(monster.moves[n])
		print(monster.moves[n].name)
		button.pressed.connect(func(): Events.request_swap_adventure_move.emit(monster.moves[n]))
		button.pressed.connect(func(): handle_chosen_move_ui(monster.moves[n]))
		n += 1

func handle_chosen_move_ui(chose_move: Move):
	move_info.text = chose_move.dump_state()
	print(chose_move)
	print(chose_move.dump_state())

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_door_zone = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_door_zone = false
		for node in v_box_container_right.get_children():
			v_box_container_right.remove_child(node)
			node.queue_free()
		GameManager.swap_eligible_adventure_monster = null
		GameManager.swap_eligible_adventure_move = null
		GameManager.swap_eligible_home_monster = null
		GameManager.swap_eligible_home_move = null
		move_info.clear()
		canvas_layer.hide()

func _on_move_switch_pressed() -> void:
	if shows_mons:
		instantiate_unlocked_moves_buttons()
		shows_mons = false
	else:
		instantiate_home_monster_buttons()
		shows_mons = true
