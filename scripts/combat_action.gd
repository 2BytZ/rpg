class_name CombatAction
extends Resource

@export var display_name: String
@export var description: String

@export var melee_damage: int = 0
@export var heal_amount: int = 0

@export var base_weight: int = 100

enum TARGETS { SELF, ALLY, DEAD, OPPONENT }
@export var valid_targets: Array [TARGETS]