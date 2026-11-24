extends Area2D

@export var character: String
@export var greetings: String
@export var battler: bool
@export var moves: Array[MoveResource]

var player_in_chat_zone = false 

func _ready() -> void:
	GameManager.moves_about_to_be_unlocked = moves

func _process(_delta):
	if Input.is_action_just_pressed("attack") and player_in_chat_zone:
		print("player activates NPC")
		$Dialogue.start()
#	if Input.is_action_just_pressed("challenge") and player_in_chat_zone:
#		print("player challenges NPC")
#		$Dialogue.start()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_chat_zone = true
		print("player enters NPC area")

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_chat_zone = false
		print("player leaves NPC area")
