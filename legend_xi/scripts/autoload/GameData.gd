extends Node
## Central database of teams, players, formations, Legend XI cards, and tournament templates.

var teams: Array[Dictionary] = []
var legend_cards: Array[Dictionary] = []
var formations: Dictionary = {}

func _ready() -> void:
	_init_formations()
	_init_teams()
	_init_legend_cards()
	_apply_saved_customs()

func _init_formations() -> void:
	# Normalized field coords for home team attacking +X (x in [-1, 0], z in [-1, 1])
	formations = {
		"4-3-3": [
			{"pos": "GK",  "x": -0.92, "z": 0.0},
			{"pos": "LB",  "x": -0.68, "z": -0.68},
			{"pos": "CB",  "x": -0.74, "z": -0.24},
			{"pos": "CB",  "x": -0.74, "z": 0.24},
			{"pos": "RB",  "x": -0.68, "z": 0.68},
			{"pos": "CM",  "x": -0.42, "z": -0.42},
			{"pos": "CDM", "x": -0.50, "z": 0.0},
			{"pos": "CM",  "x": -0.42, "z": 0.42},
			{"pos": "LW",  "x": -0.18, "z": -0.64},
			{"pos": "ST",  "x": -0.12, "z": 0.0},
			{"pos": "RW",  "x": -0.18, "z": 0.64},
		],
		"4-4-2": [
			{"pos": "GK",  "x": -0.92, "z": 0.0},
			{"pos": "LB",  "x": -0.68, "z": -0.68},
			{"pos": "CB",  "x": -0.74, "z": -0.24},
			{"pos": "CB",  "x": -0.74, "z": 0.24},
			{"pos": "RB",  "x": -0.68, "z": 0.68},
			{"pos": "LM",  "x": -0.40, "z": -0.66},
			{"pos": "CM",  "x": -0.46, "z": -0.22},
			{"pos": "CM",  "x": -0.46, "z": 0.22},
			{"pos": "RM",  "x": -0.40, "z": 0.66},
			{"pos": "ST",  "x": -0.14, "z": -0.24},
			{"pos": "ST",  "x": -0.14, "z": 0.24},
		],
		"4-2-3-1": [
			{"pos": "GK",  "x": -0.92, "z": 0.0},
			{"pos": "LB",  "x": -0.68, "z": -0.68},
			{"pos": "CB",  "x": -0.74, "z": -0.24},
			{"pos": "CB",  "x": -0.74, "z": 0.24},
			{"pos": "RB",  "x": -0.68, "z": 0.68},
			{"pos": "CDM", "x": -0.52, "z": -0.24},
			{"pos": "CDM", "x": -0.52, "z": 0.24},
			{"pos": "LW",  "x": -0.26, "z": -0.62},
			{"pos": "CAM", "x": -0.26, "z": 0.0},
			{"pos": "RW",  "x": -0.26, "z": 0.62},
			{"pos": "ST",  "x": -0.10, "z": 0.0},
		],
		"3-5-2": [
			{"pos": "GK",  "x": -0.92, "z": 0.0},
			{"pos": "CB",  "x": -0.74, "z": -0.44},
			{"pos": "CB",  "x": -0.76, "z": 0.0},
			{"pos": "CB",  "x": -0.74, "z": 0.44},
			{"pos": "LM",  "x": -0.42, "z": -0.72},
			{"pos": "CDM", "x": -0.52, "z": -0.22},
			{"pos": "CAM", "x": -0.34, "z": 0.0},
			{"pos": "CDM", "x": -0.52, "z": 0.22},
			{"pos": "RM",  "x": -0.42, "z": 0.72},
			{"pos": "ST",  "x": -0.14, "z": -0.24},
			{"pos": "ST",  "x": -0.14, "z": 0.24},
		]
	}

func _make_player(id: String, pname: String, number: int, pos: String, pac: int, sho: int, pas: int, dri: int, def_s: int, phy: int, skin: Color, hair: Color) -> Dictionary:
	var ovr := int(round((pac + sho + pas + dri + def_s + phy) / 6.0))
	if pos == "GK":
		ovr = int(round((def_s * 2.0 + phy * 1.5 + pas + pac * 0.5) / 5.0))
	return {
		"id": id,
		"name": pname,
		"number": number,
		"pos": pos,
		"pac": pac,
		"sho": sho,
		"pas": pas,
		"dri": dri,
		"def": def_s,
		"phy": phy,
		"ovr": ovr,
		"skin": skin,
		"hair": hair
	}

