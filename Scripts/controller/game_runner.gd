extends Node

#enum BATTLE_PICK_MODE {MOVE, TARGET}
#var current_mode: BATTLE_PICK_MODE
var target_selection_mode: bool = false
var wild_encounter_combat: bool = false

var battle_state: BattleState
var rng: RandomNumberGenerator

var chosen_move_index: int

var available_targets: Array
var available_move_indices: Array

func _ready():
	# Connect signal listeners
	Events.on_ui_ready.connect(setup_model)
	Events.request_quit.connect(handle_quit)
	Events.request_log.connect(handle_log)
#	Events.request_move_by_index.connect(handle_request_move_by_index)
	Events.move_button_pressed.connect(handle_move_button_pressed)
	Events.request_target_monster.connect(handle_target_monster)

func setup_model():
	rng = RandomNumberGenerator.new()
	battle_state = BattleState.new()
	Events.on_new_game_state_created.emit()

	var monster1: Monster = GameManager.monster1
	var monster2: Monster = GameManager.monster2
	var monster3: Monster = GameManager.monster3

	var monster4: Monster = GameManager.monster4
	var monster5: Monster = GameManager.monster5
	var monster6: Monster = GameManager.monster6

	battle_state.player = TrainerController.create_trainer([monster1, monster2, monster3], true)
	battle_state.opponent = TrainerController.create_trainer([monster4, monster5, monster6], false)

	Calculations.calculate_monster_turn_order(monster1, monster2, monster3, monster4, monster5, monster6)
	battle_state.all_battle_monsters = [monster1, monster2, monster3, monster4, monster5, monster6]
	battle_state.all_battle_monsters.sort_custom(func(a, b): return a.priority > b.priority)

	print(battle_state.round_size)
	start_turn()

func end_turn():
	await get_tree().create_timer(0.45).timeout
	start_turn()

func start_turn():
	available_move_indices.clear()
	available_targets.clear()
	
	target_selection_mode = false

	MonsterController.check_defeated_monster()

	battle_state.round_size = battle_state.all_battle_monsters.size()
	battle_state.turn_index += 1
	if battle_state.turn_index >= battle_state.round_size or battle_state.turn_index == battle_state.round_size:
		end_round()

	battle_state.active_monster = battle_state.all_battle_monsters[battle_state.turn_index]
	if !battle_state.active_monster.current_hp == 0:
		MonsterController.on_turn_begun(battle_state.active_monster)
	if battle_state.active_monster.current_hp == 0:
		end_turn()

	Events.update_all_monsters.emit()
	if check_game_end():
		return
	
	Events.start_active_monster_turn.emit(battle_state.active_monster)
	if battle_state.is_player_turn:
		print("it is players turn")
	else:
		handle_auto_move()
		print("it is opponents turn")
	print("new turn finished")

	pass

func end_round():
	battle_state.round += 1
	battle_state.turn_index = 0
	Events.round_changed.emit(battle_state.round)
	var i: int = 0
	if !battle_state.active_terrain == null:
		for effect in battle_state.active_terrain.resource.use_effects:
			for monster in battle_state.all_battle_monsters:
				if i == battle_state.all_battle_monsters.size():
					i = 0
				print(i)
				effect._do(battle_state.all_battle_monsters[i], battle_state.all_battle_monsters[i], Terrain, battle_state, false)
				i += 1

func handle_auto_move():
	available_move_indices.shuffle()
	if available_move_indices.is_empty():
		end_turn()
		return
	handle_move_button_pressed(available_move_indices[0])
	available_targets.shuffle()
	if available_targets.is_empty():
		end_turn()
		return
	handle_target_monster(available_targets[0])
	end_turn()

func handle_target_monster(target: Monster):
	MonsterController.do_monster_turn(battle_state.active_monster, target, chosen_move_index)

func handle_move_button_pressed(index: int):
	target_selection_mode = true
	var pressed_move: Move
	pressed_move = battle_state.active_monster.moves[index]
	chosen_move_index = index
	Events.chosen_move_target.emit(pressed_move)
#	Events.chosen_move_target.emit(battle_state.active_monster.moves[index].target)
	print(battle_state.active_monster.moves[index].target)

#func handle_request_move_by_index(index: int):
#	battle_state.active_monster.chosen_move =\
#	 MonsterController.do_monster_turn(battle_state.active_monster, index)
#	MonsterController.do_monster_turn(battle_state.active_monster, index)
	#note that game_state.player.current_monster was switched to battle_state.active_monster

func check_game_end():
	if wild_encounter_combat:
		var n: int = 0
		for i in battle_state.all_battle_monsters:
			if battle_state.all_opponent_monsters.has(i):
				n += 1
				GameManager.wild_escaping_monster = i
		if n == 1:
			GameManager.monster_escaped = true
			GameManager.set_monster_hp_minimum()
			Events.game_over.emit(true, true)
			return true
	var opponent_monsters_remaining = battle_state.all_opponent_monsters.any(
		func(monster): return battle_state.all_battle_monsters.has(monster)
	)
	var player_monsters_remaining: bool = battle_state.all_player_monsters.any(
		func(monster): return battle_state.all_battle_monsters.has(monster)
	)
	
	if !opponent_monsters_remaining:
		print("win game")
		if !wild_encounter_combat:
			GameManager.set_monster_hp_minimum()
			GameManager.level_up()
		Events.game_over.emit(true, false)
		return true
	
	if !player_monsters_remaining:
		print("lose game")
		Events.game_over.emit(false, false)
		return true
	print(battle_state.all_opponent_monsters)
	print(battle_state.all_battle_monsters)
	print(battle_state.all_battle_monsters.has(battle_state.all_opponent_monsters[0]))
	return false

func handle_log():
#	battle_state.all_opponent_monsters.append_array(battle_state.all_player_monsters)
	print(battle_state.all_battle_monsters)
#	print(battle_state.all_player_monsters)

func handle_quit():
	get_tree().quit()
