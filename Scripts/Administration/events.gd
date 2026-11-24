extends Node

# Events sent from dialogue
signal request_challenge_npc

# Events sent from battle renderer
signal on_ui_ready
signal request_quit
signal request_log
signal request_move_by_index
signal move_button_pressed

# Module
signal update_all_monsters
signal request_target_monster

# Events sent from game runner
signal on_new_game_state_created
signal round_changed
signal start_active_monster_turn
signal chosen_move_target
signal game_over

# Events sent from trainer controller
signal on_monster_added_to_battle
signal on_monster_updated

# Events sent from monster controller
signal on_monster_damaged

# Events sent from 
signal on_terrain_updated

# Events from game manager
signal request_save_game
signal request_open_option_menu
signal update_home_menu

# Events sent from home
signal request_swap_home_monster
signal request_swap_adventure_monster
signal request_swap_home_move
signal request_swap_adventure_move