func _build_squad(prefix: String, names: Array, rating_base: int) -> Array[Dictionary]:
	var positions := ["GK", "LB", "CB", "CB", "RB", "CM", "CDM", "CM", "LW", "ST", "RW"]
	var nums := [1, 3, 4, 5, 2, 8, 6, 10, 11, 9, 7]
	var skins := [
		Color(0.90, 0.74, 0.60), Color(0.76, 0.55, 0.40),
		Color(0.55, 0.36, 0.25), Color(0.84, 0.66, 0.50)
	]
	var hairs := [
		Color(0.10, 0.08, 0.07), Color(0.24, 0.16, 0.10),
		Color(0.06, 0.06, 0.06), Color(0.38, 0.26, 0.12)
	]
	var squad: Array[Dictionary] = []
	for i in range(11):
		var b := rating_base + (i % 5) - 2
		var p: Dictionary = _make_player(
			"%s_p%d" % [prefix, i + 1],
			names[i],
			nums[i],
			positions[i],
			clamp(b + (6 if i >= 8 else (2 if i in [1, 4] else -3)), 60, 97),
			clamp(b + (8 if i >= 8 else (-15 if i <= 4 else 1)), 50, 97),
			clamp(b + (6 if i in [5, 6, 7] else -1), 58, 96),
			clamp(b + (7 if i >= 7 else -4), 56, 97),
			clamp(b + (10 if i <= 4 else -18), 45, 96),
			clamp(b + (6 if i in [2, 3, 6, 9] else 0), 58, 95),
			skins[i % skins.size()],
			hairs[i % hairs.size()]
		)
		squad.append(p)
	return squad

