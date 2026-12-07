extends Node

###player position
var player_location: Dictionary = {
	"entrance": 0,
	"player_room": "HomeRoom",
	"player_position": Vector2(3,16)
}

var battle_return: bool
var biome: String

###player unlocks
var unlocked_abilities: Dictionary = {
	"dash": false,
	"wall_jump": false,
	"double_jump": false
}

var player_level: int = 20
var enemy_level: int

###monsters

var wild_level_max: int 
var wild_level_min: int 

var monster1: Monster 
var monster2: Monster
var monster3: Monster

var player_monsters: Dictionary = {
	"player_monster_1": null,
	"player_monster_2": null,
	"player_monster_3": null
}

var stay_at_home_monsters: Array
var unlocked_moves: Array
var moves_about_to_be_unlocked: Array

var monster4: Monster
var monster5: Monster
var monster6: Monster

var wild_escaping_monster: Monster
var monster_escaped: bool = false

var swap_eligible_adventure_monster: Monster = null
var swap_eligible_home_monster: Monster = null

var swap_eligible_adventure_move: Move = null
var swap_eligible_home_move: Move = null

func _ready():
	SaveManager.load_data()
	
	Events.request_challenge_npc.connect(_start_challenge)
	Events.request_swap_adventure_monster.connect(assing_swap_eligible_adventure_monster)
	Events.request_swap_home_monster.connect(assing_swap_eligible_home_monster)
	Events.request_swap_adventure_move.connect(assing_swap_eligible_adventure_move)
	Events.request_swap_home_move.connect(assing_swap_eligible_home_move)
	print_machine()

func set_player_monster():
	print("set player monsters")
	var species1 = preload("res://content/Species/Bjarki.tres")
	var species2 = preload("res://content/Species/Mulderine.tres")
	var species3 = preload("res://content/Species/Moonpie.tres")
	print(player_monsters)
	player_monsters["player_monster_1"] = MonsterController.create_monster(species3, player_level)
	player_monsters["player_monster_2"] = MonsterController.create_monster(species2, player_level)
	player_monsters["player_monster_3"] = MonsterController.create_monster(species1, player_level)
	monster1 = player_monsters["player_monster_1"]
	monster2 = player_monsters["player_monster_2"]
	monster3 = player_monsters["player_monster_3"]
	SaveManager.save_game()
	print(player_monsters)

func heal_player_monster():
	print("full party heal")
	player_monsters["player_monster_1"].current_hp = player_monsters["player_monster_1"].max_hp
	player_monsters["player_monster_2"].current_hp = player_monsters["player_monster_2"].max_hp
	player_monsters["player_monster_3"].current_hp = player_monsters["player_monster_3"].max_hp
	SaveManager.save_game()

func print_machine():
	print(player_location)
	print(player_monsters)
	print(unlocked_abilities)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("option_menu"):
		print("escape was used")
		Events.request_open_option_menu.emit()
		SaveManager.save_game()
		print("request_open_option_menu")
		Events.request_quit.emit()
	if Input.is_action_just_pressed("heal"):
		heal_player_monster()

func _start_challenge(wild: bool):
	monster_escaped = false
	if player_monsters["player_monster_1"] == null:
		set_player_monster()
	var species_umimmak = preload("res://content/species/Umimmak.tres")
	var species_uppik = preload("res://content/species/Uppik.tres")
	var species_natseq = preload("res://content/Species/Natseq.tres")
	print("challenge started")
	monster1 = player_monsters["player_monster_1"]
	monster2 = player_monsters["player_monster_2"]
	monster3 = player_monsters["player_monster_3"]
	if wild:
		print("MonsterController.random_encounter_table().name")
		print(MonsterController.random_encounter_table().name)
		get_wild_level()
		monster4 = MonsterController.create_monster(MonsterController.random_encounter_table(), enemy_level)
		monster5 = MonsterController.create_monster(MonsterController.random_encounter_table(), enemy_level)
		monster6 = MonsterController.create_monster(MonsterController.random_encounter_table(), enemy_level)
		GameRunner.wild_encounter_combat = true
		print(enemy_level)
	else:
		# TODO fix npcs so this can work properly
		enemy_level = 50
		monster4 = MonsterController.create_monster(species_umimmak, enemy_level, "non-evil Steven")
		monster5 = MonsterController.create_monster(species_natseq, enemy_level, "Fat bastard")
		monster6 = MonsterController.create_monster(species_uppik, enemy_level, "Sinful Steve")
		GameRunner.wild_encounter_combat = false

	get_tree().change_scene_to_file.call_deferred("res://Scenes/UI/BattleScene.tscn")
	return

func get_wild_level():
	enemy_level = randi_range(wild_level_min, wild_level_max)
	print(enemy_level)

func level_up():
	var level_up_amount: int = 5
	player_level += level_up_amount
	player_monsters["player_monster_1"].level += level_up_amount
	player_monsters["player_monster_2"].level += level_up_amount
	player_monsters["player_monster_3"].level += level_up_amount

func unlock_moves(moves: Array):
	for resource in moves:
		var move = Move.new()
		move.resource = resource
		if !unlocked_moves.has(move):
			unlocked_moves.append(move)

