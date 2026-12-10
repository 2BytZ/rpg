class_name BattleManager
extends Node

signal battle_ended(outcome: OUTCOME)

@export var player_actor : BattleActor
@export var enemy_actor : BattleActor

@onready var player_ui : Control = %PlayerUI
@onready var battle_end_screen : Control = %BattleEndScreen

var current_actor : BattleActor

enum OUTCOME { LOST, WON, FLED }

var battle_actors : Array[BattleActor]
var enemy_team : Array[BattleActor]
var player_team:  Array[BattleActor]

var move_order: Array

var current_move: int = 0
var current_turn: int = 1

var is_players_turn: bool

func _ready() -> void:
	await get_parent().ready

	battle_end_screen.visible = false

	player_ui.action_chosen.connect(player_cast_combat_action)

	create_turn_order()
	next_move()
	

func next_move():
	if player_team.all(func(a): return a.is_dead):
		end_battle(OUTCOME.LOST)
		return

	if enemy_team.all(func(a): return a.is_dead):
		end_battle(OUTCOME.WON)
		return

	if current_actor != null:
		current_actor.end_turn()

	# Check if there are more characters
	if current_move > move_order.size() - 1:
		current_turn += 1
		current_move = 0

		create_turn_order()

	current_actor = move_order[current_move]
	is_players_turn = current_actor.is_player
	current_actor.begin_turn()

	if current_actor.is_player:
		# enable and set player ui
		player_ui.show_player_ui(current_actor)
	else:
		# disable player ui
		player_ui.visible = false

		var action_to_cast = enemy_decide_combat_action()
		enemy_actor.cast_combat_action(action_to_cast, player_actor)
		# cast combat action

		current_move += 1
		next_move()


func player_cast_combat_action(action: CombatAction):
	if player_actor != current_actor:
		return

	player_actor.cast_combat_action(action, enemy_actor)
	# disable player ui

	# play an animation or something and await for it to finish

	current_move += 1
	next_move()

func enemy_decide_combat_action() -> CombatAction:
	var chosen_action = enemy_actor.combat_actions.pick_random()
	return chosen_action

	
func create_turn_order() -> void:

	battle_actors.clear() # new battle_actors array
	
	# get all battle actors and append them based on speed stat

	for actor in get_parent().get_children():
		if actor is BattleActor:
			battle_actors.append(actor)

	player_team = battle_actors.filter(func(p): return p.team == BattleActor.TEAM.PLAYER_TEAM)
	enemy_team = battle_actors.filter(func(e): return e.team == BattleActor.TEAM.ENEMY_TEAM)

	# debug message
	print("party members: ", player_team)
	print("enemies: ", enemy_team)

	move_order = battle_actors.duplicate()
	move_order.sort_custom(func(a, b): return a.speed > b.speed)

func end_battle(outcome: OUTCOME):

	# win / lose stuff

	if outcome == OUTCOME.FLED:
		print("Got away safely!")
	elif outcome == OUTCOME.WON:
		battle_end_screen.visible = true
		var end_battle_text : Label = battle_end_screen.get_node("EndBattleText")
		end_battle_text.text = "VICTORY"
	else:
		battle_end_screen.visible = true
		var end_battle_text : Label = battle_end_screen.get_node("EndBattleText")
		end_battle_text.text = "GAME OVER"

	await get_tree().create_timer(5).timeout

	battle_ended.emit(outcome)

func _unhandled_input(event):
	if event.is_action_pressed("ui_accept"):
		player_cast_combat_action(player_actor.combat_actions[0])
