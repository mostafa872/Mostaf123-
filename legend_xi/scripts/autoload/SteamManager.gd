extends Node
## Optional offline-safe Steamworks integration wrapper (GodotSteam).
## If GodotSteam is not installed, all calls safely no-op so the game stays 100% offline and error-free.

var steam_available: bool = false
var steam_api = null
var steam_user_name: String = "Offline Legend"

func _ready() -> void:
	if Engine.has_singleton("Steam"):
		steam_api = Engine.get_singleton("Steam")
		var init_response = steam_api.steamInitEx(false, 480)
		if typeof(init_response) == TYPE_DICTIONARY and int(init_response.get("status", 1)) == 0:
			steam_available = true
			steam_user_name = str(steam_api.getPersonaName())
			print("SteamManager: Connected as ", steam_user_name)
		else:
			print("SteamManager: Steam not running, continuing offline.")
	else:
		print("SteamManager: GodotSteam addon not installed, running in offline mode.")

func _process(_delta: float) -> void:
	if steam_available and steam_api != null:
		steam_api.run_callbacks()

func unlock_achievement(api_name: String) -> void:
	if not steam_available or steam_api == null:
		return
	steam_api.setAchievement(api_name)
	steam_api.storeStats()

func set_rich_presence(status_text: String) -> void:
	if not steam_available or steam_api == null:
		return
	steam_api.setRichPresence("status", status_text)
