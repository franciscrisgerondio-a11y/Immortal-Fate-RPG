# The Ninth Oath: chapter implementation

This is the implementation contract for the current campaign. The complete narrative, quest names, character arcs and dialogue are in [story.md](story.md). Material costs, cultivation bonuses and combat rules are in [mechanics.md](mechanics.md).

## Content and state

`data/chapterStory.gd` is the source of player-facing chapter content. It defines nine chapter records, five quest records per chapter, individual speaker/text/portrait entries for each scene, and ending prose. `data/tianxuCast.gd` resolves display names independently of stable asset keys. Both male and female appearances use the same narrative and retain the player's chosen name.

`models/chapterProgress.gd` owns saved narrative state. `controllers/tianxuCampaign.gd` connects it to the existing cultivation, inventory, combat, quest panel and journal. `controllers/gameController.gd` presents scenes through `DialogueBox` and reports completion only after the last line.

| Layer | Responsibility |
|---|---|
| `ChapterStory` | Chapter titles, antagonists, quest objectives, scenes and endings |
| `TianxuCast` | Mentor/instructor names by school, explicit portrait IDs and old-name compatibility |
| `ChapterProgress` | Ordered quests, allowed scenes, encounter attempt identity, completion and migration |
| `TianxuCampaign` | Playable actions, gate validation, mission/boss encounters, resources, ascent and ending transactions |
| `GameController` / `DialogueBox` | Speaker changes, portraits, safe name substitution, opening staging and scene completion |
| `StoryWorldBindings` | Story locations, contact positions and map changes derived from the existing chapter progress |

The nine chapter IDs are `c01` through `c09`. Quest IDs append `_q01` through `_q05`. Existing `tribulation_1` through `tribulation_8` encounter IDs remain compatible; their numbers refer to the target realm index, while the chapter itself belongs to the realm being completed.

## Chapters 1–8

### Chapter 1 — The Gate Left Open

Begin at the home capital’s Pillar Hall. The instructor lives at this post after the opening. Enter the Inn and take its marked rear door to the Relief Shelter. The shelter door returns to the same threshold inside the Inn. Follow the shelter’s east gate to the Mill Road, where Deng waits near the barricade and the Debt Collector’s Captain stands beyond it. Win that expedition to clear the crossing and move the stranded families to the shelter.

Read the recovered order at the shelter’s record stand, then talk to Ruan to hear the witnesses. Pursue Foundation preparation through the existing home services, then meet Duan at the damaged gate beyond the mill crossing. Return to Ruan after victory to resolve the chapter and ascend. The quest panel shows directions and prerequisite actions.

The order’s inspection is saved separately from testimony. Combat and dialogue still award only their existing quests. Chapter scenes opened from the world restore the current map and tile after the last line. The shelter’s occupants and the repaired route are derived from chapter progress, including on an older save with the corresponding quests completed.

Once the party leaves for Needlegate, a steward and a rescued driver remain at the shelter. Duan’s order stays on display. Guards and residents at the current host capital can give directions to the service building that leads to the chapter site. Story fights use the site and the room or landmark where the encounter took place. The altar backdrops remain available in exhibition duels.

### Chapters 2–6 — Regional routes

| Chapter | Entrance | Saved consequences |
|---|---|---|
| 2 · A Price for Every Name | Refugee Registry through the Needlegate Library | The transfer checkpoint opens, the public roll restores names and ration claims, and the recovered list leads to Cinderhold. |
| 3 · The Furnace of Borrowed Years | Furnace Convoy Yard through the Cinderhold Clinic | Workers leave the convoy and reach the clinic. The resolved furnace cools and the receipts establish the medicine shortage and water transfers. |
| 4 · The City Beneath the Lake | Lakeside Relief Post through the Springmere Inn | The lower homes dry out and the reserve storeroom floods. The gate remains under relief supervision. |
| 5 · The Mercy of Beasts | Fangspine Refuge through the Titangate Sparring Ring | The witnessed crossing opens to neutral clans, relief supplies and an envoy. Nhalira appears as a story ally. |
| 6 · The Names We Keep | Whisper Archive through the Needlegate Pillar Hall | The archive restores witness statements and names. The Authentication Desk verifies the index once the player has three Dao Fragments. |

The routes open when the corresponding chapter becomes available. Visit the local contact, clear the expedition checkpoint and inspect both physical records before hearing the witnesses. Return to the site's relief contact after winning the confrontation. The quest panel keeps cultivation preparations and material expeditions available. The special story areas have their own entrances, and the Hunt interface keeps its ordinary Maw depth rules.

### Chapters 7–8 — Council and tribunal

Chapter 7 opens the Relief Council through the General Shop in the home capital. Follow the intercepted supplies, inspect the ledger and emergency orders, and collect the Void anchor at the council’s station. Confront the regent at the hearing pavilion. Return to the relief contact to establish public oversight of the stores.

