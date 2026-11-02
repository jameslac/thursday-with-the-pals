class_name MinigameData
extends Resource

## Metadata definition for a self-contained minigame in Thursday with the Pals.
## Place a `minigame.tres` of this type inside `res://minigames/<your_game>/`
## and `MinigameRegistry` will automatically discover and load it.

## Genre/gameplay categories used for playlists, filtering, and "Minigame Only" modes.
enum Category {
	ACTION,          ## Fast movement, platforming, dodging, or brawling
	BUTTON_MASHER,   ## Rapid tapping / button-mashing challenges
	LUCK_BASED,      ## Chance, dice rolls, roulette, mystery boxes
	SURVIVAL,        ## Last player standing, hazard avoidance, shrinking arena
	PUZZLE,          ## Mental challenges, matching, memory, trivia
	RACING,          ## Point A to B, time trials, obstacle navigation
	PRECISION,       ## Timing, aiming, micro-adjustments, reflex stops
	RHYTHM,          ## Beat-matching, music-driven mechanics
	OTHER,           ## Custom or hybrid category (specified via custom_category)
}

## How players participate in the minigame.
enum PlayerFormat {
	FREE_FOR_ALL,    ## Individual scores; every pal for themselves
	TEAMS,           ## Team-based play (split evenly or into fixed squads)
	ONE_VS_ALL,      ## 1 player versus the rest (e.g. 1v3, 1v7)
	COOP,            ## All players collaborate toward a shared objective
}

## Backward-compatible alias for team_mode in earlier drafts.
const TeamMode = PlayerFormat

## How players are distributed when PlayerFormat.TEAMS is selected.
enum TeamDistribution {
	EVEN_SPLIT,      ## Evenly distribute players across `team_count` teams
	FIXED_COUNT,     ## Exactly `team_count` teams
	PAIR_2V2,        ## Exactly 2 teams of 2 players (requires 4 players)
	CUSTOM,          ## Minigame manages team composition internally
}


@export_group("Identity")
## Unique identifier slug (e.g. "bumper_balls"). Must match folder name under res://minigames/.
@export var id: String = ""
## Display name shown in menus and loading screens.
@export var title: String = "Untitled Minigame"
## Author(s) of the minigame (e.g. ["James"], ["Greg", "John"]).
@export var authors: PackedStringArray = []
## Whether this minigame is enabled for standard main-game party rotation.
## If false, it is excluded from standard party rotation and shown with an "Experimental" tag in Minigame-Only mode.
@export var is_active: bool = true


@export_group("Category")
## Primary gameplay category used for filtering and "Minigame Only" party modes.
@export var category: Category = Category.ACTION
## Optional custom category name when `category` is set to OTHER, or to specify a sub-genre.
@export var custom_category: String = ""


@export_group("Player Format & Teams")
## Whether this game is Free-for-all, Teams, 1 vs All, or Co-op.
@export var player_format: PlayerFormat = PlayerFormat.FREE_FOR_ALL
## How teams are formed when player_format == TEAMS.
@export var team_distribution: TeamDistribution = TeamDistribution.EVEN_SPLIT
## Number of teams when team_distribution is FIXED_COUNT or EVEN_SPLIT.
@export_range(2, 4) var team_count: int = 2
## If true, minigame requires players to be evenly divisible across teams (e.g. 4 players for 2 teams).
@export var require_even_teams: bool = true
## Minimum required players to play this minigame.
@export_range(1, 8) var min_players: int = 2
## Maximum supported players for this minigame (supports 2-8 multiplayer by default).
@export_range(1, 8) var max_players: int = 8


@export_group("Presentation & Rules")
## Short tagline / premise shown on cards and selection previews.
@export_multiline var description: String = ""
## Detailed gameplay instructions and rules explaining how to play and win.
@export_multiline var instructions: String = ""
## Optional preview screenshot / thumbnail texture.
@export var preview_image: Texture2D
## Time limit in seconds (0.0 means untimed / survival until last player standing).
@export var time_limit_seconds: float = 60.0


@export_group("Controls")
## Structured list of controls (button/input name + description).
@export var controls: Array[MinigameControl] = []
## Quick text summary / fallback controls hint (e.g. "Left Stick: Move | A: Jump").
@export_multiline var controls_hint: String = ""


@export_group("Scene")
## Path to the entry `.tscn` file for this minigame (avoids preloading heavy assets during discovery).
@export_file("*.tscn") var main_scene_path: String = ""


## Backward-compatible alias for team_mode in earlier drafts.
var team_mode: PlayerFormat:
	get:
		return player_format
	set(value):
		player_format = value


# ==============================================================================
# Helper & Query Methods
# ==============================================================================

## Returns true if this minigame is marked inactive (WIP / Experimental).
func is_experimental() -> bool:
	return not is_active


## Returns the status badge label (e.g. "Experimental" when inactive, or "" when active).
func get_status_tag() -> String:
	return "Experimental" if not is_active else ""


## Returns the human-readable display name of this minigame's category.
func get_category_name() -> String:
	if category == Category.OTHER and not custom_category.is_empty():
		return custom_category
	return get_category_display_name(category)


