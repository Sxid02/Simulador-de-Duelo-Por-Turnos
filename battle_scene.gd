extends Node2D

enum BattleState {
	PLAYER_TURN,
	PLAYER_ACTION,
	ENEMY_TURN,
	BATTLE_END
}

var state = BattleState.PLAYER_TURN

# -----------------------------
# CLASES POSIBLES DEL JUGADOR
# -----------------------------
var player_classes = [
	{
		"name": "Jugador",
		"class": "guerrero",
		"sprite": "res://assets/players/warrior_back.png",
		"max_hp": 110,
		"hp": 110,
		"attacks": [
			{"name": "Espadazo", "min": 10, "max": 16},
			{"name": "Golpe Fuerte", "min": 14, "max": 20},
			{"name": "Corte Doble", "min": 12, "max": 18},
			{"name": "Embestida", "min": 16, "max": 22}
		]
	},
	{
		"name": "Jugador",
		"class": "mago",
		"sprite": "res://assets/players/mage_back.png",
		"max_hp": 90,
		"hp": 90,
		"attacks": [
			{"name": "Bola de Fuego", "min": 14, "max": 20},
			{"name": "Rayo Oscuro", "min": 18, "max": 26},
			{"name": "Hielo Místico", "min": 13, "max": 19},
			{"name": "Explosión Arcana", "min": 20, "max": 28}
		]
	},
	{
		"name": "Jugador",
		"class": "bestia",
		"sprite": "res://assets/players/beast_back.png",
		"max_hp": 100,
		"hp": 100,
		"attacks": [
			{"name": "Garrazo", "min": 11, "max": 17},
			{"name": "Mordida Salvaje", "min": 15, "max": 21},
			{"name": "Zarpazo", "min": 13, "max": 19},
			{"name": "Aullido Feral", "min": 17, "max": 24}
		]
	},
	{
		"name": "Jugador",
		"class": "asesino",
		"sprite": "res://assets/players/assassin_back.png",
		"max_hp": 85,
		"hp": 85,
		"attacks": [
			{"name": "Puñalada", "min": 15, "max": 21},
			{"name": "Corte Sombrío", "min": 17, "max": 24},
			{"name": "Ataque Rápido", "min": 12, "max": 18},
			{"name": "Golpe Crítico", "min": 20, "max": 30}
		]
	},
	{
		"name": "Jugador",
		"class": "paladin",
		"sprite": "res://assets/players/paladin_back.png",
		"max_hp": 125,
		"hp": 125,
		"attacks": [
			{"name": "Martillo Sagrado", "min": 12, "max": 18},
			{"name": "Luz Divina", "min": 14, "max": 20},
			{"name": "Escudo Justiciero", "min": 10, "max": 16},
			{"name": "Castigo Sagrado", "min": 18, "max": 26}
		]
	},
	{
		"name": "Jugador",
		"class": "nigromante",
		"sprite": "res://assets/players/necromancer_back.png",
		"max_hp": 95,
		"hp": 95,
		"attacks": [
			{"name": "Toque Maldito", "min": 13, "max": 19},
			{"name": "Calavera Oscura", "min": 16, "max": 23},
			{"name": "Niebla Mortal", "min": 15, "max": 22},
			{"name": "Llamado de Tumbas", "min": 19, "max": 27}
		]
	}
]

var player = {}

# -----------------------------
# LISTA DE ENEMIGOS
# -----------------------------
var enemies = [
	{
		"name": "Slime",
		"class": "bestia",
		"sprite": "res://assets/enemies/slime_front.png",
		"max_hp": 75,
		"hp": 75,
		"attack_min": 8,
		"attack_max": 14
	},
	{
		"name": "Dragon",
		"class": "bestia",
		"sprite": "res://assets/enemies/dragon_front.png",
		"max_hp": 120,
		"hp": 120,
		"attack_min": 14,
		"attack_max": 22
	},
	{
		"name": "Mago Oscuro",
		"class": "mago",
		"sprite": "res://assets/enemies/dark_mage_front.png",
		"max_hp": 90,
		"hp": 90,
		"attack_min": 12,
		"attack_max": 18
	},
	{
		"name": "Caballero Negro",
		"class": "guerrero",
		"sprite": "res://assets/enemies/dark_knight_front.png",
		"max_hp": 110,
		"hp": 110,
		"attack_min": 10,
		"attack_max": 17
	},
	{
		"name": "Asesino Nocturno",
		"class": "asesino",
		"sprite": "res://assets/enemies/night_assassin_front.png",
		"max_hp": 85,
		"hp": 85,
		"attack_min": 15,
		"attack_max": 24
	},
	{
		"name": "Paladin Caído",
		"class": "paladin",
		"sprite": "res://assets/enemies/fallen_paladin_front.png",
		"max_hp": 125,
		"hp": 125,
		"attack_min": 12,
		"attack_max": 21
	},
	{
		"name": "Nigromante Antiguo",
		"class": "nigromante",
		"sprite": "res://assets/enemies/ancient_necromancer_front.png",
		"max_hp": 95,
		"hp": 95,
		"attack_min": 14,
		"attack_max": 23
	}
]

