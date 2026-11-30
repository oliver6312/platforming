extends Node

var battle_state: BattleState
var rng: RandomNumberGenerator

func _ready():
	Events.on_new_game_state_created.connect(get_controller_components)

func get_controller_components():
	battle_state = GameRunner.battle_state
	rng = GameRunner.rng

func do_monster_turn(monster: Monster, target: Monster, index: int) -> Move:
	use_monster_move(monster, target, monster.moves[index])
#	if monster.current_hp > 0:
#		use_monster_move(monster, target, monster.moves[index])
	return

func on_turn_begun(monster: Monster):
	for condition in monster.conditions:
		for effect in condition.resource.on_begin_turn_effects:
			effect._do(monster, monster, condition, battle_state, false)
		condition.duration_remaining -= 1
		if condition.duration_remaining <= 0:
			end_condition(monster, condition)

func end_condition(monster: Monster, condition: Condition):
	monster.conditions.remove_at(monster.conditions.find(condition))
	Events.on_monster_updated.emit(monster)

func use_monster_move(monster: Monster, target: Monster, move: Move):
	var crit_chance: float = 0.05
	if move.resource.single_use:
			move.usages -= 1
	var crit = rng.randf() < crit_chance

	for effect in move.resource.use_effects:
		effect._do(monster, target, move, battle_state, crit)

func instantiate_condition_on_monster(monster: Monster, condition_resource: ConditionResource):
	if monster.conditions.filter(func(condition): return condition.resource == condition_resource):
		monster.conditions.filter(func(condition): 
				condition.duration_remaining += 2
				return
					)
		return

	print("this is new")
	print(condition_resource.name)
	var condition = Condition.new()
	condition.resource = condition_resource
	condition.duration_remaining = condition.resource.duration
	monster.conditions.append(condition)
	
	Events.on_monster_updated.emit(monster)

func remove_condition_on_monster(monster: Monster):
	if monster.conditions:
		monster.conditions.clear()
	Events.on_monster_updated.emit(monster)

func check_for_evasion(monster: Monster, condition_damage: bool) -> bool:
	if condition_damage:
		return false
	var i: int = 0
	for condition in monster.conditions:
		if condition.resource.evasion == true:
			print("has evasion")
			monster.conditions.remove_at(i)
			return true
		else:
			i += 1
			print("has no evasion")
	return false

func check_defeated_monster():
	var all_battle_monsters_before_defeat_check: Array = battle_state.all_battle_monsters.duplicate()
	
	for monster in all_battle_monsters_before_defeat_check:
		if monster.current_hp == 0:
			battle_state.all_battle_monsters.erase(monster)


func adjust_monster_hitpoints(monster: Monster, amount: int):
	print(monster.current_hp)
	
	monster.current_hp = clamp(monster.current_hp + amount, 0, monster.max_hp)
	print(monster.current_hp)

#	if monster.hp == 0:
#		faint_monster(monster)
		
#	Events.on_monster_updated.emit(monster)

func create_monster(species: SpeciesResource, level: int, nickname: String = "") -> Monster:
	var monster = Monster.new()
	monster.species = species
	monster.level = level
	monster.current_hp = monster.max_hp
	monster.nickname = nickname


	var moves: Array[Move] = []
	
	for move_resource in species.starter_moves:
		if move_resource == null:
			continue
		var move = Move.new()
		move.resource = move_resource
		moves.append(move)
	monster.moves = moves
	
#	monster.fallback_move = Move.new()
#	monster.fallback_move.resource = preload("res://content/moves/smack.tres")
#	monster.fallback_move.usages = 999
	return monster

func random_encounter_table() -> SpeciesResource:
	var rng1 = RandomNumberGenerator.new()
	var rolled_number: float = rng1.randf_range(0, 1)
	print("rolled_number")
	print(rolled_number)
	match GameManager.biome:
		"":
			return null_table(rolled_number)
		"Cave":
			return cave_table(rolled_number)
		"Peak":
			return peak_table(rolled_number)
	return

func null_table(rolled_number: float) -> SpeciesResource:
	if rolled_number < 0.2:
		var species = preload("res://content/Species/Regens Florae.tres")
		return species
	if rolled_number < 0.4:
		var species = preload("res://content/Species/Ohuu.tres")
		return species
	if rolled_number < 0.5:
		var species = preload("res://content/Species/Spork.tres")
		return species
	if rolled_number < 0.6:
		var species = preload("res://content/Species/Natseq.tres")
		return species
	if rolled_number < 0.7:
		var species = preload("res://content/Species/Snyx.tres")
		return species
	if rolled_number < 0.8:
		var species = preload("res://content/Species/Mulderine.tres")
		return species
	if rolled_number < 1.0:
		var species = preload("res://content/Species/Umimmak.tres")
		return species
	var species1: SpeciesResource = preload("res://content/Species/Uppik.tres")
	return species1

func cave_table(rolled_number: float) -> SpeciesResource:
	if rolled_number < 0.1:
		var species = preload("res://content/Species/Ritari.tres")
		return species
	if rolled_number < 0.2:
		var species = preload("res://content/Species/Ruspin.tres")
		return species
	if rolled_number < 0.3:
		var species = preload("res://content/Species/Muldvarp.tres")
		return species
	if rolled_number < 0.4:
		var species = preload("res://content/Species/Intaxilote.tres")
		return species
	if rolled_number < 0.5:
		var species = preload("res://content/Species/Stjerne.tres")
		return species
	if rolled_number < 0.6:
		var species = preload("res://content/Species/Urbra.tres")
		return species
	if rolled_number < 0.7:
		var species = preload("res://content/Species/Stirit.tres")
		return species
	if rolled_number < 0.8:
		var species = preload("res://content/Species/Snyx.tres")
		return species
	if rolled_number < 0.9:
		var species = preload("res://content/Species/Muldvarp.tres")
		return species
	if rolled_number < 1.0:
		var species = preload("res://content/Species/Muldvarp.tres")
		return species
	var species1: SpeciesResource = preload("res://content/Species/Uppik.tres")
	return species1

func peak_table(rolled_number: float) -> SpeciesResource:
	if rolled_number < 0.1:
		var species = preload("res://content/Species/Uppik.tres")
		return species
	if rolled_number < 0.2:
		var species = preload("res://content/Species/Pualavoq.tres")
		return species
	if rolled_number < 0.3:
		var species = preload("res://content/Species/Moonpie.tres")
		return species
	if rolled_number < 0.4:
		var species = preload("res://content/Species/Magbolt.tres")
		return species
	if rolled_number < 0.5:
		var species = preload("res://content/Species/Bjarki.tres")
		return species
	if rolled_number < 0.6:
		var species = preload("res://content/Species/Urbra.tres")
		return species
	if rolled_number < 0.7:
		var species = preload("res://content/Species/Stirit.tres")
		return species
	if rolled_number < 0.8:
		var species = preload("res://content/Species/Snyx.tres")
		return species
	if rolled_number < 0.9:
		var species = preload("res://content/Species/Umimmak.tres")
		return species
	if rolled_number < 1.0:
		var species = preload("res://content/Species/Regens Florae.tres")
		return species
	var species1: SpeciesResource = preload("res://content/Species/Uppik.tres")
	return species1
