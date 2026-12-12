extends SceneTree


func _init() -> void:
	var labels: Dictionary = {
		"prologue": "Before the bell", "prologue_aftermath": "The broken gate",
		"c09_choice": "The informed choice", "c09_resolution": "Final resolution fallback",
		"ending_breach": "The Broken Sky — additional manuscript dialogue",
	}
	for chapter: Dictionary in ChapterStory.CHAPTERS:
		for quest: Dictionary in chapter["quests"]:
			labels[quest["scene"]] = str(quest["title"])
	for ending: Dictionary in ChapterStory.ENDINGS.values():
		labels[ending["scene"]] = str(ending["title"])
	var output: PackedStringArray = [
		"# The Ninth Oath: complete dialogue script", "",
		"**Author document — includes the final revelation and all endings.**", "",
		"[Documentation](README.md) · [Story and cast](story.md) · [Chapter requirements](chapters.md) · [Dialogue source](../data/chapterStory.gd)", "",
		"The game fills in `{player}`, `{mentor}`, `{instructor}`, `{sect}` and `{school}` from the chosen character and school. A quoted letter preserves the mentor’s words after their death.", "",
		"This manuscript includes %d scenes. The three playable final routes have individual endings. `c09_resolution` is a fallback. The Great Breach displays a summary and leaves the extended `ending_breach` scene unused." % ChapterStory.SCENES.size(), "",
		"Edit ChapterStory and run this command from the project root to regenerate the manuscript.", "", "```sh",
		"godot --headless --path . --script res://tools/exportDialogue.gd", "```", "",
	]
	var turns: int = 0
	for id: String in ChapterStory.SCENES:
		output.append("## %s — %s" % [id, labels.get(id, id.replace("_", " "))])
		output.append("")
		for entry: Dictionary in ChapterStory.scene(id):
			output.append("**%s:** %s" % [entry["speaker"], entry["text"]])
			output.append("")
			turns += 1
	var file: FileAccess = FileAccess.open("res://doc/dialogue_script.md", FileAccess.WRITE)
	if file == null:
		push_error("Could not write the dialogue manuscript.")
		quit(1)
		return
	file.store_string("\n".join(output))
	file.flush()
	var status: Error = file.get_error()
	file.close()
	print("Dialogue manuscript: %d scenes, %d speaker turns." % [ChapterStory.SCENES.size(), turns])
	quit(0 if status == OK else 1)
