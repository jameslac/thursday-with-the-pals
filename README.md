# Thursday with the Pals

A multiplayer party game built in **Godot 4** by James, Greg, and John.

---

## Project Architecture & Folder Structure

To keep development smooth and prevent Git merge conflicts when multiple people work at the same time, the codebase is split into **isolated feature folders** that can depend on **shared reusable components**:

```text
res://
├── core/                  # Framework contracts, registries, and global managers
│   ├── minigame_data.gd   # Resource schema for minigame metadata (category, player format, teams, instructions, controls)
│   ├── minigame_control.gd # Resource schema for control bindings (keybinding + description)
│   ├── minigame_base.gd   # Base class for minigame root nodes (lifecycle & results signal)
│   ├── minigame_registry.gd # Auto-discovers and queries minigames without a central hardcoded list
│   └── input_bindings.gd  # Rebindable input catalogue, save/load, conflict detection & display names
├── ui/                    # Global UI screens (Main Menu, lobbies, scoreboards)
│   ├── main_menu/         # Starting menu & options screen
│   └── keybindings/       # Options -> Keybindings remapping screen
├── shared/                # Reusable gameplay mechanics & entities (bullets, hitboxes, timers)
└── minigames/             # Self-contained minigames (1 subfolder per minigame)
```

### Dependency Rule (One-Way Flow)
* **`minigames/<game_name>/`** CAN use anything from `core/` and `shared/`.
* **`shared/`** and **`core/`** MUST NEVER depend on anything inside a specific `minigames/<game_name>/` folder.
* Minigames must never depend on other minigames. If two minigames need the same mechanic (e.g., a projectile or knockback component), promote it to `shared/`!

---

## Quick Start for Teammates (Greg & John)

1. **Adding a New Minigame**:
   * Create a new folder inside [`minigames/`](./minigames/README.md) (e.g., `res://minigames/lava_dodge/`).
   * Create a `minigame.tres` resource of type [`MinigameData`](./core/minigame_data.gd) inside your folder.
   * Extend [`MinigameBase`](./core/minigame_base.gd) on your minigame's root scene node.
   * Because [`MinigameRegistry`](./core/minigame_registry.gd) auto-scans `res://minigames/*/minigame.tres`, you **never** have to edit a shared registry file—meaning zero Git merge conflicts!
   * Read the full step-by-step guide in [`minigames/README.md`](./minigames/README.md).

2. **Adding or Using Shared Mechanics**:
   * Check [`shared/README.md`](./shared/README.md) before building generic items like bullets, pickups, or health components.

---

## Input & Keybindings

All minigames share **one virtual controller** so players only remap once (Options -> **Keybindings**):

| Action | Default Keyboard / Mouse | Default Controller |
| --- | --- | --- |
| `move_up/down/left/right` | W / S / A / D | Left Stick + D-Pad |
| `look_up/down/left/right` | Arrow Keys (+ mouse motion, handled per game) | Right Stick |
| `action_1` (South) | Space | A / Cross |
| `action_2` (East) | Shift | B / Circle |
| `action_3` (West) | E | X / Square |
| `action_4` (North) | Q | Y / Triangle |
| `action_5` / `action_6` | R / F | LB / RB |
| `action_7` / `action_8` | Right Mouse / Left Mouse | LT / RT |
| `pause` | Esc | Start |

* **Menus** use `ui_accept` (Enter / Space / A), `ui_cancel` (Esc / B), and `ui_up`/`down`/`left`/`right` (Arrows / D-Pad / Left Stick) with full controller and keyboard focus navigation. Menus and gameplay are separate **contexts**, so "Accept" and "Jump" can share a button without being flagged as a duplicate. The Keybindings screen highlights duplicates only within the same context.
* **Camera / Look Settings**: Options includes **Mouse Look Sensitivity**, **Controller Look Sensitivity**, and **Invert Look Y-Axis** for both first- and third-person games. Use `InputBindings.get_mouse_look_delta(event)` and `InputBindings.get_stick_look_delta(delta)` so player preferences apply automatically.
* Defaults live in `project.godot` (`[input]`), and [`InputBindings`](./core/input_bindings.gd) is registered as the `InputBindingsLoader` autoload so custom bindings (`user://input_bindings.cfg`) load automatically even when running a minigame scene directly with F6.
* In your minigame, read input with `Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")` and `Input.is_action_just_pressed(&"action_1")`, and label what each action does via `MinigameControl` (see [`minigames/README.md`](./minigames/README.md)).

---

## Addons & Local AI Tooling (`res://addons/`)

We distinguish between **shared game addons** (needed by everyone) and **personal AI editor tooling**:

### 1. Shared Game Addons (Committed to Git)
If we add a Godot plugin/addon that the game or team relies on (e.g., camera systems, input helpers, Steam integration):
* Place it in `res://addons/<addon_name>/` and **commit the folder and its `project.godot` settings to Git**.
* Because `.gitignore` only ignores `addons/godot_ai/`, any shared addon in `addons/` will automatically be downloaded when Greg or John runs `git pull`—no manual installation required!

### 2. Local Editor & AI Tooling (`addons/godot_ai/` — Gitignored)
We **do not** commit `addons/godot_ai/` or `godot-ai-LICENSE.txt` to Git (they are in `.gitignore`) because each person may use different AI tools or plugin versions.

* **If you use the Godot AI / MCP plugin**:
  1. Install or copy your version of `godot_ai` into `res://addons/godot_ai/`.
  2. In Godot, go to **Project -> Project Settings -> Plugins** and enable **Godot AI** (this will also automatically register the `_mcp_game_helper` autoload).
* **If you do NOT use `godot_ai`**:
  * You don't need to install anything!
  * **Git & CI Note**: Our GitHub Actions workflow ([`.github/workflows/ci.yml`](./.github/workflows/ci.yml)) checks that local-only `addons/godot_ai` lines (`_mcp_game_helper` under `[autoload]` or `res://addons/godot_ai/plugin.cfg` under `[editor_plugins]`) are not committed to `project.godot`, so teammates without the plugin never get missing-script warnings on startup.

---

## Automated Checks & Workflows

This repository runs three GitHub Actions workflows:
1. **[`ci.yml`](./.github/workflows/ci.yml)**: Runs on every push and Pull Request to `main`. Verifies modular folder boundaries (`core/`, `shared/`, `minigames/`), core framework contracts, shared input action definitions, `minigame.tres` metadata, `project.godot` cleanliness, and headless Godot `4.7.2-stable` project import + GDScript syntax validation.
2. **[`ai-daily-audit.yml`](./.github/workflows/ai-daily-audit.yml)**: Runs on a daily schedule (and manual dispatch) via `jameslac/github-workflows` to audit the repository and file labeled GitHub issues for bugs or regressions.
3. **[`pr-merged-sync.yml`](./.github/workflows/pr-merged-sync.yml)**: Runs when a same-repo Pull Request merges to close linked issues, clean up workflow labels, and move linked Trello cards to `Done`.

---

## Contributing & Security

* Read [`CONTRIBUTING.md`](./CONTRIBUTING.md) for local setup (Godot `4.7.2-stable`), branch/PR workflow, and contribution guidelines.
* See [`SECURITY.md`](./SECURITY.md) for reporting security issues privately.
