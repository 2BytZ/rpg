class_name BattleManager
extends Node

signal battle_ended(outcome: OUTCOME)

@export var player_actor : BattleActor
@export var enemy_actor : BattleActor

@onready var player_ui : Control = %PlayerUI
@onready var battle_end_screen : Control = %BattleEndScreen
@onready var target_selector : Node = %TargetSelector

var current_actor : BattleActor
var chosen_action : CombatAction

enum OUTCOME { LOST, WON, FLED }

var battle_actors : Array[BattleActor]
var enemy_team : Array[BattleActor]
var player_team:  Array[BattleActor]

var valid_targets: Array [BattleActor]

var move_order: Array

var current_move: int = 0
var current_turn: int = 1

var is_players_turn: bool

func _ready() -> void:
	await get_parent().ready

	battle_end_screen.visible = false

	player_ui.action_chosen.connect(_on_chosen_combat_action)
	target_selector.target_chosen.connect(_on_target_chosen)

	create_turn_order()
	next_move()
	

func next_move():
	print("Current turn: ", current_turn)
	print("Current move: ", current_move) # DEBUG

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
	if current_actor.is_dead:
		current_move += 1
		next_move()
		return
	is_players_turn = current_actor.is_player
	current_actor.begin_turn()

	if current_actor.is_player:
		# enable and set player ui
		player_ui.show_player_ui(current_actor)
	else:
		# disable player ui
		player_ui.visible = false

		var action_to_cast = enemy_decide_combat_action()
		current_actor.cast_combat_action(action_to_cast, get_valid_targets(action_to_cast).pick_random())
		# cast combat action

		current_move += 1
		next_move()


func player_cast_combat_action(action: CombatAction, opponent: BattleActor):
	if player_actor != current_actor:
		return

	player_actor.cast_combat_action(action, opponent)
	# disable player ui

	# play an animation or something and await for it to finish

	current_move += 1
	next_move()

func enemy_decide_combat_action() -> CombatAction:
	chosen_action = current_actor.combat_actions.pick_random()
	return chosen_action

	
func create_turn_order() -> void:

	battle_actors.clear() # new battle_actors array
	
	# get all battle actors and append them based on speed stat

	for actor in get_parent().get_children():
		if actor is BattleActor:
			battle_actors.append(actor)

	player_team = battle_actors.filter(func(p): return p.team == BattleActor.TEAM.PLAYER_TEAM) # Exclude dead entities (add later)
	enemy_team = battle_actors.filter(func(e): return e.team == BattleActor.TEAM.ENEMY_TEAM) # Exclude dead entities (add later)

	
	print("party members: ", player_team) # DEBUG
	print("enemies: ", enemy_team) # DEBUG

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

func _on_chosen_combat_action(action: CombatAction):
	chosen_action = action
	print("Action chosen: ", chosen_action.display_name) # DEBUG
	valid_targets = get_valid_targets(chosen_action)

	target_selector.start(valid_targets)

func _on_target_chosen(target: BattleActor):
	player_cast_combat_action(chosen_action, target)

func get_valid_targets(action: CombatAction) -> Array [BattleActor]:
	var targets : Array [BattleActor]

	var actor_team = player_team if current_actor.is_player else enemy_team
	var opposing_team = enemy_team if current_actor.is_player else player_team
	
	if action.valid_targets.has(CombatAction.TARGETS.SELF):
		targets.append(current_actor)
	if action.valid_targets.has(CombatAction.TARGETS.ALLY):
		targets.append_array(actor_team.filter(func(a): return a.is_dead == false))
	if action.valid_targets.has(CombatAction.TARGETS.DEAD):
		targets.append_array(actor_team.filter(func(a): return a.is_dead))
	if action.valid_targets.has(CombatAction.TARGETS.OPPONENT):
		targets.append_array(opposing_team.filter(func(a): return a.is_dead == false))
	
	return targets