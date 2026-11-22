extends Area2D

@onready var player_character: CharacterBody2D = $"../PlayerCharacter"
@export var biome: String

func _ready() -> void:
	GameManager.biome = biome
	var entrance = GameManager.player_location["entrance"]
	print("get entrance")
	var start_position: Vector2
	if GameManager.battle_return:
		player_character.position = GameManager.player_location["player_position"]
		GameManager.battle_return = false
		return
	match entrance:
		1:
			var entrance_1: CollisionShape2D = %Entrance1
			start_position = entrance_1.position
			print(start_position)
		2:
			var entrance_2: CollisionShape2D = %Entrance2
			start_position = entrance_2.position
			print(start_position)
	player_character.position = start_position
#	return (start_position)
