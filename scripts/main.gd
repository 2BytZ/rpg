extends Node2D

const BATTLE_SCENE = preload("res://scenes/battle/battle_scene.tscn")

@onready var level_root = get_node("LevelRoot")

var battle_scene : Node2D
func _unhandled_input(event):
    if event.is_action_pressed("battle"):
        start_battle()



func start_battle():

    battle_scene = BATTLE_SCENE.instantiate()
    add_child(battle_scene)
    # pause overworld
    level_root.process_mode = Node.PROCESS_MODE_DISABLED
    level_root.visible = false
    

    var battle_manager = battle_scene.get_node("BattleManager")
    battle_manager.battle_ended.connect(_on_battle_ended)
    var battle_camera = battle_scene.get_node("Camera2D")
    battle_camera.make_current()


func _on_battle_ended(outcome: BattleManager.OUTCOME):
    battle_scene.queue_free()
    level_root.process_mode = Node.PROCESS_MODE_INHERIT
    level_root.visible = true