# The Ninth Oath

Current game plan for the testing branch. Tianxu is a single-player xianxia RPG with a tile-based overworld, turn-based card duels, and cultivation progression. The AI implementation is the project's focus. The campaign puts the agents into gameplay, and the Arena lets players observe and compare them directly.

## Design sources

- The [original corrected notes](original_design_notes.md) preserve the combat formulas, 144-card catalog, AI design, and original verification targets.
- [Story](story.md), [mechanics](mechanics.md), and [world building](world_building.md) describe Tianxu’s campaign and overworld requirements. This plan describes the current implementation and remaining work.
- The [Tale of Immortal reference](tale_of_immortal_reference.md) supplies genre context. Its ten realms, skill IDs, controls, and locations belong to that game.
- The [decision history](DECISIONS.md) records earlier prototypes and subsequent changes.

## Current game modes

| Mode | What it provides |
|---|---|
| New Game | Opens the New Game setup with a name, school, build, hero appearance, and optional encounter seed. Begin Story starts in the selected school’s capital on the fixed campaign map. |
| Continue | Loads the existing save slot. Campaign saves retain the encounter seed, location, cultivation, cards, and quest progress. |
| AI Arena | Offers a tutorial, human and AI matches at any realm, mixed-school deck editing for both fighters, spectator play, same-seed rematches, two-game sets with alternating openers, match comparisons, and battle history. |
| Boss Duels | Replays saved campaign victories against Tribulation Echoes and Depth Lords. Completed endings unlock their final bosses immediately. Trial opens the entire roster and offers school presets, custom decks, and a choice of player realm. Exhibition battles grant no campaign rewards or progression. |
| Playtest | Opens its own setup for school, build and starting stage, then starts the legacy Hamlet prototype. |

## Interface design

Tianxu’s interface uses dark jade panels, brass borders, parchment text and serif headings. The title has a single menu column on the left and a layered portrait composition of Shen Yu, Bai Qinglan, Tang Mingxia, and Ravak on the right. **New Game** opens a separate setup and previews the selected hero and school mentor. **Playtest** holds the legacy realm selector. Use **Main Menu** or Esc from either setup to return to the title. Illustrated battlebacks stage the Arena, Boss Duels and campaign menus. The Arena displays both fighters and their decks, and the boss register shows portraits and access status.

