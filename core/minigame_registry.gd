class_name MinigameRegistry
extends RefCounted

## Auto-discovers and queries `MinigameData` resources inside `res://minigames/` subdirectories.
## Keeps team members from editing a central file and causing Git merge conflicts.

const MINIGAMES_ROOT := "res://minigames"
const METADATA_FILENAME := "minigame.tres"


## Scans `res://minigames/<subfolder>/minigame.tres` and returns all discovered minigames.
## Pass `only_active = true` for Main Party Mode rotation, or `only_active = false` for
## Minigame-Only Mode (where `not game.is_active` games display an "Experimental" tag).
static func load_all_minigames(only_active: bool = true) -> Array[MinigameData]:
	var results: Array[MinigameData] = []
	var dir := DirAccess.open(MINIGAMES_ROOT)
	if dir == null:
		return results

	dir.list_dir_begin()
	var folder_name := dir.get_next()
	while folder_name != "":
		if dir.current_is_dir() and not folder_name.begins_with("."):
			var resource_path := "%s/%s/%s" % [MINIGAMES_ROOT, folder_name, METADATA_FILENAME]
			if ResourceLoader.exists(resource_path):
				var res := ResourceLoader.load(resource_path)
				if res is MinigameData:
					var data := res as MinigameData
					if not only_active or data.is_active:
						results.append(data)
		folder_name = dir.get_next()
	dir.list_dir_end()

	results.sort_custom(func(a: MinigameData, b: MinigameData) -> bool:
		return a.title.naturalnocasecmp_to(b.title) < 0
	)
	return results


## Returns all minigames eligible for the specified player count and team constraints.
static func get_eligible_minigames(player_count: int, only_active: bool = true) -> Array[MinigameData]:
	var all_games := load_all_minigames(only_active)
	var eligible: Array[MinigameData] = []
	for game in all_games:
		if game.supports_player_count(player_count, not only_active):
			eligible.append(game)
	return eligible


## Returns all minigames belonging to a specific gameplay category.
static func get_minigames_by_category(category: MinigameData.Category, only_active: bool = true) -> Array[MinigameData]:
	var all_games := load_all_minigames(only_active)
	var matched: Array[MinigameData] = []
	for game in all_games:
		if game.category == category:
			matched.append(game)
	return matched


## Returns all minigames matching a specific player format (e.g. Free-for-all, Teams).
static func get_minigames_by_format(format: MinigameData.PlayerFormat, only_active: bool = true) -> Array[MinigameData]:
	var all_games := load_all_minigames(only_active)
	var matched: Array[MinigameData] = []
	for game in all_games:
		if game.player_format == format:
			matched.append(game)
	return matched


## Finds a specific minigame by its unique slug id (e.g. "bumper_balls").
## Returns null if not found.
static func get_minigame_by_id(id: String) -> MinigameData:
	if id.is_empty():
		return null
	var all_games := load_all_minigames(false)
	for game in all_games:
		if game.id == id:
			return game
	return null


## Returns all minigames marked as inactive (useful for Admin / Debug menus).
static func get_inactive_minigames() -> Array[MinigameData]:
	var all_games := load_all_minigames(false)
	var inactive: Array[MinigameData] = []
	for game in all_games:
		if not game.is_active:
			inactive.append(game)
	return inactive


## Returns a list of all distinct categories currently present in discovered minigames.
static func get_all_categories_in_use(only_active: bool = true) -> Array[MinigameData.Category]:
	var all_games := load_all_minigames(only_active)
	var seen: Dictionary = {}
	var result: Array[MinigameData.Category] = []
	for game in all_games:
		if not seen.has(game.category):
			seen[game.category] = true
			result.append(game.category)
	return result