var current_enemy = {}

# -----------------------------
# STATS DE COMBATE
# -----------------------------
var player_hp = 100
var player_max_hp = 100
var enemy_hp = 100
var enemy_max_hp = 100

# -----------------------------
# ITEMS Y EFECTOS
# -----------------------------
var shield_active = false
var fury_active = false
var item_used = false

var items = [
	{"name": "Poción", "type": "heal", "value": 25},
	{"name": "Bomba", "type": "damage", "value": 20},
	{"name": "Escudo", "type": "shield", "value": 0},
	{"name": "Furia", "type": "buff", "value": 1.5}
]

# -----------------------------
# REFERENCIAS A NODOS
# -----------------------------
@onready var lbl_player_name = $CanvasLayer/PlayerName
@onready var lbl_enemy_name = $CanvasLayer/EnemyName
@onready var bar_player_hp = $CanvasLayer/PlayerHP
@onready var bar_enemy_hp = $CanvasLayer/EnemyHP

@onready var dialog_box = $CanvasLayer/DialogBox
@onready var lbl_dialog = $CanvasLayer/DialogBox/DialogLabel
@onready var next_arrow = $CanvasLayer/DialogBox/NextArrow

@onready var btn_attack1 = $CanvasLayer/Menu/BtnAttack1
@onready var btn_attack2 = $CanvasLayer/Menu/BtnAttack2
@onready var btn_attack3 = $CanvasLayer/Menu/BtnAttack3
@onready var btn_attack4 = $CanvasLayer/Menu/BtnAttack4
@onready var btn_item = $CanvasLayer/Menu/BtnItem
@onready var btn_run = $CanvasLayer/Menu/BtnRun

@onready var timer = $Timer
@onready var player_sprite = $PlayerSprite
@onready var enemy_sprite = $EnemySprite

# -----------------------------
# INICIO
# -----------------------------
func _ready():
	randomize()

	select_random_player()
	make_bar_styles_unique()
	select_random_enemy()
	setup_battle_ui()

	btn_attack1.pressed.connect(func(): use_player_attack(0))
	btn_attack2.pressed.connect(func(): use_player_attack(1))
	btn_attack3.pressed.connect(func(): use_player_attack(2))
	btn_attack4.pressed.connect(func(): use_player_attack(3))
	btn_item.pressed.connect(_on_item_pressed)
	btn_run.pressed.connect(_on_run_pressed)

	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)

	next_arrow.text = "▼"
	next_arrow.visible = true

# -----------------------------
# BARRAS INDEPENDIENTES
# -----------------------------
func make_bar_styles_unique():
	var player_fill = bar_player_hp.get_theme_stylebox("fill")
	if player_fill != null:
		bar_player_hp.add_theme_stylebox_override("fill", player_fill.duplicate())

	var enemy_fill = bar_enemy_hp.get_theme_stylebox("fill")
	if enemy_fill != null:
		bar_enemy_hp.add_theme_stylebox_override("fill", enemy_fill.duplicate())

	var player_bg = bar_player_hp.get_theme_stylebox("background")
	if player_bg != null:
		bar_player_hp.add_theme_stylebox_override("background", player_bg.duplicate())

	var enemy_bg = bar_enemy_hp.get_theme_stylebox("background")
	if enemy_bg != null:
		bar_enemy_hp.add_theme_stylebox_override("background", enemy_bg.duplicate())

# -----------------------------
# SELECCIÓN ALEATORIA
# -----------------------------
func select_random_player():
	var random_index = randi_range(0, player_classes.size() - 1)
	player = player_classes[random_index].duplicate(true)

