# Shared Mechanics & Components (`res://shared/`)

This directory holds **generic, reusable gameplay building blocks** that multiple minigames can depend on.

## What Belongs Here?
If an object or mechanic could reasonably be used in two or more minigames, put it in `res://shared/<component_name>/`:
* `res://shared/projectiles/` — Generic bullets, throwables, explosion hitboxes
* `res://shared/combat/` — Hurtbox / Hitbox components, health & knockback handlers
* `res://shared/hazards/` — Bumpers, conveyor belts, spike traps
* `res://shared/hud/` — Countdown timers, score popups, round announcements

## Rules for `res://shared/`
1. **Self-Contained & Configurable**: Shared scenes/scripts should expose `@export` variables (like `speed`, `damage`, `knockback_force`) so each minigame can tune them without modifying the shared script for everyone else.
2. **No Minigame Dependencies**: Nothing in `res://shared/` may reference a path inside `res://minigames/`. Communication goes up via signals or down via method calls/exports.
3. **Ask Before Modifying Shared Contracts**: If Greg or John's minigame already uses a shared component, changing its node structure or signal signatures can break their game. Add optional parameters or ask the team first!
