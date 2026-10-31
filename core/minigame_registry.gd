class_name MinigameRegistry
extends RefCounted

## Auto-discovers `MinigameData` resources inside `res://minigames/` subdirectories.
## Keeps team members from editing a central file and causing Git merge conflicts.

const MINIGAMES_ROOT := "res://minigames"
const METADATA_FILENAME := "minigame.tres"


## Scans `res://minigames/<subfolder>/minigame.tres` and returns all discovered minigames.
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
