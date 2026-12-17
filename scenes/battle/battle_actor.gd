class_name BattleActor
extends Node2D

@onready var entity_sprite: Sprite2D = $Sprite2D
@onready var pointer_anchor: Marker2D = $PointerAnchor

@export var battle_entity: BattleEntity


enum TEAM { PLAYER_TEAM, ENEMY_TEAM }

@export var team: TEAM

var is_player: bool
var is_dead: bool = false

var entity_name: String
var hp: int
var maxHP: int
var baseAtk: int
var speed: int
var combat_actions: Array[CombatAction]

func _ready() -> void:
	is_player = team == TEAM.PLAYER_TEAM
	entity_name = battle_entity.display_name
	hp = battle_entity.hp
	maxHP = battle_entity.maxHP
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

func take_damage(amount: int):
	# decrease actor hp by amount
	hp -= amount
	print(entity_name, " took ", amount, " damage.")

	if hp <= 0:
		is_dead = true
		print(entity_name, " has died.")


func heal(amount: int):

	print("maxHP: ", maxHP) # DEBUG

	if hp == maxHP:
		print(entity_name, " is already full HP!")
	else:
		# Heal user by amount
		hp += amount
		print(entity_name, " healed ", amount, " HP!")
		print("current HP Value: ", hp) #Debug message

func cast_combat_action(action: CombatAction, opponent: BattleActor):
	if action.heal_amount > 0:
		print(entity_name, " used ", action.display_name)
		heal(action.heal_amount)
	
	if action.melee_damage > 0:
		print(entity_name, " uses ", action.display_name, " on ", opponent.entity_name)
		opponent.take_damage(action.melee_damage)
