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

#### Identity & Activation
* **`id`**: Unique snake_case slug (must match folder name, e.g. `"bumper_brawl"`).
* **`title`**: Display name shown in menus and loading screens (e.g. `"Bumper Brawl"`).
* **`authors`**: Add your name (`"James"`, `"Greg"`, or `"John"`).
* **`is_active`**: Check `true` when ready for Main Party Mode rotation. Leave `false` while work-in-progress—the game will be excluded from the main party rotation, and in **Minigame-Only Mode** it will still be playable with an **`"Experimental"`** badge (`game.get_status_tag()`).

#### Category
* **`category`**: Pick from the dropdown for playlists and "Minigame Only" modes:
  * `ACTION`: Fast platforming, movement, or combat.
  * `BUTTON_MASHER`: Rapid tapping / speed tests.
  * `LUCK_BASED`: Chance, dice rolls, wheel spins, mystery boxes.
  * `SURVIVAL`: Last player standing, hazard dodging, shrinking platforms.
  * `PUZZLE`: Brainteasers, trivia, pattern matching.
  * `RACING`: Point A to B, time trials, obstacle tracks.
  * `PRECISION`: Timing, aiming, reflex stops.
  * `RHYTHM`: Beat-matching and music gameplay.
  * `OTHER`: Custom category (type your genre into `custom_category`).

#### Player Format & Team Settings
* **`player_format`**:
  * `FREE_FOR_ALL`: Individual play where every pal scores for themselves.
  * `TEAMS`: Team competition.
  * `ONE_VS_ALL`: 1 player vs everyone else (e.g. 1v3, 1v7).
  * `COOP`: All players cooperate toward a common goal.
* **`team_distribution`** (when `player_format` is `TEAMS`):
  * `EVEN_SPLIT`: Evenly split players into `team_count` teams (default: 2).
  * `FIXED_COUNT`: Fixed number of teams defined by `team_count`.
  * `PAIR_2V2`: Standard 2v2 (requires exactly 4 players).
  * `CUSTOM`: Minigame script manages team assignments internally.
* **`require_even_teams`**: If `true`, the game will only launch if total player count can be evenly divided across teams.
* **`min_players` / `max_players`**: Player count bounds supported (e.g. 2 to 8).

#### Rules, Instructions & Controls
* **`description`**: A quick 1–2 sentence premise/tagline (e.g. *"Knock your friends off the iceberg before time runs out!"*).
* **`instructions`**: Clear how-to-play rules and win condition (e.g. *"Ram into opponents to push them. Ice melts over time. Last player on the ice wins."*).
* **`controls`**: Add entries to the structured `controls` list:
  * Click **Add Element** -> **New MinigameControl**.
  * Set **`keybinding`**: The button to press (e.g. `"Space / A"`, `"Left Stick"`).
  * Set **`input_action`**: (Recommended) One of the shared virtual-controller actions from [`InputBindings`](../core/input_bindings.gd): `&"move_up"`/`down`/`left`/`right`, `&"look_*"`, `&"action_1"`..`&"action_8"`, or `&"pause"`. The pre-game screen then shows the player's *current* (possibly remapped) keyboard/controller buttons automatically.
  * Set **`description`**: What it does (e.g. `"Jump"`, `"Steer"`).
  * Example: `input_action = &"action_1"`, `description = "Jump"`; `input_action = &"action_3"`, `description = "Punch"`.
  * Don't add new global InputMap actions for your game — map your mechanics onto `action_1`..`action_8` so every game shares one Keybindings screen. For camera look (first- or third-person), use `InputBindings.get_mouse_look_delta(event)` in `_unhandled_input` and `InputBindings.get_stick_look_delta(delta)` in `_process(delta)` so the player's Mouse/Controller Look Sensitivity and Invert Look Y-Axis settings apply automatically.
* **`controls_hint`**: Quick text fallback (e.g. `"A: Jump | B: Dash"`).
* **`time_limit_seconds`**: Duration in seconds (`0.0` for untimed survival until last pal standing).
* **`main_scene_path`**: Path to your minigame's entry `.tscn` file.

---

## Querying Minigames with `MinigameRegistry`

The game engine provides several static helper methods on `MinigameRegistry`:

```gdscript
# Main Party Mode: Get active minigames eligible for current player count (2-8 players):
var party_games = MinigameRegistry.get_eligible_minigames(player_count, true)

# Minigame-Only Mode: Get ALL minigames (active + experimental) eligible for current player count:
var all_eligible = MinigameRegistry.get_eligible_minigames(player_count, false)
for game in all_eligible:
    var tag = game.get_status_tag() # Returns "Experimental" if not game.is_active

# Get all Button Masher minigames:
var mashers = MinigameRegistry.get_minigames_by_category(MinigameData.Category.BUTTON_MASHER)

# Get team-based games:
var team_games = MinigameRegistry.get_minigames_by_format(MinigameData.PlayerFormat.TEAMS)

# Look up a specific minigame by id:
var bumper_game = MinigameRegistry.get_minigame_by_id("bumper_brawl")
```

---

## Rules & Best Practices
* **Do NOT reach into another minigame's folder.**
* **Use `res://shared/` for generic mechanics** (e.g., bullets, hazards, knockback boxes, countdown timers).
