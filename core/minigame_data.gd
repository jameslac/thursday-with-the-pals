class_name MinigameData
extends Resource

## Metadata definition for a self-contained minigame.
## Place a `minigame.tres` of this type inside `res://minigames/<your_game>/`
## and `MinigameRegistry` will automatically discover it.

enum TeamMode {
	FREE_FOR_ALL,
	TEAMS_2V2,
	ONE_VS_ALL,
	COOP,
}

@export_group("Identity")
## Unique identifier slug (e.g., "bumper_balls").
@export var id: String = ""
## Display name shown in menus and loading screens.
@export var title: String = "Untitled Minigame"
## Whether this minigame is enabled in active rotation / selection.
@export var is_active: bool = true
## Author(s) of the minigame (e.g., "James", "Greg", "John").
@export var authors: PackedStringArray = []

@export_group("Players & Teams")
@export_range(1, 8) var min_players: int = 2
@export_range(1, 8) var max_players: int = 4
@export var team_mode: TeamMode = TeamMode.FREE_FOR_ALL

@export_group("Presentation & Rules")
@export_multiline var description: String = ""
@export_multiline var controls_hint: String = ""
@export var preview_image: Texture2D
## Time limit in seconds (0.0 means untimed / survival until last player standing).
@export var time_limit_seconds: float = 60.0

@export_group("Scene")
## Path to the entry `.tscn` file for this minigame (avoids preloading heavy assets during discovery).
@export_file("*.tscn") var main_scene_path: String = ""


## Validates whether this minigame can be played with the given number of players.
func supports_player_count(player_count: int) -> bool:
	return is_active and player_count >= min_players and player_count <= max_players
