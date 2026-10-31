# Minigames Guide (`res://minigames/`)

Welcome! Every minigame in **Thursday with the Pals** lives in its own self-contained subfolder inside `res://minigames/`.

## Why This Structure?
When James, Greg, and John are all building minigames on separate branches, nobody has to touch a shared registry script or shared scene folder. Everything unique to your minigame stays inside your folder.

```text
res://minigames/
└── my_cool_game/
    ├── minigame.tres          # REQUIRED: MinigameData resource (auto-discovered!)
    ├── my_cool_game.tscn      # Main scene referenced by minigame.tres
    ├── my_cool_game.gd        # Extends MinigameBase
    └── assets/                # Local sprites, sounds, or sub-scenes unique to this game
```

---

## How to Create a Minigame (Step-by-Step)

### 1. Create Your Folder
Create a snake_case folder under `res://minigames/`, for example:
`res://minigames/bumper_brawl/`

### 2. Create Your Main Scene & Script
Create your main `.tscn` scene and attach a script to its root node that extends `MinigameBase`:

```gdscript
extends MinigameBase

func _on_minigame_initialized() -> void:
	# Spawn players using `active_players` array
	pass

func _on_minigame_started() -> void:
	# Enable movement / start game loop
	pass

func _on_some_win_condition_met(winner_id: int) -> void:
	# End the game and report scores/placements back to the core loop
	finish_minigame({ winner_id: 1 })
```

### 3. Create `minigame.tres`
In the Godot Inspector:
1. Right-click your folder `res://minigames/<your_game>/` -> **Create New** -> **Resource...**
2. Search for **`MinigameData`** and save it as **`minigame.tres`**.
3. Fill out the metadata fields in the Inspector:
   * **`id`**: Unique slug (e.g., `"bumper_brawl"`)
   * **`title`**: Display name (e.g., `"Bumper Brawl"`)
   * **`is_active`**: Check `true` when ready for rotation (or `false` to hide while work-in-progress)
   * **`authors`**: Add your name (`"James"`, `"Greg"`, or `"John"`)
   * **`min_players` / `max_players`**: Supported player count (`1`–`8`)
   * **`team_mode`**: `FREE_FOR_ALL`, `TEAMS_2V2`, `ONE_VS_ALL`, or `COOP`
   * **`main_scene_path`**: Select your minigame's main `.tscn` file

---

## Rules & Best Practices
* **Do NOT reach into another minigame's folder.**
* **Use `res://shared/` for generic mechanics** (e.g., bullets, hazards, knockback boxes, countdown timers).
