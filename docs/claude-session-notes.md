# Claude session notes

Summary of the conversations with Claude about the battle system. Last updated: **2026-12-17**.
If you're a new Claude session: read this whole file first, then [RPG game design doc.md](RPG%20game%20design%20doc.md).

---

## 1. How to work with me

- **Teach, don't build.** I'm learning game development and want to write the game myself. Don't write or edit game code unless I ask for it explicitly. Explain concepts, give small examples (preferably with different content than my code, so I make the adjustments myself), point out bugs and explain *why* they're bugs, and give second opinions on design ideas.
- **I'm a beginner** in Godot / GDScript and learn mostly from tutorials. I tend to get stuck thinking about the future instead of what's in front of me. Help me keep focus: "build for what you need now", and use the parking lot for the rest. Break larger tasks into small, **testable steps**. That has worked well.
- **The design doc isn't the full picture.** I've had many of these ideas for 4+ years, and much of what's decided isn't written down. If something is missing from the doc, *ask* instead of assuming it's undecided.
- **Check the code before saying something is or isn't implemented.**
- At the end of a session I ask you to update this file before I commit. I work on more than one device.
- Engine: **Godot 4**, GDScript. Project root: `rpg/`. Design doc: `docs/RPG game design doc.md` (+ a PDF version with the images).

---

## 2. Current architecture

### Scene tree during a battle
```
Main (main.gd)                 ← boss: starts/stops battles
├── LevelRoot                  ← overworld; hidden + process_mode DISABLED during battle
└── BattleScene (Node2D)       ← instantiated on battle start, queue_free() on end
    ├── Camera2D
    ├── player, enemy, enemy2  ← BattleActor instances (battle_actor.tscn); enemy2 = test slime no. 2
    │     (each one: Sprite2D + PointerAnchor (Marker2D) above the head)
    ├── BattleManager          ← battle_manager.gd (class_name BattleManager)
    ├── TargetSelector (%)     ← target_selector.tscn: Node + Sprite2D (the pointer)
    └── UI (CanvasLayer)       ← UI is drawn in screen space, not world space
        ├── PlayerUI (%PlayerUI, player_ui.gd)
        │   └── ActionsContainer (GridContainer, anchored bottom-center)
        └── BattleEndScreen (%BattleEndScreen) → ColorRect + EndBattleText (Label)
```

### Scripts
| file | role |
|---|---|
| `scripts/battle_entity.gd` | `BattleEntity` Resource: the character's data (display_name, hp, maxHP, baseAtk, speed, texture, combat_actions) |
| `scripts/combat_action.gd` | `CombatAction` Resource: name, description, melee_damage, heal_amount, base_weight, `enum TARGETS { SELF, ALLY, DEAD, OPPONENT }`, `valid_targets: Array[TARGETS]` |
| `scenes/battle/battle_actor.gd` | `BattleActor` node: copies stats from the entity, `team` (enum TEAM), `is_player`, `is_dead`, `pointer_anchor`, take_damage / heal / cast_combat_action |
| `scenes/battle/battle_manager.gd` | turn order (by speed), `next_move()` loop (skips dead actors), win/lose check, `get_valid_targets(action)` (relative to the caster), enemy AI (random action + random valid target), end_battle + `battle_ended(outcome)` |
| `scripts/target_selector.gd` | `TargetSelector`: `start(targets)` shows the pointer; left/right cycles with `wrapi()`, the pointer glides (Tween, killed before each new one) to the target's `pointer_anchor`; confirm emits `target_chosen(target)` |
| `scripts/player_ui.gd` | builds one ActionButton per action (`show_player_ui(actor)`), emits `action_chosen(action)` |
| `scripts/action_button.gd` | `ActionButton`: holds its combat_action, emits `action_selected(action)` on pressed |
| `scripts/main.gd` | starts the battle on the "battle" key, pauses/hides the level, listens to `battle_ended` |