## Returns the standard readable name for any Category enum value.
static func get_category_display_name(cat: Category) -> String:
	match cat:
		Category.ACTION:
			return "Action"
		Category.BUTTON_MASHER:
			return "Button Masher"
		Category.LUCK_BASED:
			return "Luck Based"
		Category.SURVIVAL:
			return "Survival"
		Category.PUZZLE:
			return "Puzzle"
		Category.RACING:
			return "Racing"
		Category.PRECISION:
			return "Precision"
		Category.RHYTHM:
			return "Rhythm"
		Category.OTHER:
			return "Other"
		_:
			return "Unknown"


## Returns instructions text if present, falling back to description.
func get_display_instructions() -> String:
	if not instructions.is_empty():
		return instructions
	return description


## Adds a control binding to the structured controls list.
func add_control(keybinding: String, p_description: String, p_input_action: StringName = &"") -> MinigameControl:
	var ctrl := MinigameControl.new(keybinding, p_description, p_input_action)
	controls.append(ctrl)
	return ctrl


## Returns formatted multi-line text of controls. Falls back to controls_hint.
func get_formatted_controls() -> String:
	if not controls.is_empty():
		var lines: PackedStringArray = []
		for ctrl in controls:
			if ctrl != null:
				var display_key := ctrl.get_display_keybinding()
				if not display_key.is_empty():
					lines.append("%s: %s" % [display_key, ctrl.description])
		if not lines.is_empty():
			return "\n".join(lines)
	return controls_hint


## Returns a list of dictionaries representation of controls for UI binding.
func get_controls_list() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not controls.is_empty():
		for ctrl in controls:
			if ctrl != null:
				result.append(ctrl.to_dict())
	elif not controls_hint.is_empty():
		for line in controls_hint.split("\n"):
			var trimmed := line.strip_edges()
			if trimmed.is_empty():
				continue
			var parts := trimmed.split(":", true, 1)
			if parts.size() == 2:
				result.append({
					"keybinding": parts[0].strip_edges(),
					"description": parts[1].strip_edges(),
				})
			else:
				result.append({
					"keybinding": "",
					"description": trimmed,
				})
	return result


## Returns true if this minigame divides players into teams.
func is_team_based() -> bool:
	return player_format == PlayerFormat.TEAMS or player_format == PlayerFormat.ONE_VS_ALL


## Checks whether the given player count satisfies the team configuration rules.
func can_form_valid_teams(player_count: int) -> bool:
	match player_format:
		PlayerFormat.FREE_FOR_ALL, PlayerFormat.COOP:
			return true

		PlayerFormat.ONE_VS_ALL:
			# Needs at least 1 player on each side (min 2 total, typically 3 or 4)
			return player_count >= 2

		PlayerFormat.TEAMS:
			match team_distribution:
				TeamDistribution.PAIR_2V2:
					return player_count == 4

				TeamDistribution.EVEN_SPLIT, TeamDistribution.FIXED_COUNT:
					if player_count < team_count:
						return false
					if require_even_teams and (player_count % team_count != 0):
						return false
					return true

				TeamDistribution.CUSTOM:
					return true

				_:
					return true

		_:
			return true


## Validates whether this minigame can be played with the given number of players.
## If include_inactive is false, returns false for inactive minigames.
func supports_player_count(player_count: int, include_inactive: bool = false) -> bool:
	if not include_inactive and not is_active:
		return false
	if player_count < min_players or player_count > max_players:
		return false
	return can_form_valid_teams(player_count)


## Generates a team assignment plan for a list of player IDs (e.g. [1, 2, 3, 4]).
## Returns a Dictionary mapping team_index (int) -> Array[int] of player_ids.
func get_team_assignment_plan(player_ids: Array[int]) -> Dictionary:
	var plan: Dictionary = {
		"is_team_game": is_team_based(),
		"player_format": player_format,
		"teams": {},
	}

	var count := player_ids.size()
	if count == 0:
		return plan

	match player_format:
		PlayerFormat.FREE_FOR_ALL:
			# Each player is their own "team" of 1
			for i in range(count):
				plan["teams"][i] = [player_ids[i]]

		PlayerFormat.COOP:
			# All players are on team 0
			plan["teams"][0] = player_ids.duplicate()

		PlayerFormat.ONE_VS_ALL:
			# Team 0: Solo player (first player), Team 1: Everyone else
			plan["solo_player"] = player_ids[0]
			var others: Array[int] = []
			for i in range(1, count):
				others.append(player_ids[i])
			plan["teams"][0] = [player_ids[0]]
			plan["teams"][1] = others

		PlayerFormat.TEAMS:
			var target_teams: int = team_count
			if team_distribution == TeamDistribution.PAIR_2V2:
				target_teams = 2

			target_teams = maxi(target_teams, 2)
			for t in range(target_teams):
				plan["teams"][t] = []

			# Round-robin assignment into teams
			for i in range(count):
				var team_idx := i % target_teams
				(plan["teams"][team_idx] as Array).append(player_ids[i])

	return plan