func _init_teams() -> void:
	teams = [
		{
			"id": "cairo_crown",
			"name": "Cairo Crown FC",
			"name_ar": "نادي تاج القاهرة",
			"short": "CAI",
			"primary": Color(0.05, 0.32, 0.20),
			"secondary": Color(0.85, 0.70, 0.22),
			"shorts": Color(0.07, 0.08, 0.08),
			"formation": "4-3-3",
			"players": _build_squad("cai", [
				"H. El-Shenawy", "M. Hamdy", "A. Hegazi", "Y. Ibrahim", "O. Kamal",
				"M. Elneny", "T. Hamed", "E. Ashour", "M. Trezeguet", "T. Al-Mansour", "K. Ramadan"
			], 84)
		},
		{
			"id": "imperial_gold",
			"name": "Imperial Gold XI",
			"name_ar": "الإمبراطوري الذهبي",
			"short": "IMP",
			"primary": Color(0.10, 0.10, 0.12),
			"secondary": Color(0.90, 0.74, 0.20),
			"shorts": Color(0.90, 0.74, 0.20),
			"formation": "4-2-3-1",
			"players": _build_squad("imp", [
				"L. Novak", "A. Mendes", "R. Silva", "D. Koster", "F. Conti",
				"J. Vermeer", "S. Al-Harbi", "C. Alvarez", "R. Santos", "M. Valente", "N. Diallo"
			], 85)
		},
		{
			"id": "aurora_united",
			"name": "Aurora United",
			"name_ar": "أورورا يونايتد",
			"short": "AUR",
			"primary": Color(0.12, 0.24, 0.54),
			"secondary": Color(0.92, 0.94, 0.98),
			"shorts": Color(0.10, 0.16, 0.36),
			"formation": "4-4-2",
			"players": _build_squad("aur", [
				"E. Lindholm", "K. Brooks", "T. Becker", "P. Lind", "J. Hale",
				"S. Okafor", "M. Petrov", "B. Silva", "L. Vance", "H. Larsen", "E. Costa"
			], 81)
		},
		{
			"id": "crimson_titans",
			"name": "Crimson Titans",
			"name_ar": "عمالقة القرمزي",
			"short": "CRM",
			"primary": Color(0.62, 0.08, 0.12),
			"secondary": Color(0.96, 0.85, 0.50),
			"shorts": Color(0.12, 0.08, 0.08),
			"formation": "4-3-3",
			"players": _build_squad("crm", [
				"D. Rossi", "L. Ferri", "M. Greco", "G. Conti", "A. Moretti",
				"F. Esposito", "N. Marino", "L. Romano", "C. Bianchi", "V. Rizzo", "S. Lombardi"
			], 82)
		},
		{
			"id": "desert_hawks",
			"name": "Desert Hawks",
			"name_ar": "صقور الصحراء",
			"short": "DSH",
			"primary": Color(0.08, 0.45, 0.28),
			"secondary": Color(0.95, 0.95, 0.92),
			"shorts": Color(0.95, 0.95, 0.92),
			"formation": "4-3-3",
			"players": _build_squad("dsh", [
				"A. Al-Owais", "Y. Al-Shahrani", "H. Tambakti", "A. Al-Bulayhi", "S. Abdulhamid",
				"S. Al-Faraj", "M. Kanno", "S. Al-Dawsari", "F. Al-Buraikan", "A. Hamdallah", "M. Salem"
			], 80)
		},
		{
			"id": "emerald_stars",
			"name": "Emerald Stars",
			"name_ar": "نجوم الزمرد",
			"short": "EMR",
			"primary": Color(0.04, 0.36, 0.30),
			"secondary": Color(0.78, 0.94, 0.84),
			"shorts": Color(0.04, 0.18, 0.14),
			"formation": "3-5-2",
			"players": _build_squad("emr", [
				"K. Mensah", "E. Tapsoba", "C. Koulibaly", "I. Konate", "A. Hakimi",
				"S. Amrabat", "W. Ndidi", "P. Zielinski", "H. Ziyech", "V. Osimhen", "A. Lookman"
			], 82)
		},
		{
			"id": "silver_wolves",
			"name": "Silver Wolves",
			"name_ar": "الذئاب الفضية",
			"short": "SLV",
			"primary": Color(0.24, 0.27, 0.30),
			"secondary": Color(0.84, 0.68, 0.24),
			"shorts": Color(0.10, 0.11, 0.12),
			"formation": "4-2-3-1",
			"players": _build_squad("slv", [
				"M. Brandt", "T. Weber", "J. Richter", "L. Bauer", "F. Klein",
				"D. Hofmann", "N. Wolf", "P. Neumann", "K. Braun", "M. Kruger", "S. Richter"
			], 79)
		},
		{
			"id": "atlas_lions",
			"name": "Atlas Lions",
			"name_ar": "أسود الأطلس",
			"short": "ATL",
			"primary": Color(0.55, 0.08, 0.16),
			"secondary": Color(0.08, 0.42, 0.22),
			"shorts": Color(0.08, 0.42, 0.22),
			"formation": "4-3-3",
			"players": _build_squad("atl", [
				"Y. Bounou", "N. Mazraoui", "N. Aguerd", "R. Saiss", "A. Hakimi",
				"A. Ounahi", "S. Amrabat", "S. Amallah", "S. Boufal", "Y. En-Nesyri", "B. Diaz"
			], 83)
		}
	]

