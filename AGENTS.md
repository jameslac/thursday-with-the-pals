# Project Rules & Architecture Guide (`AGENTS.md`)

This file is automatically loaded by AI agents working in this workspace (`thursday-with-the-pals`). It serves as our persistent project memory, collaboration rules, and architectural baseline.

## 1. Core Collaboration Principles (Always Follow)

- **Treat Every Update as Production-Ready**: Never frame UI, features, or code as a "sandbox", "prototype", or "throwaway test" in user-facing text or design. Everything built is part of the real game *Thursday with the Pals*.
- **Ask About Organization & Architecture First**: Do **not** assume where files should live or how systems should be wired if it hasn't been made clear. Always ask the user before introducing new top-level folders, autoload singletons, or architectural patterns.
- **Don't Assume — Ask & Offer Counterpoints**: When requirements or design choices have trade-offs, ask clarifying questions and proactively offer constructive counterpoints or stronger architectural alternatives rather than blindly agreeing.
- **Team Readiness (James, Greg, & John)**: Maintain clear `README.md` documentation and strict modular boundaries so teammates (**Greg** and **John**) can understand the structure and add minigames or shared mechanics without causing Git merge conflicts.
- **Keep `AGENTS.md` & `README.md` Updated**: Whenever architectural decisions or folder structures evolve, update `AGENTS.md` and the relevant `README.md` files immediately.
- **Pair New Architecture with CI Validation**: Whenever we introduce or evolve an architectural system, folder boundary, or contract, proactively ask whether we should add an automated GitHub Actions validation check alongside it.
- **Commit & Push Changes Proactively (via Feature Branch + PR)**: You have permission to commit and push changes to a feature branch and open a pull request after completing tasks without waiting to be asked. Do not push directly to `main`.
- **Keep PR Descriptions Realigned with Latest Logic**: Whenever you update logic or push new commits to an open PR branch, always update the PR description (`gh pr edit --body ...`) so it reflects the **current cumulative changes** on the branch rather than leaving stale first-pass notes or superseded assumptions.

## 2. Folder Structure & Dependency Flow

We use a **Hybrid Modular Architecture** where minigames are self-contained folders that treat shared mechanics as dependencies:

- `res://core/` — Core framework contracts and systems:
  - [`MinigameData`](./core/minigame_data.gd): Custom `Resource` defining minigame metadata (`id`, `title`, `is_active`, `authors`, `category`, `player_format`, `team_distribution`, `min_players`, `max_players`, `description`, `instructions`, `controls`, `main_scene_path`, etc.).
  - [`MinigameControl`](./core/minigame_control.gd): Custom `Resource` defining structured control bindings (`keybinding`, `description`) for pre-game instruction screens and dynamic button hints.
  - [`MinigameBase`](./core/minigame_base.gd): Base `Node` class for minigame root nodes (`initialize_minigame`, `start_minigame`, `finish_minigame`, `minigame_finished` signal).
  - [`MinigameRegistry`](./core/minigame_registry.gd): Auto-discovers and queries `res://minigames/<game_name>/minigame.tres` at runtime with filtering by player count, category, format, and active status so teammates never have to edit a central registry list.
  - [`InputBindings`](./core/input_bindings.gd): Catalogue, persistence (`user://input_bindings.cfg`), camera/look settings (`mouse_sensitivity`, `stick_sensitivity`, `invert_look_y`, `get_mouse_look_delta`, `get_stick_look_delta`), conflict detection, and display names for rebindable input. Registered as the `InputBindingsLoader` autoload in `project.godot` so custom bindings and look settings load before any scene runs (including F6). Gameplay uses abstract virtual-controller actions (`move_*`, `look_*`, `action_1`..`action_8`, `pause`) whose defaults live in `project.godot` `[input]`; menus use Godot's `ui_*` actions. Duplicates are only flagged within the same context (Gameplay vs Menus). Minigames give abstract actions meaning via `MinigameControl.input_action` (e.g. `action_1` = "Jump") and must **not** add their own global InputMap actions without team agreement.
- `res://ui/` — Global UI screens and menus (e.g., `res://ui/main_menu/menu.tscn` and `menu.gd`, `res://ui/keybindings/keybindings_panel.tscn` for the Options -> Keybindings screen).
- `res://shared/` — Generic, reusable gameplay mechanics and components (e.g., bullets, hitboxes, timers) used as dependencies by multiple minigames.
- `res://minigames/<game_name>/` — Self-contained folder for each minigame containing its `minigame.tres`, scenes, scripts, and game-specific assets.

### Strict Dependency Rule
- `minigames/<game_name>/` -> may depend on `shared/` and `core/`.
- `shared/` -> may depend on `core/`, **never** on `minigames/`.
- Minigames must **never** import files from another minigame's folder. If two minigames need the same object, extract it to `res://shared/`.

## 3. Technical Standards & CI Validation

- **Engine**: Godot 4 (`4.7.2.stable`, `project.godot` at repository root)
- **Language**: GDScript with static typing (`var speed: float = 100.0`, `func _ready() -> void:`)
- **Main Entry Scene**: `res://ui/main_menu/menu.tscn`
- **GitHub Actions CI (`.github/workflows/`)**:
  - **Architecture & Hygiene Checks ([`ci.yml`](./.github/workflows/ci.yml))**: Automatically validates on every push/PR to `main` that:
    1. `project.godot` does not contain local-only `addons/godot_ai` references.
    2. `core/` and `shared/` never reference `res://minigames/`, and no minigame references another minigame's folder.
    3. Core framework contracts (`MinigameBase`, `MinigameData`, `MinigameControl`, `MinigameRegistry`, `InputBindings`) remain intact.
    4. Every action in `InputBindings.PROJECT_ACTIONS` has default bindings in `project.godot` `[input]`.
    5. Every folder under `res://minigames/<game_name>/` has a valid `minigame.tres` with a unique `id` and valid `main_scene_path`.
    6. Headless Godot (`4.7.2-stable`, SHA-512 verified) cleanly imports the project, parses all GDScript files (`--check-only`), and boots the main scene (`--quit`).
  - **AI Daily Audit ([`ai-daily-audit.yml`](./.github/workflows/ai-daily-audit.yml) via `jameslac/github-workflows`)**: Runs daily on a schedule (and via `workflow_dispatch`) to audit the repository and file labeled GitHub issues.
  - **PR Merged Sync ([`pr-merged-sync.yml`](./.github/workflows/pr-merged-sync.yml) via `jameslac/github-workflows`)**: Runs when a same-repo PR merges to close linked issues, clean up AI workflow labels, and sync linked Trello cards to `Done`.
- **Addons Policy (`res://addons/`)**:
  - **Shared Team Addons** (e.g., gameplay libraries, camera/input tools, test frameworks): Committed directly into `res://addons/<addon_name>/` AND enabled in `project.godot` so teammates get them automatically via `git pull`.
  - **Local AI Tooling (`addons/godot_ai/`)**: Ignored in `.gitignore` so teammates aren't forced onto the same AI plugin version. Avoid committing `addons/godot_ai` references in `project.godot`.
