# The Ninth Oath: game integration roadmap

> Historical plan. The branch and milestone dates below refer to the original merge. Use [chapter implementation](../chapters.md) and [campaign checks](../testing.md#campaigns-and-natural-quests) for the current project on `main`.

The [current route](../chapters.md) covers all nine chapters. See [story consistency checks](../testing.md#story-consistency) for evidence gates, return visits and starting-school coverage. The milestones below preserve the original plan.

**Status:** Approved narrative and campaign foundation merged on 8 December 2026 through [PR #3](https://github.com/franciscrisgerondio-a11y/Immortal-Fate-RPG/pull/3), merge commit `2e82fab33edce4d0ff1c385c3454252d913a6306`, into `Trial-Branch-Testing-Purposes-Only`.

The story foundation provides authored dialogue, dedicated card encounters and saved chapter progression. The geography milestone brings the corrected authored mainland, settlements and Border Passes into campaign walking. The following milestones connect chapter actions and persistent consequences to those locations. [Current map integration](../world_building.md#6-world-generation-pipeline)

The approved [story bible](../story.md) and [dialogue manuscript](../dialogue_script.md) remain the narrative sources. [Chapter implementation](../chapters.md) defines the progression contract. [Narrative verification](../testing.md#earlier-results) records the tests performed before the merge. Future requested story changes should update those sources and their affected bindings together, keeping stable quest and character IDs wherever possible.

The table below describes the original foundation milestone. The [current manuscript](../dialogue_script.md) and [chapter rules](../chapters.md) reflect the subsequent dialogue and quest-guidance revision.

## 1. What is already integrated

| Area | Merged behavior | Remaining integration work |
|---|---|---|
| Story content | Nine realm chapters, 45 main quests, connected realm antagonists, recurring cast, 532 authored speaker turns | Stage the scenes in locations with the appropriate participants and aftermath |
| Chapter progression | Ordered objectives, exact story encounter matching, boss victory, resolution, one-time ascent | Attach the existing actions to world interactions without creating another progression system |
| Dialogue | Named speakers, portraits, selected school mentor, custom player name, mandatory completion, pending-scene recovery | Position participants, add contextual ambient dialogue, improve scene transitions and readability through visual playtests |
| Breakthroughs | Early/Mid/Late advancement within a realm; chapter completion required before the next realm | Make preparation and confrontation destinations understandable while walking |
| Finale | Revelation before informed Defy/Bind/Obey choice; Ravak on every route; deadline and retry rules | Build the final approach, witness-ward staging, retreat, and visible ending states |
| Saves | Version-2 save envelope, internal chapter-state version 1, conservative legacy migration, temporary-file checkpoint replacement | Preserve this state if spatial objectives add new saved fields or a new schema version |
| Art and world | Existing settlements, interiors, biome assets, NPC/hero/boss art, battlebacks, card illustrations and skill effects | Reuse those assets first; add only missing story-specific actors, props and state variants |

The 52 scene definitions include a fallback and additional failure dialogue that are not all played in one run. The Great Breach currently uses its shorter ending summary. The recorded automated checks establish state behavior and integration, not a full visual or balance playthrough.

## 2. Target player experience

A player should discover the next main-quest action through a conversation, a recognizable place, a physical clue, or a clear destination in the quest log. Walking to that destination should lead into the same validated scenes and encounters already implemented. A victory should leave understandable changes in the world, and returning later should preserve those changes.

The first production target is a complete Chapter 1 route: opening at the selected school's home gate; meeting the living instructor; reaching the evacuation road; rescuing refugees through the story encounter; hearing testimony; preparing and confronting Duan; returning to a shelter that reflects the outcome; and entering Foundation only after the resolution.

Retain the existing 2D, tile-based, Pokemon-style overworld presentation. New buildings and props must match the current top-down/front-facing format, tile alignment, door access, and collision scale. Battle illustrations and portraits keep their separate presentation rules.

## 3. Build order and completion gates

Milestones are ordered by dependencies rather than promised dates. Measure the first complete chapter before estimating the remaining work. Art, dialogue staging, and balance review accompany each chapter; their final campaign-wide passes happen after the whole route is connected.

| Milestone | Status / dependency | Deliverable | Completion gate |
|---|---|---|---|
| **M0 — Approved foundation** | **Merged** | Story data, chapter state, dialogue, realm gates, endings and regression coverage | PR #3 merged; the documented baseline remains reproducible |
| **Corrected geography** | Implemented before M1 | Native map adapter, authored entrances, service compatibility and safe save recovery | Map regressions exercise the corrected mainland, passes and all settlement services |
| **M1 — Chapter 1 in the world** | Implemented | Home instructor, shelter, evacuation road and damaged ward gate | A fresh character can finish Chapter 1 through world interactions, save/reload at its checkpoints, and advance exactly once after the resolution |
| **M2 — Investigation and rescue** | Implemented | Refugee Registry and Furnace Convoy Yard | The registered evidence, restored names and worker recovery persist across both chapters |
| **M3 — Regional consequences** | Implemented | Lakeside Relief Post, Fangspine Refuge and Whisper Archive | Flood, alliance and testimony states can be revisited after travel or reload |
| **M4 — Tribunal and finale** | Implemented | Relief Council, Unwritten Tribunal, Outer Witness Line, Throne threshold and three epilogues | The campaign reaches every ending through local interactions, and the four wards and revelation save correctly |
| **M5 — Campaign tuning and presentation** | Automated candidate checks complete | Legal deck growth, façade and prop audit, deadline and seat-balance checks | All starting schools pass the map and deck audit. Single-duel balance observations remain in the verification report. |
| **M6 — Release candidate** | Verified headless candidate | Fresh and migrated saves, full Fire and Sword routes, all three endings and campaign regressions | Automated exploration reaches each ending with controlled battle outcomes. Manual combat tuning and desktop export remain unverified. |

M1 is the template for later chapters. Finish and play it before constructing all nine dedicated story spaces or commissioning a broad new asset set.

## 4. M1: the first complete chapter

### 4.1 Bind existing quest IDs to places

Add a small data-driven binding layer, provisionally `data/storyWorldBindings.gd`. Each binding identifies an existing chapter/quest, an eligible NPC or fixture, its destination or map, prerequisite state, and the existing campaign action it requests. It may also provide objective-marker text and participant placement.

Use stable identifiers, not displayed names or translated dialogue. Chapter 1's home anchors must resolve from the player's selected school. Do not hard-code the Sword capital, one mentor, or one appearance.

Resolve the home capital from the selected school, then locate the Pillar Hall, Inn, Clinic and relevant gate through named building/fixture records and spawn keys. Avoid depending on today's numeric interior suffixes. The existing notice board can guide the player while retaining its village-delivery behavior. Required routes must work for every school without requiring an optional school-specific field art.

The quest log becomes a guide to the next place and a way to resume a pending conversation. Once a chapter is world-integrated, its ordinary mission-start button should direct the player to the interaction rather than start that mission remotely. Preserve development access explicitly for testing; it must still use the validated campaign actions. Do not remove the working quest-panel path for later chapters until their spatial replacement is complete.

### 4.2 Chapter 1 interaction plan

The current bindings and save behavior are documented with the campaign rules. Earlier completed quests reconstruct the matching local consequences. [Chapter 1 walking route](../chapters.md#chapter-1--the-gate-left-open)

| Existing quest | Proposed world interaction | Visible result |
|---|---|---|
| `c01_q01` — The Empty Place | Meet the living instructor in the selected school's home Pillar Hall; survivor count connects the hall to the damaged gate | Instructor and survivors establish the next route; the deceased mentor does not respawn |
| `c01_q02` — The Last Evacuation | Speak to Deng at a home-capital gate or relief post; enter a compact authored evacuation-road area; start the existing mission encounter at its obstruction | After victory, survivors occupy the safe end of the route; the return point remains reachable |
| `c01_q03` — A Captain's Signature | Inspect the evacuation order and hear witnesses at the shelter | The journal records the testimony and identifies Duan without awarding a second copy of a reward |
| `c01_q04` — The Broken Spear | Use the existing preparation services; meet Duan at a controlled confrontation point linked to the breakthrough site | A dedicated challenge leads into the existing exact boss encounter; losing preserves the established retry behavior |
| `c01_q05` — Room at the Table | Return to Ruan's relief area and the surviving instructor for the resolution | Refugees occupy the shelter, local dialogue changes, and the one-time Foundation ascent becomes valid |

The first evacuation can use staged positions before and after the card battle. A continuous follower/escort simulation is optional later polish. The minimum implementation must still show where the people were stranded, what prevented escape, and where they went afterward.

### 4.3 Share the existing progression authority

World interactions request actions through `TianxuCampaign`. `ChapterProgress` remains authoritative for ordering, completed scenes, allowed battles, final choice and realm completion. A map trigger must not set `mission_won`, `boss_won`, `complete`, `identity_revealed`, realm, or rewards directly.

Battle resolution must continue to match the exact active attempt and enemy ID. Reading a clue is a local prerequisite where useful; it cannot replace a mandatory encounter win or mark an unread conversation complete. Leaving and re-entering a map cannot respawn quest rewards or re-run an ascent transaction.

When mission configuration needs map entry, return context and more encounter fields, move the current parallel mission arrays into a chapter-keyed encounter definition. Keep this extraction small and preserve the existing mission, boss and ending IDs. Avoid routing new campaign bosses through the legacy Hamlet boss handler.

### 4.4 Return points, scenes and consequences

World-triggered dialogue needs an explicit return context: map, tile, facing and intended control state. The present chapter-scene path returns to the campaign panel; add a tested world-return path rather than leaving the player in an unrelated menu after every conversation.

Build scene participants from stable actor IDs and the current quest state. Suppress duplicate actors, prevent ordinary hostile interactions with essential allies, and keep doors and services reachable. Use the existing opening mentor staging as a reference for temporary participants, then generalize only what the chapter needs.

Derive visual consequences from completed quest/scene state when possible. A finished shelter, changed notice board, missing boss, or restored worker group should reconstruct correctly after reloading and after a cached map is revisited. Persist only additional irreversible interactions that cannot be derived safely.

Continue the existing safe-retry policy for interrupted battles. Dialogue checkpoints are already supported; restoring an exact mid-turn battle is a separate feature. A resumed world mission or final phase must return to a valid retry point without awarding an unearned victory.

### 4.5 M1 acceptance checks

- Finish Chapter 1 by walking, talking, inspecting and fighting, with no manual editing of progression state.
- Verify the home bindings for all twelve schools; visually play the complete route with two contrasting school layouts and both hero appearances.
- Save/reload before the mission, during a pending conversation, after mission victory, after boss victory but before resolution, and after ascent.
- Test a loss, an interrupted battle preview, repeated interaction, leaving/re-entering, and map reload. Rewards and ascent occur once.
- Confirm that the next objective names a destination the player can reach at the current realm.
- Confirm that the shelter remains changed after travel and that the first Chapter 2 lead is available without an unexplained jump.

## 5. Two engineering dependencies to resolve early

### 5.1 Story locations and normal Maw access do not line up automatically

Normal walking entry currently limits Maw zones to `zone <= min(profile.realm, 7)` and applies depth-clear requirements. Several story locations would be ahead of their chapter's normal exploration unlock: Cinder Furnace, Drowned Sky Lake, Fangspine Ridge and Whisper Archive. Ravak's Throne Maw is outside ordinary walking entry entirely.

Therefore, placing new quest objects directly in those ordinary depth maps would create progression dead ends. Use **quest-gated authored entrances or story instances** that reuse the appropriate terrain and battleback assets. These entrances should validate the existing chapter state, provide a safe return point, and expose only the story route required at that time. Preserve ordinary hunt unlocks, depth rewards and farming rules.

Existing intentional material expeditions above normal walking-zone access must remain available under their own cultivation rules. They do not count as story mission victories and should not be removed while introducing the new entrance layer.

Choose stable story-map IDs, add their handling to the map loader, and ensure saved locations can restore them. Do not assume that a future `story_...` ID will work: the current loader distinguishes interiors, passes and `maw_...` maps, then falls back to settlement creation.

### 5.2 Preserve the just-merged save state

The current chapter normalizer treats a missing or mismatched internal version as legacy input. Simply increasing its version would recreate chapter state and could lose a current Ninth Oath chapter's scene history or pending progress.

If world objectives require a schema change, implement an explicit version-1-to-version-2 migration first. Preserve chapter entries, seen scenes, pending scene, attempt serials, informed choices, completed endings and previously awarded ascent. Keep pre-rewrite legacy handling separate. If the binding layer can derive its state without a schema change, retain the current version.

An unknown future schema must not be silently downgraded or treated as a pre-story save. Report unsupported versions without overwriting the original checkpoint.

For saves already partway through a chapter, completed quests stay complete. New physical steps for those quests are acknowledged or reconstructed from their existing completion. An active unfinished quest may resume at a safe staging point; it must not be reset to the opening or stranded in a removed map.

## 6. Chapter-by-chapter world integration

The approved plot and quest order remain unchanged. The locations below are implementation anchors; exact tile positions and any new room IDs are selected during each chapter's map pass. Existing settlement identity and school variation must be respected.

| Chapter and antagonist | Required playable spaces and interactions | Reuse first | Persistent aftermath / acceptance |
|---|---|---|---|
| **1 — Duan Jinheng** | Home gate, living instructor, relief shelter, evacuation road, confrontation point | Selected capital, Pillar Hall, inn/clinic district, road terrain, existing Duan art | Shelter occupants, repaired/guarded route and changed survivor dialogue; home-school variation works |
| **2 — Xie Canglan** | Registry counter, guarded register transfer, evidence comparison and magistrate hearing | Civic/library/Task Hall furnishings, paper/scroll props, guard art, existing boss art | Restored names and rights appear on a notice/registry; Xu's family and the furnace lead remain consistent |
| **3 — Pei Shouyuan** | Furnace approach, convoy obstruction, worker release, receipt review and furnace confrontation | Fire terrain, kiln/industrial props, Cinder assets and existing battlebacks | Extraction stops, rescued workers relocate, clinic dialogue acknowledges the medicine shortage; use story-specific access |
| **4 — Wen Qingshu** | Lakeside relief post, floodgate/spillway inspection, rescue encounter and lake confrontation | Water terrain, bridges, docks, water machinery variants and lake battlebacks | A bounded before/after district state shows homes saved and reserve stores lost; no simulated fluid system is required |
| **5 — Lu Hongzhao** | Witnessed crossing, neutral-clan refuge, warband encounter and supply agreement | Ridge terrain, camp props, Nhalira's existing art and separate guardian identity | Nonhostile clan presence and relief supplies reflect the agreement; Nhalira cannot be confused with the repeatable trial opponent |
| **6 — Zhao Mingxu** | Archive entrance, record stations, witness circle and custodian confrontation | Library interiors, scroll fixtures, archive terrain and existing boss art | Corrected records and companion memories remain readable; no archive interaction exposes the protagonist's origin |
| **7 — Yan Shouque** | Relief council, supply-road interception, administrative records and regent confrontation | Capital civic spaces, council furniture, banners, road battlebacks | Emergency authority and local dialogue change without deleting essential shops or cultivation services |
| **8 — Gu Wuxiang** | Tribunal hearing, public-technique records, record vault, personal letter and judgment arena | Court/library rooms, seals, scrolls, existing Gu art and judgment battleback | Copied techniques are visibly explained by public records; the letter remains personal; witness wards become available without an origin reveal |
| **9 — Ravak** | Alliance preparation, anchor encounter, final approach, authenticated source record, choice and final arena | Throne biome/backdrops, Ravak art, existing seal/portal effects with focused additions | Reveal only inside the final quest; ward structures remain while bearers retreat; Defy, Bind, Obey and premature failure each restore the correct post-scene state |

For Chapters 7–8, keep the ordinary Void anchor component used for cultivation separate from the mentor's personal relic and letter. The latter remains impounded until Chapter 8. For endings, Defy already supports Sovereign free roam; Bind, Obey and Breach should receive staged epilogues rather than assuming new playable post-ending worlds.

### Character placement

Ruan, Deng, Ji, Xu Yunniang and Xu Xiaoman need explicit campaign actor placement and chapter availability. Portrait mappings alone do not place these people in the world. Avoid replacing every generic innkeeper or guard with the same named character. A recurring character can move between chapters, but the old location must stop spawning an unintended duplicate.

Use dialogue availability rules such as before mission, after mission and after chapter resolution. Keep optional conversations separate from required scene completion. The plot can suggest that time has passed through changed residents and props without adding full daily NPC schedules to the critical path.

### Environmental changes

Favor small, legible changes that the player can revisit: an opened gate, a changed registry page, an idle furnace, rescued workers at a clinic, a different water boundary, an allied camp or an amended public notice. Apply any collision change together with the visual change. Recover a saved player on a tile that becomes blocked to the nearest valid authored arrival point.

## 7. Presentation and asset plan

Inventory the current asset registry before creating new images. Existing heroes, mentors, realm bosses, portraits, 144 school effects, terrain, buildings and battlebacks already provide much of the required coverage.

Current reuse includes townsfolk art for Deng, Ji and Xu Yunniang, one city-guard sheet for the first eight expedition enemies, and shared art for Nhalira and the separate trial guardian. Plan recognizable labels, staging and limited visual variants where those identities could be confused. Xiaoman and her father do not have distinct supplied cast art; introduce a targeted asset or deliberate staging when their physical presence requires it.

| Priority | Asset or presentation need | Acceptance |
|---|---|---|
| Required for M1 | Named survivor/companion placement; damaged-gate, evacuation obstruction and shelter states | Correct feet, scale, collision and dialogue identity in the current 16-pixel movement grid |
| Required when introduced | A readable Xu Xiaoman child representation; distinctive relief/registry/furnace/ward props where existing art is insufficient | Characters and important interactables can be recognized without reading every label; no child portrait is falsely claimed as already supplied |
| Chapter-specific | Floodgate and water-state variants, record stations, hearing staging, witness wards and ending states | The visible state matches the saved story state and does not block required routes |
| Dialogue polish | Participant facing, speaker focus, transitions, line pacing, safe re-entry after reload | Both appearances and custom names remain correct; all required text fits at the supported window sizes |
| Combat presentation | Boss introductions, clearly readable key attacks, victory/defeat and return transitions | The visual cues match the existing battle rules and do not reveal later boss identities prematurely |
| Audio pass | Focused ambient loops, dialogue cues, boss transitions and ending cues | Volume controls and readable text remain sufficient for play without audio |

Keep overworld buildings 2D and compatible with the existing Pokemon-style layouts. Do not replace the whole sprite pack to deliver a story milestone. Check whether modest prop variants, a child sprite, or clearer companion silhouettes solve the actual presentation gap first.

## 8. Combat, cultivation and time-budget tuning

The current story expeditions use chapter-specific identities, names, schools and backdrops, with decks generated through the existing realm preview system. Review each encounter against its role before treating it as a bespoke designed battle.

For each chapter, record the expected realm/stage, available player cards, required cultivation resources, travel/action-slot cost, typical number of retries and total in-game days. Use existing school mechanics and effects to establish tactical identity. Add a new combat mechanic only when a chapter needs it and its rules can be verified independently.

Keep these questions separate:

- **Progression correctness:** can the chapter be completed, saved and advanced without a bypass or dead end?
- **Campaign balance:** can a player with the expected cards and resources win without unreasonable grinding or a mandatory lucky draw?
- **Narrative pacing:** does the time spent traveling, cultivating and retrying support the urgency and emotional continuity of the story?

The 30-year deadline is measured in game time. Adding physical destinations must not silently charge extra action slots for conversations or double-count travel already charged by an existing service. Define each new action's time cost and verify that loss/retry behavior remains consistent. Decide numerical duration and difficulty targets after observing M1, then revise them using later chapters.

Check boss viability across the twelve schools with focused battle fixtures. Use representative full campaign playthroughs to assess the accumulated resource and time costs. Existing Arena mirror-balance targets are useful combat evidence but are not a substitute for campaign tuning.

## 9. Verification and release gates

### At every chapter integration

Preserve the existing chapter, presentation and smoke tests. Add focused coverage for the new risk: a map trigger, an actor condition, a state-changing prop, a safe return point, a migration, or a chapter-specific battle rule. Do not duplicate every story line in tests.

Add a headless continuous-integration gate early in M1 using the tested Godot version and isolated user-data directories. It should import the project and run the relevant existing progression/presentation suites plus focused new world tests. Keep visual playthroughs as a separate gate. Define a desktop export preset and verify the packaged build during the release milestone; editor success alone does not establish that exported assets and saves work.

Manually verify that the player can find the next destination, reach it at the correct realm, interact using the supported input methods, lose and retry, save and resume, see the aftermath, and leave the chapter normally. Check the main quest and relevant side quests together so a chapter actor or map change does not remove an unrelated service.

### Finale-specific gate

- No early journal, NPC, map label, collectible, boss preview or failure screen confirms the origin.
- Chapter 8's technique evidence remains public-record evidence; its personal letter remains an ordinary letter.
- The final source record precedes the informed choice.
- The Pillars remain at their anchors, and the ward structures stay in place while bearers withdraw.
- Each path fights Ravak; Defy requires both phases; Bind retains the anchor it needs; Obey follows the protected retreat.
- Early expiry produces the spoiler-safe failure. Eligible expiry, reload and retry enter the same valid final-quest flow.

### Release-candidate gate

Run a fresh-start route to each ending using legitimate progression, along with targeted deadline-failure coverage. Use both hero appearances and contrasting schools in complete visual playthroughs; verify the remaining school-specific openings and gate bindings through focused checks. Record actual playtime, in-game days, retries and confusing objectives.

Load pre-rewrite saves, the merged chapter-state-version-1 saves, and saves made during the new world interactions. Verify that progress, names, appearances, choices, endings and safe map positions survive. Revisit transformed areas to confirm that effects persist and remain navigable.

Run the documented regression suites, import/export checks and the actual target build. Review default and smaller supported windows, keyboard/mouse and existing touch controls where supported. The release gate requires no progression blocker, no premature origin disclosure, no reproducible duplicate reward/ascent, and no loss of supported save progress.

## 10. First implementation backlog

These tasks are the recommended next coding slice; this roadmap itself adds no runtime behavior.

| Order | Task | Primary surfaces | Done when |
|---|---|---|---|
| 1 | Define world-binding records and a Chapter 1 route sheet | New binding data; `chapterStory.gd`; existing map IDs | Every Chapter 1 quest has a reachable source, destination, action, return point and visible result |
| 2 | Resolve save compatibility before adding persisted objectives | `chapterProgress.gd`, `playerProfile.gd`, `saveService.gd` | Existing version-1 chapter progress and pending scenes survive the proposed extension |
| 3 | Add world interaction dispatch and scene return context | `gameController.gd`, `tianxuCampaign.gd`, `npcActor.gd`, `dialogueBox.gd` | NPC/fixture actions enter the validated story flow and return to the correct map state |
| 4 | Add an authored story-map entry and safe restoration path | Map loader, `tianxuMaps.gd`, `MapDef`/builder surfaces | Evacuation area loads, exits and restores correctly without changing ordinary Maw access |
| 5 | Place Chapter 1 actors, clue, obstruction and shelter aftermath | Binding data, map NPC/fixture definitions, cast mapping | All five quests have the intended visible locations and no duplicate essential actors |
| 6 | Turn the quest tracker into a reliable destination guide | Quest panel, overworld tracker, atlas/markers where useful | A player can find the next target without hidden knowledge or a remote mission-start shortcut |
| 7 | Verify and play Chapter 1; revise the reusable pattern | Existing test suites plus focused map/save checks | M1 acceptance checks pass; observed pacing informs the next chapter batch |
| 8 | Build Chapters 2–3 using the proven pattern | Registry/furnace bindings, scenes and props | M2 acceptance gate passes before expanding the more complex regional changes |

Suggested ownership is by work type: gameplay engineering owns triggers, persistence and transactions; narrative/level design owns locations, clues and consequences; art/audio owns targeted presentation gaps; QA/playtesting owns repeatable routes and reports. These are responsibilities, not assumed available team members or fixed calendar commitments.

## 11. Work deliberately outside the first slice

Continuous escort AI, simulated flooding, comprehensive NPC schedules, voice acting, new relationship systems, a replacement combat engine and wholesale asset regeneration are optional expansions. None is required to prove that the approved story can work through the existing overworld. Reassess them after M1 and only add those that solve a demonstrated player-experience problem.

## 12. Source and status references

- [Merged narrative PR](https://github.com/franciscrisgerondio-a11y/Immortal-Fate-RPG/pull/3) and [verification record](../testing.md#earlier-results).
- [Story data](../../data/chapterStory.gd) and [cast/art mapping](../../data/tianxuCast.gd).
- [Chapter state and migration](../../models/chapterProgress.gd) and [save checkpoints](../../services/saveService.gd).
- [Quest actions, encounters and ascent](../../controllers/tianxuCampaign.gd).
- [Map loading, NPC interaction and scene presentation](../../controllers/gameController.gd).
- [World locations](../../data/tianxuWorld.gd), [map builders](../../data/tianxuMaps.gd), [settlement districts](../../data/tianxuDistricts.gd), and [existing environment art plan](../environment_sprites.md).

All milestones after M0 remain planned until their own implementation and verification are recorded. Update this roadmap, the affected design documents and the changelog with each completed milestone.
