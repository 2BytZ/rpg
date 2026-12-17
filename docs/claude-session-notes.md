# Claude session notes

Summary of the conversation with Claude about the battle system, written 2026-12-17.
If you're a new Claude session: read this whole file first, then [RPG game design doc.md](RPG%20game%20design%20doc.md).

---

## 1. How to work with me

- **Teach, don't build.** I'm learning game development and want to write the game myself. Don't write or edit game code unless I ask for it explicitly. Explain concepts, give small examples (preferably with different content than my code, so I make the adjustments myself), point out bugs and explain *why* they're bugs, and give second opinions on design ideas.
- **I'm a beginner** in Godot / GDScript and learn mostly from tutorials. I tend to get stuck thinking about the future instead of what's in front of me. Help me keep focus: "build for what you need now", and use the parking lot for the rest.
- **The design doc isn't the full picture.** I've had many of these ideas for 4+ years, and much of what's decided isn't written down. If something is missing from the doc, *ask* instead of assuming it's undecided.
- **Check the code before saying something is or isn't implemented.**
- Engine: **Godot 4**, GDScript. Project root: `rpg/`. Design doc: `docs/RPG game design doc.md` (+ a PDF version with the images).

---

## 2. Current architecture

### Scene tree during a battle
```
Main (main.gd)                 ← boss: starts/stops battles
├── LevelRoot                  ← overworld; hidden + process_mode DISABLED during battle
└── BattleScene (Node2D)       ← instantiated on battle start, queue_free() on end
    ├── Camera2D
    ├── player / enemy         ← BattleActor instances (battle_actor.tscn)
    ├── BattleManager          ← battle_manager.gd (class_name BattleManager)
    ├── TargetSelector         ← target_selector.tscn / target_selector.gd
    └── UI (CanvasLayer)       ← UI is drawn in screen space, not world space
        ├── PlayerUI (%PlayerUI, player_ui.gd)
        │   └── ActionsContainer (GridContainer, anchored bottom-center)
        └── BattleEndScreen (%BattleEndScreen) → ColorRect → EndBattleText (Label)
```

### Scripts
| file | role |
|---|---|
| `scripts/battle_entity.gd` | `BattleEntity` Resource: the character's data (name, hp, maxHP, baseAtk, speed, texture, combat_actions) |
| `scripts/combat_action.gd` | `CombatAction` Resource: name, description, melee_damage, heal_amount, base_weight, `enum TARGETS { SELF, ALLY, DEAD, OPPONENT }`, `valid_targets: Array[TARGETS]` |
| `scenes/battle/battle_actor.gd` | `BattleActor` node: copies stats from the entity, `team` (enum TEAM), `is_player`, `is_dead`, take_damage / heal / cast_combat_action |
| `scenes/battle/battle_manager.gd` | turn order (by speed), next_move loop, win/lose check, end_battle + `battle_ended(outcome)` signal, `enum OUTCOME { LOST, WON, FLED }` |
| `scripts/player_ui.gd` | builds one ActionButton per action (`show_player_ui(actor)`), emits `action_chosen(action)` |
| `scripts/action_button.gd` | `ActionButton`: holds its combat_action, emits `action_selected(action)` on pressed |
| `scripts/target_selector.gd` | `TargetSelector`: `start(targets)`, left/right cycles index with `wrapi()`, confirm emits `target_chosen(target)` |
| `scripts/main.gd` | starts the battle on the "battle" key, pauses/hides the level, listens to `battle_ended` |

### Signal flow ("call down, signal up")
```
ActionButton.pressed → action_selected(action)
  → PlayerUI → action_chosen(action)
    → BattleManager._on_chosen_combat_action: saves chosen_action, builds target list
      → (TO DO) TargetSelector.start(targets) … target_chosen(target)
        → (TO DO) BattleManager: player_cast_combat_action(chosen_action, target)

BattleManager.battle_ended(outcome) → Main._on_battle_ended: frees the battle, shows the level again
```

---

## 3. Decisions made

**Graphics / resolution** (also in the design doc)
- Base resolution **640×360** (scales evenly to 720p, 1080p, 1440p, 4K). Planned settings: stretch mode `viewport`, scale mode `integer`. Texture filter is already Nearest.
- Overworld characters **~40 px** tall (range 32–40), battle characters **~72 px**, ratio **~1.8** between them, used for all characters so heights stay consistent.
- Tiles: one **16 px grid**; larger objects are multi-cell (e.g. 2×2) or their own sprites.
- Don't scale sprites up. Redraw at the right size (avoid "mixels").
- Possibly: render UI/text at a higher resolution than the world (like Deltarune). In the parking lot.
- Battle layout: party on the left (4 slots), enemies on the right (8 slots), action menu bottom center. Mockup tested and liked.

