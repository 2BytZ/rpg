class_name BattleActor
extends Node2D

@onready var entity_sprite: Sprite2D = $Sprite2D

@export var battle_entity: BattleEntity

enum TEAM { PLAYER_TEAM, ENEMY_TEAM }

@export var team: TEAM

var is_player: bool

var hp: int
var baseAtk: int
var speed: int
var combat_actions: Array[CombatAction]

func _ready() -> void:
	is_player = team == TEAM.PLAYER_TEAM
	hp = battle_entity.hp
	baseAtk = battle_entity.baseAtk
	speed = battle_entity.speed
	combat_actions.append_array(battle_entity.combat_actions)
	
	entity_sprite.texture = battle_entity.texture


func begin_turn():
	if is_player:
		print("Player turn has begun")
	else:
		print("Enemy turn has begun")

func end_turn():
	pass

func _process(delta) -> void:
	pass

func take_damage(amount: int):
	# decrease actor hp by amount
	print(battle_entity.display_name, " took ", amount, " damage.")

func heal(amount: int):
	# Heal user by amount
	print(battle_entity.display_name, " healed ", amount, " HP!")

func cast_combat_action(action: CombatAction, opponent: BattleActor):
	if action.heal_amount > 0:
		heal(action.heal_amount)
		print(battle_entity.display_name, " used ", action.display_name)
	
	if action.melee_damage > 0:
		print(battle_entity.display_name, " uses ", action.display_name, " on ", opponent.battle_entity.display_name)
		opponent.take_damage(action.melee_damage)