Chapter 8 opens the Unwritten Tribunal through Needlegate’s School Hall. Recover the public technique register and the mentor’s personal letter from the record vault. Hear the witnesses and confront Gu at the judgment dais. The final tribunal release names the Outer Witness Line as the next destination.

After testimony, records remain readable without advancing the investigation again. Resolution closes the Authentication Desk and Void Anchor Station to new work. The tribunal retains a receipt for the returned letter. The council’s Void Anchor and the tribunal’s Void Relic are distinct objects.

### Progression rules

Each chapter follows this playable sequence:

1. **Briefing.** Hear the immediate problem and the people affected. Completing the scene completes quest one.
2. **Expedition.** Read the mission's setup and win its dedicated story encounter. The encounter has its own `story_mission_cNN` identity. Ordinary hunts or side-quest wins do not satisfy it.
3. **Testimony.** After the expedition victory, read the Evacuation Order in Chapter 1 or both site records in Chapters 2–9. The campaign checks the saved inspections before starting the witness scene. Finishing the scene completes quest three.
4. **Confrontation.** Reach the current realm's Late-stage bottleneck, collect the existing gate resources, make its path choices, attend any required audience and finish the preparation seclusion. Complete the antagonist's challenge scene, then win that exact chapter's boss duel.
5. **Resolution.** Settle the chapter's consequences and establish the next lead. The scene must finish before gate items are spent or the realm rises.

Early-to-Mid and Mid-to-Late cultivation remains possible throughout the chapter. Requiring the entire chapter before those advances would prevent reaching the Late-stage boss. Chapter completion gates only the transition to another realm.

The system distinguishes a boss being challengeable from the chapter being complete. It never requires completion before the boss that completes it. Defeat retains materials, records no victory and applies the existing retry cooldown. The actor's resources and path choice are checked again before committing the ascent.

Each active story battle has a serial, source realm, encounter kind and exact enemy ID. A result must match the active attempt. Duplicate, stale, wrong-boss or exhibition results cannot award a quest. Defy's second phase has its own final encounter ID and cannot be confused with a normal zone-nine enemy.

The advancement transaction marks the current chapter ascended, consumes its resources once, applies the selected existing bonuses, increments the realm, resets stage cultivation, restores HP and maintains the owned-card deck rules. Loading the pending resolution resumes the scene; loading after the transaction starts in the next chapter. Repeating the completion callback cannot advance twice.

## Final quest and revelation

Ascension is Chapter 9. Enter the Outer Witness Line through the home Pillar Hall. Its briefing, dedicated field encounter and testimony establish the alliance and ward preparations. Examine the four witness wards to confirm the relief, evacuation, care and Fangspine commitments. The confirmed wards remain lit after travel or reload. Ascension Late and all four confirmations open the Throne threshold.

The entry order is enforced:

1. Complete Chapter 9's first three quests and reach the Half Step.
2. Examine the authenticated record at the Throne threshold and finish `c09_revelation`. This is the only scene that first confirms the protagonist’s origin.
3. Finish `c09_choice`, which makes the consequences of Defy, Bind and Obey explicit.
4. Select a path and confront Ravak. Every path uses Ravak as the realm boss.
5. Follow the opened path beyond the throne to the branch’s ending area and finish its scene. Only then finalize the chapter and ending.

Defy requires both Ravak phases and ends at the homecoming garden. Bind leads to the Seal Watch. Obey leads to the protected retreat. Their display titles are **A Heaven Unowned**, **The Last Watch** and **The Sovereign’s Vessel**, stored as `defy`, `bind` and `obey`.

The four towers bear the marks of Ruan, Deng, Ji and Nhalira. Each bearer acknowledges the inspection immediately. After Ravak’s defeat the bearers withdraw and the towers remain lit. The tracker names **Homecoming**, **Seal Watch** or **Protected Retreat** to match the interaction in the ending area. In Sovereign free roam the Homecoming notice records the new rule for emergency orders. Journal replay follows the revelation, the informed choice and the ending that the player actually saw.

The Great Breach countdown begins with the opening seal fracture and retains its 10,950-day duration. An eligible deadline arrival starts the mandatory final sequence using its existing Ascension Late and testimony checks. An ineligible arrival, or a final defeat at expiry, produces **The Broken Sky**, stored as `breach`. The failure text preserves the protagonist’s unknown origin. Reloading keeps the deadline and any pending revelation.

Sovereign remains Defy's post-ending effective stage index 28, with the saved realm still Ascension. There is no tenth main chapter.

## Presentation and spoiler boundaries

Scenes use individual speaker turns and explicit portrait IDs. The player’s appearance and selected school determine hero, mentor and instructor art. The hero stays on the left as the listener’s portrait dims on each turn. Custom names are substituted literally, including names containing braces or matching an NPC name.