func _init_legend_cards() -> void:
	legend_cards = [
		{"id": "card_icon_tariq", "name": "Tariq Al-Mansour", "pos": "ST", "rarity": "Icon", "ovr": 95, "pac": 94, "sho": 97, "pas": 90, "dri": 95, "def": 52, "phy": 88, "nation": "EGY"},
		{"id": "card_icon_valente", "name": "Marco Valente", "pos": "CAM", "rarity": "Icon", "ovr": 94, "pac": 91, "sho": 92, "pas": 96, "dri": 97, "def": 58, "phy": 82, "nation": "ITA"},
		{"id": "card_leg_marcus", "name": "Marcus Silva", "pos": "RW", "rarity": "Legendary", "ovr": 91, "pac": 95, "sho": 89, "pas": 86, "dri": 93, "def": 49, "phy": 79, "nation": "BRA"},
		{"id": "card_leg_khalid", "name": "Khalid Ramadan", "pos": "LW", "rarity": "Legendary", "ovr": 90, "pac": 93, "sho": 88, "pas": 87, "dri": 92, "def": 50, "phy": 81, "nation": "EGY"},
		{"id": "card_leg_novak", "name": "Lukas Novak", "pos": "GK", "rarity": "Legendary", "ovr": 90, "pac": 76, "sho": 55, "pas": 84, "dri": 78, "def": 93, "phy": 91, "nation": "CZE"},
		{"id": "card_epic_karem", "name": "Karem El-Sayed", "pos": "CM", "rarity": "Epic", "ovr": 86, "pac": 82, "sho": 81, "pas": 89, "dri": 86, "def": 79, "phy": 83, "nation": "EGY"},
		{"id": "card_epic_mendes", "name": "Andre Mendes", "pos": "CB", "rarity": "Epic", "ovr": 85, "pac": 79, "sho": 58, "pas": 76, "dri": 72, "def": 88, "phy": 90, "nation": "POR"},
		{"id": "card_epic_diallo", "name": "Nadir Diallo", "pos": "ST", "rarity": "Epic", "ovr": 85, "pac": 90, "sho": 86, "pas": 77, "dri": 84, "def": 46, "phy": 85, "nation": "SEN"},
		{"id": "card_rare_diego", "name": "Diego Alvarez", "pos": "CAM", "rarity": "Rare", "ovr": 81, "pac": 80, "sho": 79, "pas": 84, "dri": 83, "def": 55, "phy": 74, "nation": "ARG"},
		{"id": "card_rare_larsen", "name": "Henrik Larsen", "pos": "CDM", "rarity": "Rare", "ovr": 80, "pac": 76, "sho": 72, "pas": 81, "dri": 75, "def": 82, "phy": 84, "nation": "DEN"},
		{"id": "card_com_youssef", "name": "Youssef Salem", "pos": "LB", "rarity": "Common", "ovr": 75, "pac": 79, "sho": 60, "pas": 73, "dri": 74, "def": 75, "phy": 74, "nation": "EGY"},
		{"id": "card_com_liam", "name": "Liam Brooks", "pos": "RM", "rarity": "Common", "ovr": 74, "pac": 81, "sho": 68, "pas": 72, "dri": 75, "def": 54, "phy": 70, "nation": "ENG"}
	]

func _apply_saved_customs() -> void:
	var saved_forms: Dictionary = SaveManager.data.get("team_formations", {})
	for t in teams:
		if saved_forms.has(t["id"]):
			t["formation"] = saved_forms[t["id"]]
	var upgrades: Dictionary = SaveManager.data.get("player_upgrades", {})
	for t in teams:
		for p in t["players"]:
			if upgrades.has(p["id"]):
				var bonus := int(upgrades[p["id"]])
				_apply_upgrade_to_dict(p, bonus)
	var customs: Array = SaveManager.data.get("custom_players", [])
	for cp in customs:
		var team := get_team(str(cp.get("team_id", "cairo_crown")))
		if not team.is_empty():
			var idx: int = clampi(int(cp.get("slot_index", 10)), 0, 10)
			team["players"][idx] = {
				"id": str(cp.get("id", "custom_%d" % idx)),
				"name": str(cp.get("name", "Custom Legend")),
				"number": int(cp.get("number", 99)),
				"pos": str(cp.get("pos", "ST")),
				"pac": int(cp.get("pac", 84)),
				"sho": int(cp.get("sho", 84)),
				"pas": int(cp.get("pas", 82)),
				"dri": int(cp.get("dri", 84)),
				"def": int(cp.get("def", 68)),
				"phy": int(cp.get("phy", 82)),
				"ovr": int(cp.get("ovr", 81)),
				"skin": Color(0.84, 0.66, 0.50),
				"hair": Color(0.08, 0.08, 0.08)
			}

func _apply_upgrade_to_dict(p: Dictionary, bonus: int) -> void:
	for k in ["pac", "sho", "pas", "dri", "def", "phy"]:
		p[k] = clamp(int(p[k]) + bonus, 40, 99)
	p["ovr"] = int(round((p["pac"] + p["sho"] + p["pas"] + p["dri"] + p["def"] + p["phy"]) / 6.0))

