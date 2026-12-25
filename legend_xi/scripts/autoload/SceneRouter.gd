extends Node
## Centralized scene router and match configuration carrier.

var next_match_config: Dictionary = {
	"home_team_id": "cairo_crown",
	"away_team_id": "imperial_gold",
	"difficulty": 1,     # 0=Amateur, 1=Pro, 2=Legend
	"duration_sec": 180, # 3 min default (2 halves of 90s)
	"camera_mode": 0,    # 0=Broadcast, 1=Tele, 2=Behind, 3=Tactical
	"time_of_day": 0,    # 0=Night, 1=Sunset, 2=Day
	"tournament_match": false,
	"tournament_fixture_index": -1
}

func go_to(scene_path: String) -> void:
	get_tree().paused = false
	var err := get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("SceneRouter: Failed to load scene %s (code %d)" % [scene_path, err])

func go_main_menu() -> void:
	AudioManager.stop_crowd()
	go_to("res://scenes/MainMenu.tscn")

func go_quick_match() -> void:
	go_to("res://scenes/QuickMatchSetup.tscn")

func go_tournament() -> void:
	go_to("res://scenes/Tournament.tscn")

func go_team_management() -> void:
	go_to("res://scenes/TeamManagement.tscn")

func go_legend_cards() -> void:
	go_to("res://scenes/LegendCards.tscn")

func go_settings() -> void:
	go_to("res://scenes/Settings.tscn")

func start_match(config: Dictionary) -> void:
	for k in config.keys():
		next_match_config[k] = config[k]
	go_to("res://scenes/Match.tscn")
