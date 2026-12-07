extends Control

@onready var actions_container: GridContainer = $ActionsContainer

const ACTION_BUTTON = preload("res://scenes/battle/action_button.tscn")

signal action_chosen(action)

func show_player_ui(actor) -> void:
	for button in actions_container.get_children():
		button.queue_free()

	for action in actor.combat_actions:
		var action_button : ActionButton = ACTION_BUTTON.instantiate()
		print("buttons instantiated")
		action_button.action_selected.connect(_on_action_selected)

		action_button.combat_action = action
		actions_container.add_child(action_button)
	visible = true
	print("UI Enabled")

func _on_action_selected(action):
	action_chosen.emit(action)
