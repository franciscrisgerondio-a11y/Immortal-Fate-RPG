# Project changelog

[Documentation](README.md) · [Decisions](DECISIONS.md) · [Current verification](testing.md#school-balance)

Record player-facing changes and significant implementation updates here, newest first.

## Unreleased

- Retained the [latest CSC 171 manuscript](../Papers/CSC-171/Short/) in Word and PDF. Removed earlier manuscripts and draft comparisons from main, preserved the research sources, and updated the verifier to check the six current tables. Defense materials stay local.

- Revised marked wording in 28 paragraphs and two subsection headings of the short CSC 171 paper. The Word and PDF editions retain the bold abstract, equations and eight-page layout.

- Restored bold formatting throughout the short CSC 171 abstract in Word and PDF without changing its wording.

- Revised the marked passages and five subsection headings in the short CSC 171 manuscript. Section IV.F explains verification without private folder paths. Added a comparison of the three reports.

- Restored the earlier eight-page CSC 171 manuscript as the basis for the current Word and PDF editions. Revised marked prose in 46 paragraphs and retained the Conceptual Framework heading, equations, figures, tables and 22 references.

- Renamed Section III to “Conceptual Framework” in the current short CSC 171 manuscript and PDF. The section text, equations and page count are unchanged.

- Kept the [latest short paper](../Papers/CSC-171/Short/Evaluating%20the%20Performance%20Gains%20and%20Computational%20Cost%20of%20Repeated%20Genetic%20Optimization%20of%20Minimax%20in%20a%20Turn-Based%20Card%20Battle%20Game.pdf) under its full title and removed superseded PDF exports from the short paper folder. Earlier entries link to the archived versions.

- Added separate PDF and Word copies of the latest CSC 171 revision. The changes are confined to marked prose in 46 paragraphs and preserve the unmarked text, tables, figures and references.

- Revised the opening of the edited CSC 171 paper in Word and PDF to introduce the AI’s decision before explaining the risk of spending Qi on an attack. Edit 02 in the comparison now shows the full paragraph.

- Added a section-by-section comparison of all 70 original and revised passages in the second CSC 171 submission.

- Added a separate PDF and Word copy of the second CSC 171 submission with targeted prose edits. The eight-page PDF retains the results, equations, pseudocode, illustrations and references.

- Updated the PDF-based illustrated CSC 171 paper in Word and PDF. Section IV.A defines Group A’s random action probabilities and cites RLCard. A new disclosure credits the tools used to plan, illustrate and program the game. The PDF retains eight pages and 22 references.

- Added separate PDF and Word revisions based on the illustrated PDF. Both retain its shorter abstract and revise selected passages without incorporating edits from the working manuscript.

- Added a separate revised illustrated CSC 171 manuscript with targeted prose edits. The existing editions, figures, tables and references remain unchanged.

- Shortened the illustrated CSC 171 abstract from 203 to 152 words in Word and PDF, retaining the study design, win rates, paired confidence interval and computational costs.

- Added a separate illustrated edition of the short CSC 171 paper in Word and PDF. Its eight pages include an annotated arena screenshot in Section IV.A. The original seven-page and 18-page papers remain unchanged.

- Clarified the fixed tactical score, genetic training parameters and search budgets in the [short CSC 171 paper](../Papers/CSC-171/Short/). Section IV.F identifies the implementation, evidence archives and checks for reproducing the reported results.

- Added the basis for victory-based fitness directly before the equation in Section III.C of the short CSC 171 paper. The text distinguishes the cited studies from the choice of 12 games per candidate and explains why converting wins to percentages preserves the ranking. The full paper already cites both studies in Section III.D.

- Revised the [short CSC 171 paper](../Papers/CSC-171/Short/) in Word and PDF to use an impersonal academic style. The abstract states the objective, methods, findings and uncertainty directly. The introduction presents four research objectives. The full edition and experimental results are unchanged.

- Added a separate seven-page [CSC 171 short edition](../Papers/CSC-171/Short/) in Word and PDF with 22 references, six tables, three figures and one algorithm. The [reference index](../Papers/CSC-171/DOI.md) maps its citations to the full bibliography. The original manuscripts and experiment remain unchanged.

- Removed the affiliation and email superscripts, asterisk and corresponding-author line from the single-author CSC 171 paper in Word and PDF. The name, institution, address and both email addresses remain.

- Saved 23 additional CSC 171 references locally and recorded their download URLs and SHA-256 checksums. The [reference index](../Papers/CSC-171/DOI.md) opens 46 saved works and marks the seven missing full texts. Third-party PDFs remain outside Git.

- Shortened the CSC 171 abstract from 282 to 206 words in Word and PDF. Section IV now explains the training cycles, matched games, bootstrap sampling and computing costs in shorter steps. The experimental data and results are unchanged.

- Added a [clickable reference list](../Papers/CSC-171/DOI.md) for the CSC 171 paper with 49 registered DOIs, four direct sources and a title discrepancy flagged for reference 26.

- Revised the CSC 171 Word and PDF manuscripts. Table I now contrasts nine studies with the prototype. The text distinguishes search decisions, learning signals and training costs, defines the paired gains in percentage points and clarifies what the experiment can establish. The manuscript checker now verifies the stage formulas and revised tables. The archived outcomes and timing records are unchanged.

- Added the four exploratory training-cost and performance comparisons to the CSC 171 paper. Tables XVI–XVII report costs by seed, omission sensitivity, paired efficiency intervals and differences between stage gains. The analysis reuses the archived games and timing records and retains nonpositive bootstrap gains.

- Revised the CSC 171 Word and PDF manuscripts across eight review stages. The paper now connects four research questions to the measured results, explains the implemented evaluator and search limits, and compares training costs per run. Added 12 references, three figures and six tables. Updated the library and verification instructions for all 15 tables. No gameplay or experimental outcomes changed.

- Completed the five-repetition CSC 171 analysis and revised both manuscripts. The two additional repetitions passed the audit. The paper reports 17,280 matched games, updated win rates, uncertainty and costs, and explains how the new results change the interpretation for Earth and Fire. Archived the extension separately and updated the verifier to reproduce both samples and all nine tables.

- Replaced Figure 4’s repeated game counts with a diagram connecting a shared deal to 16 games, paired win-rate differences and 95% intervals in both CSC 171 manuscripts.

- Grounded the CSC 171 fitness function in two card-game studies in Section III.D. Explained why victory counts and percentages produce the same ranking on complete 12-game panels. The trainer and experimental settings are unchanged.

- Clarified both minimum scores and the final Minimax choice in Figure 1 of the CSC 171 paper. Preserved the course template’s section headings and pagination in both editions.

- Revised the CSC 171 Word and PDF manuscripts with black-and-white diagrams, brightly colored charts and three numbered algorithms in the sample paper’s style. Verified all nine tables against the archived experiment.

- Added a [replication analysis](testing.md#additional-repetitions) that verifies the runtime decision, profile locks and game records before computing separate and combined win rates, paired intervals, training costs and diagnostics. Tests cover the added panel sizes and incomplete or contradictory run records.

- Expanded the [CSC 171 manuscript](../Papers/README.md) to eight sections with 41 recent references, six figures and three pseudocode algorithms. Added seven methods sources to the catalog. The [table audit](testing.md#phase-7-release-review) now reconstructs all nine tables, including opening order and sensitivity to each training repetition. The original three-repeat study remains separate from the ongoing replication.

- Expanded the [CSC 171 literature review](../Papers/README.md) to 13 references. Section III.F relates the results to earlier studies of game evaluation, training cost and statistical uncertainty. Added four reference links to the catalog and checked the five-page Word and PDF versions against the original tables.

- Revised the CSC 171 methodology in Word and PDF for [manuscript Phase 3](research_roadmap.md#paper-revision). Sections II.D–F explain how the 27 runs produced 81 cycles, how profiles qualified for comparison, how the study measured cost and how it preserved pairing in the uncertainty estimates. The archived results and running experiments remain unchanged.

- Completed Phase 2 of the [paper revision](research_roadmap.md#paper-revision) in Word and PDF. Sections II.A and II.C explain the limits of Minimax with hidden hands, why training uses game outcomes, and how the six weights relate to fixed combat rules. The experiment and results are unchanged.

- Added [two independent research repetitions](testing.md#additional-repetitions) with a time-based decision on a second pair. Each pair uses a separate audit and leaves the original results and live opponents unchanged.
- Revised the CSC 171 abstract, introduction, methodology and conclusion in Word and PDF. [Paper revision Phase 1](research_roadmap.md#paper-revision) connects earlier card game research to the cost of further training and limits claims to simulated play.

- Identified Immortal Fate as an unreleased research prototype in Section II.D of the [CSC 171 paper](../Papers/README.md) in Word and PDF. The study measures simulated combat performance and training cost.
- Retitled the [CSC 171 paper](../Papers/README.md) to emphasize the performance gains and computational cost of repeated genetic optimization. Aligned the Word file, PDF, research summary and roadmap with the four objectives. Preserved the original experiment and seven tables.
- Installed [four GA-trained rival profiles](../Papers/phase7/README.md#rival-balance-review) for Sword and Earth at realms 1 and 9 after 3,536 balance validation games and 1,352 final games. Only the six evaluation weights change. Minimax still chooses moves live. Added reproducible offline comparisons and checks for profile integrity, preset fallback and legal campaign decisions.
- Archived the [pre-deployment campaign reruns](../Papers/phase7/README.md#verified-reruns-before-installing-trained-rivals). All three endings passed. The additional run reached Defy after 7,776 battles and verified 47 rewards in one save. The audit now reports retry counts and fight lengths for requests that exhausted their attempts.
- Expanded Section III.B of the [CSC 171 paper](../Papers/README.md) and the [research summary](../Papers/SUMMARY.md#csc-171-training-results) to explain how gains vary by school, realm and opponent. The discussion compares Earth's diminishing returns with Sword's overall improvement and its persistent difficulty against Earth at realm 9. The experiment and reported tables are unchanged.
- Updated the [automated campaign and quest runners](testing.md#campaigns-and-natural-quests) to skip battle graphics and give Godot time to clear pending operations. Added a 1,500-fight stress test and a [local audit option](testing.md#phase-7-release-review) for reruns under fresh names. Normal gameplay, animated checks, Minimax decisions and offline genetic training keep their existing code paths. Updated the [roadmap](research_roadmap.md#follow-up-after-phase-7) and corrected the development baseline status in the testing guide.
- Expanded the [CSC 171 paper](../Papers/README.md) to four pages with the position score, genetic training procedure, paired outcomes and results by school, realm and training repeat. The [table audit](testing.md#phase-7-release-review) now verifies all seven tables. Recorded the [separate quest run](../Papers/phase7/README.md#campaign-and-quest-coverage) as failed after a Godot crash prevented final save verification.

- Updated the [two-page CSC 171 paper](../Papers/README.md) with the held-out results, paired confidence intervals, costs and limitations. Added [Phase 7 checks](testing.md#phase-7-release-review) for the published tables, isolated profile loading, campaign timing and ending saves. All three earned endings passed. All 96 requests passed the prepared checks. The [release review](../Papers/phase7/README.md) retained the existing Minimax presets because the offline win-rate study supplied no approved balance profiles.

- Completed the [Phase 6 comparison](../Papers/phase6/README.md) for Fire, Earth and Sword at realms 1, 5 and 9. Three cycles gained 3.59 percentage points over one cycle across 10,368 held-out games. Archived the run and added [reproducible checks](testing.md#phase-6-statistical-analysis) for paired intervals, matchup results, decision times and training costs, including two interrupted jobs. Live Minimax settings remain unchanged.

- Added [automatic recovery](testing.md#training-recovery) for Phase 4 and 5 GA workers, including the timing run. A crashed or timed-out worker gets one retry in the same slot. The retry restores completed evaluations, repeats unfinished work with the same seeds and preserves failed logs and elapsed time. Changed inputs or damaged checkpoints block advancement.

- [Phases 4 and 5](testing.md#automatic-phase-handoff) now share up to 14 workers across independent GA training runs and fixed-budget comparison deals. Each run keeps its three cycles in sequence, writes isolated checkpoints and exports results in schedule order. The Phase 3 baseline keeps six workers.

- Switched the [CSC 171 study](../Papers/README.md) to the [medium plan](../Papers/phase2/medium.json). Fire, Earth and Sword train at three realms over three repeats. Phase 5 runs 58,320 training battles plus validation and checkpoint tests, freezes every profile, then evaluates all four groups over 10,368 games. The two-page paper and research notes use the new scope.

- Added a [local study handoff](testing.md#automatic-phase-handoff) that waits for the Phase 3 audit, checks the nine pilot cases, times one separate full cycle and starts Phase 5 training and selection. It preserves checkpoints, supports pausing and keeps the final test deals locked.

- Added “Theoretical Framework and Parameter Justification” to the [CSC 171 paper](../Papers/README.md) in Word and PDF. Four local studies from 2018–2023 support the methods. The [research notes](../Papers/SUMMARY.md#theoretical-framework-and-parameter-justification) trace all six starting weights for each school and explain the experiment’s search and training limits.

- Renamed the “Flagged defeats” heading in Table I of the [CSC 171 paper](../Papers/README.md) to “Potentially Avoidable Defeats” in Word and PDF. The counts are unchanged.

- The [CSC 171 comparison](testing.md#phase-3-comparison-runner) now uses one fixed search budget without a decision timer. The offline research trainer ranks only by wins, changes only six evaluation weights and keeps trained checkpoints isolated. The [paper](../Papers/README.md) reports the 384 fixed-budget Blade games. The running baseline retained 2,552 verified Arena games and archived the timed results. Live combat keeps its 150 ms target and ordinary balance training retains its original scoring.

- Updated both page headers and the Word subject to CSC 171 – Introduction to Artificial Intelligence. The [paper and supporting data](../Papers/README.md) now live in `Papers/CSC-171/`.

- Retitled the [CSC 171 paper](../Papers/README.md) *Performance Evaluation of Genetically Optimized Minimax in a Turn-Based Card Battle Game* in the Word draft and PDF. The study compares standard Minimax with settings selected after one and three offline training cycles.

- Revised the [CSC 171 paper](../Papers/README.md) and [research roadmap](research_roadmap.md#playing-strength-experiment) to focus on whether offline genetic training improves Minimax’s win rate. The paper reports paired baseline results and proposes evolving six weights with decks and stats fixed. The existing difficulty trainer and active study are unchanged.

- Added the [CSC 171 paper draft](../Papers/README.md) in editable Word and two-page PDF formats. Its [interim results](../Papers/SUMMARY.md#csc-171-interim-results) include 768 verified Blade games and separate completed baseline measurements from the planned genetic training comparisons.

- Reduced [Minimax search time](testing.md#minimax-performance-replay) by 23.7% in a 48-decision replay. Search branches share a private read-only card cost table, reuse a random generator and skip unused evaluations, board copies and simulated End Turn messages. Live effects and search budgets are unchanged. The new replay checks moves and search counters across all twelve schools.

- The [study scheduler](testing.md#run-or-resume-the-development-baseline) now assigns fixed-budget Arena deals to six workers by default, then isolates campaign timing on one worker. It saves verified batches, shows progress in the live report and keeps complete comparisons in protocol order. Tests cover concurrency, resume and whole-deal retries. The first 48 Arena replays reproduced every move and outcome.

- Added the [Phase 3 comparison runner](testing.md#phase-3-comparison-runner) for Random, Standard Minimax and one or three offline training cycles. It keeps validation checkpoints isolated, applies rival stats and tactical audits in either seat, preserves boss loadouts, retries failed deals and checks exported CSV rows against battle histories. The short replay uses separate deals from the development baseline.

- Implemented [Phase 2](../Papers/phase2/README.md) with a versioned study plan, matched assignments, a separate final seed range and checks for profile changes, target difficulty, tactical mistakes and decision time. The [verification commands](testing.md#phase-2-comparison-protocol) exercise the plan without training or affecting gameplay.

- Added the [Phase 1 research report](../Papers/phase1/README.md) with the match design, search depths, opening-player results and limits of the repeatability check.

- Completed [Phase 1 of the AI study](testing.md#phase-1-standard-minimax). Saved the original settings, card definitions, nine-realm schedule and a replay check for 54 Standard Minimax games. The check compares every recorded decision and outcome without changing campaign settings or installing trained profiles.

- Added a [combat AI research roadmap](research_roadmap.md) that orders the baseline checks, four-group experiment, training cost analysis, campaign verification and paper writing. It identifies which tools still need to be built.

- Added a [single-file AI walkthrough](ai_workflow.html) covering New Game, encounters, Minimax turns, boss behavior and all four outcomes. It also explains how offline training, Arena opponents and automated test players relate to the campaign.

- Split offline GA matches into [training, validation and final test groups](combat_ai.md#experiment-seeds) with reproducible deals and both opening orders. Validation locks the selection before testing. Pilots use separate rehearsal seeds. Live combat and campaign seeds are unchanged.
- Added [playtest checks and reports](testing.md#verify-seed-separation) for deal separation, completed pairs, the selected profile and its measured results. Updated the research comparison to distinguish the earlier experiment from the current protocol.

- Updated the [project guides](README.md) for the current campaign, Galehaven’s walking grid and school balance. Combined the design overview with the index, gathered commands and evidence in [testing](testing.md), and merged the art checklist, Galehaven notes and overworld review in [environment art](environment_sprites.md).
- Separated [historical sources](README.md#design-sources) from current rules, repaired local links and identified the research probe’s original revision. Updated the dialogue exporter and regenerated the [manuscript](dialogue_script.md) with navigation to the story and chapter rules. The 52 scenes and 503 speaker turns are unchanged.

- Rebalanced the [school arts and passives](mechanics.md#current-battle-rules-and-controls) for equal-stat duels. Buffet now loses a stack when the extra Qi is paid. Reduced Tailwind, Shock, Spear penetration and the base damage of Twin Gleam and Gleam Dash. Strengthened Fist Shield, Poison, Bloom, Gash, Injury, Burn and selected starter attacks. Minimax shares the engine’s Poison and Bloom rates. No profiles were promoted.
- Added distinct deals per school matchup, seat swaps over consecutive pairs, deal validation and school totals to the [automated playtests](testing.md#combat-and-training). The original shared deal is available for [before-and-after comparisons](testing.md#school-balance). Added regression checks for school passives, paid surcharges and reporting.

- Added the [automated playtest framework](testing.md) for all 144 school, preset and oath combinations. Isolated runs record earned progress, chapter costs, encounter losses and saved endings. The pilot checks the Late-stage gate and can navigate Galehaven’s enlarged walking map. The driver keeps manifests and per-job logs, resumes matching work and reports incomplete jobs.
- Added visiting-student and single-save routes for the 96 School Hall requests. The pilot earns reputation, follows trial and delivery routes, uses owned decks and checks saved claims. Automatic unlocks, blocked objectives and prepared contract checks are reported separately.
- Added paired Minimax simulations, per-realm seat checks against the 47–53% target, matchup and card observations, and isolated offline GA jobs with finalist decks and tactics. Added [screening results](testing.md#automated-playtest-screen), driver regression tests and Python cache exclusions. Gameplay settings and deployed profiles are unchanged.

- Added [earned campaign and school request checks](testing.md#earned-campaign-and-school-requests). The campaign pilot starts a Thunder Vanguard, earns cultivation and materials, fights live Minimax opponents, and checks the saved ending. The request suite exercises acceptance, qualifying and rejected evidence, claim limits and persistence for all 96 requests.
- Corrected [School Hall progress](mechanics.md#school-trials-and-deliveries) to use actual damage, healing, Shield, Qi, marks, stack spends, debuff removal and bonus draws. Progress stops at each target. Orbiting Swords, Meteor Shower and Razor Storm now offer ways to earn their schools’ detonation or release techniques. Voidtooth’s armored beasts and Depth Lord start with Stone Skin for the Spear challenges.
- Matched Chapter 5’s three mandatory Fangspine material trials to the next realm’s Mid stage after repeated losses in campaign tests. They keep their boss decks and special openings. The ordinary Depth 10 Lord remains Late.

- Aligned [The Ninth Oath](chapters.md) with the playable route. Residents point to the correct entrances, investigations require their records, campaign battles show the local sites, and the journal follows the chosen oath. Corrected speaker lines and directions in the [dialogue manuscript](dialogue_script.md). Returning to the shelter, archive, council, tribunal and ward line now reflects the witnesses’ progress.
- Gave School Hall trials named opponents and enforced the Moonglass duel, Sword deck, Titan waves, Lotus meditation, Judge Peak streak, distinct scroll depths and named delivery destinations. Fixed Sword Intent tracking. Separated Nhalira from the Fangspine guardian and reserved Depth Lord rewards, quest credit and rematches for actual Lord victories. See [school requests](mechanics.md#school-trials-and-deliveries).
- Updated the [Galehaven checks](environment_sprites.md#galehaven-verification) for its 54 entrances, four roads and separate walking and mainland layouts. Added [campaign regression checks](testing.md#story-consistency) for all twelve starting schools, evidence, return visits, trials, ward bearers and ending markers.

- Added a [combat AI research library](../Papers/README.md), [implementation comparison](../Papers/COMPARISON.md) and [findings summary](../Papers/SUMMARY.md). A standalone Godot probe records how training, campaign and validation budgets affect Minimax decisions on the same 24 positions. Gameplay and profile selection are unchanged.
- Minimax now learns from visible actions within each duel, plans school and mixed-deck combinations, checks winning lines and risky replies, and reports completed search depth and sampled outcomes. Bosses shift priorities as HP falls and telegraph a heavy attack that players can interrupt.
- Moved genetic optimization out of live encounters. Paired Minimax tournaments diversify populations, audit missed wins and survivable losses, and compare finalists with the incumbent before exporting a profile. Added [combat AI tests, diagnostics and training instructions](combat_ai.md).

- Renamed the default branch from `Trial-Branch-Testing-Purposes-Only` to `main`.

- Merged `seamless-town-route` into `Trial-Branch-Testing-Purposes-Only` to consolidate town routes, village illustrations and Galehaven artwork on one branch.

- Replaced the village sprite composites with original north-up illustrations of the buildings, grounds, walls, vegetation and static fixtures.

- Composited each village’s buildings into registered map artwork, replacing individually rendered building sprites.

- Expanded the Driftwood concept’s paved lanes, painted grass, river shallows and earthen routes across all 36 villages and the connected mainland. Added a painted overhead house façade that uses the existing doorstep registration.

- Added a Driftwood exterior art preview, with painted village paving, grass banks and the trail toward Galehaven registered to the connected mainland.

- Refined the existing artwork for the eleven other capital exteriors at three times their original texture dimensions, with local detail enhancement and matching filtered gate roof crops.

- Repainted Galehaven’s exterior districts in the approved garden style. The city detail texture follows the existing painting, entrance locations, road grid and depth layers.

- Added a localized close-view art study for the stele garden, refining its existing foliage, stairs and path edges.

- Restored the original Galehaven planting and tripled close-view texture density along each axis. Visible chunks reconstruct from the compact city artwork in the background.

- Redrew Galehaven vegetation with tree silhouettes and grass tufts, reduced exterior camera magnification to 3×, compressed the city detail art, and opened additional painted road and stair cells. Restricted ceramic relief to dark, cool roof surfaces.

- Reconstructed the complete Galehaven exterior at 7,240 × 5,430, extended painted surfaces onto the mainland approaches, and enabled surface detail at intermediate zoom levels.

- Applied the approved close-view art to Galehaven, with registered cottage artwork, shared architectural materials, sharper terrain edges, and seven district gameplay review points.

- Galehaven keeps the hero’s walking cycle across tile boundaries and shows a translucent copy of the current animation frame under occluding scenery. Magnified roof tiles, timber, stone, foliage and water have reference-anchored surface detail. Shared-depth row runs reduce the full city geometry to 52,980 quads.

- Replaced Galehaven’s enlarged block collision with a foot-contact street map, corrected the 54 entrance approaches, and routed walkers under the gate roofs between solid piers. Close views use 4,344 × 3,258 reconstructed color samples. Architecture and foliage use silhouette depth masks.

- Expanded playable Galehaven fourfold along each axis, sized ordinary house doors to the standing hero, and mapped entrances, routes and mainland gates onto the larger grid.
- Added reproducible Godot player-frame measurements and documented the road and door scale conflict in the Galehaven reference.

- Replaced the simplified Galehaven geometry with one colored square per supplied reference pixel in the Godot exterior renderer.

- Added hand-placed Galehaven waterfront, plaza, cave, arena, and wall details to the in-game pixel renderer.

- Added a native 3840 × 2880 Galehaven geometry blockout for reviewing the traced layout, with image-space pavement connectivity checks.

- Redrew Galehaven from code-defined pixel geometry following the approved city layout and its 54 entrance approaches. [Galehaven layout and verification](environment_sprites.md#galehaven-layout)

- Rebuilt Galehaven from modular walls, roof pieces, gates, stairs and door blocks. Connected 54 entrances to the civic plaza and retained all 23 numbered story rooms. [Galehaven layout and verification](environment_sprites.md#galehaven-layout)

- Replaced the Galehaven backdrop with terrain, buildings, and scenery built from the approved sprites. The old capital painting no longer loads in the game.

- Integrated the 45 rebuilt Galehaven buildings and all 24 approved environment sprites at their fixed design positions across the three overworld layers.

- Added Design Anchors and Gate Walkthrough to Galehaven’s location HUD. Review registered landmark placements on the live map and follow the walkable route beneath the south gate.

- Separated Galehaven’s registered capital artwork into ground, architecture at character height, and overhead roofs. The three layers preserve the original image and fixed positions while the southern gate remains walkable.

- Added a dedicated overhead pass for capital and village gate roofs. Terrain draws underneath the character and fixture pass, with walls, rails, and gate posts at character height. Gate walkability still comes from the map tiles.

- Rejoined four disconnected mainland road sections, including the Water Village 3 approach. Capital NPCs and fixtures leave the full street network connected, and clicking an ordinary road or bridge tile walks to it.

- Registered the 12 reviewed capital paintings directly in the streamed exterior. Fixed walking grids follow the visible courts, bridges, stairs, and entrances. All 23 room IDs per capital, resident IDs, and four seven-tile road openings stay attached to their stories and travel routes.

- Connected the campaign’s 48 settlements, 17 Border Passes and mainland routes on one world grid. The view shows the actual street, bridge or pass ahead before the player crosses. Crossing preserves the player’s lane and the camera’s sightline. Shared road and water terrain tiles join across the boundary.

- Replaced the Rift Gate region list with a three- or four-column grid of in-game map previews. Region names sit beneath the images. Locked regions show a padlock and their unlock requirement. The depth picker retains unlocks, free entry and Quick Hunt.
- Moved settlement travel to visible boundaries. Capitals have seven-tile road openings and villages have five-tile openings. The mainland approaches join regional roads, and crossing in either direction keeps the side and lane. Building doors serve their own interiors.

- Removed the oversized stone rectangles behind town buildings. The lower façade blocks movement while open ground behind the roof stays walkable. Buildings keep their existing doors and return points.

- Rendered country roads with packed earth from their regional tilesets. Paving begins near each town and continues across its marked entrance lanes, so the approach reads as part of the same road.

- Added 48 larger groves, ponds and rock formations along the stretches between settlements. The features break up long views of empty ground and leave the existing paved routes connected.

- Gave all 17 Border Passes fixed terrain features on both sides of their through-roads. Groves, meadows, marsh pools and rock shelves vary the crossings while keeping the existing guard posts, bridges and exits connected.

- Kept the animated river surface continuous across dominion boundaries. Bridge decks now use continuous planks with rails along the water-facing edges, and only the nearer side of a shared Border Pass is labeled while walking.

- Framed dominion borders with rocky shelves or woodland, leaving the existing roads and river bridges as visible openings. Only those openings lead into a Border Pass. Added wet shoreline edges and reed stands, and moved Frost Bridge cues from dry ground to real pond banks.

- Connected the north, east, south and west roads of every settlement to matching mainland approaches. Crossing a road inward arrives on that side of town, and leaving returns to the pavement just outside it. Quest navigation points to the closest approach. Small gardens and trees break up large paved forecourts where the surrounding streets can stay connected.

- Dressed the roads around all 48 mainland settlements with fixed groves, meadows, ridges, ponds and marshes. Existing forests now have denser, biome-specific tree stands with gaps for walking. The authored rivers, lava, bridges and road network retain their geography.
- Gave mainland mountains and Border Pass cliffs up to three rock shelves, with separate rock tops, exposed faces and sides. Adjacent streamed windows show the same relief where they overlap.

- Added a contrasting stone cap to town perimeter walls.
- Replaced city, village and Border Pass arches with roads continuing through their map edges. Road openings use the available space, carry a destination label and retain directional town arrivals, bridges and travel costs.

- Added nearby building and door labels, a gold waypoint for each main quest and preparation step, and a Town Directory that lets players mark a building entrance. The tracker identifies the next door, contact or object, and an edge arrow gives the direction and distance when it is out of view.
- Gave the selected school's instructor one physical post at the home Pillar Hall after the opening. The School Hall Registrar still handles card quests. Story areas now use labeled two-way doors inside their host buildings. The Chapter 1 shelter connects through the Inn, with its east door leading to the Mill Road.
- Put the Debt Collector’s Captain beyond the Chapter 1 barricade and gave the captain a visible battle stance using the existing guard art. Field-only combatants can use their standing and movement frames when dedicated battle art is missing.
- Reworked the in-game campaign menu around the active quest and a clickable town map. Section tabs sit beneath the character summary, with Save Story and Title Screen in Game and a close button that returns to the same walking tile.

- Clarified the story dialogue, narration, and quest records in all nine chapters. The opening introduces the mentor as the teacher who raised the hero and explains the rescue, the mentor’s death, and the countdown to the Great Breach. Evidence and ending scenes explain what players discover and why it matters.

- Revised conversations across all 52 story scenes. Deng remembers the cart tally at the Archive, Xu and Ji face the cost of the medicine together, and the mentor’s unfinished conversation returns in the letter and at the threshold.

- Rewrote the opening, nine chapters, and ending scenes. The evidence players inspect now carries the investigation, and consequences such as the medicine shortage, grain loss, and Fangspine crossing recur in later scenes. Updated the story bible and regenerated the dialogue manuscript.
- Revised all 45 main-quest objectives. The tracker and quest log name contacts and map landmarks, update after inspections, explain the next breakthrough requirement, and count final ward confirmations. The recorded evidence describes what the player can see on each document or site.
- Extended the campaign route checks to cover tracker changes after reading evidence, reloading a save, completing Foundation preparation, and confirming the final wards. Verified the full story routes from Fire and Sword.

- Keep the hero on the left and the current conversation partner on the right during dialogue. Dim the listener’s portrait and show the active speaker at full brightness.
- Keep campaign decks usable when a realm increases the required card count. Fill vacancies from owned and unlocked cards first, then supply the school reserve or a validated training deck if needed. Apply the same recovery to older campaign saves.
- Restored the authored smithy sprite and grounded workshop, market, guard, foliage and crate art. The live world reads a compact portal index before loading regional terrain and props. Added checks for all twelve starts, 48 settlement renders, save migration and streamed edges.
- Connected the regent hearing and tribunal to local evidence, battles and post-resolution records. The council issues the Void anchor on site, and the tribunal keeps the mentor’s personal letter separate from the public technique register.
- Added the Outer Witness Line, four saved ward confirmations and the Throne threshold. Ravak’s encounter follows the final revelation and informed oath choice. Defy, Bind and Obey each end in a distinct explorable scene, with Defy retaining Sovereign free roam.
- Connected Chapters 2–6 to the Refugee Registry, Furnace Convoy Yard, Lakeside Relief Post, Fangspine Refuge, and Whisper Archive. Each site has its own approach, expedition checkpoint, evidence, witnesses, confrontation and resolution. The quest tracker names the next location.
- Rebuilt restored names, freed workers, flood damage, Fangspine allies and corrected archive records from saved chapter progress. Archive authentication now happens at the local desk using the same Dao Fragment requirement.
- Connected Chapter 1 to exploration. Meet the home Pillar Hall instructor, enter the Relief Shelter near the inn, and follow the mill road to Deng and the stranded carts. The recovered order and witnesses lead to Duan at the damaged gate, then back to the shelter for the Foundation resolution.
- Story scenes and battles started in the world return to the player’s current location. An interrupted expedition can be retried from its contact. The cleared road, sheltered survivors and repaired gate are rebuilt from saved quest progress.
- Integrated the corrected fixed map pack into campaign walking. The mainland streams the 12 authored regions with their repaired river crossings, 48 settlement maps and 17 Border Passes. Settlement doors, service interiors, directional arrivals and pass action costs carry over. Existing saves recover to an authored arrival when their saved tile is blocked.
- Imported authored building footprints, NPC posts and prop collisions using the game’s pixel-art tilesets and façades. The conversion validates source terrain, dimensions and portal arrivals. The standalone atlas, Maw samples and legacy preview links stay outside campaign travel.
- Added a shared deck editor to AI Arena and Boss Duels. Search and filter cards across all schools, then add, remove, or replace cards with live deck validation. The Arena supports custom decks on both sides at any match realm. Boss Trials offer a main school and realm selection, and campaign rematches start from a copy of the saved deck when it passes validation.
- Directional movement effects such as Lightning Step, Shadow Step, and Ripple Slip now travel from either caster to the opposing fighter. The effect fades at the end of its path while Evade remains on the caster. Local hops play above the caster.
- Intent Release now erupts at the defender’s feet. Stationary attacks such as Charge Up and Harden Skin play on the defender from either side of the arena. Self-only effects such as Qi Shield play on the caster.
- Added mirrored diagonal travel for angled battle effects. Rending Edge rises toward its opponent, and Meteor Fists and Hundred Demon Blade descend from the attacker’s side. Gleam Dash reaches the defender, and Wildfire Sweep travels along the ground. Beast and Bandit attacks now show a slash at the defender, damaging stances show a separate contact flash, and either fighter’s cast tucks the card hand out of the way.
- Aligned skill movement with the effect art. Sideways attacks such as Furnace Roar cross the arena, waves and rolling boulders travel along the ground, downward swords drop, and pillars grow from the ground. Corrected Triple Arc’s flight direction and kept the shield and debris in several attacks at the point of contact. Vertical effects reveal their main frames during release. The battle smoke test verifies each card’s sheet, release path, facing, and impact frames from both sides.
- Reclassified 19 skill effects that crossed the arena. Ground bursts such as Furnace Roar and Verdant Burst rise at the defender, and close-range strikes such as Bone Cracking Blow play at contact. Grounded attacks mark their landing spot during charge. Cast poses hold their wind-up for anchored spells, keeping the shot drawn in the pose’s release frame out of the animation. Multi-hit skills with anchored effects play the sprite sheet once while the impact flashes repeat.
- Added release-path checks for all school effects on both sides of the arena. The story test fixtures now pass completed battle states to the final victory and defeat callbacks.

### Story integration roadmap

- Recorded the approved Ninth Oath merge and added a phased roadmap for connecting its existing chapter system to world locations, recurring NPCs, physical clues and persistent consequences. Defined a complete Chapter 1 walking route as the first milestone, followed by chapter batches, campaign tuning and release verification.
- Identified quest-specific location access and preservation of current chapter-state saves as early dependencies. Added chapter-specific acceptance criteria, a focused asset plan and the first implementation backlog. These are planning changes; this documentation does not add new runtime interactions.

### The Ninth Oath campaign

- Rewrote the campaign as nine chapters, one per playable realm, with 45 main quests and named realm antagonists. Added conversations, a recurring supporting cast and a causal story from the opening evacuation to Ravak. Renamed the story and cast while retaining Ravak, custom player names and existing art identifiers.
- Added persistent chapter progress, authored story expeditions, quest checklists and completed-scene journal entries. A chapter's exact boss victory and resolution now precede the one-time realm advancement transaction. Ordinary hunts, replayed callbacks, exhibition battles and legacy breakthrough functions cannot bypass the main quest.
- Moved confirmation of the protagonist's origin into Chapter 9's final quest. Removed early revelations from the opening, archive, relic, failure text and boss labels. The informed ending choice follows the revelation, and every route confronts Ravak.
- Reframed the thirty-year deadline as the Great Breach caused by the opening seal fracture. Manual entry, expiry, retries and reloads share the final-quest gate. Added stable ending IDs and compatible migration for existing version-2 campaign saves and boss unlocks. Story checkpoints now flush a temporary file before replacing the prior complete save.
- Added dialogue scenes with individual speakers and portraits, literal custom-name substitution, and completion only after the final line. Pending scenes survive reload. Replaced the deceased mentor with the living instructor in the home hall after the opening.
- Preserved the application's existing save directory while changing its visible title. Updated the story, mechanics, world, art mapping and verification documentation, added a complete dialogue manuscript with a reproducible export command, linked historical design records to the new rules, and added chapter/presentation regression coverage.

### Earlier work on this branch

- Turned the opening Rift Gate scene into a conversation with the selected school’s mentor. The mentor stands beside the hero and both portraits face inward. The final narration clears the guest actor and returns control at the same tile.
- Assigned an explicit release motion to all 144 school effects. Avalanche drops over the defender, Tidal Surge rises at their feet, and stance effects such as Stone Stance stay with the caster. Anchored effects compensate for transparent frame padding on both sides of the arena. Unclassified effects stay in place.

- Rebuilt the opening screen as a single vertical menu beside a cast splash with Lantern, Lin Yue, Qiu Lan, and Ravak. New Game opens its own setup with a live hero and mentor preview. Playtest opens its separate realm setup. Back or Esc returns to the title menu.

- Replaced the Settlement action list with an illustrated directory that uses each town’s building art and positions. Cultivation, shops, Pillar audiences, tournaments and village requests open through their local NPCs. The upper-right × resumes walking, and the adjacent Menu contains Save Story and Title Screen.
- Reviewed all 144 school effect sheets and corrected motion on 27. Falling attacks such as Meteor Fists descend onto the defender, eruptions such as Nine Springs Torrent start at their feet, and arrays and seals such as Heaven Sundering Array form on the defender. Projectile effects still cross the arena.

- Redesigned the title, AI Arena, Boss Duels, campaign, character menu, shop, overworld HUD, travel atlas, NPC interaction, dialogue, touch controls and battle HUD around Tianxu’s palette and existing pixel art. Boss Duels now previews the selected fighter and their unlock status. The campaign shows illustrated deck and collection panels, and the character screen shows vitality, cultivation and combat stats at a glance. The atlas includes matching map symbols and supports arrow-key selection when focused.

- Rebalanced the twelve schools' builders, detonators and Divine cards. Dawn Edge and Twin Gleam now build the same visible Bleed that Sword finishers spend. Finishers keep their base hit, and a missed attack leaves its stacks and conversion Shield available. Updated school passives, late-realm preset decks, the AI's valuation of combat stacks, and the second fighter's opening Shield, now 12.5% of max HP.

- Gave all cards in the battle hand the same scale and let angled cards extend below the viewport. Hits that reduce HP now show a red slash and a floating red number for the HP lost after Shield.

- Enlarged battle skill effects to about 2.5× at the standard viewport, including the charge glows, trails and impact rings. Increased the size of the battle cards and aligned the raised fan with the bottom of the screen.

- Gave skill cards a continuous charge, release and impact sequence. Tier I skills run for 1.50 seconds. Higher tiers build longer and land with larger shockwaves. Pillars, eruptions and falling strikes now form at the enemy's position. HP and Shield update at impact, and defensive and movement skills resolve around the caster.

- Integrated the latest Immortal Fate pixel pack. Heroes, townsfolk, enemies and bosses use the new frames and portraits, and heroes use school-specific combat poses. Added 21 biome palettes with animated liquids and stable shore edges at streaming boundaries, school-specific halls, themed room furnishings, field obstacles, HUD meters and map markers. Removed obsolete sheets, unused resident combat poses, redundant beast walks, duplicate terrain and status exports, and unused battleback resolutions. Refreshed the 87 drone views with the replacement art.
- Replaced the 87 drone-view PNGs with current Godot renders, including every redesigned capital and village. Updated the preview manifest with the current map titles and grid sizes.
- Rebuilt all 12 capitals and 36 villages around distinct street plans. Added village school branches, inns, restaurants and training grounds, and grouped capital sect courts, market halls, clinics, housing, gardens and services into neighborhoods. Gate wardens and other outdoor NPCs now have spaced posts tied to a place. Building fronts open their existing doorways and interiors.
- Integrated all 144 replacement school card illustrations, including Crescent Cut, with the realm frames and live card rules. Removed duplicate full-card renders, separate frameless icons, copied backdrops, and the old raster card frames and back.
- Added Qi Shield’s dedicated illustration and deck icon. Its battle card uses the Spirit frame and live card rules.
- Gave the second fighter opening Shield equal to 10% of max HP while retaining the first-turn +1 Qi. Added Arena two-game sets with alternating openers and a seeded balance report by school and realm.
- Isolated AI search from the live hidden draw order and battle RNG. Both policies replan from the actual hand when a mid-turn draw resolves.
- Grounded duel sprites on the painted foreground across the 100 battle backgrounds. Added contact shadows and moved fighters inward on narrow platforms and the rope bridge.
- Reworked paths and settlement districts across all 12 capitals and 36 villages. Added connected canal bridges, public gardens, markets and work yards, furnished interiors, and moved residents to the street edges. The notice board and Lantern Tower interact directly from the map.
- Calibrated crop, scale and ground contact for 45 static overworld assets. Replaced the angled village gate with a front-facing open arch with level stone feet. Removed neighboring sprite fragments from prop crops, added contact shadows, and aligned actor depth sorting with fixture bases.
- Added directional town arrivals, readable road and gate signs, and a signed landmark with a supply chest in each dominion. The travel atlas shows the player's location, 48 settlements, and 17 Border Passes.
- Framed capital approaches and roadside landmarks with fixed planting and terrain beds. Softened grass, water and paving tints and gave mainland lava its own atlas cell.
- Replaced angled settlement façades with front-facing clinic, inn, hall, and house sprites. Their foundations join the street paving and the centered steps line up with the entrance tiles.
- Replaced curved mainland terrain and pass edges with tile-aligned rectangles and stepped corners. Forest floors are walkable between visible tree trunks, and canopies extend over nearby tiles.
- Made campaign maps fixed across encounter seeds. The mainland uses placed landscape features, settlements use fixed lots, lawns and connected streets, and Maw depth layouts replay from a single layout seed.
- Aligned each building warp with its painted door or stairs. Clicking the door approaches from the front, and exiting returns to the connected sidewalk. Existing saves recover to an arrival tile if a layout change blocks their saved position.
- Turned map characters toward each other for dialogue and pointed angled portraits inward. Kept field idle poses on one frame and skipped the small reference sprite in the male hero's upward walk to stop size flicker.
- Stretched dialogue across the full bottom edge and docked the character sprites directly on the upper border.
- Varied ground, water, and paving art by seed and tile position. Ground and water now show three FastNoiseLite elevation shades. Shallow water uses a continuous water tile and wider paths use solid paving.
- Grouped NPC portraits with their interaction buttons and aligned the dialogue portraits above the text box. Names appear below each portrait. The male hero preview skips the stray pixels at the top of its source sheet.
- Enlarged battle fighters and centered them above Basic Strike and End Turn, with their feet level with the raised card fan. Skill effects travel between the new fighter positions.
- Show the result of route and Border Pass duels over the walking map. Victory keeps the player on the battle's starting tile and shows XP and Spirit Stones earned. Defeat shows the result at the last settlement after recovery.
- Added a shared terrain generator using Godot's built-in FastNoiseLite, world-coordinate sampling, and layer seeds derived from the complete 64-bit world seed. Directional ledge metadata preserves south-facing ledges in legacy maps.
- Wired Fire into the mainland noise generator. Settlement anchors are fixed across seeds. Fire reserves settlement footprints before adding terrain and uses weighted A* for trails and pass roads. Fire's lava is blocked, with shallow springs and ash ground around it. Blocked mainland save positions recover to the last settlement's road.
- Replaced the removed Sword Jian resources with the Tianxu atlas, school buildings, settlement fixtures, Rift Gates, and pickups. Terrain reflects each dominion, and bridges and interior floors have their own tiles. The campaign and Azure Hamlet still use the same 16 × 16 movement grid.
- Added male and female hero appearances to New Story and used the saved choice for overworld movement, dialogue, and duels. Town services, Pillars, Maw beasts, and bosses use the replacement sprite sheets and portraits.
- Added fighter poses and 144 school-art effects to the main game's duels, with travel, hit, guard, and defeat visuals driven by battle events. Both fighters fit above the card hand. The dialogue panel, inventory frame, and battle action buttons use the new UI art.
- Fixed ending recovery to rebuild the campaign from the saved world seed and location. Harvest Day now opens the required path choice, and losing a final duel on the deadline ends the run.
- Refreshed dispatch progress when dialogue closes, enabled Thunder's Judgment Echo challenge, and counted evaded Basic Strikes for quests that forbid the action.
- Restored cave miasma and limited Maw beast placements to terrain reachable from the Rift Anchor. Earth now loses 25% of its Shield at turn start, and advanced Sword arts can spend stacks from starter cards.
- Limited breakthrough deck autofill to cards the player owns.

- Added a game logic audit covering overworld generation, quests, cultivation, story, combat, saves, interface, and AI. The report includes reproduced failures, proposed fixes, and acceptance checks for all 96 school card quests. Updated the current mode description to reflect the fixed player appearance in New Story.

- Integrated the higher-resolution Sword Jian terrain atlas and character sheets while preserving the overworld movement grid. The Azure Cloud variants appear in the Azure Hamlet playtest, and Su Lanqing's sprite and portrait are used for the Azure Innkeeper.
- Removed the floating Play label from battle cards and centered the Qi, cooldown, and realm values in their frame medallions. Mulligan keeps its Swap and Selected labels.
- Added descriptions to status tooltips. The hand slides down and straightens during skill animations and enemy turns. During enemy turns, clicking a card raises the hand for inspection and clicking it again lowers the hand.
- Added 28 combat status icons with live stack counts and tooltips for both fighters.
- Enlarged skill illustrations within battle cards by 18%.
- Battles now use backgrounds matched to their map, dominion, Hollow Maw zone, altar, or arena.
- Battle cards combine skill illustrations, scene backgrounds, and realm frames with live card stats. The battle hand fans out, and hovering or focusing a card brings it forward. The deck menu shows skill icons.
- Enlarged battle cards and placed Basic Strike and End Turn on either side of the hand. End Turn now grants 2 Qi and draws a card, subject to the usual caps and Clear Spirit bonus.
- Tempest Cage now requires five wins in four rounds or fewer, since battle Meditate was removed.
- Added regression checks for End Turn recovery, the card catalog, biome backdrops, status icons, and hand interaction during enemy turns.
- Added repository instructions for keeping the changelog and affected Markdown files current. Ignored Godot's generated translations from the battle backdrop catalog CSV.

## 2026-12-06 · Tianxu overworld art and interactions

- Replaced placeholder terrain in the overworld with the Sword Jian tileset. Terrain edges connect across neighboring tiles, and Maw maps use a separate miasma layer.
- Added animated player and Sword disciple sprites, character portraits, and settlement props such as sect halls, herb stalls, shrines, bridges, and Rift Gates.
- Updated settlement layouts to account for building footprints and prop placement. The camera zooms in on the pixel art, and characters and props render in depth order.
- Added contextual interaction prompts and expanded click targets for buildings and Rift Gate arches. Updated the location HUD, dialogue, quest tracker, and title screen styling.
- Updated the story smoke test to cover walking to a Rift Gate before its interaction panel opens.

## Earlier milestones

- `cb65a99` Added campaign boss rematches and unlocked boss trials.
- `bd9d19c` Expanded the Tianxu campaign, battle interface, and AI playtesting.
- `bac105e` Introduced the playable cultivation RPG preview.