func set_monster_hp_minimum():
	if player_monsters["player_monster_1"].current_hp < (player_monsters["player_monster_1"].max_hp * 0.2):
		player_monsters["player_monster_2"].current_hp = player_monsters["player_monster_2"].max_hp * 0.2
	if player_monsters["player_monster_2"].current_hp < (player_monsters["player_monster_2"].max_hp * 0.2):
		player_monsters["player_monster_1"].current_hp = player_monsters["player_monster_1"].max_hp * 0.2
	if player_monsters["player_monster_3"].current_hp < (player_monsters["player_monster_3"].max_hp * 0.2):
		player_monsters["player_monster_3"].current_hp = player_monsters["player_monster_3"].max_hp * 0.2

func handle_end_battle():
	battle_return = true
	SaveManager.save_game()

	match biome:
		"":
			get_tree().change_scene_to_file.call_deferred("res://Scenes/MapAssests/Room/PrototypeLevel.tscn")
		"Cave":
			get_tree().change_scene_to_file.call_deferred("res://Scenes/MapAssests/Room/HomeRoom.tscn")
		"Peak":
			get_tree().change_scene_to_file.call_deferred("res://Scenes/MapAssests/Room/ThirdRoom.tscn")

func get_adventure_monster_save_data() -> Dictionary:
	var data = {}
	
	for key in player_monsters:
		var monster = player_monsters[key]
		if monster != null:
			data[key] = monster.to_save_data()
		else:
			data[key] = null
	return data

func get_home_monster_save_data() -> Array:
	var data: Array = []
	
	for monster in stay_at_home_monsters:
		if monster != null:
			data.append(monster.to_save_data())
		else:
			data.append(null)
	return data

func get_unlocked_move_save_data() -> Array:
	var data: Array = []
	
	for move in unlocked_moves:
		if move != null:
			data.append(move.resource.resource_path)
		else:
			data.append(null)
	return data

func load_monster_save_data(data: Dictionary):
	print("loaded monster from save data")
	for key in data:
		if data[key] != null:
			player_monsters[key] = Monster.from_save_data(data[key])

		else:
			player_monsters[key] = null

func load_home_monster_save_data(data: Array):
	stay_at_home_monsters.clear()
	
	for monster_data in data:
		if monster_data is Dictionary:
			var monster = Monster.from_save_data(monster_data)
			stay_at_home_monsters.append(monster)
		else:
			stay_at_home_monsters.append(null)

func load_unlocked_moves_save_data(data: Array):
	unlocked_moves.clear()
	print(data)

	for path in data:
		var move_resource = load(path) as MoveResource

		if move_resource != null:
			var move := Move.new()
			move.resource = move_resource
			unlocked_moves.append(move)
	print(unlocked_moves)
	print("stop")

func assing_swap_eligible_adventure_monster(swap_picked_monster: Monster):
	swap_eligible_adventure_monster = swap_picked_monster
	maybe_swap_monsters()

func assing_swap_eligible_home_monster(swap_picked_monster: Monster):
	swap_eligible_home_monster = swap_picked_monster
	maybe_swap_monsters()

func assing_swap_eligible_adventure_move(swap_picked_move: Move):
	swap_eligible_adventure_move = swap_picked_move
	maybe_swap_moves()

func assing_swap_eligible_home_move(swap_picked_move: Move):
	swap_eligible_home_move = swap_picked_move
	maybe_swap_moves()

func maybe_swap_monsters():
	if swap_eligible_adventure_monster != null and swap_eligible_home_monster != null:
		stay_at_home_monsters.erase(swap_eligible_home_monster)
		stay_at_home_monsters.append(swap_eligible_adventure_monster)

		if player_monsters["player_monster_1"] == swap_eligible_adventure_monster:
			player_monsters["player_monster_1"] = swap_eligible_home_monster
		if player_monsters["player_monster_2"] == swap_eligible_adventure_monster:
			player_monsters["player_monster_2"] = swap_eligible_home_monster
		if player_monsters["player_monster_3"] == swap_eligible_adventure_monster:
			player_monsters["player_monster_3"] = swap_eligible_home_monster

		Events.update_home_menu.emit()
		swap_eligible_adventure_monster = null
		swap_eligible_home_monster = null

func maybe_swap_moves():
	if swap_eligible_adventure_move != null and swap_eligible_home_move != null:
		if player_monsters["player_monster_1"] == swap_eligible_adventure_monster:
			player_monsters["player_monster_1"].moves.erase(swap_eligible_adventure_move)
			player_monsters["player_monster_1"].moves.append(swap_eligible_home_move)
		if player_monsters["player_monster_2"] == swap_eligible_adventure_monster:
			player_monsters["player_monster_2"].moves.erase(swap_eligible_adventure_move)
			player_monsters["player_monster_2"].moves.append(swap_eligible_home_move)
		if player_monsters["player_monster_3"] == swap_eligible_adventure_monster:
			player_monsters["player_monster_3"].moves.erase(swap_eligible_adventure_move)
			player_monsters["player_monster_3"].moves.append(swap_eligible_home_move)

		Events.update_home_menu.emit()
		swap_eligible_adventure_move = null
		swap_eligible_home_move = null
