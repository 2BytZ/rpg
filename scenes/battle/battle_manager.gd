extends Node

@export var battle_actors: Array[BattleActor]	

var current_team: BattleActor.TEAM
var current_actor: BattleActor
var current_turn: int
var current_move: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for node in get_tree().current_scene.get_children():
		if node is BattleActor:
			battle_actors.append(node)

	for actor in battle_actors:
		print(actor.name)
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func init_battle() -> void:
	current_turn = 1
	current_team = BattleActor.TEAM.PLAYER_TEAM


func move() -> void:
	var maxMoves: int = 0
	for actor in battle_actors:
		if actor.team == current_team:
			maxMoves += 1
	
	current_actor = battle_actors[current_move]


	for enemy in battle_actors:
		if enemy.team == BattleActor.TEAM.ENEMY_TEAM:
			enemy.hp -= current_actor.battle_entity.baseAtk
