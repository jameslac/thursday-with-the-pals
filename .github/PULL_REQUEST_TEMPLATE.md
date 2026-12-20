## Summary
<!-- Briefly describe what this PR adds or changes and why. -->

## Linked Issues / Tasks
<!-- e.g., Closes #12 -->

## Checklist
- [ ] Tested locally in **Godot 4.7.2-stable** (including standalone F6 run if applicable)
- [ ] GDScript uses static typing (`var`, parameters, and return types)
- [ ] No local-only plugin references (`addons/godot_ai`, `_mcp_game_helper`) in `project.godot`
- [ ] Modular dependency boundaries respected (`minigames/` does not import from other minigames; `core/` and `shared/` do not import from `minigames/`)
- [ ] New or updated minigames include a valid `minigame.tres` and map controls via shared `InputBindings` actions (`action_1`..`action_8`, `move_*`, `look_*`, `pause`)
- [ ] Relevant documentation (`README.md`, `AGENTS.md`, `minigames/README.md`, `shared/README.md`) updated if architecture or contracts changed
