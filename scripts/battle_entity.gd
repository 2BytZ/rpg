class_name BattleEntity
extends Resource


@export var hp: int
@export var baseAtk: int
@export var speed: int
@export var texture: Texture

func _init() -> void:
    hp = 10 # default HP
    baseAtk = 1 # default atk
    speed = 10 # default speed