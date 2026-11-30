class_name BattleActor
extends Node2D

@onready var entity_sprite: Sprite2D = $Sprite2D

@export var battle_entity: BattleEntity

enum TEAM { PLAYER_TEAM, ENEMY_TEAM }

@export var team: TEAM

func _ready() -> void:
    entity_sprite.texture = battle_entity.texture