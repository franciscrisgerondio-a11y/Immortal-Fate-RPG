# Immortal Fate RPG · The Ninth Oath

Explore Tianxu, build a deck from twelve martial schools and advance through nine cultivation realms. The campaign has three oath endings and a thirty-year deadline. AI Arena and Boss Duels let you try battles without changing campaign progress.

**Run the game.** Open [project.godot](../project.godot) in Godot 4.7, let the editor import the assets, then press F5. Choose **New Game** for the campaign. **Playtest** opens the older Hamlet prototype.

## Find a guide

| Task | Where to start |
|---|---|
| Learn combat, cultivation or school quests | [Battle rules](mechanics.md#current-battle-rules-and-controls) · [Progression](mechanics.md#7-stage-breakthrough) · [School requests](mechanics.md#school-trials-and-deliveries) |
| Work on the campaign | [Chapter state and gates](chapters.md) · [Chapter map](story.md#4-player-safe-chapter-map) · [Story bible](story.md) · [Dialogue manuscript](dialogue_script.md) |
| Edit maps, buildings or art | [World systems](world_building.md) · [Environment art](environment_sprites.md) · [Galehaven](environment_sprites.md#galehaven-layout) |
| Follow the AI from New Game to the endings | [Plain-language walkthrough](ai_workflow.html) · Open the file in a browser. Contains ending spoilers. |
| Plan and run the Minimax and GA study | [Roadmap](research_roadmap.md) · [Phase 6 results](../Papers/phase6/README.md) · [Baseline report](../Papers/phase1/README.md) · [Fixed research settings](../Papers/phase2/medium.json) · [Runner](testing.md#phase-3-comparison-runner) · [CSC 171 paper](../Papers/README.md) |
| Inspect a decision or train a profile | [Minimax and offline evolution](combat_ai.md) · [Research findings](../Papers/SUMMARY.md) |
| Verify a change | [Test commands](testing.md) · [School balance](testing.md#school-balance) · [Campaign results](testing.md#earned-campaign-and-school-requests) |
| Trace project history | [Changelog](CHANGELOG.md) · [Decisions](DECISIONS.md) · [Earlier sources](#design-sources) |

The story bible, manuscript and chapter tests contain spoilers. The chapter map lists player-safe objectives.

[Modes](#current-game-modes) · [Interface](#interface-design) · [Travel](#overworld-and-interaction) · [Campaign](#cultivation-quests-and-story) · [Combat](#combat-and-ai) · [Remaining work](#remaining-work-and-verification)

## Current game modes

| Mode | What it provides |
|---|---|
| New Game | Opens the New Game setup with a name, school, build, hero appearance, and optional encounter seed. Begin Story starts in the selected school’s capital on the fixed campaign map. |
| Continue | Loads the existing save slot. Campaign saves retain the encounter seed, location, cultivation, cards, and quest progress. |
| AI Arena | Offers a tutorial, human and AI matches at any realm, mixed-school deck editing for both fighters, spectator play, same-seed rematches, two-game sets with alternating openers, match comparisons, and battle history. |
| Boss Duels | Replays saved campaign victories against Tribulation Echoes and Depth Lords. Completed endings unlock their final bosses immediately. Trial opens the entire roster and offers school presets, custom decks, and a choice of player realm. Exhibition battles grant no campaign rewards or progression. |
| Playtest | Opens its own setup for school, build and starting stage, then starts the legacy Hamlet prototype. |

## Interface design

The title screen previews the selected hero and school mentor. Esc returns from setup to the main menu. In the campaign, use the following controls.

| Action | Control |
|---|---|
| Walk or run | WASD or arrow keys. Hold Shift to run. |
| Approach and interact | Left-click an NPC, object or entrance. Move manually or right-click to cancel. |
| Open the quest log | Press Q or Esc while walking. Close with Esc or × to return to the same tile. |
| Mark an entrance | Choose a building in Town. **Follow Main Quest** restores the quest marker. |
| Survey the mainland | Press M and select a dominion to see settlements and visits. |
| Save or leave | Open **Game** and select **Save Story** or **Title Screen**. |

<details>
<summary>Menu layout and visual references</summary>

The dark jade panels, brass borders and serif headings carry through the title, campaign and exhibition screens. The title pairs a vertical menu with Shen Yu, Bai Qinglan, Tang Mingxia and Ravak. The campaign menu groups Quests, Town, World Map, Rift Gate, Requests, Deck, Bag and Journal under the character summary. The deck editor shows equipped cards and collection art side by side.

The title design references the character-led composition and vertical action list in The Witcher 3, and the separate character setup and large preview in Baldur’s Gate 3. [The Witcher 3 title screenshot](https://media.gdcvault.com/gdc2018/presentations/Hemovich_Vanessa_SchemaMightierThanSword.pdf#page=21) · [Baldur’s Gate 3 character creation](https://playcraft.space/gallery/baldur-s-gate-3/create-hero-character-creation/)

The research references were wuxia pixel-art presentation in [Wandering Sword](https://store.steampowered.com/app/1876890/Wandering_Sword/), scene-first framing in the [Octopath Traveler II screenshots](https://press.es.square-enix.com/Octopath-Traveller-II/Focus/Octopath-Traveller-II-screenshots) and [Sea of Stars press kit](https://sabotagestudio.com/presskits/sea-of-stars/), and Xbox guidelines for visible [focus](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/112) and [contrast](https://learn.microsoft.com/en-in/gaming/accessibility/xbox-accessibility-guidelines/102).

The settlement layout follows the principle of tying services to recognizable buildings, as shown in the [Tale of Immortal sect screenshot](https://cdn.cloudflare.steamstatic.com/steam/apps/1468810/ss_08b2e18dbb11333791d35fed9338a6e6eedd923a.1920x1080.jpg?t=1656671880). Save and title commands share a game menu, as in the [Divinity Engine game menu](https://docs.larian.com/Game_Menu).

</details>

## Overworld and interaction

The mainland connects 12 capitals, 36 villages and 17 Border Passes. Walking and using building doors are free. Entering a pass or a different settlement uses one of three daily action slots. The Lantern Network opens at Realm 4 for eligible visited capitals.

Use a Rift Gate to choose an available Hollow Maw zone and depth. You can enter the map or start a Quick Hunt. See [world geometry](world_building.md#5-world-structure-and-scale), [Galehaven](environment_sprites.md#galehaven-layout) and [depth rules](mechanics.md#6-the-hollow-maw-zones-and-depths).

<details>
<summary>Map layout, route encounters and interactions</summary>

- **Scale.** The 1,280 × 960 mainland streams 32 × 32 chunks. The 480 × 270 overworld uses 16-pixel tiles beneath a 1920 × 1080 interface. The default window is 1440 × 810.
- **Travel.** Capitals have seven-tile road openings and villages have five. Each entrance lines up with its mainland approach. Walk into a doorway, click it, or face it and use Interact. See [settlements](world_building.md#9-settlement-generation) and the [art review](environment_sprites.md#reference-observations).
- **Encounters.** Victory leaves you on the route tile. Defeat returns you to the last settlement. The encounter seed changes opponents and weather while the roads and towns stay fixed. The [save rules](mechanics.md#13-save-data-and-migration) explain position recovery.
- **Rift Gate.** Zone cards show previews, locks and unlock conditions. Cultivation unlocks zones, victories open deeper floors and the ninth zone belongs to the finale.
- **People.** The selected hero and mentor meet at the home Rift Gate. NPCs turn toward the player during dialogue. Portraits face inward and the listener dims. Ruan Qinghe also appears as the Azure Innkeeper in the Hamlet prototype.

</details>

## Cultivation, quests, and story

The story starts at your home Rift Gate. Follow the gold marker through five quests in each of nine chapters. The current chapter’s story encounter, boss victory and resolution govern advancement. A pending conversation resumes on reload. The School Hall offers optional card requests, and the Requests tab lists village dispatches.

See [chapter objectives](story.md#4-player-safe-chapter-map), [progression rules](chapters.md) and [save migration](mechanics.md#13-save-data-and-migration).

<details>
<summary>Story progression and endings · spoilers</summary>

The seal fracture starts the thirty-year countdown. After the mentor dies, the living instructor takes over the home Pillar Hall. Chapter 9 reveals the protagonist’s origin before the choice between Defy, Bind and Obey. Each route faces Ravak. Missing the deadline without meeting the entry requirements leads to The Broken Sky.

See [final quest and revelation](chapters.md#final-quest-and-revelation) for emergency entry, retries and the oath-specific ending areas. The [ending rules](mechanics.md#12-endings-and-final-battles) cover Sovereign free roam.

</details>

<details>
<summary>Narrative influences</summary>

The narrative takes broad structural inspiration from late-2010s cultivation fiction: resources create rivalries, advancement changes social responsibility, mentors leave lasting consequences, and mysteries unfold alongside immediate problems. Its characters, causal chain, nine oaths and ending dialogue are original. Sources and access limits appear in the story's research appendix.

</details>

## Combat and AI

Each school has twelve arts. Build marks with starter attacks, spend them on finishers, and manage Qi, Shield and cooldowns. [Battle rules](mechanics.md#current-battle-rules-and-controls) cover damage, turn order and school effects.

- **Minimax** chooses live enemy actions. Boss phases and interruptible attacks influence its evaluation. Random is available as an Arena baseline.
- **Genetic Algorithm** jobs optimize profiles offline using [separate training, validation and test deals](combat_ai.md#experiment-seeds). The [balance review](../Papers/phase7/README.md#rival-balance-review) qualified Sword and Earth rivals at realms 1 and 9. Other rivals and bosses retain their existing settings.
- **Two-game sets** keep the decks and shuffle seed fixed and alternate who opens. The [school balance check](testing.md#school-balance) also exchanges shuffle assignments between schools.

See [combat AI and training](combat_ai.md) for search limits and deployment rules.

<details>
<summary>Battle presentation and animation showcase</summary>

The battle HUD shows HP, Shield and Qi, with 28 status icons and live card values. Basic Strike and End Turn flank the hand. Cards lower during skills and enemy turns. Select a card during the enemy turn to inspect it.

Fighters stand on the painted foreground, with shadows and contact points adjusted for each arena. The 144 school arts, Basic Strike and Qi Shield use dedicated effect sheets. See [skill motion](mechanics.md#current-battle-rules-and-controls), [asset metadata](environment_sprites.md#card-and-combat-art) and [manual checks](testing.md#manual-checks).

### Combat animation showcase

The separate Godot 4.7.2 animation package previews 144 skills across 514 fighters. Tianxu uses its effect sheets from `assets/fx/school_arts`.

To run the standalone showcase, extract the animation package separately and open its `project.godot`. Press F5, select an attacker, skill, and defender, then choose **Play Skill Sequence**. Its bundled `README_GODOT_4.7.2.md` describes the preview controls and original sprite library.

</details>

## Remaining work and verification

- Run the [campaign matrix](testing.md#coverage) across all 144 school, preset and oath combinations. Record retries, unfinished routes and human pacing. Verify whether a single save can earn all 96 requests through play.
- Check [school balance](testing.md#school-balance) with more deals and deeper searches. Track the 47–53% opening-player target separately for each equal-strength mirror. The school win rates exclude mirrors.
- Test the top [offline training candidates](combat_ai.md#offline-optimization) under campaign time limits before deployment. The [research comparison](../Papers/COMPARISON.md#experiment-with-the-three-search-budgets) explains why search budgets matter.
- Expand [terrain and prop coverage](environment_sprites.md), NPC schedules, beast behavior, seasonal events, bespoke encounters and battle audio.

## Design sources

Use the linked guides above for current behavior. These documents preserve the assumptions and findings of their original revisions.

| Source | What it records |
|---|---|
| [Game logic audit](archive/game_logic_audit.md) | The December 7 review, proposed fixes and school quest matrix |
| [Story integration roadmap](archive/story_integration_roadmap.md) | Original chapter milestones, dependencies and acceptance checks |
| [Original design notes](archive/original_design_notes.md) | Original card catalog, formulas and AI proposals |
| [Tale of Immortal reference](archive/tale_of_immortal_reference.md) | External genre reference with its own realms, IDs and controls |

Record changes under [Unreleased](CHANGELOG.md#unreleased) and include the affected documentation in the same commit. See [repository instructions](../AGENTS.md).
