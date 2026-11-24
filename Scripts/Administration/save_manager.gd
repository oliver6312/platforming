extends Node

const SAVE_PATH = "user://undergrowthsavegame.json"

func save_game():
	print("game is saved")
	var save_data = {
		"unlocked_abilities": GameManager.unlocked_abilities,
		"player_location": GameManager.player_location,
		"player_level": GameManager.player_level,
		"unlocked_moves": GameManager.get_unlocked_move_save_data(),
		"player_monsters": GameManager.get_adventure_monster_save_data(),
		"home_monsters": GameManager.get_home_monster_save_data()
	}
	print(save_data)
	print("Unlocked moves being saved: ", GameManager.get_unlocked_move_save_data())
	var file = FileAccess.open(
		SAVE_PATH,
		FileAccess.WRITE
	)
	
	if file:
		file.store_string(JSON.stringify(save_data))

func load_data():
	print("game is loaded")
	if not FileAccess.file_exists(SAVE_PATH):
		print("no data saved")
		return
	print("loading data")
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)

	if file == null:
		return

	var save_data = JSON.parse_string(file.get_as_text())
	if typeof(save_data) != TYPE_DICTIONARY:
		return
	GameManager.unlocked_abilities = save_data.get(
		"unlocked_abilities",
		GameManager.unlocked_abilities
	)
	GameManager.player_location = save_data.get(
		"player_location",
		GameManager.player_location
	)
	GameManager.player_level = save_data.get(
		"player_level",
		GameManager.player_level
	)
	GameManager.load_unlocked_moves_save_data(
		save_data.get("unlocked_moves", [])
	)
	GameManager.load_monster_save_data(
		save_data.get("player_monsters", {})
	)
	GameManager.load_home_monster_save_data(
		save_data.get("home_monsters", [])
	)
	print("Unlocked moves in GameManager: ", GameManager.unlocked_moves)
	pass