**Code / structure**
- Battles are added *on top of* the overworld (not `change_scene_to_file`), so the overworld keeps its state.
- UI always goes under a **CanvasLayer**. Layout with anchors, not Scale.
- Battle outcome: `OUTCOME` enum (LOST / WON / FLED), sent with `battle_ended`.
- Target types are **relative to the caster**: ALLY = the caster's team, OPPONENT = the other team. That way enemy AI can use the same code later.
- `TargetSelector` is its own node that works like a state (inactive ↔ choosing).
- Targeting: **left/right** cycles; later sorted by **slot number** (from the formation sketch) and labeled A–H (e.g. "Slime (A)").
- Planned: `BattleEntity` gets subclasses via inheritance: `EnemyEntity` (limbs, AI weights…) and `PartyEntity` (EXP, equipment…).
- Planned: limbs as their own **`Limb` Resource**. *All* enemies have limbs (the slime: Head + Torso).

---

## 4. Where we are: implementing target selection

Step plan (each step should be testable before moving on):

- [x] **1.** Target type on CombatAction (`TARGETS` enum + `valid_targets` array)
- [~] **2.** Separate "choose action" from "cast": `action_chosen` now goes to `_on_chosen_combat_action` (saves the action), and `player_cast_combat_action(action, opponent)` takes a target. *Still to do:* the actual call to cast after the target is chosen.
- [~] **3.** `get_valid_targets(action)`: written with `actor_team` / `opposing_team` (relative to the caster). See the known issues below.
- [~] **4.** TargetSelector: node is in the scene, start + left/right + confirm are written. See the known issues below.
- [ ] **5.** Connect it: manager calls `target_selector.start(targets)`, listens to `target_chosen`, and then casts `chosen_action` on the target.
- [ ] **6.** Visual pointer/highlight on the current target.

**Later:** cancel/back to menu (a `cancelled` signal), slot numbers + A–H labels, skipping the selector for SELF moves, enemy AI using target types, multiple enemies attacking correctly (the enemy branch in `next_move` still uses the hardcoded `enemy_actor` / `player_actor`), then **limb selection**.

### Known issues in the current code (found 2026-12-17, not fixed yet)
- `target_selector.gd`, the "right" branch: `i += wrapi(...)` should be `i = wrapi(...)` (the left branch is correct).
- `get_valid_targets`: checks `action.TARGETS.has("SELF")`, but `TARGETS` is the enum itself and the values aren't strings. Should be `action.valid_targets.has(CombatAction.TARGETS.SELF)` (and the same for the other types).
- `get_valid_targets` doesn't `return targets` and has no return type (`-> Array[BattleActor]`), and `_on_chosen_combat_action` doesn't store the result.
- If an action has both SELF and ALLY, the caster can end up in the list twice. Decide whether ALLY includes yourself.

---

## 5. Parking lot (from the conversation)
- Weighted enemy AI (`base_weight` already exists on CombatAction).
- `await` animations before `next_move()`.
- Battles should eventually be started from encounters in the overworld, not a key press.
- Flee option (FLED is already in the enum).
- Revive items: target only dead allies (DEAD is already in the enum).
- Party status UI: the stacked status column on the left collides with the party. Consider putting status in the bottom panel, showing full details only for the active character, and/or moving EXP to the victory screen. Try it in a greybox mockup.
- Layered "paper doll" sprites, so equipment shows in battle without drawing every combination.
- If `next_move()` gets complicated: look into a "state machine" for the battle flow.

---

## 6. Concepts learned (so a new session knows the level)
Resources and @export · references (`opponent.take_damage()`) · reading null errors ("look left of the dot", follow the null back) · Stack Variables in the debugger · `@onready`, `$Path`, `%UniqueName`, `../` · the `_ready()` order (children first, siblings top to bottom) and `await get_parent().ready` · scope (variables inside functions vs at the top of the script) · signals: declare / emit / connect, plus arguments · "call down, signal up" · instantiate/add_child/queue_free · lambdas with `filter()`, `all()`, `any()`, `sort_custom()`, `pick_random()` · enums are named numbers, compare with `==` · `TEAM` (enum) vs `team` (variable) · `process_mode` is inherited by children · CanvasLayer vs world space, anchors vs Scale · `wrapi()` · `_unhandled_input` + an active flag.
