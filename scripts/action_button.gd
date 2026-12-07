class_name ActionButton
extends Button

var combat_action : CombatAction

signal action_selected(combat_action)

func _ready():
    text = combat_action.display_name

    pressed.connect(_on_pressed)

func _on_pressed():
    print("button pressed")
    action_selected.emit(combat_action)
