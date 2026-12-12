# Tianxu game logic and feature audit

The [automated playtest framework](../testing.md) now tracks campaign failures, earned School Hall claims and paired Minimax results. See the [measured sample](../testing.md#automated-playtest-screen) for scope and limitations.

For current evidence gates, school trials, deliveries and Lord victories, see [chapter rules](../chapters.md), [school requests](../mechanics.md#school-trials-and-deliveries) and the [earned campaign and school request checks](../testing.md#earned-campaign-and-school-requests). The original findings below describe the audited revision.

> Historical/reference material. The current campaign is **The Ninth Oath**. Its story, renamed cast, final-only revelation, chapter gates and save migration are documented in [story.md](../story.md), [mechanics.md](../mechanics.md) and [chapters.md](../chapters.md). Earlier narrative names and rules below are preserved for context.

Audit of the testing branch at `7ef2c86`, December 7, 2026. This report covers New Story, the generated overworld, the Hollow Maw, all eight realm gates, school quests and decks, the combat engine, save and recovery flows, AI Arena, Boss Duels, and the legacy Hamlet playtest. It compares the running branch with the [current design](../README.md), [mechanics](../mechanics.md), [story](../story.md), [world-building specification](../world_building.md), and the combat targets in the [original notes](original_design_notes.md#11-verification-checklist-simulate-before-building). Proposed behavior is a backlog for future implementation.

For the updated settlement layouts, directional arrival behavior, art calibration and travel atlas, see the [current overworld reference review](../environment_sprites.md#reference-observations) and [Town Map rules](../world_building.md#21-hud-and-town-map).

The first repair batch addresses the reproduced seed-recovery and deadline failures (P01, S01) and parts of W08, Q02–Q04, C01 and C02. See [Unreleased](../CHANGELOG.md#unreleased) for the resulting behavior. The findings and measurements below describe the audited revision.

The asset integration replaces the old terrain mask lookup, uses the generated resident art assignments, connects appearance selection to saved hero art, and renders fighters and skill effects. These changes address parts of W02, the NPC presentation findings, and the interface and presentation findings. [Current implementation and verification](../README.md)

For U02’s title and appearance findings, see the current title menu and separate character setup. [Interface design](../README.md#interface-design)

| Severity | What to fix first |
|---|---|
| P0 | Preserve recoverable campaign saves, make the Harvest deadline authoritative, and clear or migrate invalid persistent state safely. |
| P1 | Repair combat and quest rules that disagree, enforce valid deck and location changes, and make maps, NPCs, and quest destinations navigable. |
| P2 | Complete the authored content, improve control and presentation, establish balance evidence, and prepare distributable builds. |

**Evidence labels.** *Reproduced* means a local Godot run exercised the issue. *Source* means code or data shows the behavior. *Gap* means the design calls for a capability that is absent or substantially represented by placeholder logic. *Decision* means multiple behaviors are plausible and the project needs one explicit rule. Where a group contains several findings, the evidence label applies to the claim it accompanies. The audit is bounded to this revision and the verification below.

1. [Tile placement, generation, and traversal](#1-tile-placement-generation-and-traversal)
2. [Quest offering, objectives, rewards and NPCs](#2-quest-offering-objectives-rewards-and-npcs)
3. [Campaign progression, time, economy and story](#3-campaign-progression-time-economy-and-story)
4. [Combat, decks, and school mechanics](#4-combat-decks-and-school-mechanics)
5. [Save, recovery, and mode boundaries](#5-save-recovery-and-mode-boundaries)
6. [Interface, accessibility, and presentation](#6-interface-accessibility-and-presentation)
7. [AI, Arena, balance, and release verification](#7-ai-arena-balance-and-release-verification)
8. [School quest correction matrix](#8-school-quest-correction-matrix)
9. [Verification performed and acceptance plan](#9-verification-performed-and-acceptance-plan)

## 1. Tile placement, generation, and traversal

### W01 · Terrain art and traversal use incompatible definitions — P1 · Source

`MapDef` exposes character rows and a map asset ID. The renderer always binds one tileset and treats shallow water, deep water, and bridge deck as a single terrain family. Rock and dense trees share a family. Fields, indoor floors, miasma and gatherable cells often fall through to grass, and an indoor map is detected from `@` in its ID. Walkability, warps, obstacles, prompts, encounter rules and season each reinterpret the same characters. This makes it easy to paint an apparently open tile that is blocked, leave a bridge visually underwater, or render a cleared obstacle without its new state. The miasma layer replaces its ground cell, which also prevents independently controlling the underlying floor and mist. [Map data](../../definitions/mapDef.gd#L4) · [Terrain rendering](../../views/mapView.gd#L33) · [Movement rules](../../controllers/gameController.gd#L779) · [Tile specification](../world_building.md#8-tile-data-and-autotiling)

**Fix.** Define a tile catalog with stable terrain IDs, base paint, overlay, collision, water depth, allowed ledge direction, encounter profile, interaction and footstep. Translate old row characters through an adapter so legacy maps continue to load. Supply terrain families for grass, fields, interior floors, paths, rock, trees, water, bridges and each hazard. Draw base, terrain transitions, ground overlays, y-sorted objects and overhead art in separate passes. Derive movement, interaction prompts and tint/animation from the effective tile after applying persistent overrides. Paint cliff faces, river banks and bridge decks as distinct pieces. Verify with a matrix of every tile code in both modes and connected examples showing the expected art, walkability, prompts and encounters.

### W02 · Autotiling guesses at window boundaries and trusts atlas contents — P1 · Source

The renderer builds its atlas index once, assumes source 0 is an atlas, indexes every requested terrain/mask directly and silently overwrites duplicate masks. Neighbor queries beyond the loaded window become `#`, and a map reload makes the same global edge acquire a new neighbor context. Grass uses a global-coordinate hash even for local maps with a common origin. A missing mask or changed atlas can break rendering and the overlap between adjacent windows has no invariant at its outer edge. [Atlas indexing and masks](../../views/mapView.gd#L70) · [Out-of-bounds tile default](../../definitions/mapDef.gd#L32) · [Window generation](../../data/tianxuMaps.gd#L253)

**Fix.** Build a validated mapping per tileset and source, with a defined all-purpose fallback per terrain and explicit weighted variants for duplicate masks. Generate the legal corner-pruned masks and validate coverage when importing content. Provide a one-tile halo from neighboring chunks or from the same deterministic tile generator. Draw only the inner owned rectangle and recompute changed transition cells on edits. Seed variation with world seed, map ID, terrain family and stable tile coordinate. Compare atlas selections for the same world cells from adjoining windows, all legal mask shapes, absent forms, and two assets swapped during a session.

### W03 · Building, prop and door placement have separate footprints — P1 · Source

The lot generator blocks a rectangular footprint and clears one tile in front. The renderer scales art by width and uses the same generic foot offset for buildings, oversized fixtures and bridges. Plaza props reserve one tile regardless of visual shape. Roof clicks use the collision rectangle, and Rift Gate clicks use a single one-tile heuristic. The art, collision, y-sort anchor and usable area can diverge as assets or layouts change. [Lot and fixture placement](../../data/tianxuMaps.gd#L351) · [Prop positioning](../../views/mapView.gd#L127) · [Click targeting](../../controllers/gameController.gd#L641)

**Fix.** Give each prop a definition with art pivot, visual and interaction bounds, occupied cells, reserved frontage, optional overhead sprite and usable sides. Place with a reservation grid. Stamp foundations, door, accessible approach and sign atomically, retry with a bounded fallback on conflicts, and run validators after placement. Assign one interaction ID to hits on its roof, door, sign and prompt. Use narrow collision for arches that can be walked under and full explicit cells for ponds, walls and furniture. Test overlapping art and collision at every zoom, each building entrance from both sides, and all lots across a seed corpus for out-of-bounds, occupied entrances and inaccessible service NPCs.

### W04 · All settlement gates share one approach — P1 · Reproduced

The four Starcut doors have distinct positions but store the same destination token. The normal outbound branch loads one mainland tile immediately south of the settlement anchor. Mainland entry always uses the southern arrival. Passes use separate mouths, but their interior always uses the first side as its biome. The opening edge of a settlement has no relationship to where the player entered or which road they choose next. [Settlement gates](../../data/tianxuMaps.gd#L315) · [City exit and entry](../../controllers/gameController.gd#L340) · [Warp handling](../../controllers/gameController.gd#L859) · [Pass map](../../data/tianxuMaps.gd#L500)

**Fix.** Decide whether exits are directional or one shared exit. The directional implementation needs paired stable portal IDs, one overworld mouth per meaningful road direction, opposite-facing safe arrivals, and signs indicating destination. Preserve the one-slot arrival rule using settlement identity independently of gate identity. Validate every round trip for safe landing, proper side, identity and charges. Make local departures use the named warp target and test opposite-side pass arrivals, same-settlement returns, and saving beside either end.

### W05 · Route connectivity is implicit and physical world guidance is thin — P1 · Source and gap

Routes use four-tile sampling, an x-then-y fallback through whatever terrain is present, and a blind widen-and-overwrite pass. Border flags override terrain on the chunk afterward. The implementation has no generated mainland graph validation and the map test checks six legacy layouts. All 492 sampled road endpoints connected, so the generator's lack of validation is a robustness gap. The travel UI mostly lists visited places by school. The mainland has no route signs, traversal-facing destination IDs, paths to marked attractions, or usable general map position. [Route generation](../../data/tianxuMaps.gd#L152) · [Chunk stamping](../../data/tianxuMaps.gd#L224) · [Travel panel](../../controllers/tianxuCampaign.gd#L379) · [Map tests](../../tests/testMaps.gd)

**Fix.** Reserve all mouths, roads and portal approaches first, with one safe tile on either side. Store an explicit road graph, type each crossing as bridge/ford/cut and preserve these types during widening. Flood-fill actual walkability after stamping, treating valid transitions as graph edges. On failure, repair the first blocked segment over a local cost grid and revalidate. Create named fork signs, add current position and next-road hints, and show discoverable road connections on the town map. Batch-check all 48 anchors and 34 pass mouths per seed, test roundtrips without field arts, and track render and generation timings for first arrival in each region.

### W06 · Mouse approaches and keyboard actions do not share transition rules — P1 · Source

Click goals are selected from adjacent walkable cells, paths exclude other warps, and interaction uses facing plus a fresh local coordinate. Keyboard movement can hop a ledge, while the pathfinder treats ledges as solid. An existing route suppresses streaming-window recentering, an invalidated path ends silently, and a blocked or inaccessible target produces the same “Too far” message as an actual distance limit. A click issued mid-stride reads the actor's logical destination ahead of its rendered position. [Click path and execution](../../controllers/gameController.gd#L641) · [Keyboard movement and ledges](../../controllers/gameController.gd#L745) · [Window recentering](../../controllers/gameController.gd#L811) · [Actor motion](../../actors/actorBase.gd#L97)

**Fix.** Resolve stable object IDs in world coordinates, then query the same movement-edge function for keyboard and pathfinding, including directional ledges and eligible arts. Treat world transitions as explicit endpoint actions. Buffer a click during an active step, revalidate occupancy and target after every step, and replan once when a moving actor obstructs the route. Cancel cleanly on movement, load or Escape. Display distinct blocked, needs-art and out-of-range hints. Verify while running, when an NPC moves into a path, at a chunk boundary, and at the exact search/range limits.

### W07 · Field Arts unlock from possession and share one removal operation — P1 · Source and gap

Any owned Motion copy can unlock an art even if the visitor license or card unlock is missing. Boulder Push checks the next cell and erases the original boulder without moving it. Seal Break, Spark, Sprout Bridge and most other arts mark an isolated tile as picked up. The Frost Bridge timer uses process-wall time, shares a transient dictionary across campaigns in the same game controller, and has no visible ice, expiry feedback or safe-expiry rule. Normal shallow water may be frozen across all non-Fire/non-Maw biomes in winter. None of these mechanics is attached to a real cache, lever, side route or gate puzzle in the seeded route generator. [Art access and execution](../../controllers/gameController.gd#L1075) · [Initial profile and game entry](../../controllers/gameController.gd#L246) · [Route obstacle placement](../../data/tianxuMaps.gd#L289) · [Field Art specification](../world_building.md#11-field-arts-and-obstacles)

**Fix.** Store an ability license from the home school or Visitor Trial. Place typed obstacle instances with persistent state and linked puzzle IDs. Use explicit effects for movement (Vault, Flight, Glide), state change (Cut, Burn, Smash), push (transfer occupancy one tile), interaction (Seal Break and Spark), and temporary/persistent bridges. Require each flight endpoint to be unoccupied and within the stated tile limit. Handle duration via a world-session clock with a chosen save and pause policy, keep one reachable safe return route, and display active changes on the map. Keep required roads valid with all arts off. Verify every art from a locked and unlocked account, interrupted movement, expiry while crossing and a save/load in each permanent state.

### W08 · Maw floors spawn beasts in sealed pockets and some floor builders erase miasma — P1 · Reproduced

From the Rift Anchor, cardinal flood fill on ground, miasma and gate tiles found 36 beast placements outside the reachable component across 480 generated floors. The lowest reachable share was 1,127 of 1,351 tiles (83.4%) on `maw_0_9` with seed `0`. All 480 samples exceeded the 70% area target, but that target alone does not protect individual spawns. Zones 4 and 6 generated zero miasma tiles in all 120 sampled cave floors because the cave generator rewrites the grid after the miasma pass. The lord is placed at a fixed central corridor coordinate and normal hunt foes inherit the boss flag at depth 10. [Maw layout and spawns](../../data/tianxuMaps.gd#L530) · [Cave rewrite](../../data/tianxuMaps.gd#L595) · [Hunt enemy template](../../data/tianxuWorld.gd#L109)

**Fix.** Shape and repair the floor before assigning encounters. Flood-fill from the guaranteed anchor with baseline abilities, preserve inaccessible islands as optional art routes, and choose critical spawns from valid reachable candidates only. Place miasma after shape and corridor processing, reserving a starter refuge and meaningful routes around it. Pick a lord arena with a path-distance target and a reachable fighting approach. Assign encounter kind from the spawned entity or explicit Quick Hunt selection. Build a deterministic seed regression using `0`, `20260403`, `-1`, `314159`, `8675309`, and `2147483647` across every explorable depth. Assert the anchor component, spawn reachability, hazard target range, and exactly one boss entity in a lord arena.

### W09 · Beast pursuit, floor clearing and respawn are tied to map reloads — P1 · Source and gap

All generated beasts start facing south. Each player step can freeze input while a detected beast moves along a greedy axis route, with no line-of-sight ray, sustained chase, stateful ambush, retreat, or return home. A player can be alerted across a barrier and a beast gives up at one blocked preferred step. Starting a hunt discards which side initiated it. Closing a Maw panel reloads its floor even when the map and tile match. Kills are marked using the encounter's start date, so a last-slot victory can regenerate the same beast when the new-day map reload occurs. Every depth-10 hunt can award lord clears/cores even when the map actor was a regular beast. [Pursuit and hunt start](../../controllers/gameController.gd#L945) · [Maw resume](../../controllers/gameController.gd#L330) · [Win and respawn data](../../controllers/tianxuCampaign.gd#L635)

**Fix.** Assign stable spawn records and encounter IDs that include entity role and start/finish date. Give visible actors idle, wander, alert, chase, return and defeated states. Use range plus line of sight and a bounded route that can choose a second axis. Let the player move during a timed chase and encode ambush priority in battle setup. Process the day rollover once and define when defeated entities return, including victories on the final slot. Preserve in-session positions or deliberately reset at a documented checkpoint. Separate regular kills, lord clears, first-clear reward and repeat rewards. Verify escape by running, different alert ranges, ambush order, no boss reward from a normal depth-10 actor, same-day reload and exactly one day-rollover refresh.

### W10 · Chunk streaming still rebuilds visible content synchronously — P2 · Source

The map window, prefetch and route generation run on the calling thread. A window rebuild recreates tile layers' contents, props and actors, while the campaign retains every loaded local `MapDef`. Props are also rescanned when any pickup flag changes. The world SubViewport updates continuously even while another full-screen view covers it. NPC pursuit can change an actor's facing or position and a recenter discards it. [Window creation](../../data/tianxuMaps.gd#L253) · [Map and NPC rebuild](../../controllers/gameController.gd#L443) · [Viewport setup](../../controllers/gameController.gd#L94) · [Prop rebuild](../../views/mapView.gd#L127)

**Fix.** Measure frame time, memory, visible NPC count, tiles updated and cold region generation. Keep the current chunk ring stable and incrementally attach/detach entering chunks. Compute deterministic terrain data ahead of use, then apply a bounded batch of scene changes on the main thread. Keep a capped local-map cache and persist small deltas for meaningful actors and props separately. Swap the viewport to on-demand or disabled behind opaque panels. Benchmark long travel across all dominions, repeated Maw entry/return and hundreds of pickup flags, with P95 transition and frame timings on the target desktop and handheld profile.

### W11 · World landmarks, props and authored geography remain sparse — P2 · Gap

Villages have the same crossroad theme and rows of lots; interior rooms are usually rectangular grass-backed boxes with one service actor. The map lacks themed campus layouts, memorials, weather states on props, meaningful directional signs, route branches, the Seal Wall's forts, interior furnishing layouts and the region-specific decorations in the asset checklist. Existing character and environment art can support a first authored slice. [City/village and interior generators](../../data/tianxuMaps.gd#L315) · [Seal Wall map boundary](../../data/tianxuMaps.gd#L224) · [Environment asset checklist](../environment_sprites.md)

**Fix.** Author a Starcut, Quietbrook and one pass slice with signposted routes, service interiors, one hidden hollow, a theme-specific village and one named Pillar memorial. Define fixed critical stamps and variable dressing slots, including neutral fallback pieces. Expand by biome slot matrices and village theme tags rather than making 48 full hand layouts. Give every included building a player-facing service, dialogue beat, map label or decorative classification. Add the Seal Wall as a dedicated layer and linked fort locations, with a coherent visual and travel relationship to the ending. Review doorway clearance, idle/walk occlusion, camera framing and actual asset fallback for every building type.

## 2. Quest offering, objectives, rewards and NPCs

### Q01 · Services are mainly capabilities of the Settlement panel — P1 · Source and gap

From any settlement or any interior, the general panel can offer shop stock, seclusion, tournament and Pillar audience. Four distinct NPC roles for shop, meditation, rest and sparring open the same view. School Hall in that view opens Deck, while only the field Instructor opens the actual offers. The Inn and Clinic do not offer a meaningful campaign rest or treatment flow. Dormitories, houses and the Library usually have no interaction. Village Talk accepts a dispatch immediately, while the menu's separate “Village Task” is a generic duel with an unrelated reward. [Service dispatch](../../controllers/gameController.gd#L1174) · [Settlement menu](../../controllers/tianxuCampaign.gd#L295) · [Interior roster](../../data/tianxuMaps.gd#L459)

**Fix.** Register each settlement service with an ID, operator, location, opening conditions, inventory and commands. Make tapping the NPC and activating its context prompt land on the same dedicated surface. Choose which convenience commands remain available remotely and label their source. For Task Givers, show the assignment, destination, reward, slot cost and Accept/Later before accepting, with a way to repeat the directions. Make Notice Boards list ready dispatches and confirm batch delivery with one reward line per quest. Give Pillar Hall act-specific conversation, the Inn an explicit rest/recovery policy, Library lore and the Sparring Ring a clear practice contract. Verify the same action through keyboard, mouse and any allowed menu path, including denied attempts from a village, world map or unrelated building.

### Q02 · Quest state is scattered and UI guidance lags the underlying state — P1 · Reproduced and source

Main progress draws a list of quest names and a single first blocker. Side states are inferred from unrelated integer counters, unlock flags and a dictionary just for dispatches. The tracker pins the first two entries by storage/order rules. `Q` goes to Main Quests while the tracker promises the full side list. After accepting Quietbrook's dispatch through Talk, the runtime tracker still showed “No active side quests” until the player reopened and closed a panel. Ready-to-turn-in instructions omit the school or capital in some branches. [Quest log and blockers](../../controllers/tianxuCampaign.gd#L218) · [Side objective text](../../controllers/tianxuCampaign.gd#L726) · [Tracker update and Q shortcut](../../controllers/gameController.gd#L434) · [Dialogue completion](../../controllers/gameController.gd#L1248) · [Tracker](../../views/questTracker.gd#L30)

**Fix.** Create quest definitions with stable ID, giver/claimant, location, prerequisite expressions, objective IDs, rewards, repeat policy and text. Persist one record per quest attempt with offered/active/ready/claimed state, objective counters and first completion time. Emit a single quest-state change after each transaction and bind both tracker and journal to it. Add Main, Side and Completed sections, pin/unpin, destination markers, exact amounts left and pending rewards. Resolve hidden objectives until the correct act. Derive giver markers and Notice Board counts from the same records. Migrate dispatch states, existing manual progress, flags and claimed rewards without duplicate payouts. Test accept/decline, completion, claim, tab switching, restarting from a save and pinning a third active quest.

### Q03 · Combat snapshots cannot prove many school objectives — P1 · Reproduced and source

The battle controller appends one snapshot only after a batch has finished. The quest reducer estimates consumption from a stack count falling, healing from net HP, shielded damage from the previous batch, and extra draws from a round-based estimate. It credits an evaded Basic Strike toward Spear's no-strike quest because that path emits `evaded` and the reducer detects only `damage`. Damage events mix pre-Shield amounts with other conventions, and events miss several resource changes. Pure-school rules accept universal cards by default, and the Sword 12-card check inspects played cards instead of validating the original loadout. Losses, successful actions in Echoes and finals, and travel changes run through separate paths. [Battle snapshots](../../controllers/battleController.gd#L276) · [Quest reducer](../../data/tianxuQuests.gd#L114) · [Evaded Basic Strike](../../rules/battleEngine.gd#L494)

**Fix.** Emit typed events from the combat engine for attempted/played cards, landed hits, HP/shield damage, prevented damage, actual heals by source, drain and gain before/after, stack applied/consumed/expired/cleansed with cause, explicit draw reason, and per-turn boundaries. Save opening deck, floor, foe tags, roster ID and winning side as encounter metadata. Reduce victory-based objectives from that event stream once under a stable encounter ID. Use the same reducer for asset-independent testing and optionally surface per-battle objective receipts. Test false positives (expired stack, fully blocked hit, evaded Strike, passive heal, ordinary draw) and true positives (two spend events in one fight, exact thresholds, actual cleanse, damage entirely before round 4). Decide separately whether attempt-based actions should count on loss and which story duels qualify.

### Q04 · Named school challenges and item objectives use generic substitutes — P1 · Reproduced and gap

Most named duels are a generic Instructor's Echo at the local school. The Sword spirit is not actually in Moonglass, Palm's Lotus Pond preparation is absent, and the Titan Trial is one normal duel. Thunder D2 is marked `field` and requires encounter metadata `manual == id`. Only `duel` entries receive an Instructor challenge button, leaving the normal Thunder D2 flow without a qualifying encounter. Several delivery and collection objectives increment from wins without their named item, location, claimant or distinct floor. [Objective catalog](../../data/tianxuQuests.gd#L4) · [Duel encounter construction](../../controllers/tianxuCampaign.gd#L567) · [Instructor branching](../../controllers/tianxuCampaign.gd#L1111)

**Fix.** Give each named challenger its own encounter asset with region, exact site, starting deck/pool or adaptive band, forced modifiers and a unique quest step. Add a local marker or a sanctioned Instructor teleport after acceptance. For collectible challenges, place the named quest token or node in the specified environment, use distinct IDs, and reserve possession/consumption for turn-in. Give Thunder D2 an explicit duel step and migration from any active zero-progress record. Publish one minimal obtainable loadout, quest route and acceptance test for every school. The school-by-school corrections in [section 8](#8-school-quest-correction-matrix) specify the individual predicates and content.

### Q05 · Reputation and village events give players little reason to explore — P2 · Source and gap

Across all villages, the ordinary reputation task is a one-time menu duel. The distinct dispatch gives stones only, per the current rule. City Tournaments are repeatable single matches but Reputation is granted once ever. Beast Tides select one random village when a 30-day boundary is crossed and the pending record is empty. Long seclusion skips intermediate opportunities and gives the selected event a new expiry measured from the actual return day. Two school manuals require a specific village's tide and currently depend on that global draw. Five tide waves are one duel each with a depth-based template. A lost wave resets the counter, and a missed tide disables the village stage pill until recovery. Market Day, yearly rites, unique tournament brackets and escort/fetch/find task templates are missing. [Settlement tasks](../../controllers/tianxuCampaign.gd#L295) · [Tide scheduler and roster](../../controllers/tianxuCampaign.gd#L487) · [Village Dispatches](../mechanics.md#village-dispatches) · [Event specification](../world_building.md#18-world-events)

**Fix.** Use a seeded calendar with absolute occurrence IDs, start/end days and a ledger of applied effects. Decide how long time skips resolve missed events and show a digest on waking. Assign three complementary village task types per dominion, keep dispatch payout unchanged, and place repeatable rewards on explicit cooldowns. Build a three-match tournament with saved bracket progress, defined prize/reputation windows and known recovery. For Lancewatch and Cairnwatch, schedule a quest-specific defense on acceptance or expose a reliable local challenge. Give tide waves encounter tags, readable previews, a loss rule, and shop fallback. Test multiple calendar boundaries crossed at once, exact expiry, unfinished bracket reloads, and max Reputation for every school with the advertised tasks.

### Q06 · NPC identity, schedules and dialogue lack story context — P2 · Source and gap

Generated residents use a small fixed name formula and largely repeat two location/sect lines. Story characters are defined in data, but the Pillar Hall always spawns the named Pillar, including the player's mentor after the prologue says they died. The generator assigns `portrait_serial`, yet `NpcActor.configure` uses a role/ID fallback and never reads it, so the guaranteed portrait coverage comment is not enforced. There are no scheduled jobs, quest/reputation/weather dialogue priorities, repeat suppression, resident injuries/clinic recovery or gatekeeper reactions. [Town NPCs](../../data/tianxuMaps.gd#L420) · [Pillar Hall population](../../data/tianxuMaps.gd#L477) · [NPC setup](../../actors/npcActor.gd#L25) · [NPC requirements](../world_building.md#14-npc-generation)

**Fix.** Keep fixed story actors in an authored roster keyed by identity, with role changes and visitable locations driven by story state. Add schedule slots, home/work route and fallback service hours for generic roles. Give dialogue a priority list from active quest to event, rumor, reputation, weather, job and signature, with a small recent-dialogue memory. Use a real sprite/portrait identity map or remove unused generated assignment once the asset mapping has equivalent coverage. Persist only meaningful deviations. Verify the home mentor never reappears in person after the prologue, while other Pillars retain their intended roles, and check NPC job positions and the ability to turn in required quests in every slot.

**Current playtest.** Towns use fixed outdoor posts and indoor households. Gate wardens, instructors, market stewards and gardeners are placed near the locations their dialogue describes. The map suite checks spacing and access. NPC schedules and story-driven replacements remain open. [Current population rules](../world_building.md#14-npc-generation)

### Q07 · Duelists track dates but lack an identity and challenge lifecycle — P2 · Source and gap

Field duelists scale from the player at the instant of battle. Their only saved data is a rematch eligibility day on victory. Their starting facing derives from the same default and can reset when a chunk rebuilds. Pass challengers use the first biome from either direction, and a sight encounter opens a question followed by an automatic duel. There are no authored ranks, persisted first-meeting level, distinct rematch rewards or tiered approach dialogue. [Duelist sight and construction](../../controllers/gameController.gd#L899) · [Rematch date write](../../controllers/tianxuCampaign.gd#L661) · [Duelist specification](../world_building.md#16-duelists-and-encounters)

**Fix.** Give each duelist a stable route/patrol ID, rank, home facing and first-encounter stage snapshot. Track last resolution, rematch count and eligible day independently. Use an explicit combat prompt when a challenge is intended to be optional, or visually advertise mandatory sight lanes in advance. Apply deterministic new genomes and a documented reward bonus on rematches. Verify facing from both pass ends, terrain-blocked sight, varied ranks, retreat, loss respawn and the day-seven rematch after loading.

## 3. Campaign progression, time, economy and story

### S01 · Harvest Day does not take control when the path is undecided — P0 · Reproduced

At the Half Step with no path selected, `_after_action` sets `_section` and `_message`, then renders without revealing the campaign panel or requesting it. In the runtime probe, the hub stayed hidden and the controller remained in overworld state at zero days. Other code branches can still spend time, and upcoming state changes depend on whether the caller already had the hub visible. A second probe resolved a final loss on the last slot before the deadline and immediately reopened the final, with zero days left and a blank result. The loss branch tests the pre-duel day count, then `_after_action` starts the final when a path is chosen. [Deadline logic](../../controllers/tianxuCampaign.gd#L198) · [Final loss resolution](../../controllers/tianxuCampaign.gd#L674)

**Fix.** Centralize calendar advancement and deadline transitions in one domain operation. Record `open`, `due`, `final_in_progress` and terminal outcomes once. A due Half-Step save with no path opens a mandatory choice panel and suspends world actions. With a choice, enqueue exactly one final encounter. Define a uniform tie rule when a final action lands on the deadline, including an attempted stage breakthrough, travel arrival, ordinary victory, final defeat and a seclusion whose duration exceeds remaining time. Apply warnings once per threshold, aggregate skipped thresholds, and stop crediting actions after the terminal transition. Test zero/one day remaining in all three slots, after Continue, at a pass, inside a battle, at seclusion confirmation and in Sovereign Mode.

```mermaid
stateDiagram-v2
    [*] --> Running
    Running --> Harvested: Deadline before the Half Step
    Running --> AwaitingPath: Deadline at Half Step with no path
    Running --> FinalInProgress: Enter the gate or deadline with path
    AwaitingPath --> FinalInProgress: Confirm path
    FinalInProgress --> Running: Defeat with time remaining
    FinalInProgress --> Harvested: Defeat at the deadline
    FinalInProgress --> StoryEnding: Bind or Obey victory
    FinalInProgress --> Sovereign: Defy victory
```

### S02 · Broad quest-log access substitutes for real realm chains and maps — P1 · Source and gap

Most prerequisites are inventory, an audience flag or a seclusion flag. Five gates reuse a generic expedition button that ignores normal zone/depth gating by design. The interface neither explains this exception as a scripted permission nor names the exact permanently unlocked depth. The final step sets its marker before time advancement, and after this step the prompt can be opened via the quest tab from another settlement. Ascension Maps are preview grids in a dialog, with no playable entry, Echo actor interaction or return portal. `_win_echo` recomputes costs from the current choice rather than committing the prepared encounter's quoted requirements. [Realm chain and offers](../../controllers/tianxuCampaign.gd#L790) · [Ascension preview](../../controllers/tianxuCampaign.gd#L925) · [Breakthrough rules](../mechanics.md#9-breakthrough-prompt-and-ascension-map)

**Fix.** Implement each gate as a series of typed steps with source NPC, activity, progress, location and paid/kept requirements. Provide an explicit restricted expedition token for any next-zone gate material and decide whether it counts as an ordinary floor clear. At prep, lock a validation ticket containing the realm, selected path, required item IDs/counts and origin coordinate. Show cancel/reopen from the altar or log as agreed. Physically enter a small bespoke Ascension Map, play a short line from the Echo, and resolve the duel once. On victory, apply materials, realm, stat perk, flags and valid loadout together. On loss, preserve materials and put the player at the proper return point with the cooldown. Verify cancellation, changed choice, exact bag shortages, deadline crossings, loss and retry for each gate.

| Target realm | Gate-specific implementation and acceptance check |
|---|---|
| 2 · Foundation | Use Alchemist and Pillar contacts. Present Mortal/Earthly/Heavenly costs up front with collectible sources, stable Essence selections and previews of the 3/6/10% modifier. Keep the seven-day Still Water step. Check insufficient Essence types and materials preserved after defeat. |
| 3 · Crystal Condensation | Assign four treasures to sanctioned Zone 2/3 sources. Distinguish the Alchemist's brewing prerequisite from final consumption and explain affinity's school requirement. Show attunement in combat details. Test claim, crafting, affinity when a secondary school changes, and four treasures consumed once. |
| 4 · Golden Core | Expose per-grade treasure/orb requirements and resulting Max Qi. Script the home-school vote, acting-head role transition and Lantern Network tutorial. Verify access requires a visited destination and charges one slot. |
| 5 · Nascent Soul | Give Earth/Heaven auras distinct source IDs, script the Council warning and Divine unlock explanation, and name the chosen Soul and prerequisites with gain previews. Check aura source, path preview and Divine eligibility. |
| 6 · Spirit Severing | Make Ironhide, Rushing Spirit and Fangspine distinct quest instances with unique clear flags and visible rules. Ordinary Zone 6 boss kills and repeated victories against one trial do not substitute for all three. Make the third-school unlock actionable and test each spirit's actual effect. |
| 7 · Dao Comprehension | Tag fragments by archive set or matching school, unlock a physical Silent Scribe encounter and grant the chosen school passive. Check mixed fragments, matching sets, recruitment or switch behavior and the Archive's story state. |
| 8 · Void Refinement | Place the relic/reveal at an authored scene with a persisted journal entry and visible +8% stat pair comparison. Give the Empty Sovereign its own encounter definition and verify the second Divine slot. |
| 9 · Ascension | Resolve the Seed Echo against the player's school identity, show the mentor's empty Lantern before the choice and route the player to the Harvest Gate. Check that final path choices and deadlines work from a real save and normal UI flow. |

### S03 · The prologue and act beats skip the world state they describe — P1 · Source and gap

The prologue marks completion and starts the clock in `_ready` before the lines play. The opening is a dialogue block with one speaker name and can be dismissed. Its described tide, mentor loss and aftermath make no visible change. Act summaries arrive as panel copy or journal entries, and section-dependent truncation hides some multi-line messages. Skarn is a regular Depth Lord entry without the eastern-village story attack. Ravak's offer, Scribe discovery, the mentor's letter, and the final choice largely use summaries and flags. [Prologue initialization](../../controllers/tianxuCampaign.gd#L74) · [Prologue and act text](../../data/tianxuWorld.gd#L79) · [Story acts](../story.md#4-player-safe-chapter-map)

**Fix.** Author a short staged prologue at the selected school's Rift Gate with speaker IDs, mentor art, one playable lesson and a visual aftermath. Start the 30-year clock at the revelation and record that marker once when skipping or resuming. Trigger act beats after a safe return from each gate, including the visitor invitation and optional first tide, acting-head ceremony and Skarn attack, Council summons, Ravak's offer, Archive scene, relic reveal and the Lantern relighting. Update the local roster, landmarks and dialogue after each beat. Save scene checkpoints and offer journal replay with earned milestones only. Start multiple schools, interrupt or skip scenes where allowed, resume from each checkpoint, and check speaker, time, map state and quest unlock after every beat.

### S04 · Final battles and Sovereign free roam have partial state — P1 · Source and gap

The Harvest Gate starts from a menu and never enters the generated Throne Maw. Defy's phase change constructs a new battle, carries current HP and an assist round offset, and resets Qi, hand, cooldowns, statuses, shields, turn count and battle history. This can alter opening-hand rules and Wrath timing. Obey uses starter techniques from three schools. Sovereign B(28) applies, but standard realm fields remain, the overworld still uses `_days_left` for red tint, and same-screen stat/reward text can present the old stage assumptions. [Final battle and transition](../../controllers/tianxuCampaign.gd#L619) · [Ending resolution](../../controllers/tianxuCampaign.gd#L1006) · [Overworld tint](../../controllers/gameController.gd#L531) · [Final mechanics](../mechanics.md#12-endings-and-final-battles)

**Fix.** Add an authored Harvest Gate and final-act Throne route with deliberate unlock conditions. Use one shared encounter definition per ending for campaign and exhibition, with named phases, selected school identities and reproducible genome IDs. For Defy, specify the phase policy for each resource, then implement the enemy transformation inside the same battle session and keep a continuous round/history unless the accepted design intentionally resets them. Show Pillar Assist once at the stated round, even across phases, with a preview and valid selection. Consolidate Sovereign as an explicit unlocked mode with no deadline tint, current realm label, available activities and valid saves. Verify fourth ending, three victories, final loss/retry on both sides of deadline, phase 2 at 60% HP and a Sovereign save/load.

### S05 · Progression incentives and reward sources need a campaign-specific model — P1 · Source and design gap

At stage 1, an equal-stage campaign win gives 21 XP with Heartmark and the bar takes 1,200, so a fight-only character needs 58 such wins for the first bar. Thirty-day seclusion gives 504 XP and ninety-day seclusion offers 1,512 before the bottleneck cap. Meditation charges even at a bottleneck and its message uses base/fatigue XP before Heartmark and the cap. Breakthrough retries start at 70% and cost both items and XP, with campaign stone rewards and pill prices rising linearly by stage. The pacing test measures a separate legacy estimate. Campaign duel resolution restores the player's HP to full on wins and losses, so the clinic and healing economy lack an explicit purpose. [Campaign reward formula](../../controllers/tianxuCampaign.gd#L635) · [XP and time rules](../../controllers/cultivationController.gd#L37) · [Config pacing and economy](../../data/config.gd#L100) · [Pacing spec](../mechanics.md#4-time-and-the-great-breach)

**Fix.** Instrument rewards and time per stage and act before changing values. Model fight-first, travel-first, seclusion-first and high-loss runs. Record elapsed campaign days and real-play minutes separately. Tune XP, stone availability and materials so a player can do a purposeful mix of challenges and rest, with clear bottleneck forecasts and a way to recover from a broke state. Define Rest, Clinic and incidental post-battle healing with one campaign policy. Show actual credited XP, capped XP, expected post-seclusion balance and projected days left. Validate the target median of 6–10 years and 95th percentile near 20 years on representative mixed routes, with real navigation, mastery and loss rates measured separately.

### S06 · Generic loot and relics interrupt the gather-and-craft loop — P2 · Source and gap

Maw rewards use global win count to select rotating Essence and one generic treasure. Soul aura and Dao fragments are generic items. A guaranteed comprehension roll can pick a card that is already capped, and can include the universal shield. World duels use a separate reward branch without a comprehension drop. World gathering creates one daily spirit herb using a coordinate flag, but herbs lack an organized pill recipe and most specified ore, seeds, springs, caches, chests and yield variations are absent. [Maw reward code](../../controllers/tianxuCampaign.gd#L684) · [Legacy comprehension](../../controllers/battleController.gd#L323) · [Herb gathering](../../controllers/gameController.gd#L1049) · [Resource specification](../world_building.md#19-items-nodes-and-treasure-placement)

**Fix.** Define shared loot pools by encounter, tier, entity and zone, with first-clear and repeat scopes. Filter known-at-cap, unauthorized tier and disallowed IDs before a distinct-card comprehension roll. Tell the player when nothing eligible remains and account for manual quest unlock separately. Add time-based harvest nodes, permanent caches, weighted chests and active-quest items with stable IDs, contextual reveal and depletion art. Ship a small recipe set that turns herbs into stage pill alternatives, plus specific sources for Essences, Mountain Stones, Spirit Seeds, Lightning Stones and Wind Spirits. Verify distribution from seeded drops, full collections, expected daily depletion/refresh, and multiple same-day save/load cycles.

### S07 · Calendar presentation and day rollover use separate rules — P2 · Source and gap

The day counter advances through the slots, `month` uses fixed 30-day rolls, while seasons and Harvest use 365-day years. The time string can show zero years and 12 months with days left. Advancing 365 days loops through 1,095 slot updates and emits intermediate signals, but most presentation and event logic updates separately once the action completes. The night camp, scheduled NPC relocation, event fade and seclusion montage are absent. A long seclusion warning can be buried alongside stale previous UI feedback. [Time mutation](../../controllers/cultivationController.gd#L11) · [Campaign clock format](../../controllers/tianxuCampaign.gd#L223) · [Seasons](../../controllers/gameController.gd#L535) · [Time-of-day requirements](../world_building.md#17-time-day-seasons-and-weather)

**Fix.** Store a single absolute day and slot, then derive dates and intervals using one explicitly chosen in-world calendar. If months remain uniformly 30 days, display the deadline as years and days or define how the five remaining days are named. Advance in one transaction and enumerate only real scheduled event/deadline boundaries. Emit one state update and an event digest, with transition scenes allowed to skip for repeat actions. Verify month and year wrap, every season boundary, fatigue resets, evening in a pass or Maw, and the same final state for many single actions versus a time skip where their semantics match.

## 4. Combat, decks, and school mechanics

### C01 · Two Sword stack systems disagree — P1 · Reproduced

Starter Sword cards use separate `bleed_stacks` and `intent_stacks` integers. Newer Sword techniques consume only timed stacks in `statuses`, but tick damage, some buffs, icons and quest snapshots combine both sets. The probe used Intent Release with six starter and two timed stacks and it left all six starter stacks. Phantom Blade Rain left six starter Bleed stacks unchanged. The DoT countdown decrements the starter field, while timed stacks expire on their own timer. Players learn one mechanic from starters and see another on their Specials. [Legacy and school card execution](../../rules/battleEngine.gd#L340) · [School spenders](../../rules/schoolCombat.gd#L89) · [Starter Sword data](../../services/cardDatabase.gd#L60)

**Fix.** Move Sword starter effects onto the same typed status model as advanced Sword cards. Preserve each tutorial card's current base power, hit count, cost and cooldown while deciding one stack cap, decay and duration for each status. Have all spenders, cleanses and multipliers read the same mutation functions. Emit the exact amount and source on consumption. Test solely starter-generated stacks, capped stacks, expiry, shield/evade cases and quests that use the consumption count. Keep legacy tutorial combat fixtures by expected outcomes, with targeted updates for the intentionally unified durations.

### C02 · Shield retention, opening buffs and turn ordering need a single contract — P1 · Reproduced and source

Earth multiplies Shield by `0.25` at turn start and retains one quarter; the notes describe Earth losing 25%. In the probe 100 Shield became 25. The Ironhide trial grants 10% Shield in the initial state and the enemy's first turn halves whatever remains; the opening 2,351 became 1,175 with no intervening damage. Clear Spirit gives first-round Qi at turn start and again at End Turn, while current mechanics specifically describe the End Turn bonus. Duration ticks happen at End Turn, Wrath precedes Shield/Qi and DoT processing, and normal DoT gets only an aggregate damage event. These orderings materially affect tactics. [Start turn](../../rules/battleEngine.gd#L113) · [End Turn](../../rules/battleEngine.gd#L541) · [Spirit trial config](../../controllers/tianxuCampaign.gd#L477) · [Original combat notes](original_design_notes.md#3-combat-rules)

**Fix.** Put the agreed effects in an explicit phase table, including battle-opening buffs, Wrath, cooldown expiry, DoT timing, Shield retained, regen, drain, start draw, play, End Turn recovery and status expiry. Use a named retained fraction for Earth, and place Ironhide's modifier on the intended branch and timing. Decide whether Clear Spirit owns a single bonus or two independent bonuses and update the current rules and UI accordingly. Emit per-phase events, then add table cases for first turn, stacked Freeze/Sluggish/Seal, Ward decay, death at Wrath, and an opening Shield both before and after the first enemy action.

### C03 · Card timing rules produce hard-to-explain dead cards — P1 · Reproduced and source

At turn start, the play limit is capped to the opening hand size. A probe started with only Wind Walk, drew Cutting Gust from it and could not play the new card despite enough Qi. That is consistent with a strict opening-hand cap, but disadvantages draw effects and conflicts with an intuitive reading of “plays remaining.” Divine exhaustion is keyed by card ID, so two legal copies of the same Divine share one lifetime cast. The exhausted copy can remain in hand and block draw space. A D1/D2 with an initial cooldown is visible as soon as drawn without a clear usable-round or one-use indicator. [Play cap and legal action](../../rules/battleEngine.gd#L213) · [Exhaust handling](../../rules/battleEngine.gd#L312) · [Divine limit](../../rules/deckRules.gd#L46)

**Fix.** Decide whether draw effects can increase effective plays to the six-card/status limit. If they can, enforce play count and current hand separately and show why a card is unavailable. If the opening-hand rule is intentional, surface it and test low-hand Wind and Divines. Choose per-instance exhaustion or one cast per technique. For one cast per technique, reject duplicate Divines at deck validation or move unused duplicates to a clearly labeled inactive zone. Show distinct insufficient Qi, initial cooldown, active cooldown, exhausted and action-cap reasons. Cover draws into an empty hand, same-ID cooldowns, a legal second different Divine, duplicate handling and both agents' legality checks.

### C04 · Generic school formulas hide card-specific behavior — P1 · Source and gap

The 144 named cards load, but repeated templates bundle school differences into a few conditions. Detonator fallback power and hit count are changed at resolution, S6 power often multiplies after adding stacks, Finger can drain Qi outside the generic card description, and Shield swapping is a special case. Basic Strike and starter Sword/legacy damage skip several modifiers that school attacks apply, including Stone Skin/Rend, Frost and Shock. One common Shock path clears stacks in `_hit` on a normal hit any school lands, rather than tying the consumption to a documented source. Fist's S6 spends Shield then can generate it back from its own damage. A lethal card returns before many secondary effects. [Card definitions](../../data/schoolCards.gd#L20) · [School passives and damage](../../rules/schoolCombat.gd#L89) · [Legacy and Basic Strike path](../../rules/battleEngine.gd#L351)

**Fix.** Separate agreed universal resolution stages from explicit per-card effect components and school passives. Define eligible sources for each modifier and when a card's attack ends on lethal damage. For each of the 144 cards, document fixed values and conditional formulas, timing, target and actual blocked/HP amount. Generate descriptions from the same data used by the resolver and use the same rule set in simulation. Add one fixture per card and matchup properties for neutral/advantage/disadvantage ring attacks, true damage with Shield, caps across multi-hit, Basic Strike under statuses and school-specific cooldown/finisher interactions.

### C05 · The budget estimator covers configured fields and misses resolved effects — P2 · Source

A probe of the school-effect definitions found no configured loadout above the in-code allowance after `PowerBudget.fit`. That check uses a three-stack proxy and omits real passive effects, several hard-coded branches and live upgrades. The calculator can trim only direct power, and its generated plain-card text is mechanical rather than card-specific. No test proves that the effective risk/reward of comparable slots sits within target. [Budget calculation](../../rules/powerBudget.gd#L7) · [In-battle upgrades](../../controllers/battleController.gd#L124) · [Resolved effects](../../rules/schoolCombat.gd#L89)

**Fix.** Keep the cheap static allowance check as a content health gate. Add resolved-effect accounting for expected stack cases, passive contribution, unavoidable HP cost, Shield interaction, stack expiry and opportunity cost. Run min, typical and cap states per card, with separate budgets for +1/+2/+3 upgrades. Surface under-budget and over-budget rows in a deterministic balance report for author review. Track excess after the clamp and test zero-power utility effects independently so they cannot be hidden by trimming attack power.

### C06 · Deck edits and realm changes can commit invalid loadouts — P1 · Reproduced and source

The campaign can remove all cards in-place. Equipping checks size, copy limits and unlock state, but battle startup only warns for `DeckRules` failures and proceeds. The legacy menu can also knowingly create an undersized deck. The campaign's `_win_echo` fills the larger deck with extra starter copies without checking ownership. In a controlled reduced-collection save state with one Twin Gleam owned, the first Echo's victory advanced the deck to two Twin Gleams equipped. Claim state, school slots, ownership, defensive/finisher requirements and unlock state are validated in separate places. Campaign school slots are filled on first equip and are never freed or swapped through the story deck panel, even after unequipping every card from that school. Campaign cooldown selection is absent while the legacy menu has it. [Campaign realm and deck editor](../../controllers/tianxuCampaign.gd#L962) · [Battle entry](../../controllers/battleController.gd#L64) · [Deck validation](../../rules/deckRules.gd#L8) · [Legacy editor](../../controllers/gameController.gd#L1347)

**Fix.** Centralize contextual loadout validation with capacity, actual ownership, quest licenses, distinct schools, per-ID copies, Divines, low-cost/defense/finisher and relevant synergy rules. Use a draft with Apply and Revert plus inline error rows. Keep a separate locked-in deck during edits. Offer a legal default and a repair preview at new realm, load and battle preparation. Fill only from eligible owned cards or grant explicit listed starter copies before filling. Add safe secondary/tertiary school replacement when no equipped cards rely on the slot. Make the cooldown perk explicit if retained in Story. Verify all 108 school/realm starter templates, invalid drafts, a migrated save, a depleted starter collection, two-school replacement and player-versus-NPC validation rules.

### C07 · The battle UI and end-of-battle flow obscure rule feedback — P1 · Source

Hand rendering binds base `CardDef` data while the controller scales a duplicate for player upgrades at first use. Card faces display unmodified Qi even under Buffet, and generic text omits condition-specific predictions. The battle controller resolves a full batch before the animation loop, so it renders the current final state for all entries in the batch. Campaign battles hide the battle screen immediately after resolution and the phase change clears history; there is no durable result page for loot, progress, events and time. Player quit/concede and replay are absent in Story. [Rendering inputs](../../views/battleScreen.gd#L450) · [Card numbers](../../views/cardView.gd#L102) · [Upgrade and event playback](../../controllers/battleController.gd#L124) · [Campaign finish](../../controllers/battleController.gd#L344)

**Fix.** Pass a combat read model with base and effective cost, runtime Power and cooldown state, upgraded level and a legal-action reason. Attach readable narration to the typed events from Q03, animate event snapshots or genuine deltas and allow reduced-motion/fast-forward. Show a post-fight summary with each reward and quest increment, exact time, loss consequences, retry and history. If conceding is supported, resolve it as a single documented outcome and preserve its checkpoint. Verify upgraded previews, health and shield progression across multi-hit, reactive status changes, instant/slow animation and loss/quit from both story and exhibitions.

### C08 · Spirit, Dao, stat investment and enemy power need intentional values — P2 · Gap and decision

Campaign setup offers four presets, and story choices implement a few stat changes and a generic first-school-card Dao gain. There is no full stat-share editor, authored twelve-school passive table, per-encounter combat budget coverage, or player-facing permanent-bonus sheet. Mystic's advertised stronger regeneration and the Heartmark formula can be inspected only partly from the UI. Spirit trials' placeholder variants and player/AI asymmetry make the choices hard to compare. [Profile stats](../../models/playerProfile.gd#L127) · [Dao logic](../../rules/schoolCombat.gd#L160) · [Spirit implementation](../../rules/battleEngine.gd#L155) · [Remaining design work](../mechanics.md#14-values-to-playtest)

**Fix.** Publish the intended stat-investment UI scope. If free allocation is supported, enforce the bounded shares and total with presets as defaults and show before/after HP, ATK, DEF, regen and Max Qi. Provide exact rules and tooltips for the three spirits and twelve Dao paths, with clear triggers and priorities against other passives. Apply player and monster stat calculations through the same typed combatant factory, using configurable exceptions. Verify across every stage, cap, school, spirit and path, including same-save respec limits and an equivalent enemy/player comparison.

## 5. Save, recovery, and mode boundaries

### P01 · Ending recovery reloads the profile and leaves the previous world running — P0 · Reproduced

`Load Last Save` restores the profile in-place and rerenders the open hub. It does not replace the generator, map cache, actors, pending transitions, selections or RNG initialization. Continuing from the title reconstructs those pieces. A probe saved a Story with seed `20260403`, ended a new Story with seed `991122`, then used the visible recovery button. The saved profile reported `20260403` and the live generator still reported `991122`. Restored `walk_map` and local position may then be applied to the wrong generated settlement, Maw floor or existing streamed window. [Ending recovery](../../controllers/tianxuCampaign.gd#L218) · [Normal campaign load](../../controllers/gameController.gd#L254)

**Fix.** Route both Continue and ending recovery through one `load campaign session` operation. Decode and validate into a temporary profile, create or restore the matching generator, resolve location and world positions, and swap the completed session after the transition succeeds. Clear click paths, dialogue callbacks, active encounters, temporary world state and stale UI focus during the swap. Reconstruct the applicable end/deadline state. Test recovery from an active run over a different seed and school for saves in the city, an interior, the mainland, both ends of a pass and a Maw floor.

### P02 · One direct-write save slot covers both Story and Hamlet — P0 · Source

Story and Playtest both write the same `user://save.json`. A write opens the path in truncate mode, reports success after `store_string` and does not keep a backup. Continue has no mode or slot summary and checks the version number rather than the shape of nested values, valid IDs or safe arrival coordinates. A matching version can admit malformed or stale content that fails later in world generation or quest rendering. Older unsupported versions simply disable Continue. There is no confirmation before replacing an existing run, and title exit has no unsaved-changes check. [Save path](../../data/config.gd#L4) · [Save and validation](../../services/saveService.gd#L22) · [Profile decoding](../../models/playerProfile.gd#L335) · [New Story and Continue](../../controllers/gameController.gd#L246)

**Fix.** Introduce per-mode slots with metadata (school, realm, location, played date and campaign seed), explicit replace confirmation, one recoverable backup and a safe save pipeline. Serialize to a sibling temp file, check write/readback, preserve the previous version and commit using a replacement strategy verified on the target platform. Load with per-version schema migrations, validation of maps/catalogs, nested types and numeric ranges, and a warning plus recovery action for an invalid save. Keep the old slot readable and import it by mode into the appropriate new slot once. Choose autosave checkpoints and manual save rules without overwriting the last safe pre-Harvest point. Simulate interruption before and after replace, corrupted/older/missing values, aliasing with a legacy save and exiting the title with unsaved changes.

### P03 · Seeded generation and repeatable campaign outcomes have different scopes — P1 · Source

The saved world seed recreates geometry, while the campaign RNG starts from `DEFAULT_GAME_SEED + total_days`. The overworld controller seeds from system time, and the battle stream shares RNG with campaign loot/progression; save/load does not preserve its position. Frost and actor changes may be transient, and duplicate saved values such as `harvest_days_left` and `highest_zone` can drift from authoritative calculations. Saves contain no generation version for future changes to placement constants or seeds. `Continue` checks local position bounds and some default values but does not validate actual walkability or canonical portal identity. [RNG setup](../../controllers/gameController.gd#L72) · [Campaign RNG and save](../../controllers/tianxuCampaign.gd#L36) · [Continue placement](../../controllers/gameController.gd#L274) · [World stream](../../data/tianxuMaps.gd#L68)

**Fix.** Separate persistent geometry, world event rolls, per-encounter rolls, loot and presentation streams. Use deterministic child seeds or save stream state and stable counters for each scope. Version map generation and keep a migration policy for old seed coordinates, retired tiles and renamed quest IDs. Persist stable IDs plus globally meaningful coordinates for walking maps, derive duplicate UI fields, and find the nearest safe tile or canonical portal when restoring invalid positions. Verify initial and resumed collision, world-map coordinates, same-seed generation across load order and chosen save/replay outcomes through day rollover.

### P04 · Boss rematches and trials reconstruct different versions of campaign fights — P1 · Source

The roster reconstructs Depth Lords with roll zero even if a campaign victory used another roll. The exhibition Avatar uses a fixed Blade/Spear/Fist roster while the campaign selects three eligible schools. Phase two starts through a new controller with a fresh fixed seed. Campaign rematches copy a profile, then erase its `campaign` dictionary to enter Arena behavior. That removes Heartmark and the Sovereign stage 28 calculation, so a saved Sovereign is downgraded to the stored Ascension Early stage for combat. Final win unlocks persist immediately, while Echo and Depth Lord rematches depend on manual campaign save. Screen copy always reads “Back to Arena” for boss matches. [Boss roster and replay construction](../../views/bossDuelsScreen.gd#L51) · [Profile stage and Heartmark](../../models/playerProfile.gd#L117) · [Campaign ending unlock](../../controllers/tianxuCampaign.gd#L1043)

**Fix.** Make exhibition rewards a battle mode property. Build player combatants from a read-only snapshot that preserves campaign stats and known progress while disabling mutations. Record stable boss template ID, phase rules, realized roster/roll and victory under a chosen persistent unlock policy. Provide separate clearly labeled exact rematch and standardized trial configurations if both are useful. Use the same final encounter asset and define which perks and cards trials grant automatically. Verify a saved Sovereign, first-time unlocks, previously unlocked finals, a lord reached through exploration and a two-phase exhibition with zero campaign rewards.

### P05 · Legacy preview rules need an explicit sandbox boundary — P2 · Source and gap

The Hamlet preview uses different XP, materials, respawn and stat defaults and another path for class unlocks. Its Hall serves all eight guardian duels, the market only sells basic pills, and ending selection is a flag in the menu. On reaching Ascension Early through normal preview progression, the Cultivation tab offers endings and no further stage-breakthrough command. Some NPC lines still call the player a Sword disciple even when the title allows other schools. The mode shares the save and several UI assumptions with Story. [Preview setup](../../controllers/gameController.gd#L394) · [Preview gate rules](../../controllers/cultivationController.gd#L127) · [Legacy Cultivation tab](../../views/menuScreen.gd#L183) · [Hamlet dialogue](../../data/worldCatalog.gd#L151)

**Fix.** Treat Playtest as a named sandbox with its own saves and scenario presets. Separate shared combat rules from campaign-specific reward/time services and keep deliberate preview shortcuts documented. Decide whether normal preview progression should include Ascension Mid/Late and make the stage and ending buttons follow that rule. Use school-aware dialogue. Add an objective and return-to-title function for each scenario. If the preview is internal only, keep its test fixtures accessible through a dedicated playtest entry. Verify preview loadout, endings, unlocks and saves leave the campaign intact.

## 6. Interface, accessibility, and presentation

### U01 · Campaign navigation and input lack one consistent state machine — P1 · Source and gap

Escape in campaign panel calls `_resume_campaign_walk`, which refuses while the battle is visible but can resume a regular panel. It is handled as unhandled input, so focused UI controls and native dialogs can consume the same action. Right-click behavior depends on game state and will not dismiss mandatory-duelist dialogue. Tile-step callbacks can still run after a panel opens mid-step. Touch controls contain only movement, run and interact buttons. Campaign log, deck, bag, map and menu have no equivalent on-screen shortcut, and ordinary buttons are built around mouse-down/up without an explicit multi-touch or lost-focus release policy. [Input routes](../../controllers/gameController.gd#L555) · [Panel resume](../../controllers/gameController.gd#L330) · [Touch controls](../../views/touchControls.gd#L4)

**Fix.** Establish state-owned Cancel/Confirm/Navigation actions with central modal ordering, focus restoration and a transition token shared with asynchronous actor motion. Suspend interaction resolution while a modal or battle owns the world. Give touch players a menu and explicit map/quest/deck navigation, and use touch input that tracks simultaneous fingers and releases on blur. Make controller bindings configurable alongside keyboard bindings. Add an input matrix for mouse, keyboard, gamepad and touch, including opening a panel mid-tween, Escape with a focused control, pause/dismiss behavior and modal return.

### U02 · Overworld and title screens omit information promised by the design — P1 · Source and gap

The location display shows biome/weather/time/slots plus “M Map,” but there is no always-visible Realm/XP/clock display or map with player location. Prompts cover a Rift Gate, herb and NPC name, while doors, pickups, blocked field skills, required tools and depletion are often silent. New Story documents a robe choice, but the title screen has no selector, `story_appearance()` always returns 0, and gameplay always loads the same player sprite key. The seed box silently treats malformed input as random on the Story path, unlike Arena validation. [Overworld HUD](../../controllers/gameController.gd#L490) · [Story title controls](../../views/titleScreen.gd#L74) · [Appearance getter](../../views/titleScreen.gd#L156) · [World seed handling](../../controllers/gameController.gd#L246)

**Fix.** Present realm/stage, XP and bottleneck, Harvest time, current slot, and a route-aware Town Map with the existing Maw depth tab. Include named doors, quest targets, locked skill requirements, selected art and depletion in the contextual prompt. Wire appearance choice and preview into the portrait, sprite frames and save, or explicitly document one appearance for the playtest. Validate seeds with clear empty-input behavior and show the resolved seed in the session. Keep full text accessible at 16:9, narrow, tall and touchscreen breakpoints. Verify invalid/empty/extreme seeds, every choice, active/sealed gates and loading an appearance from an older profile.

### U03 · Battle, deck and journal controls rebuild frequently and focus is fragile — P2 · Source and gap

Campaign sections recreate their whole scrolling list on updates. Battle hand nodes are recreated when entries change, so keyboard focus and inspected card identity are fragile as cards move. Status details depend primarily on hover; card tooltips can get long, small card text trims to three lines, and player play count uses one shared counter even on the enemy turn. Dialogues offer a keyboard shortcut, but the Continue button itself opts out of focus. Card names have accessibility labels, while keyboard/controller flow is not tested across all screens. [Campaign list rebuild](../../controllers/tianxuCampaign.gd#L218) · [Battle hand and status controls](../../views/battleScreen.gd#L450) · [Card label bounds](../../views/cardView.gd#L180) · [Dialogue UI](../../views/dialogueBox.gd#L20)

**Fix.** Use reusable list rows keyed by record/card instance, preserve tab, focus and scroll position on updates, and supply labelled and focusable inspection for cards, statuses and rewards. Provide filters by school, realm and readiness, loadout counts and a readable detail panel for full card text. Separate the active fighter's turn indicator from each player's play allowance. Support scalable text, reduced motion and reliable focus sequences. Test with a long title/quest description, seven cards, 28 status icons, keyboard-only control, held input, touch inspection and multiple window sizes.

### U04 · Art and audio coverage stops before several core loops — P2 · Gap

Combat stages still use color-block combatants. The overworld shares a small set of disciple sprites across all schools and generated beasts, and battle, assets and menus have no established audio layer. Weather is primarily a label with generalized tint, with no production sky/season transitions, warning bell, ambient sources, footstep selection or sound/motion settings. `AssetRegistry` can look up audio but there are no tracked sound assets or runtime audio consumers in the audited code. [Combatant stage](../../views/battleScreen.gd#L351) · [Disciple and asset paths](../../services/assetRegistry.gd#L196) · [Weather logic](../../controllers/gameController.gd#L531) · [Environment checklist](../environment_sprites.md)

**Fix.** Add one full audiovisual slice around the tutorial, a home settlement, one pass and one Maw floor. Ship animations for ready, cast, hit, defend, fail and win; readable status/skill cues; short region/encounter/clock effects; and persistent master/music/SFX settings. Use audio buses, cap stacking of repeated effects, choose footsteps from actual terrain and expose accessibility controls for flashing, screen shake, motion and volume. Expand standardized assets using the biome/role/animation checklist. Validate resource imports and low-end performance before extending the set to all schools and zones.

## 7. AI, Arena, balance, and release verification

**Follow-up.** A01 through A03 below describe the audited revision. The [current implementation and verification](../combat_ai.md) cover independent sampling, complete-pass ranking, the public model, adaptive search, offline Minimax fitness, champion validation and Arena diagnostics. Full balance certification remains open.

### A01 · Search sees hidden future draws and budget cutoffs mix shallow and deep rankings — P1 · Source

Minimax creates its initial root beam on the live full state, including the exact acting deck order and RNG. Only when evaluating replies does it shuffle the opposing hand plus draw pile. The limit is time and/or nodes, but expensive child batches and explanation replay sit around budget checks. If the first sample is incomplete the evaluated prefix can outrank plans that never received an equivalent reply search. Evaluation counts a few debuffs and largely ignores options and positive school-specific stacks. There is no explicit transposition table or difficulty policy per act beyond samples. [Minimax front end](../../ai/minimaxAgent.gd#L30) · [Opponent sampling and budget](../../ai/minimaxAgent.gd#L113) · [Evaluator](../../ai/minimaxAgent.gd#L203)

**Fix.** Define public battle knowledge and the actor's private hand as the input. Build hidden draw pools from known cards and publicly observed discards and use the same sample set across candidate plans. Prevent root planning from following exact future draws. Compare a completed full iteration to the previous complete iteration and retain a legal deterministic fallback. Check budget inside long expansions and track enumeration, evaluation, and explanation independently. Add deduplication or a bounded transposition cache keyed on relevant state only, then measure its effect. Test hidden draw reordering, fairness by side, fixed-budget repeatability, budget overshoot, and strong school synergies using independent verification battles.

**Current playtest.** Root search samples unseen draws with a separate RNG. The live agent replans when an actual draw changes the hand. The regression changes the hidden card order, the opponent’s hand, and the battle RNG and verifies that the current decision is identical. [Current AI rules](../README.md#combat-and-ai)

### A02 · Genetics does not train the same play policy used in campaign — P1 · Source and gap

Normal hunts and rivals call `campaign_genome`, which adjusts shares/tactics and occasionally swaps the order of two pre-existing deck cards. The shipped runtime does not call `evolve_population` or load a hall of fame. Even late single-school templates stop at S3 and S1, leaving most Specials and both Divines out of routine encounters and bosses. The offline fitness simulator always plays the first legal card, ignoring the tactics chromosomes that actual Minimax uses. It models side zero through a profile without copying first genome stage and starting modifiers, and `_repair` resets invalid decks to a fixed single-school template. The panel uses the first eight schools, one paired seed per opponent, and no held-out validation or true population similarity sharing. [Runtime and offline evolution](../../ai/geneticAlgorithm.gd#L12) · [Base deck template](../../data/realmPreview.gd#L28) · [Fitness and greedy sparring](../../ai/geneticAlgorithm.gd#L139) · [Enemy generation spec](original_design_notes.md#9-enemy-generation-genetic-algorithm)

**Fix.** Factor a symmetric genome-to-combatant builder and a shared headless battle runner. Train against the policy used by the released enemies or a documented approximation with correlated evaluation. Mutate legal deck composition, schools and weights with deterministic repair. Use balanced seeded opponents and side swaps at each realm, then score novelty, balance-band fitness and held-out seeds. Export a versioned pool with genome ID, ruleset version, realm, scenario, match statistics and checksum. Load it by realm/school/tier and keep a validated deterministic fallback. Prove a change in tactics affects fitness on the same fixture and compare evolved, baseline and held-out opponents before shipping it.

### A03 · Arena tools give useful smoke evidence and limited balance evidence — P2 · Source and gap

The compare UI runs ten mirror-deck matches from five seeds, then reports win count and mean decision time. It lacks confidence intervals, loss-by-side charts, per-school/realm coverage, timeout stats, settings export and a persistent match artifact. Random samples from legal actions and spends until none remain, so it is a plays-everything baseline. The Arena deck editor only offers Realm 1. The spectator pause is checked between turns and the next turn may already start before the check; synchronous search still runs on the scene thread. [Arena comparison](../../views/arenaScreen.gd#L237) · [Spectator and search execution](../../controllers/battleController.gd#L245) · [Random agent](../../ai/randomAgent.gd#L12)

**Fix.** Keep the short comparison for immediate feedback. Add realm/stage, deck, side-swap, seed list and sample count in a reproducible simulation configuration. Expose legal random, greedy, Basic Strike/End Turn and Minimax baselines. Show completed/aborted counts, per-side rates, round distribution, Wrath percentage and search p50/p95/max, with downloadable settings/events for study. Allow pause/cancel at safe decisions or event boundaries and budget work off the interactive frame as appropriate. Check same-seed rematch action logs independently of elapsed timing and measure outcomes per matchup over adequate seeded pairs.

### A04 · Baseline tests miss end-to-end state and packaged builds — P1 · Gap

All documented local regression commands passed, but the map validator covers six legacy maps, the pacing runner verifies a constant-derived legacy estimate, and the campaign smoke script sets profile realm/stage directly for critical milestones and endings. There is no tracked CI workflow/export preset or readiness check for packaged builds. The game loads JSON asset catalogs by file path, which should be verified in a real export with explicit inclusion policies. Passing current tests does not cover valid navigation to every target, acquisition of all 96 manual rewards, campaign saves at every origin or target device input/rendering. [Map tests](../../tests/testMaps.gd) · [Story smoke](../../tests/storySmokeRunner.gd#L145) · [Pacing test](../../tests/testPacing.gd) · [Asset catalogs](../../services/assetRegistry.gd#L22)

**Fix.** Build three verification lanes. Fast CI validates definitions, migrations and deterministic mechanics. Seeded integration exercises map graph reachability, public event-to-quest reduction, save/reload locations and each campaign outcome from real actions. Packaged smoke boots an export into New Story, save/Continue, a quest, battle and asset-rich UI, checking included fonts/catalogs and target control sizes. Add portable runner commands and isolated user data for every mode. Automate exporting target platform artifacts once platforms are chosen. Record which platform runs are manual and which block release. Add a separate optional balance lane for large paired samples, export runtime diagnostics and use the published thresholds below.

### A05 · Starter mirrors show a side advantage and frequent Wrath — P1 · Reproduced

In 120 seeded Realm 1 mirrors using the same school, starter deck and Random policy on both sides, the first side won 86 matches (71.7%). Matches averaged 7.86 rounds and 20 (16.7%) reached round 12. In 36 fixed-budget Minimax mirrors, the first side won 33 (91.7%), the mean was 6.83 rounds and five (13.9%) reached round 12. The design target is a first-side win rate within three percentage points of even and less than 5% of typical same-realm battles reaching Wrath. A separate Basic Strike/End Turn-only baseline lost all 120 trials against Random. These are small, repeated-seed samples for the tested entry tier and policies. [Turn order and first-round Qi](../../rules/battleEngine.gd#L118) · [Wrath](../../rules/battleEngine.gd#L233) · [Balance targets](original_design_notes.md#11-verification-checklist-simulate-before-building)

**Fix.** Add paired simulations that swap side and replay a controlled deal/decision seed per fighter. Log opening cards, first-round damage and resource differences, first lethal opportunity, turn-length distribution and ending cause. Compare the one-Qi opening compensation against candidates such as different opening hands, staggered first-round draw or a limited defensive benefit. Use exact same configurations and seed cohorts for each experiment and check across multiple policies and realms before selecting a rule. Tune pacing separately with the same standard starting conditions. Confirm that school-specific matchups, bosses and skill, Shield, draw and control archetypes remain viable after global changes.

**Earlier opening-balance run.** Arena sets alternate who starts. The headless balance runner reports paired mirrors by school and realm. With 10% opening Shield and the +1 Qi bonus, the first fighter won 2,182 of 4,320 Random mirrors in Realms 1, 4 and 7. Fourteen of 36 school and realm groups finished within 47–53%, with observed rates from 32.5% to 71.7%. The fixed-budget Minimax pilot covered six Realm 1 Sword matches. The current rules and the cross-school runner are documented separately. [Current rules and balance command](../README.md#remaining-work-and-verification)

## 8. School quest correction matrix

These rows cover all 96 defined manual quests. A row marked **Keep** has a predicate aligned with its current catalog text at a glance and still needs one legal-build, one true-case and one false-case test. The remaining rows describe a concrete correction, clarification or authored encounter. Use Q02–Q04's shared state, event and encounter changes so the same fixes serve all schools. The [catalog and evaluator](../../data/tianxuQuests.gd#L4) and [mechanics quest list](../mechanics.md#10-card-unlock-quests) should agree after each change.

### Blade

| Slot | Correction and acceptance check |
|---|---|
| S3 | **Keep.** Count three distinct Zone 3 wins with at least four Blade card uses in each. Reject three Blade casts plus one universal. |
| S1 | Sum actual HP restored by Blade lifesteal only. Exclude explicit healing, Bloom and other passive restoration. Require 30% of max HP in the winning battle. |
| S2 | Measure the minimum HP after each event. Decide whether card HP costs qualify. Check below 25%, exactly 25%, and a drop immediately followed by lifesteal. |
| S4 | Count landed-hit turn records that reach six, including two qualifying turns in the same battle if allowed. Reject attempted or evaded hits. |
| D1 | Use a Zone 5 `depth_lord` encounter tag and track explicit Shield cards played even on a fully capped or otherwise ineffective use. Define whether incidental Shield counts. |
| S5 | Drop named Gash Cores in Zone 5 on active quest encounters, show bag amount, deliver five at the specified claimant and consume them once. Current wins with any Blade use increment a counter. |
| S6 | **Keep.** Count ten wins with Ferocity at least four on the victory boundary. Reject peak four that expired before victory. |
| D2 | Require 100 tagged beast victories in Zones 7/8 and specify whether “with Blade” means a Blade finishing hit or a Blade-only loadout. Apply one consistent rule and review grind against the campaign budget. |

### Spear

| Slot | Correction and acceptance check |
|---|---|
| S3 | Choose when the target must have Rend three (current text reads as at the win). Test that an earlier peak that expired does not satisfy an end-state objective. |
| S1 | Specify whether nine percentage points are nominal Rend reduction or the actual marginal difference against a defended target. For the effective version, record the delta after passive ignore/floor and ensure a suitable armored opponent is accessible. |
| S2 | **Keep.** Count a win with end Momentum four, excluding a four-stack peak lost before the win. |
| S4 | Count Basic Strike action use even on Evade. Require five wins with zero use. The evasion case is reproduced. |
| D1 | Require a genuine Zone 5 Depth Lord and explicitly resolve whether the universal Shield is permitted under “only Spear cards.” Validate chosen loadout or casts consistently with the final copy. |
| S5 | Place a Lancewatch defense offer available to the active quest. Verify all five distinct waves complete at that village, without awaiting a rare globally selected tide. |
| S6 | Record actual target effective pre-ignore DR at the chosen checkpoint during a tagged Lord fight. Supply a Lord with a legal and demonstrably reachable >40% defense state. |
| D2 | Give Zone 8 armored beasts a discernible tag and trait. Count 12 wins against that tag, including checks that a standard beast with a Spear card used does not qualify. |

### Sword

| Slot | Correction and acceptance check |
|---|---|
| S3 | **Keep after C01.** Require three wins ending with at least three unified Intent stacks. Use the normalized victory snapshot. |
| S1 | C01 must let a legal Sword starter generate bleed for the early detonation. Count one player card that consumes five stacks; expiry or decay yields no credit. |
| S2 | Count two explicit Intent Release spends of six stacks, at least one per separate cast. Reject a six-stack peak followed by natural expiry. |
| S4 | Count 20 tagged Zone 4 beasts and enforce the approved Sword-only rule, including the treatment of universal cards and Basic Strike. |
| D1 | Write an encounter for Qiu Lan's sword spirit in Moonglass and route the player to it after Instructor acceptance. Only that encounter can qualify. |
| S5 | Place or drop three distinct Sword Shards at Zone 7 Depth 5 with readable hints, then consume them at final delivery. |
| S6 | Require three winning fights with zero HP damage in rounds one through three. Decide if an early flawless win qualifies and reflect that choice in the text. |
| D2 | Verify all 12 equipped cards before starting the named challenge. A non-Sword card left undrawn or unused must not bypass a Sword-only deck requirement. |

### Fist

| Slot | Correction and acceptance check |
|---|---|
| S3 | **Keep.** Three winning battles with final Shield strictly above 20% of max HP. Add exact-boundary and zero-Shield cases. |
| S1 | Count actual applied Fracture totaling six in a battle if cumulative is intended, or specify simultaneous stacks in the catalog. Confirm refresh and cap behavior. |
| S2 | Sum actual Shield absorption across all enemy damage sources, including Basic Strike and eligible DoTs. Do not require a separate Shield card if Fist passives are a valid source. |
| S4 | **Keep with enemy tag.** Win against the Zone 4 Depth Lord before round eight. Test wins in rounds seven and eight. |
| D1 | Create ten sequential waves with a saved stage and defined HP/Qi recovery. Advancing after one generic duel does not satisfy the named trial. |
| S5 | Source three Mountain Stone items from Zone 6 and require delivery to Titangate. Gate consumption on the actual turn-in. |
| S6 | Credit an explicit Shield-to-damage finisher event with Shield spent and qualifying target result. Ending with zero Shield is neither required nor sufficient under the current wording. |
| D2 | Create Brother Tie's Titan Echo with a distinct identity, Shield strategy and win flag. Tie unlock to that asset. |

### Palm

| Slot | Correction and acceptance check |
|---|---|
| S3 | **Keep.** Three wins with Inner Force at least three at victory. Verify stacks from different Palm sources accumulate within the cap. |
| S1 | Sum the chosen actual damage amount per hit while target Shield is available at hit start. Specify whether blocked or Shield-bypassing damage is intended. Verify a hit that breaks Shield partway through a multi-hit sequence. |
| S2 | Count two explicit releases of at least five Inner Force, without inferring from a final zero status. Include two releases in one battle if the objective permits. |
| S4 | **Keep with count semantics.** Five Palm cards in one turn, twice; credit each qualifying turn once. Validate a legal Palm deck can reach the threshold for the earliest eligible realm. |
| D1 | Add Lotus Pond as the required location, record 30 days of approved local preparation, then unlock its authored guardian at the pond. |
| S5 | Credit actual HP from card-based heal events, excluding passive heal and overheal. Require 30% of max HP in one winning battle. |
| S6 | Assign one page to each of seven distinct Zone 6 depth IDs. Prevent duplicate Depth 1 wins from substituting for unvisited floors. |
| D2 | Track six actual Injury stacks applied and consumed by the player in the same battle. Give no spend credit for expiration or cleanse. |

### Finger

| Slot | Correction and acceptance check |
|---|---|
| S3 | Count actual Qi drained by Finger effects across the battle, including Seal trigger where intended. Six Seal stacks on the foe with no actual Qi removed earn no progress. |
| S1 | Group actual enemy Qi lost by the intended turn owner. Require three in a single turn and test capped drains from foes with one and zero Qi. |
| S2 | Count six explicitly consumed Seal stacks and the required original applications. Ignore expiry and overwrites. |
| S4 | **Keep.** Three wins before round seven. Check exactly round seven and define any special encounter exclusions. |
| D1 | Author Yin Jie's illusion with a real encounter ID and tell the player where to challenge it. |
| S5 | Preserve the existing three-orb deduction in Meridian Rest, route it through the persistent turn-in transaction and stamp the delivery ID. Test three items consumed once and no progress at two. |
| S6 | Require a tagged Zone 6 Depth Lord and ten actual Qi drained during that encounter. A six-stack Seal snapshot alone does not qualify. |
| D2 | Choose the exact Qi observation window for each enemy turn, including the point before and after mandatory regen and drains. Track the maximum over the agreed checkpoints for all five wins. |

### Fire

| Slot | Correction and acceptance check |
|---|---|
| S3 | Clarify “with Burn at four” as end-of-fight or peak. Test a simultaneous four stack count and one that decays before the chosen checkpoint. |
| S1 | Count six Burn stacks consumed by one player card. Reject six drops caused by decay, cleansing or a previous battle. |
| S2 | Clarify whether max Kindle five must be held at victory or can be reached at any point. Test that the selected checkpoint is used. |
| S4 | Require 15 real Zone 4 beast wins and the chosen Fire-use criterion. Count eligible finishing damage or declared card-use threshold consistently. |
| D1 | Place named Ember Cores in eligible Zone 4 encounters, require five in the bag and a single paid turn-in at the Cinderhold Furnace. |
| S5 | Track turns or rounds spent under 30% HP with an explicit continuous/cumulative rule. A late dip during a battle that lasted five rounds is insufficient. |
| S6 | Sum Fire Burn damage during hits or ticks where the target had Shield. Exclude other direct damage and clarify whether Burn detonation counts. |
| D2 | **Keep with enemy tag.** Require the genuine Zone 8 Depth Lord and victory by round ten, including exact-boundary coverage. |

### Water

| Slot | Correction and acceptance check |
|---|---|
| S3 | Track applied Frost events so Freeze clearing its stack value cannot erase credit. Specify three total or one simultaneous three-stack state, and require the configured three battles. |
| S1 | **Keep with event source.** Require a player-triggered Freeze in each of three separate winning encounters. Test immunity and existing Freeze so neither earns a new trigger. |
| S2 | **Keep.** Credit reaching Tide five once; if the stated goal can be earned on a lost or abandoned fight, save progress at the appropriate event. |
| S4 | Require five wins with no actual HP loss in the first three rounds, then clarify whether short flawless wins qualify. Damage blocked entirely by Shield should pass if the wording remains “losing HP.” |
| D1 | Preserve pickup in Springmere and delivery in Deepwell. Show a named carried item, invalidate it via any Lantern Network trip, and permit returning to reissue it without duplicating credit. |
| S5 | Count actual removed debuff stacks. Provide a legal earliest-realm tool for Water characters that does not depend on the reward manual itself, or explicitly allow an accessible learned secondary school card. |
| S6 | Count two new qualified Freeze applications to the same fighter, separated by removal/immunity. Verify the second application after immunity expires. |
| D2 | Grant credit only for Lan Xi's authored Mist Echo, with distinct frost/visibility or card conditions stated before the duel. |

### Thunder

| Slot | Correction and acceptance check |
|---|---|
| S3 | Count the stated player-triggered consumption of three Shock, using reason and amount. Generic attack consumption must follow the chosen core Shock rule. Test decay, same-turn application/consumption and caps. |
| S1 | Specify whether Static five is an end-state or peak condition. Track victory and the chosen status checkpoint. |
| S2 | Use actual HP damage from the turn and define whether the foe's own-start Shock/DoT events belong to that turn. Require 40% of target max HP with a legal card sequence. |
| S4 | **Keep.** Count four Thunder card plays inside one player turn. Verify assistance, copies and an interrupted turn using defined source eligibility. |
| D1 | Author the Judge Peak route with five consecutive wins and explicit between-fight recovery rules. Persist the streak and reset on loss or outside healing. Generic zone wins do not prove the climb. |
| S5 | Place named Lightning Stones at appropriate Zone 6 sources, require three and show the intended delivery point. |
| S6 | **Keep.** Award a win in round 12 or later. Review whether this intentionally rewards stalling and provide clear PvE opponents to attempt it on. |
| D2 | Correct the dead `field`/`manual` combination. Offer Zhao Dian's Judgment Echo as an explicitly named challenge and verify it credits a win through the standard UI. |

### Wind

| Slot | Correction and acceptance check |
|---|---|
| S3 | Count two extra draws from effects per winning battle, excluding opening, regular per-turn and End Turn draws. Require three distinct qualifying wins. |
| S1 | Count enemy turns where a Buffet surcharge actually applied to a first played card. Separately verify enemy turns with no card and charges negated by agreed effects. |
| S2 | Count two actual Tailwind spends of at least three stacks. Test a legal Wind build and expiration at the end of the fight as a negative case. |
| S4 | Give the player a message and destination. Route crossed dominion IDs from completed physical border transitions, cap at distinct five and check the final delivery. The current reducer counts settlement arrivals through a travel menu command. |
| D1 | **Keep with enemy tag.** Defeat a Zone 5 Depth Lord by round six. Test the exact target and reject an ordinary depth-10 beast. |
| S5 | Add a visible Wind Spirit capture node or encounter outcome in Zone 6 and record three unique captures. |
| S6 | **Keep.** Use the current five wins by round four rule that superseded the old battle Meditate objective. Verify exactly round four and larger player/equal-stage gaps. |
| D2 | Count actual enemy landed hits versus the player in a genuine Zone 8 Lord victory. Determine whether DoT, reflected damage and Wrath should count, and make the UI wording match. |

### Earth

| Slot | Correction and acceptance check |
|---|---|
| S3 | Use victory Stone Skin three if the wording stays “ending with.” The current logic uses the maximum stack observed at any time. |
| S1 | Resolve whether “losing under 20%” means total HP loss or lowest observed HP relative to max. Test a heal-and-repeat scenario and make the target explicit. |
| S2 | Count three actual Sluggish applications from the player. A single card applying three stacks only qualifies if the wording changes to a stack total. |
| S4 | Schedule a reliable Cairnwatch tide encounter, including five explicit wave clears and a persistent completion record. |
| D1 | Place named Mountain Stones in the relevant areas and require 15 in the same Stonehearth hand-in. Tune its repetition cost against other Divine quests. |
| S5 | **Keep.** Five wins with over 30% max HP in final Shield. Test strict threshold and explain Earth retention after C02. |
| S6 | **Keep with enemy tag.** Count 12 real beasts from Zone 7 Depth 3, crediting each eligible encounter once. |
| D2 | Create Tu Hou's Mountain Echo with identifiable terrain/defense conditions and a unique clear receipt. |

### Wood

| Slot | Correction and acceptance check |
|---|---|
| S3 | Decide whether Poison four must be held at victory or reached during each win. Count three distinct wins with that condition. |
| S1 | **Keep.** Credit an actual Bloom peak of five and state whether victory is required for this “reach” objective. |
| S2 | Sum actual healing of the approved types over one battle, with overheal excluded. Verify at the 25% boundary. |
| S4 | Divide actual HP damage attributed to Poison by total defined player damage. Require a majority and test a fight with Poison five where most damage came from cards. |
| D1 | Generate Spirit Seed rewards or gather nodes with source zone IDs. Require three distinct zones and the appropriate turn-in. Avoid conflating generic wins with gathering. |
| S5 | Record all per-event HP points and classify self-costs as agreed. Count a sub-10% visit followed by recovery only if a victory follows under the catalog rule. |
| S6 | **Keep.** Credit an actual Poison count of eight on a target, including an application that reaches the cap and checking the required battle outcome. |
| D2 | Author the Gardener's Echo as a distinct encounter and validate a win with its canonical ID. |

## 9. Verification performed and acceptance plan

### Local baseline

Godot `4.7.2.stable.official.ed1daf0bf` on Windows. Each test used a workspace-local `APPDATA` directory so saves and unlocks were isolated from the player's profile and other tests. All eight entry points returned success. The engine printed a Windows root certificate store diagnostic during these headless runs. Tests used local project assets and completed despite that diagnostic.

| Entry point | Observed result |
|---|---|
| `tests/run_tests.gd` | Passed damage pipeline, End Turn recovery, cooldown counter and deterministic seeded battle. |
| `tests/testMaps.gd` | Passed Hamlet, Route One, Tribulation Hall, Inn, Market and Sect Hall. |
| `tests/smokeRunner.tscn` | Passed title, card art, Arena, legacy movement and combat, cultivation, save/load, Inn and Market flow. |
| `tests/storySmokeRunner.tscn` | Passed boss trial presentation, all 28 status icons, enemy-turn inspection, starting city, asset sizing, world size, free and paid transitions, dispatch, Maw entry and battle, first gate plus endings and Pillar Assist checks. |
| `tests/testDeck.gd` | Passed its deck-validation cases. |
| `tests/testPacing.gd` | Passed the legacy estimate of 21,940 seconds. |
| `tests/testPreview.gd` | Passed 144 school-card catalog, preview guardians, genome shares, gate choices and mulligan cases. |
| `tests/testWrath.gd` | Passed Wrath cases. |

### Targeted runtime probes

These probes combined standard game entry points with controlled test setup. Tests of advanced states injected the relevant realm, stage or turn conditions. They did not simulate natural play through all nine realms.

| Probe | Setup and observed result |
|---|---|
| Harvest path | Start Story, dismiss the opening dialogue, leave the hub hidden, inject Ascension Late and a day count at the deadline with blank path. Set previous days to one when processing the action. Controller remained in world state, hidden hub selected Quests, and no result was set. |
| Final loss on the deadline | Inject Ascension Late on the third slot of the last full day, choose Bind, and submit a final-defeat result. The deadline reached zero and a new final encounter opened with no ending recorded. |
| Cross-seed recovery | Save Story at seed `20260403`, start Story at `991122`, reach Harvested via controlled calendar state and press the ending's Load Last Save button. Saved profile seed returned to `20260403`, live generator stayed at `991122`. |
| Dispatch tracker | Accept Quietbrook's dispatch through the Task Giver. The side quest backing list rose to one but the HUD still reported none after the dialogue closed. Opening and closing the Bag refreshed the tracker. |
| Loadout fill | Set Twin Gleam ownership to one in an otherwise normal Qi Gathering profile, meet the first gate's requirements and call the victory handler. The resulting Foundation deck contained two copies while the collection still contained one. |
| Settlement warps | Build seeded Starcut and inspect the four exits at `(32,63)`, `(32,0)`, `(0,32)` and `(63,32)`. Each stored the same settlement token. The outbound branch uses anchor + south. A separate interior save/Continue roundtrip kept `(12,14)` and the Maw panel preserved its tested arrival coordinate `(22,39)`. |
| Road and building sweep | Across the same six seeds as W08, flood the generated road footprint with border walls excluded and settlement/pass mouths restored. All 492 checked endpoints connected within their own dominion to the city. Across 288 settlement layouts, all 2,869 checked building frontages were reachable from arrival using walkable floor, roads, bridges and Rift Gate cells with NPC tiles blocked. This checks terrain topology, before dynamic encounters and portal roundtrips. |
| Tile and spawn sweep | For each of six seeds listed in W08, generate zones 1–8, depths 1–10. Flood fill from `arrival` on `.`, `m`, and `R`, treating NPC cells as terrain for this structural check. Of 480 maps, zero were below 70% reachable tiles, 36 beasts were outside the start component, and all 120 cave layouts had zero miasma. |
| Sword resource mismatch | Give a player six starter Intent and two timed Intent, play S2 and inspect both fields. Six starter stacks remained and timed fell to zero. Give the foe six starter Bleed, play S1 and verify all six remain. |
| No-strike predicate | Feed a victory evaluation with the `evaded` event for a player Basic Strike and no landed Strike damage. `spear_s4` advanced by one. Thunder D2's catalog marks it as field and an encounter without a manual ID gives zero progress. |
| Shield and play caps | Start Earth with 100 Shield and observe 25 after turn start. Build an opening Ironhide Shield of 2,351 and observe 1,175 at its first turn start. Play the only opening card, Wind Walk, with a valid extra draw queued; the drawn Cutting Gust could not be played at a play limit of one despite sufficient Qi. |
| Starter balance | Run Realm 1 mirrors for all 12 school starters under Random-vs-Random with ten consecutive seeds per school starting at `20260403`. The first side won 86/120, average duration was 7.86 rounds, and 20 reached round 12. In a second 120-match run using five starting seeds and both seats for each school, Basic Strike plus End Turn alone won 0/120 against Random. |
| Fixed-budget Minimax mirrors | Run Realm 1 mirrors with the same school and starter deck on both sides, `ARENA_AI_NODE_CAP`, and seeds `20260403` through `20260405` for each of twelve schools. The first side won 33/36, mean duration was 6.83 rounds, and five reached round 12. The batch took about 304 seconds locally. The sample is an early-balance signal and gives no late-realm or cross-matchup measurements. |
| Useful baselines | The Seed Echo resolved to the selected Sword school. All 108 default school/realm templates passed the existing `DeckRules`, and the tested configured school-effect cards passed the in-code budget. These sanity checks can become fast assertions while fixing the surrounding gameplay rules. |

The direct commands for the four primary suites are in [current game design](../README.md#remaining-work-and-verification). For the four auxiliary suites, run `godot --headless --path . --script res://tests/<file>.gd` from the project root with `testDeck`, `testPacing`, `testPreview` or `testWrath`. On Windows, set `APPDATA` to a fresh project-local folder for these runs. The probes used the real scene where needed and catalog/engine calls for isolated conditions. Native display rendering, mobile/gamepad input, exported binaries, and long-form human play and balance data remain unverified.

### Implementation and acceptance order

| Milestone | Required evidence before proceeding |
|---|---|
| 1. Save and ending safety | P01/P02/S01 pass versioned migration, mid-write failure recovery, independent Story/Playtest, all deadline boundaries and same-session reload. Use one state transition authority and preserve an independent recoverable pre-ending checkpoint. |
| 2. Shared rule contracts | W01–W07, C01–C04, C06 and Q02/Q03 share reliable tile, action, deck and quest event data. Validate all deck sizes, battle actions and mappers, then check mainland graph, click-to-interact and replay with intentional blockers. |
| 3. Complete a campaign slice | Build a full path for at least one school from the prologue to its first two Echoes, including travel, a village dispatch, a themed side quest, a timed event and save/resume. Repeat with a different home school and seed. Use this slice to settle service locations, HUD navigation and art standards. |
| 4. Extend to all realms and schools | Progress every gate via ordinary actions, complete all 96 quests with an eligible loadout and real claimant, exercise zone floors/lords, and win or lose every ending route. Verify new and migrated saves at each gate and ending. |
| 5. Establish AI and balance targets | Run seeded side-swapped mirrors and the full 12×12 matrix with versioned decks, across early, mid and late campaign brackets. Check **47–53% first-side mirror rate**, **6–12 round average** and **under 5% Wrath** in typical same-realm tests, **45–55% overall school win rates**, no matchup beyond **65/35**, **at least 40%** expected-player success for every Echo and **at least 70% loss rate** for Basic Strike/End Turn-only baseline. Report intervals, sample sizes, seeds and versions. Establish separate budgets for boss or challenge exceptions and evaluate actual quest gating. |
| 6. Package and playtest | Verify at least one target export end-to-end, from boot and save recovery to assets, UI controls, audio settings and late-game state. Profile map transitions and search latency using target hardware, then revise campaign economy from real mixed-play sessions. |
