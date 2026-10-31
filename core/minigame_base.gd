class_name MinigameBase
extends Node

## Base class for the root node of any minigame scene.
## Provides a standard lifecycle contract so the core game loop can start,
## time, and collect results from any minigame built by the team.

## Emitted when the minigame concludes.
## `results` maps player_id (int) -> score or placement (int).
signal minigame_finished(results: Dictionary)

## Assigned by the launcher before the minigame starts.
var metadata: MinigameData
var active_players: Array[int] = []
var is_running: bool = false


## Called by the game manager after the scene is loaded and players are ready.
func initialize_minigame(data: MinigameData, player_ids: Array[int]) -> void:
	metadata = data
	active_players = player_ids
	_on_minigame_initialized()


## Called after any intro countdown completes to begin actual gameplay.
func start_minigame() -> void:
	is_running = true
	_on_minigame_started()


## Call this from your minigame when a winner is decided or time runs out.
func finish_minigame(results: Dictionary = {}) -> void:
	if not is_running:
		return
	is_running = false
	_on_minigame_ended(results)
	minigame_finished.emit(results)


## Override in subclass to spawn players or set up the arena.
func _on_minigame_initialized() -> void:
	pass


## Override in subclass to enable player controls / start timers.
func _on_minigame_started() -> void:
	pass


## Override in subclass for cleanup or victory animations before exiting.
func _on_minigame_ended(_results: Dictionary) -> void:
	pass