### Signal flow ("call down, signal up")
```
ActionButton.pressed → action_selected(action)
  → PlayerUI → action_chosen(action)
    → BattleManager._on_chosen_combat_action: saves chosen_action, get_valid_targets(), target_selector.start(targets)
      → TargetSelector (left/right/confirm) → target_chosen(target)
        → BattleManager._on_target_chosen → player_cast_combat_action(chosen_action, target)

Enemy turn: enemy_decide_combat_action() (random from current_actor) → get_valid_targets(action).pick_random() → cast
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
- Target types are **relative to the caster**: ALLY = the caster's team, OPPONENT = the other team. Enemy AI uses the same `get_valid_targets()`.
- **Dead actors stay in all arrays** (the arrays say *who's in the battle*, `is_dead` says *what condition they're in*). This is needed for the win check, DEAD targets and revive. Dead actors are skipped **when their turn comes up** in `next_move()`.
- `TargetSelector` is its own node that works like a state (inactive ↔ choosing). One pointer that moves to the target's `PointerAnchor` (Marker2D). Different heights per enemy are handled by the anchor's position.
- Targeting: **left/right** cycles; later sorted by **slot number** (from the formation sketch) and labeled A–H (e.g. "Slime (A)").
- Planned: `BattleEntity` gets subclasses via inheritance: `EnemyEntity` (limbs, AI weights…) and `PartyEntity` (EXP, equipment…).
- Planned: limbs as their own **`Limb` Resource**. *All* enemies have limbs (the slime: Head + Torso).

---

## 4. Where we are

### Done (2026-12-17)
- Enemy target selection works: choose action → choose target with left/right + confirm → cast. The pointer glides between enemies.
- Enemies use `current_actor` (not the hardcoded `enemy_actor`) and choose a random valid target.
- Dead actors are skipped in the turn order.

### Next: limb selection
This is the core mechanic of the game (see the design doc). Not started yet. What we've discussed so far:
- `Limb` Resource (body part + later e.g. damage multiplier/weaknesses). The 8 body parts in the design doc: Head, Torso, Left/Right arm, Left/Right hand, Left/Right leg.
- Enemies get a list of limbs, probably via `EnemyEntity extends BattleEntity`. Existing `.tres` files would need to switch script.
- The flow becomes: action → target → **limb** → cast. Probably a second selection step after `target_chosen` (only for enemy targets).
- UI sketch (design doc, PDF page 2): a body diagram where the selected part lights up and missing limbs are darkened. It could reuse the action menu's space during selection.
- Still open in the design: what does hitting a particular limb actually *do*? (multiplier, weakness per damage type, disabling effects…). Ask me, I may have already decided.
- Tip: start small and testable, as before (e.g. 1. Limb resource + the slime's limbs, 2. print the limb list on target_chosen, 3. selection with print, 4. visual).

### Known issues / leftovers in the code
- `player_cast_combat_action` still uses the hardcoded `player_actor` (both in the check `if player_actor != current_actor` and when casting). With more than one party member, other members' turns will be rejected. Fix: `current_actor`.
- PlayerUI **isn't hidden** during target selection (`_on_action_selected` in player_ui.gd only emits). Risk: a focused button can take the confirm key, or the player can click another action in the middle of targeting.
- No check for an **empty target list**: `target_selector.start()` reads `targets[0]`, and the enemy's `pick_random()` gives `null` if the list is empty.
- `cast_combat_action`: heal always heals **the caster itself** (`heal()` on self), not the chosen target. This matters once ALLY heals are meant to hit others.
- `target_selector` in battle_manager.gd is typed as `Node`. It could be `TargetSelector` for autocomplete.
- `@export var player_actor / enemy_actor` on BattleManager are now almost unused and can be removed once the above is fixed.

### Later (from the targeting plan)
Cancel/back to menu (a `cancelled` signal), slot numbers + A–H labels, skipping the selector for SELF-only moves, the pointer "bob" (Sprite2D as a child that bobs, the parent moves), a visual for dead actors.

---

## 5. Parking lot (from the conversations)
- Weighted enemy AI (`base_weight` already exists on CombatAction).
- `await` animations before `next_move()`.
- Battles should eventually be started from encounters in the overworld, not a key press.
- Flee option (FLED is already in the enum).
- Revive items: target only dead allies (DEAD is already in the enum and works in `get_valid_targets`).
- Party status UI: the stacked status column on the left collides with the party. Consider putting status in the bottom panel, showing full details only for the active character, and/or moving EXP to the victory screen. Try it in a greybox mockup.
- Layered "paper doll" sprites, so equipment shows in battle without drawing every combination.
- If `next_move()` gets complicated: look into a "state machine" for the battle flow.
- Pointer anchor position per enemy could later come from the entity resource (an exported offset) instead of the Marker2D in the actor scene.

---

## 6. Concepts learned (so a new session knows the level)
Resources and @export · references (`opponent.take_damage()`) · reading null errors ("look left of the dot", follow the null back) · Stack Variables in the debugger · `@onready`, `$Path`, `%UniqueName`, `../` · the `_ready()` order (children first, siblings top to bottom) and `await get_parent().ready` · scope (variables inside functions vs at the top of the script) · signals: declare / emit / connect, plus arguments · "call down, signal up" · instantiate/add_child/queue_free · lambdas with `filter()`, `all()`, `any()`, `sort_custom()`, `pick_random()`, `append_array()` · enums are named numbers, compare with `==`; enum (e.g. `TARGETS`) vs variable (e.g. `valid_targets`) · `process_mode` is inherited by children · CanvasLayer vs world space, anchors vs Scale · `wrapi()` (upper limit is exclusive) · `_unhandled_input` + an active flag · `global_position`, Marker2D as an anchor point · Tweens (`create_tween`, `tween_property`, `kill()`) · return types (`-> Array[...]`) and `return` · `return` only exits its *own* function · indentation decides which block a line belongs to.