func select_random_enemy():
	var random_index = randi_range(0, enemies.size() - 1)
	current_enemy = enemies[random_index].duplicate(true)

# -----------------------------
# CONFIGURAR UI
# -----------------------------
func setup_battle_ui():
	player_hp = player["hp"]
	player_max_hp = player["max_hp"]

	enemy_hp = current_enemy["hp"]
	enemy_max_hp = current_enemy["max_hp"]

	shield_active = false
	fury_active = false
	item_used = false

	lbl_player_name.text = player["name"] + " (" + player["class"] + ")"
	lbl_enemy_name.text = current_enemy["name"] + " (" + current_enemy["class"] + ")"

	if player.has("sprite"):
		player_sprite.texture = load(player["sprite"])

	if current_enemy.has("sprite"):
		enemy_sprite.texture = load(current_enemy["sprite"])

	btn_attack1.text = player["attacks"][0]["name"]
	btn_attack2.text = player["attacks"][1]["name"]
	btn_attack3.text = player["attacks"][2]["name"]
	btn_attack4.text = player["attacks"][3]["name"]
	btn_item.text = "Item"
	btn_run.text = "Huir"

	bar_player_hp.max_value = player_max_hp
	bar_enemy_hp.max_value = enemy_max_hp

	update_hp_bars()
	set_dialog("Tu clase es " + player["class"] + ".\n¡Un " + current_enemy["name"] + " apareció!")

	set_menu_enabled(true)
	state = BattleState.PLAYER_TURN

# -----------------------------
# UI
# -----------------------------
func set_dialog(texto: String):
	lbl_dialog.text = texto
	next_arrow.visible = true

func set_menu_enabled(enabled: bool):
	btn_attack1.disabled = not enabled
	btn_attack2.disabled = not enabled
	btn_attack3.disabled = not enabled
	btn_attack4.disabled = not enabled
	btn_item.disabled = (not enabled) or item_used
	btn_run.disabled = not enabled

func update_hp_bars():
	bar_player_hp.value = player_hp
	bar_enemy_hp.value = enemy_hp

	update_hp_color(bar_player_hp, player_hp, player_max_hp)
	update_hp_color(bar_enemy_hp, enemy_hp, enemy_max_hp)

func update_hp_color(bar: ProgressBar, hp: int, max_hp: int):
	var percent = float(hp) / float(max_hp)
	var fill = bar.get_theme_stylebox("fill")

	if fill == null:
		return

	if percent > 0.5:
		fill.bg_color = Color.GREEN
	elif percent > 0.25:
		fill.bg_color = Color.YELLOW
	else:
		fill.bg_color = Color.RED

# -----------------------------
# SISTEMA DE CLASES
# -----------------------------
func get_class_multiplier(attacker_class: String, defender_class: String) -> float:
	if attacker_class == "guerrero" and defender_class == "bestia":
		return 1.25
	elif attacker_class == "bestia" and defender_class == "mago":
		return 1.25
	elif attacker_class == "mago" and defender_class == "guerrero":
		return 1.25
	elif attacker_class == "asesino" and defender_class == "nigromante":
		return 1.25
	elif attacker_class == "nigromante" and defender_class == "paladin":
		return 1.25
	elif attacker_class == "paladin" and defender_class == "asesino":
		return 1.25

	elif attacker_class == "bestia" and defender_class == "guerrero":
		return 0.85
	elif attacker_class == "mago" and defender_class == "bestia":
		return 0.85
	elif attacker_class == "guerrero" and defender_class == "mago":
		return 0.85
	elif attacker_class == "nigromante" and defender_class == "asesino":
		return 0.85
	elif attacker_class == "paladin" and defender_class == "nigromante":
		return 0.85
	elif attacker_class == "asesino" and defender_class == "paladin":
		return 0.85

	return 1.0

