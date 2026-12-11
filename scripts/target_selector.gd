class_name TargetSelector
extends Node

var selected_target : BattleActor
signal target_chosen(target: BattleActor)

var is_selecting : bool
var i : int = 0
var target_list : Array [BattleActor]

func start(targets: Array[BattleActor]):
    target_list = targets
    i = 0
    is_selecting = true
    print("Hovered target: ", targets[i])

func _unhandled_input(event):
    if is_selecting == true:
        if event.is_action_pressed("left"):
            i = wrapi(i - 1, 0, target_list.size())
            print("Hovered target: ", target_list[i])
        if event.is_action_pressed("right"):
            i += wrapi(i + 1, 0, target_list.size())
            print("Hovered target: ", target_list[i])
        if event.is_action_pressed("confirm"):
            is_selecting = false
            target_chosen.emit(target_list[i])