func upgrade_player(player_id: String, cost: int = 200) -> bool:
	if SaveManager.get_coins() < cost:
		return false
	for t in teams:
		for p in t["players"]:
			if p["id"] == player_id:
				if int(p["ovr"]) >= 99:
					return false
				SaveManager.add_coins(-cost)
				var upgrades: Dictionary = SaveManager.data.get("player_upgrades", {})
				upgrades[player_id] = int(upgrades.get(player_id, 0)) + 2
				SaveManager.data["player_upgrades"] = upgrades
				_apply_upgrade_to_dict(p, 2)
				SaveManager.save_game()
				return true
	return false

func add_custom_player(team_id: String, slot_index: int, pname: String, number: int, pos: String, rating: int) -> void:
	var team := get_team(team_id)
	if team.is_empty():
		return
	var r: int = clamp(rating, 65, 95)
	var cp := {
		"id": "custom_%s_%d" % [team_id, Time.get_unix_time_from_system()],
		"team_id": team_id,
		"slot_index": slot_index,
		"name": pname.strip_edges() if pname.strip_edges() != "" else "Legend",
		"number": clamp(number, 1, 99),
		"pos": pos,
		"pac": clamp(r + 3, 55, 99),
		"sho": clamp(r + 2, 55, 99),
		"pas": clamp(r, 55, 99),
		"dri": clamp(r + 2, 55, 99),
		"def": clamp(r - (10 if pos in ["ST", "LW", "RW"] else -4), 45, 99),
		"phy": clamp(r + 1, 55, 99),
		"ovr": r
	}
	var customs: Array = SaveManager.data.get("custom_players", [])
	customs.append(cp)
	SaveManager.data["custom_players"] = customs
	SaveManager.save_game()
	team["players"][clamp(slot_index, 0, 10)] = {
		"id": cp["id"], "name": cp["name"], "number": cp["number"], "pos": cp["pos"],
		"pac": cp["pac"], "sho": cp["sho"], "pas": cp["pas"], "dri": cp["dri"],
		"def": cp["def"], "phy": cp["phy"], "ovr": cp["ovr"],
		"skin": Color(0.84, 0.66, 0.50), "hair": Color(0.08, 0.08, 0.08)
	}

func set_team_formation(team_id: String, formation_name: String) -> void:
	if not formations.has(formation_name):
		return
	var team := get_team(team_id)
	if team.is_empty():
		return
	team["formation"] = formation_name
	var saved_forms: Dictionary = SaveManager.data.get("team_formations", {})
	saved_forms[team_id] = formation_name
	SaveManager.data["team_formations"] = saved_forms
	SaveManager.save_game()

func get_team(team_id: String) -> Dictionary:
	for t in teams:
		if t["id"] == team_id:
			return t
	return teams[0] if teams.size() > 0 else {}

func get_team_display_name(team: Dictionary) -> String:
	if LocalizationManager.is_rtl() and team.has("name_ar"):
		return str(team["name_ar"])
	return str(team.get("name", "Team"))

func get_team_overall(team: Dictionary) -> int:
	var players: Array = team.get("players", [])
	if players.is_empty():
		return 75
	var total := 0
	for p in players:
		total += int(p.get("ovr", 75))
	return int(round(float(total) / float(players.size())))

func get_formation_slots(formation_name: String) -> Array:
	if formations.has(formation_name):
		return formations[formation_name]
	return formations["4-3-3"]

func open_legend_pack(cost: int = 300) -> Dictionary:
	if SaveManager.get_coins() < cost:
		return {}
	SaveManager.add_coins(-cost)
	var roll := randf()
	var target_rarity := "Common"
	if roll > 0.94:
		target_rarity = "Icon"
	elif roll > 0.80:
		target_rarity = "Legendary"
	elif roll > 0.58:
		target_rarity = "Epic"
	elif roll > 0.30:
		target_rarity = "Rare"
	var pool: Array[Dictionary] = []
	for c in legend_cards:
		if c["rarity"] == target_rarity:
			pool.append(c)
	if pool.is_empty():
		pool = legend_cards
	var picked: Dictionary = pool[randi() % pool.size()]
	var owned: Array = SaveManager.data.get("owned_cards", [])
	if not owned.has(picked["id"]):
		owned.append(picked["id"])
		SaveManager.data["owned_cards"] = owned
		SaveManager.save_game()
	return picked