# -----------------------------
# ATAQUES DEL JUGADOR
# -----------------------------
func use_player_attack(index: int):
	if state != BattleState.PLAYER_TURN:
		return

	state = BattleState.PLAYER_ACTION
	set_menu_enabled(false)

	var attack = player["attacks"][index]
	var base_damage = randi_range(attack["min"], attack["max"])
	var multiplier = get_class_multiplier(player["class"], current_enemy["class"])
	var damage = int(round(base_damage * multiplier))

	var used_fury = fury_active
	if fury_active:
		damage = int(round(damage * 1.5))
		fury_active = false

	enemy_hp -= damage
	enemy_hp = max(enemy_hp, 0)

	update_hp_bars()
	shake_sprite(enemy_sprite)

	var text = player["name"] + " usó " + attack["name"] + " e hizo " + str(damage) + " de daño."

	if used_fury:
		text += "\n¡Furia potenció el ataque!"

	if multiplier > 1.0:
		text += "\n¡Fue muy efectivo!"
	elif multiplier < 1.0:
		text += "\nNo fue muy efectivo..."

	set_dialog(text)
	timer.start(1.2)

# -----------------------------
# ITEM ALEATORIO
# -----------------------------
func _on_item_pressed():
	if state != BattleState.PLAYER_TURN:
		return

	if item_used:
		set_dialog("Ya usaste un item en esta partida.")
		return

	state = BattleState.PLAYER_ACTION
	set_menu_enabled(false)
	item_used = true

	var random_index = randi_range(0, items.size() - 1)
	var item = items[random_index]

	var text = "Usaste " + item["name"] + ".\n"

	match item["type"]:
		"heal":
			player_hp += item["value"]
			player_hp = min(player_hp, player_max_hp)
			text += "Recuperaste " + str(item["value"]) + " HP."

		"damage":
			enemy_hp -= item["value"]
			enemy_hp = max(enemy_hp, 0)
			text += "El enemigo recibió " + str(item["value"]) + " de daño."
			shake_sprite(enemy_sprite)

		"shield":
			shield_active = true
			text += "Reducirás el próximo daño recibido."

		"buff":
			fury_active = true
			text += "Tu próximo ataque hará más daño."

	update_hp_bars()
	set_dialog(text)
	timer.start(1.2)

# -----------------------------
# HUIR
# -----------------------------
func _on_run_pressed():
	if state != BattleState.PLAYER_TURN:
		return

	state = BattleState.BATTLE_END
	set_menu_enabled(false)
	set_dialog("¡Has huido del combate!")

# -----------------------------
# TIMER
# -----------------------------
func _on_timer_timeout():
	if state == BattleState.PLAYER_ACTION:
		check_enemy_defeat()
	elif state == BattleState.ENEMY_TURN:
		enemy_attack()

# -----------------------------
# REVISAR SI EL ENEMIGO CAYÓ
# -----------------------------
func check_enemy_defeat():
	if enemy_hp <= 0:
		state = BattleState.BATTLE_END
		set_dialog("¡Ganaste! " + current_enemy["name"] + " fue derrotado.")
		return

	state = BattleState.ENEMY_TURN
	set_dialog(current_enemy["name"] + " va a atacar...")
	timer.start(1.0)

# -----------------------------
# ATAQUE ENEMIGO
# -----------------------------
func enemy_attack():
	var base_damage = randi_range(current_enemy["attack_min"], current_enemy["attack_max"])
	var multiplier = get_class_multiplier(current_enemy["class"], player["class"])
	var damage = int(round(base_damage * multiplier))

	var used_shield = shield_active
	if shield_active:
		damage = int(round(damage * 0.5))
		shield_active = false

	player_hp -= damage
	player_hp = max(player_hp, 0)

	update_hp_bars()
	shake_sprite(player_sprite)

	var text = current_enemy["name"] + " atacó e hizo " + str(damage) + " de daño."

	if used_shield:
		text += "\n¡El escudo redujo el daño!"

	if multiplier > 1.0:
		text += "\n¡Fue muy efectivo!"
	elif multiplier < 1.0:
		text += "\nNo fue muy efectivo..."

	set_dialog(text)

	if player_hp <= 0:
		state = BattleState.BATTLE_END
		set_menu_enabled(false)
		set_dialog("Perdiste. " + player["name"] + " fue derrotado.")
		return

	state = BattleState.PLAYER_TURN
	set_menu_enabled(true)

# -----------------------------
# ANIMACIÓN SIMPLE
# -----------------------------
func shake_sprite(target: Node2D):
	var original_pos = target.position
	var tween = create_tween()
	tween.tween_property(target, "position", original_pos + Vector2(10, 0), 0.05)
	tween.tween_property(target, "position", original_pos + Vector2(-10, 0), 0.05)
	tween.tween_property(target, "position", original_pos, 0.05)
