extends Node
## Runtime localization manager supporting English (LTR) and Arabic (RTL).

signal language_changed(lang: String)

var translations: Dictionary = {}
var current_lang: String = "en"

func _ready() -> void:
	_load_translations()
	var saved_lang := str(SaveManager.get_setting("language", "en"))
	set_language(saved_lang, false)

func _load_translations() -> void:
	var path := "res://data/translations.json"
	if not FileAccess.file_exists(path):
		push_warning("LocalizationManager: translations.json missing.")
		return
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		translations = parsed

func set_language(lang: String, persist: bool = true) -> void:
	if lang != "en" and lang != "ar":
		lang = "en"
	current_lang = lang
	if persist:
		SaveManager.set_setting("language", lang)
	language_changed.emit(lang)

func is_rtl() -> bool:
	return current_lang == "ar"

func tr_key(key: String, fallback: String = "") -> String:
	if translations.has(current_lang) and translations[current_lang].has(key):
		return str(translations[current_lang][key])
	if translations.has("en") and translations["en"].has(key):
		return str(translations["en"][key])
	return fallback if fallback != "" else key