The title design references the character-led composition and vertical action list in The Witcher 3, and the separate character setup and large preview in Baldur’s Gate 3. [The Witcher 3 title screenshot](https://media.gdcvault.com/gdc2018/presentations/Hemovich_Vanessa_SchemaMightierThanSword.pdf#page=21) · [Baldur’s Gate 3 character creation](https://playcraft.space/gallery/baldur-s-gate-3/create-hero-character-creation/)

The campaign menu overlays the current scene. Tabs beneath the character summary open Quests, Town, World Map, Rift Gate, Requests, Deck, Bag and Journal. Q or Esc opens Quests while walking. The upper-right × or Esc closes the panel and resumes walking on the same tile. The adjacent **Game** menu contains **Save Story** and **Title Screen**. Town shows the actual town plan, the hero’s position, and a list of buildings. Select a pin or building name to return to walking with that entrance marked. **Follow Main Quest** restores the main waypoint. Talk to the relevant NPC or use the local fixture for service actions. The deck shows equipped cards and collection art side by side. The legacy Playtest shares the interface theme. The focused world atlas accepts arrow keys as well as pointer selection.

The research references were wuxia pixel-art presentation in [Wandering Sword](https://store.steampowered.com/app/1876890/Wandering_Sword/), scene-first framing in the [Octopath Traveler II screenshots](https://press.es.square-enix.com/Octopath-Traveller-II/Focus/Octopath-Traveller-II-screenshots) and [Sea of Stars press kit](https://sabotagestudio.com/presskits/sea-of-stars/), and Xbox guidelines for visible [focus](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/112) and [contrast](https://learn.microsoft.com/en-in/gaming/accessibility/xbox-accessibility-guidelines/102).

The settlement layout follows the principle of tying services to recognizable buildings, as shown in the [Tale of Immortal sect screenshot](https://cdn.cloudflare.steamstatic.com/steam/apps/1468810/ss_08b2e18dbb11333791d35fed9338a6e6eedd923a.1920x1080.jpg?t=1656671880). Save and title commands share a game menu, as in the [Divinity Engine game menu](https://docs.larian.com/Game_Menu).

## Overworld and interaction

- The 1,280 × 960 mainland streams 32 × 32 chunks from 12 authored dominions. It links 12 capitals at 64 × 64, 36 villages at 32 × 32, and 17 separate Border Passes at 20 × 40. The 12 capitals use registered pixel-art paintings with fixed walking routes. Fixed groves, meadows, ponds and rock ridges frame the town approaches and the longer routes between settlements. Rivers use the same animated surface across a dominion boundary. Bridge planks stay clear down the middle, with rails along the water. Rock caps and faces read as separate elevations. Terrain and settlement addresses stay fixed across encounter seeds. Nine native Maw zones and the older Playtest maps keep their own layouts.
- Press M to survey the mainland. The map marks your position and each settlement and pass. Selecting a dominion shows all four settlements and their visited state. Using a Lantern Tower adds travel for eligible visited capitals after the Realm 4 unlock.
- The signed 64-bit encounter seed is saved as text. Continuing from a blocked mainland tile places the player on the road outside their last settlement. Blocked local positions recover to the map's arrival or starting tile.
- Move with WASD or arrows and hold Shift to run. Left-click an NPC or object to approach and interact. Manual movement or right-click cancels the approach. The NPC interaction menu offers Talk, Attack where available, and Nevermind.
- Nearby doors and building entrances show their names. Walk into a painted threshold, click the door to approach, or use Interact while facing the door. Story sites have labeled passages inside their host buildings. Returning from a story site leaves the hero just inside the same door. Walking and building doors cost no action slots. Entering a Border Pass costs one slot and entering a different settlement costs another. Days have three action slots.
- North, east, south and west settlement roads connect to the mainland on one world grid. Every capital opening is seven tiles across and every village opening is five. The camera sees the actual settlement and countryside before the crossing. Twelve-tile approaches taper out to the local road network, and the settlement’s paving begins inside the town. Clicking a roadway opening walks across it. Border Passes line up with both adjacent dominions and their bridge approaches. Rock shelves and woodland frame the road openings. Each dominion has a signed roadside landmark and a one-time supply chest.
- Route and Border Pass duel victories show the result over the tile where the battle started. Dismiss the result to resume walking. Defeat returns the player to the last settlement before showing the result.
- The Rift Gate displays the Hollow Maw regions in a preview grid with three or four cards per row. Each name sits below its image. Locked cards are darkened with a padlock and an unlock requirement. Choose an available region and depth to enter the map or start a Quick Hunt. Zone access follows cultivation, depths unlock through clears, and the ninth zone is reserved for the final act.
- The 16 × 16 overworld tiles render at 480 × 270 inside the 1920 × 1080 interface. The default window is 1440 × 810. The Tianxu atlas supplies dominion ground, paths, forest, water, cliffs, bridge decks, and interior floors.
- All 48 settlements have fixed, distinct layouts. Bends lead to sect courts, market stalls, restaurants, inns, training grounds and housing. Capitals add civic, academy and clinic districts. Villages group their buildings around a common with a Rift Gate. Many landmarks use gardens, farm beds, ponds or canals. The building body blocks movement while open ground behind its roof stays walkable. Interiors have a clear aisle to the service. The mainland uses grid-aligned shores and cliffs, and forest floors are walkable between visible trunks. FastNoiseLite shapes and shades the Hollow Maw depth maps from a single layout seed. [Reference review and asset audit](overworld_review.md)
- New Story uses the saved hero appearance for walking, dialogue, and battles. New character sheets supply directional movement, idle loops and portraits. Actors face each other and hold their standing pose during dialogue. Gate wardens, market stewards, instructors and gardeners have fixed posts, and household residents stay indoors. Ruan Qinghe appears as the Azure Innkeeper in the legacy playtest.
- NPC interaction shows the portrait beside Talk, Attack, and Nevermind. Characters turn toward each other on the map and hold their idle poses. The dialogue box spans the full width at the bottom. The hero’s portrait rests on the left and their conversation partner’s rests on the right. Both face inward, and the listener’s portrait is darker.
- A new story opens at the home Rift Gate with the selected school’s mentor beside the hero. Their conversation uses the same named portraits and facing as ordinary NPC dialogue. The guest actor leaves as the final narration begins, and walking resumes from the same tile without using an action slot.

## Cultivation, quests, and story

**The Ninth Oath** is the current campaign. Its nine chapters correspond to Qi Gathering, Foundation, Crystal Condensation, Golden Core, Nascent Soul, Spirit Severing, Dao Comprehension, Void Refinement and Ascension. Every chapter has a named antagonist who becomes its realm boss, with motives and evidence connecting one chapter to the next. [Complete story and dialogue](story.md)

- Each chapter has five main quests with saved progress, an authored story encounter, conversations and a resolution. The overworld tracker and Q quest log show the next objective. A gold diamond marks the next door, contact or object. An offscreen arrow gives its direction and tile distance. After the opening the selected instructor stays in the home Pillar Hall. The School Hall handles school-card requests, and village dispatches stay in Requests.
- Early/Mid/Late cultivation still uses the existing XP, pill, cost and pity rules. Advancing into another realm requires the current chapter's prerequisites, exact boss victory and completed resolution. [Progression contract](chapters.md)
- Scenes display individual speakers and their portraits, use the selected mentor and instructor, and preserve the player's chosen name and appearance. Mandatory scenes finish through Continue; a reload replays a pending scene instead of treating cancellation as completion. The Journal includes only scenes that have actually completed.
- The publicly visible seal fracture starts the thirty-year Great Breach countdown. The mentor's death is followed by the living instructor taking the home hall, not by the mentor respawning.
- The protagonist's origin is confirmed only in Chapter 9's final quest. The reveal precedes the informed choice between Defy, Bind and Obey. All three routes face Ravak. The endings are A Heaven Unowned, The Last Watch and The Sovereign's Vessel; expiry gives The Broken Sky without revealing the secret.
- The final-quest gate is shared by manual entry, deadline entry, reload and retry. Sovereign free roam remains the Defy reward, at effective stage index 28 rather than a tenth playable realm.
- Existing version-2 saves migrate without resetting character progress or inventing the current chapter's completion. Cast display names use a separate mapping from art IDs. The visible application title changes, while its save-directory path remains compatible.

The narrative takes broad structural inspiration from late-2010s cultivation fiction: resources create rivalries, advancement changes social responsibility, mentors leave lasting consequences, and mysteries unfold alongside immediate problems. Its characters, causal chain, nine oaths and ending dialogue are original. Sources and access limits appear in the story's research appendix.

## Combat and AI

- Duels use the twelve-school card system, with Qi, Shield, cooldowns, deck construction, and school effects. Implementation choices for card effects and tuning are recorded in [DECISIONS.md](DECISIONS.md).
- Each school has starter attacks that apply its enemy stack. Detonators add to their base damage on a landed hit, and Divine arts earn a bonus from existing marks. Default Arena and realm-preview decks bring in finishers at their unlock tiers and keep stack builders in the deck. [Current battle mechanics](mechanics.md)
- The second fighter gains Shield equal to 12.5% of max HP before the opening attack and gets +1 Qi at the start of their first turn. Encounter-specific Shield adds to the opening bonus.
- Heaven’s Wrath starts in round 12 and applies true damage at each fighter’s own turn start. Round 20 is the backstop, and an exact HP-percentage tie favors the fighter who went second.
- [Minimax](combat_ai.md) models visible actions, samples hidden cards independently of live RNG and compares diverse school combinations against replies. It deepens from one turn to three and can check a fourth in critical positions. Boss phase and interruptible intent guide its evaluation. Both Minimax and the Arena Random baseline replan after a real mid-turn draw.
- Enable **Two-game set** in the Arena to play both opening orders with the same decks and deal seed. A player can win 2–0 or draw 1–1. Compare AIs also alternates the opener for each seed.
- Battles use location-specific backgrounds, all 144 school card illustrations, and 28 status icons with live counts and hover descriptions. Card faces place the illustration above the name and display live rules, Qi, cooldown, and realm values in the corresponding SVG frame. Basic Strike and End Turn flank the card fan. All cards use one scale, and the outer corners can extend below the viewport. The hand lowers during skill animations and enemy turns, with click-to-inspect during the enemy turn.
- Story, Arena, Boss Duels, and legacy encounters place fighters on the painted foreground beside the card fan. Narrow platforms pull fighters inward. Contact shadows and skill effects follow the fighters when the scene or window changes. Heroes use school-specific combat poses, and all 144 school arts, Basic Strike and Qi Shield use their own effect sheets. The battle HUD uses the pack's HP, Shield and Qi meters and turn indicators.
- Skill cards use a charge, release and impact sequence. Sideways art travels across the arena, with waves and rolling boulders following the fighters’ foot level. Angled slashes rise toward their opponent, and angled drops descend from the caster’s side. Pillars grow from the ground and straight drops start overhead. Both kinds of grounded effects mark their landing spot during the charge. Seals and arrays form in place. A damaging stance can animate around the caster and show a contact flash on the defender. Either fighter’s card animation tucks the hand. The stage draws skill effects and their accents at about 2.5× their former size at the standard viewport. Upper tiers gather more energy, dim the arena behind the fighters and release larger rings and bursts. Automated Arena spectating uses its accelerated playback.
- [Offline evolution](combat_ai.md#offline-optimization) runs paired Minimax matches. Runtime profiles use reviewed champions when available and fall back to configured bosses or school presets. Full population training and campaign-wide balance validation remain open.

## Remaining work and verification

All nine chapters have playable locations, investigations and saved consequences. [Chapter implementation](chapters.md) lists the route. The [automated playtests](automated_playtesting.md) schedule all 144 combinations of school, preset and oath. Natural School Hall runs complement the [96 prepared request cases](narrative_verification.md#earned-campaign-and-school-requests). Review incomplete routes and confirm human pacing before changing difficulty. The [integration roadmap](story_integration_roadmap.md) preserves the original milestones.

The [game logic audit](game_logic_audit.md) records findings from this branch, with proposed fixes, a review of all 96 school quests, and acceptance checks for each system.

The [combat AI research review](../Papers/SUMMARY.md) recommends comparing finalists under both the fixed validation budget and the timed campaign budget. The [recorded decisions](../Papers/COMPARISON.md#experiment-with-the-three-search-budgets) cover individual positions. The [first full-match screen](narrative_verification.md#automated-playtest-screen) covers all realms. Recheck flagged groups with larger paired samples.

- Expand the [overworld sprite coverage](environment_sprites.md) with terrain transitions, more prop states, and weather art. Add battle audio.
- Complete detailed NPC schedules, beast behavior and spawn tiers, seasonal event presentation, and bespoke encounters where the campaign uses representative battles.
- The single-duel balance target is 47–53% first-player wins for equal-strength school and realm mirrors. Check each school and realm as its own group before tuning.

From the project root, import the assets and run the regression suites.

```powershell
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/run_tests.gd
godot --headless --path . --script res://tests/testCombatAI.gd
godot --headless --path . --script res://tests/testPreview.gd
godot --headless --path . --script res://tests/testMaps.gd
godot --headless --path . res://tests/testChapters.tscn
godot --headless --fixed-fps 60 --path . res://tests/smokeRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/storySmokeRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/storyPresentationRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --finale
godot --headless --fixed-fps 60 --path . res://tests/storyWorldRunner.tscn -- --finale --wind
godot --headless --fixed-fps 60 --path . res://tests/campaignReadinessRunner.tscn
```

Run the game in a window for visual verification. Confirm that the title shows the vertical action list. Open **New Game**, change the appearance and school, and press Esc to return to its menu item. Open **Playtest** and check that it shows the starting stage. Check the title and setup at the default and a smaller window size. Change the Arena schools, then use both Boss Duels tabs and leave a fight through **Back to Boss Duels**. In a campaign, open the travel atlas and use Tab and the arrow keys, check card art and actions in Deck, and open a conversation and a Rift Gate. Check the Playtest character screen and market, and inspect the battle hand and HUD.

In a settlement, open **Town**, choose the Meditation Hall from the map or list, and follow the marker to its attendant. Check **Game** for save and title actions and use × to return to the same tile. At the start of a campaign, follow the gold marker to the Pillar Hall, then through the Inn to the Relief Shelter. Cross the shelter doorway in both directions, follow Deng to combat and check that the captain appears at the barricade and in the battle. The story smoke runner also verifies that Meteor Fists and Nine Springs Torrent stay on the defender’s vertical axis, Heaven Sundering Array forms in place, and Ember Dart travels across the arena.

Start a new story with two different schools and check that the matching mentors speak beside the hero. Advance to the final narration or dismiss the conversation and confirm that the guest actor leaves. The story smoke runner checks the opening participant placement and motion metadata. It exercises Avalanche, Tidal Surge and Stone Stance and verifies the visible effect’s horizontal registration on both fighter sides.

Use the same policy on both sides to check opening balance. This command runs 60 seed pairs per school in Realms 1, 4, and 7. Omit `--realms` to cover all nine realms, use `--school=sword` to focus on one school, and choose `--policy=search` for one-turn search or `--policy=minimax` for fixed-budget Minimax with up to four turns of lookahead. The report also counts distinct opening sequences and full action sequences that repeat for the same fighter later in a duel.

The [combat AI checks](combat_ai.md#verification) cover public observations, school combinations, boss interruption, tactical safety, population diversity and held-out regression tests. **Compare AIs** also reports Minimax simulation count, p95 decision time and risky alternatives avoided.

```powershell
godot --headless --path . --script res://tests/seatBalance.gd -- --policy=random --pairs=60 --realms=1,4,7
```

For current school tuning, use the [paired Minimax checks](automated_playtesting.md#combat-and-training) with an even number of cross-school pairs. Review the [measured school results](narrative_verification.md#school-balance) alongside the [current combat rules](mechanics.md#current-battle-rules-and-controls).

The separate random-policy cross-school mode compares the twelve preset decks across opponents. It runs each matchup with either school on the player side and either fighter opening.

```powershell
godot --headless --path . --script res://tests/seatBalance.gd -- --policy=random --pairs=6 --realms=1,4,7,8 --matchups=true
```

The preview runner verifies all 144 card budgets and plays a starter-to-finisher combo in every school. It checks that detonation keeps its base damage, landed attacks spend the listed stacks, Evade preserves the setup, and fully charged skills still obey the damage cap. Campaign readiness checks all schools’ starter decks through Ascension and validates the 48 settlement renders. [Candidate and seat-balance results](narrative_verification.md#campaign-candidate-verification)

Across Realms 1, 4, 7 and 8, the Random policy won 48.6% of 5,760 mirror duels as the opener. In 6,336 cross-school duels, the schools averaged 41.8–56.9% wins across the four realms. Individual school and realm groups varied more widely. A separate 96-duel Sword run with the one-turn search policy gave the opener 69.8% of wins.

In AI Arena, set **Match Realm** and edit both fighters’ decks. Equip a card from another school and start a match. In Boss Duels, select a boss, choose **Edit Deck**, and apply a mixed deck before using **Start Duel**. Test both **Match Boss** and a fixed trial realm. In Campaign Rematches, verify that the editor starts with a copy of the saved loadout and that a battle uses the custom deck. The deck runner checks every school preset across all nine realms.

In the Arena, play Game 1 of a two-game set and select **Next Game**. The other fighter acts first in Game 2. Verify that the final set score includes both results. The unit runner verifies the opening Shield and Qi on either side and checks that changing hidden draws leaves the AI’s current plan intact.

In New Game, choose each appearance and confirm it with Begin Story. Check both horizontal directions and the dialogue portrait. Enter a school building, cross a pass, and explore a Maw depth to check that art lines up with doors, terrain and beast positions. In the Arena tutorial, play Qi Shield and Twin Gleam to see a self-effect and two damage reactions. Open Boss Duels to check that the Echo and Maw bosses use their own fighter art.

Check a rope bridge, an open courtyard, and a narrow ice arena. The feet and contact shadows should stay on the painted platform while the hand lowers and rises. Story smoke checks the foreground anchors for these types of scenes and for the fallback backdrop.

Hover or inspect a card to check that the illustration fills the upper window and the live effect text and stat values are legible below it. The smoke suite checks all 144 school illustrations, including Crescent Cut, their separate deck icons and realm frames, and Qi Shield’s dedicated illustration and icon. [Card asset layout](environment_sprites.md)

Play Furnace Roar, Tidal Surge, Intent Release, and Nine Heavens Bolt to check sideways flight, flight at foot level, ground eruption, and a straight drop. Try Rending Edge and Hundred Demon Blade from both sides to check their mirrored diagonal approaches. Triple Arc’s bolt should face its opponent during flight, and Armor Shatter Impale should show its shield at contact. Twin Gleam should show two bursts when both hits land. Check that HP and Shield change on contact and the card hand returns once the effect finishes. Story smoke checks all school effects from both positions and uses live battle events to verify that stationary enemy attacks such as Charge Up land on the player and the enemy’s Qi Shield forms around the enemy.

Play Lightning Step, Shadow Step, and Ripple Slip from the enemy side. Each sheet should cross the arena once and fade by the player while Evade appears on the caster. Check that Flame Leap and Skirmisher’s Hop stay around their own casters. Story smoke checks that each traveling effect progresses toward its destination without reversing.

Check that the raised fan reaches the bottom of the battle viewport, uses the same card scale across the hand, and leaves both action buttons visible. In Mulligan mode, check that the Swap and Selected labels fit under their cards. At impact, check for a red slash on the target and a red number equal to the HP lost after Shield.

The map runner checks a walkable path from each settlement center to its four gates, building doorsteps and interactive fixtures. Story smoke verifies the biome kits, animated liquids, interior themes, prop crop profiles, sign interaction, gate round trip and atlas selection. The [overworld walkthrough checks](overworld_review.md#walkthrough-checks) cover placement and readability in the renderer.

Open the interaction menu and choose Talk. Verify that the dialogue box reaches both side edges and the bottom, and that portraits sit directly on its top border and face inward. Advance the opening conversation through the mentor’s first line and the hero’s reply. Confirm that both portraits keep their positions and the listener dims on each turn. Approach an NPC from different sides to check that both map sprites face each other and hold a steady size. Check the male hero portrait for stray pixels above his hair.

Start two stories with different encounter seeds and compare Starcut and its surrounding routes. Cross a chunk boundary and back to check that the terrain aligns. Walk through a grove and verify that the trunks block movement while the floor and canopy overhangs are passable. Compare Starcut, Springmere, Cinderhold and two villages for distinct street bends, service addresses, house lots and guard stations. Click a school façade and leave the room to check that both directions use the same doorstep. The map regression checks the road network, distinct building and NPC placements, occupied services, and paved access to every door and gate across all 48 settlements.

With the hand raised, check each fighter's feet against the top of the cards and their center against the action button below. Inspect the hand during the enemy turn and check that the fighters stay in place as the cards rise and lower.

Win a duel against a Traveling Disciple to verify that the result displays XP and Spirit Stones over the same route tile. Dismiss it and take another step. Lose a Border Pass duel to verify that the result appears at the last settlement's arrival tile.

### Combat animation showcase

The separate Godot 4.7.2 animation package previews 144 skills across 514 fighters. Tianxu uses its effect sheets from `assets/fx/school_arts`.

To run the standalone showcase, extract the animation package separately and open its `project.godot`. Press F5, select an attacker, skill, and defender, then choose **Play Skill Sequence**. Its bundled `README_GODOT_4.7.2.md` describes the preview controls and original sprite library.
