class_name TargetSelector
extends Node

@onready var pointer : Sprite2D = $Sprite2D

var selected_target : BattleActor
signal target_chosen(target: BattleActor)

var is_selecting : bool
var i : int = 0
var target_list : Array [BattleActor]

var tween

func start(targets: Array[BattleActor]):
	target_list = targets
	i = 0
	is_selecting = true
	print("Hovered target: ", targets[i])
	pointer.visible = true
	update_pointer_position(targets[i])

func update_pointer_position(target: BattleActor):
	if tween != null:
		tween.kill()
	
	tween = create_tween()
	tween.tween_property(pointer, "global_position", target.pointer_anchor.global_position, 0.05)

func _unhandled_input(event):
	if is_selecting == true:
		if event.is_action_pressed("left"):
			i = wrapi(i - 1, 0, target_list.size())
			print("Hovered target: ", target_list[i])
			update_pointer_position(target_list[i])

		if event.is_action_pressed("right"):
			i = wrapi(i + 1, 0, target_list.size())
			print("Hovered target: ", target_list[i])
			update_pointer_position(target_list[i])

		if event.is_action_pressed("confirm"):
			is_selecting = false
			pointer.visible = false
			target_chosen.emit(target_list[i])
