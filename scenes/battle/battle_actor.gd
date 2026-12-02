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
    pass

func heal(amount: int):
    pass

func cast_combat_action(action: CombatAction, opponent: BattleActor):
    pass