Mandatory scenes use Continue, click, Space or Enter. Right-click does not mark an unread scene complete. A saved pending scene replays from its start on load. Ordinary optional NPC conversations retain their usual dismissal behavior.

The opening places the selected mentor beside the protagonist, then removes that guest actor before the aftermath. Only finishing the opening marks `prologue_done`. The living instructor acts as steward in the home Pillar Hall afterward. Other schools retain their living Pillars.

The Main Quest tracker and the five-entry quest log use the same next instruction. A gold diamond identifies the next door, contact or object on the current map. It becomes a directional arrow with distance when out of view. The waypoint advances as each record is saved and each witness is heard. At the confrontation step it can lead to a preparation service before leading to the boss. The final tracker counts the four physical ward confirmations and names the ending interaction after victory. The Journal exposes completed scenes only; visiting a realm or reading an earlier archive does not unlock the finale's text. Legacy `second_truth` data cannot substitute for the new revelation.

The normal Boss Duels roster hides locked story names and portraits. Exhibition trials retain access to combat testing with the new spoiler-safe names; they grant no campaign quest progress. Stable asset filenames such as `echo_of_the_seed` remain for compatibility, but they are never displayed as the current character's identity.

## Existing saves

The outer save envelope remains version 2. `campaign.chapter_state` has a separate internal version, with chapter entries, scene history, pending scene, active attempt and next attempt serial. The visible application title changes to The Ninth Oath while its existing user-data directory remains unchanged.

Checkpoints write and flush a temporary file, check the write result, and replace the prior save only after that succeeds. First-save and overwrite behavior, along with pending-scene restoration, are covered by the chapter suite.

When an older save has no chapter state, chapters strictly below its current realm receive legacy acknowledgments. The current chapter still requires its new quests. This preserves already-earned cultivation without fabricating rewards or claiming the player viewed the new scenes. Old completed endings keep their ending/free-roam status and global unlocks as legacy outcomes; migration does not pretend their rewritten finale dialogue was read.

Old display-title ending keys are accepted as aliases for the stable new IDs. The protagonist's custom name, appearance, inventory, cards, school choices, map position, elapsed time and side quests remain in their existing fields. The old early path selection is not treated as an informed choice in an unfinished new finale.

## Verification

Use the [automated playtest framework](automated_playtesting.md) for the 12-school, four-preset and three-oath matrix. Each full combination starts a fresh game. A chapter limit checks only that prefix. The driver reports the last completed chapter, elapsed game days, repeated defeats and any unmet stage gates.

See [earned campaign and school requests](narrative_verification.md#earned-campaign-and-school-requests) for the New Story pilot, its isolated save directory, all three ending options and the 96-request suite. Use those checks alongside the controlled route below. Chapter 5 also checks that mandatory Fangspine trials use the next realm’s Mid stage and ordinary Depth 10 encounters retain Late-stage scaling.

Run from the Godot project root after importing assets:

```sh
godot --headless --editor --path . --import
godot --headless --path . res://tests/testChapters.tscn
godot --headless --fixed-fps 60 --path . res://tests/storyPresentationRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/storySmokeRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --sword
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --regional
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --finale
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --finale --wind
```

The chapter suite checks ordering, gate conditions, encounter matching, duplicate callbacks, materials, migration, school trials and final-quest entry. The presentation runner checks speaker and portrait flow, mandatory dialogue completion, custom names, school selection and save recovery. Story smoke covers world and combat presentation. The story-world runner checks all twelve home entrances and accepts a starting school such as `--wind` with `--finale`. Fire is the default. It walks the route with controlled battle outcomes, checks interrupted and lost expeditions, and verifies evidence, local testimony, resolution, ward confirmations and all three ending locations across reloads.

Manual playthroughs should also check dialogue readability at small windows, all twelve school openings, loss/retry pacing, the costs of each cultivation path and the emotional continuity between chapters. Automated state checks establish that transitions work; they do not establish that the new campaign's combat difficulty or total duration is balanced.

## Scope of this implementation

The next integration work is ordered in the [story integration roadmap](story_integration_roadmap.md). Its proposed world triggers and maps must continue to use the chapter state and transaction rules described here.

The chapter missions are playable through authored dialogue, dedicated card battles and saved quest consequences on the existing world. Rescue routes, the furnace operation, the flood conflict and the archive are represented by those encounters and conversations. The rewrite does not add separate escort AI, flood-control puzzles, voiced dialogue or new cinematic maps. The existing art, nine realm systems, 144 school skills and combat engine provide the presentation and battles; their broader balance remains a playtest concern.

There are 52 authored scene arrays. The three final paths use their own ending scenes; `c09_resolution` remains a fallback. The Great Breach currently displays its concise ending summary instead of the additional `ending_breach` dialogue array. The full writing includes both, without claiming every array is a separate reachable conversation.
