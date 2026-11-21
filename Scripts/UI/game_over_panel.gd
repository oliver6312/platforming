extends Panel

@onready var label: Label = $Label

func _ready() -> void:
	Events.game_over.connect(handle_game_over)
	
func handle_game_over(win: bool, escape: bool):
	if win:
		label.text = "you win"
	else:
		label.text = "you lose"
	if escape:
		label.text = "The last monster ran off!"
		
	self.show()

func _on_button_pressed() -> void:
	SaveManager.save_game()
	GameManager.handle_end_battle()
