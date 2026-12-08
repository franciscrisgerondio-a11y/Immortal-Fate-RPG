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
		"Generated from [ChapterStory](../data/chapterStory.gd). The [story bible](story.md) explains the plot, character arcs and quest consequences; [chapter rules](chapters.md) explain when each scene can play.", "",
		"The tokens `{player}`, `{mentor}`, `{instructor}`, `{sect}` and `{school}` resolve at runtime to the chosen character and school. A mentor's quoted letter is a reading of that letter, not a resurrection of the mentor.", "",
		"There are %d authored arrays. `c09_resolution` is a fallback; the three playable final routes use their own ending scenes. The current Great Breach outcome uses its concise summary rather than playing the additional `ending_breach` array. All other main-quest scenes are reached through their saved quest requirements." % ChapterStory.SCENES.size(), "",
		"Regenerate after editing dialogue:", "", "```sh",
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
