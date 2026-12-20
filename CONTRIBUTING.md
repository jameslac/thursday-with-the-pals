# Contributing to Thursday with the Pals

Thanks for checking out *Thursday with the Pals*! This game is actively built by James, Greg, and John in **Godot 4**.

If you are outside the core team and want to propose a bug fix or improvement, please open an issue first to discuss the change before opening a large pull request.

## Local Setup

1. Install **Godot `4.7.2-stable`** from [godotengine.org/download](https://godotengine.org/download).
2. Clone the repository and open `project.godot` in Godot:
   ```bash
   git clone https://github.com/jameslac/thursday-with-the-pals.git
   ```
3. Run the main scene (`res://ui/main_menu/menu.tscn`) with **F5**, or any individual scene with **F6**.

> **Note**: `.agents/setup.sh` is intended only for headless Linux cloud agent environments—do not run it on a local workstation.

## Architecture & Coding Standards

- **Static Typing**: Use explicit static types in GDScript (`var speed: float = 100.0`, `func _ready() -> void:`).
- **Modular Boundaries** (enforced by CI):
  - `res://minigames/<game_name>/` may depend on `core/` and `shared/`, never on another minigame folder.
  - `res://shared/` and `res://core/` must never depend on `res://minigames/`.
  - Read [`minigames/README.md`](./minigames/README.md) and [`shared/README.md`](./shared/README.md) before adding new minigames or shared mechanics.
- **Shared Input Actions**: Map minigame inputs onto the shared virtual-controller actions in [`core/input_bindings.gd`](./core/input_bindings.gd) (`move_*`, `look_*`, `action_1`..`action_8`, `pause`) instead of adding minigame-specific global InputMap actions.
- **Keep `project.godot` Clean**: Do not commit local-only AI editor plugins (`addons/godot_ai`, `_mcp_game_helper`) or export credentials.

## Branch & Pull Request Workflow

1. Create a feature branch from `main` (e.g. `feat/my-minigame` or `fix/input-slot-order`).
2. Keep PRs focused and make sure all checks in [`.github/workflows/ci.yml`](./.github/workflows/ci.yml) pass:
   - Architecture & Repo Hygiene checks
   - Headless Godot import, script parse (`--check-only`), and startup checks
3. Fill out the PR template checklist and request a review. Do not push directly to `main`.
