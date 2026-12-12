class_name TianxuQuests
extends RefCounted

# A School Hall hosts a trial, even where the registrar takes requests.
# The trial depicts a technique or guardian, never a second living teacher.
const TRIAL_NAMES: Dictionary = {
	"sword_d1": "Tang Mingxia's Sword Spirit", "sword_d2": "Tang Mingxia's Sword Echo",
	"fist_d1": "Titan Trial Guardian", "fist_d2": "Xu Dingshi's Titan Echo",
	"palm_d1": "Lotus Guardian", "finger_d1": "Ke Zhilan's Illusion",
	"thunder_d1": "Judge Peak Guardian",
	"water_d2": "Yu Lianshuang's Mist Echo", "thunder_d2": "Wei Zhaowu's Judgment Echo",
	"earth_d2": "Qiao Yunshan's Mountain Echo", "wood_d2": "Zeng Chunhe's Grove Echo",
}
const TRIAL_TOWNS := {
	"sword_d1": "sword_village2", "palm_d1": "palm_city", "thunder_d1": "thunder_city",
}
const DELIVERY_TOWNS := {"fist_s5": "fist_city", "fire_d1": "fire_city", "earth_d1": "earth_city"}
const TITAN_WAVES := 10
const LOTUS_DAYS := 30

const OBJECTIVES: Dictionary = {
	"blade_s3": ["win 3 Zone 3 battles playing 4 or more Blade cards each", 3, "field"],
	"blade_s1": ["win a battle with lifesteal healing 30 percent of max HP", 1, "field"],
	"blade_s2": ["win a battle after falling below 25 percent HP", 1, "field"],
	"blade_s4": ["land 6 hits in a single turn, three separate times", 3, "field"],
	"blade_d1": ["defeat a Zone 5 Depth Lord without playing a Shield card", 1, "field"],
	"blade_s5": ["recover 5 Gash Cores by winning Zone 5 battles with Blade cards", 5, "field"],
	"blade_s6": ["win 10 battles ending with Ferocity at 4 or more", 10, "field"],
	"blade_d2": ["defeat 100 beasts in Zones 7 or 8 with Blade cards", 100, "field"],
	"spear_s3": ["win 3 battles with 3 or more Rend stacks on the target", 3, "field"],
	"spear_s1": ["win a battle after Rend cuts target DR by 9 percent", 1, "field"],
	"spear_s2": ["win a battle with Momentum at 4", 1, "field"],
	"spear_s4": ["win 5 battles without playing Basic Strike", 5, "field"],
	"spear_d1": ["defeat a Zone 5 Depth Lord using only Spear cards", 1, "field"],
	"spear_s5": ["hold Lancewatch against a 5 wave tide", 1, "field"],
	"spear_s6": ["defeat a Depth Lord whose DR is above 40 percent", 1, "field"],
	"spear_d2": ["defeat 12 armored beasts in Zone 8", 12, "field"],
	"sword_s3": ["win 3 battles with Intent at 3 or more", 3, "field"],
	"sword_s1": ["detonate 5 Bleed stacks in one card", 1, "field"],
	"sword_s2": ["consume 6 Intent at once, twice", 2, "field"],
	"sword_s4": ["defeat 20 beasts in Zone 4 using only Sword cards", 20, "field"],
	"sword_d1": ["defeat Tang Mingxia's Sword Spirit at the Moonglass School Hall", 1, "duel"],
	"sword_s5": ["recover 3 sword shards by winning battles at Zone 7 Depth 5", 3, "field"],
	"sword_s6": ["win 3 battles taking no damage in the first 3 rounds", 3, "field"],
	"sword_d2": ["win a duel using a 12 card Sword only deck", 1, "duel"],
	"fist_s3": ["end 3 battles with Shield above 20 percent of max HP", 3, "field"],
	"fist_s1": ["win a battle after applying 6 Fracture", 1, "field"],
	"fist_s2": ["absorb damage equal to 100 percent of max HP with Shield in one battle", 1, "field"],
	"fist_s4": ["defeat a Zone 4 Depth Lord in under 8 rounds", 1, "field"],
	"fist_d1": ["win 10 successive waves in the Titan Trial, starting over on defeat", 1, "duel"],
	"fist_s5": ["carry 3 Mountain Stones from Zone 6 to Titangate", 3, "field"],
	"fist_s6": ["win 10 battles using Shield to damage finishers", 10, "field"],
	"fist_d2": ["win a duel against Xu Dingshi's Titan Echo", 1, "duel"],
	"palm_s3": ["win 3 battles ending with Inner Force at 3 or more", 3, "field"],
	"palm_s1": ["deal 500 damage to enemies while their Shield is up", 1, "field"],
	"palm_s2": ["release Inner Force at 5 or more, twice", 2, "field"],
	"palm_s4": ["play 5 Palm cards in one turn, twice", 2, "field"],
	"palm_d1": ["meditate 30 days at the Lotus Pond in Lotusrise, then defeat the Lotus Guardian", 1, "duel"],
	"palm_s5": ["heal 30 percent of max HP in a battle using Heal cards", 1, "field"],
	"palm_s6": ["collect 7 scroll pages from 7 Zone 6 depths", 7, "field"],
	"palm_d2": ["apply and consume 6 Internal Injury in one battle", 1, "field"],
	"finger_s3": ["drain 6 Qi from enemies in one battle", 1, "field"],
	"finger_s1": ["make an enemy lose 3 Qi in one turn", 1, "field"],
	"finger_s2": ["apply 6 Seal and consume them", 1, "field"],
	"finger_s4": ["win 3 battles in under 7 rounds", 3, "field"],
	"finger_d1": ["win a duel against Ke Zhilan's illusion", 1, "duel"],
	"finger_s5": ["deliver 3 Qi Orbs to Meridian Rest", 3, "field"],
	"finger_s6": ["defeat a Zone 6 Depth Lord while draining 10 Qi in total", 1, "field"],
	"finger_d2": ["win 5 battles where the enemy never has more than 3 Qi in a turn", 5, "field"],
	"fire_s3": ["win 3 battles with Burn at 4 or more", 3, "field"],
	"fire_s1": ["detonate 6 Burn stacks in one card", 1, "field"],
	"fire_s2": ["win a battle with Kindle at 5", 1, "field"],
	"fire_s4": ["defeat 15 beasts in Zone 4 with Fire cards", 15, "field"],
	"fire_d1": ["recover 5 Ember Cores in Zone 4 at Depth 4 or deeper and deliver them through the Cinderhold School Hall", 5, "field"],
	"fire_s5": ["survive 5 rounds while under 30 percent HP", 1, "field"],
	"fire_s6": ["deal 800 Burn damage to Shielded enemies", 1, "field"],
	"fire_d2": ["defeat a Zone 8 Depth Lord in 10 rounds or fewer", 1, "field"],
	"water_s3": ["win 3 battles after applying Frost 3 or more", 3, "field"],
	"water_s1": ["trigger a Freeze in 3 different battles", 3, "field"],
	"water_s2": ["reach Tide 5", 1, "field"],
	"water_s4": ["win 5 battles without losing HP in the first 3 rounds", 5, "field"],
	"water_d1": ["carry a spring vial from Springmere to Deepwell without using the Lantern Network", 1, "field"],
	"water_s5": ["cleanse 5 debuff stacks in one battle", 1, "field"],
	"water_s6": ["Freeze the same target twice in one battle", 1, "field"],
	"water_d2": ["win a duel against Yu Lianshuang's Mist Echo", 1, "duel"],
	"thunder_s3": ["win 3 battles after consuming 3 Shock", 3, "field"],
	"thunder_s1": ["win a battle with Static at 5", 1, "field"],
	"thunder_s2": ["deal 40 percent of the target's max HP in one turn", 1, "field"],
	"thunder_s4": ["play 4 Thunder cards in one turn", 1, "field"],
	"thunder_d1": ["climb Judge Peak from Stormcrown and win 5 trials in a row without healing in battle", 5, "duel"],
	"thunder_s5": ["bring 3 Lightning Stones from Zone 6", 3, "field"],
	"thunder_s6": ["win a battle that reaches round 12", 1, "field"],
	"thunder_d2": ["win a duel against Wei Zhaowu's Judgment Echo", 1, "duel"],
	"wind_s3": ["win 3 battles drawing 2 extra cards each", 3, "field"],
	"wind_s1": ["make the enemy's first card cost more for 3 turns in one battle", 1, "field"],
	"wind_s2": ["consume 3 Tailwind at once, twice", 2, "field"],
	"wind_s4": ["deliver a message across 5 dominions using trips", 5, "field"],
	"wind_d1": ["defeat a Zone 5 Depth Lord in 6 rounds or fewer", 1, "field"],
	"wind_s5": ["catch 3 Wind Spirits by winning Zone 6 battles at Depth 4 or deeper", 3, "field"],
	"wind_s6": ["win 5 battles in 4 rounds or fewer", 5, "field"],
	"wind_d2": ["defeat a Zone 8 Depth Lord while being hit 3 times or fewer", 1, "field"],
	"earth_s3": ["win 3 battles with Stone Skin at 3 or more", 3, "field"],
	"earth_s1": ["win a battle after losing under 20 percent of max HP", 1, "field"],
	"earth_s2": ["apply Sluggish 3 times in one battle", 1, "field"],
	"earth_s4": ["defend Cairnwatch against a 5 wave tide", 1, "field"],
	"earth_d1": ["bring 15 Mountain Stones from Zone 6 at Depth 4 or deeper to Stonehearth", 15, "field"],
	"earth_s5": ["win 5 battles ending with Shield above 30 percent of max HP", 5, "field"],
	"earth_s6": ["defeat 12 beasts in Zone 7 Depth 3", 12, "field"],
	"earth_d2": ["win a duel against Qiao Yunshan's Mountain Echo", 1, "duel"],
	"wood_s3": ["win 3 battles with Poison at 4 or more", 3, "field"],
	"wood_s1": ["reach Bloom 5", 1, "field"],
	"wood_s2": ["heal 25 percent of max HP in one battle", 1, "field"],
	"wood_s4": ["win a battle where Poison deals most of the damage", 1, "field"],
	"wood_d1": ["gather 3 Spirit Seeds from 3 different zones", 3, "field"],
	"wood_s5": ["win a battle after dropping under 10 percent HP", 1, "field"],
	"wood_s6": ["apply Poison 8 to a target", 1, "field"],
	"wood_d2": ["win a duel against Zeng Chunhe's Grove Echo", 1, "duel"],
}


static func trial_ready(profile: PlayerProfile, id: String) -> bool:
	return id in TRIAL_NAMES and TRIAL_TOWNS.get(id, profile.map_id) == profile.map_id \
		and (id != "palm_d1" or profile.campaign["quests"].get("lotus_meditation", false))


static func reputation(slot: String) -> int:
	match slot:
		"S3": return 1
		"S1", "S2", "S4": return 2
		"D1": return 3
		"S5", "S6": return 4
		"D2": return 5
	return 1


static func progress(
	id: String, profile: PlayerProfile, state: BattleState, events: Array[BattleEvent], encounter: Dictionary
) -> int:
	var school: String = id.get_slice("_", 0)
	var own: Dictionary = state.combatants[0]
	var foe: Dictionary = state.combatants[1]
	var zone: int = int(encounter.get("zone", -1)) + 1
	var depth: int = int(encounter.get("depth", 0))
	var cards: int = 0
	var minimum_hp: int = int(own["max_hp"])
	var damage := 0
	var turn_damage := 0
	var max_turn_damage := 0
	var incoming_hits := 0
	var peak_enemy_dr := 0.0
	var shielded_damage := 0
	var basic := false
	var shield_card := false
	var only_school := true
	var first_three_hurt := false
	var actions := 0
	var best_actions := 0
	var hits := 0
	var multi_turns := 0
	var palm_turns := 0
	var draw_count := 0
	var debuff := SchoolCombat.enemy_status(school)
	var stance := SchoolCombat.self_status(school)
	var peak_debuff := 0
	var peak_stance := 0
	var peak_consumed := 0
	var consumed := 0
	var releases := 0
	var applications := 0
	var healing := 0
	var lifesteal := 0
	var heal_cards := 0
	var cleansed := 0
	var absorbed := 0
	var converted := 0
	var freezes := 0
	var was_frozen := false
	var drained := 0
	var turn_drain := 0
	var max_drain := 0
	var peak_qi := -1
	var surcharges := 0
	var burn := 0
	var poison := 0
	var low_rounds := 0
	var enemy_turn_ended := false
	var max_hp: int = own["max_hp"]
	var previous_hp := max_hp
	var restored := 0
	for event: BattleEvent in events:
		var info := event.details
		if event.type == "campaign_snapshot":
			var hp: int = info["hp"]
			minimum_hp = mini(minimum_hp, hp)
			if hp < previous_hp and int(info["round"]) <= 3:
				first_three_hurt = true
			healing += maxi(restored, hp - previous_hp)
			restored = 0
			previous_hp = hp
			if enemy_turn_ended and hp > 0 and hp * 10 < max_hp * 3:
				low_rounds += 1
			enemy_turn_ended = false
			peak_qi = maxi(peak_qi, int(info.get("enemy_qi", -1)))
			var targets: Dictionary = info["enemy_statuses"]
			var reduction := DamagePipeline.defense_reduction(foe["def"], foe["base_b"])
			reduction = minf(Config.DR_CAP, reduction + int(targets.get("stone_skin", 0)) * 0.06)
			peak_enemy_dr = maxf(peak_enemy_dr, reduction - int(targets.get("rend", 0)) * 0.03)
			peak_debuff = maxi(peak_debuff, int(targets.get(debuff, 0)))
			peak_stance = maxi(peak_stance, int(info["statuses"].get(stance, 0)))
			var frozen := int(targets.get("freeze", 0)) > 0
			freezes += int(frozen and not was_frozen)
			was_frozen = frozen
			continue
		if event.type == "turn_started":
			turn_drain = 0
			if event.actor_side == 0:
				actions = 0
				hits = 0
				turn_damage = 0
			else:
				drained += int(info.get("drained", 0))
				if school == "finger":
					consumed += int(info.get("seal_spent", 0))
		if event.actor_side != 0:
			if event.type == "turn_ended":
				enemy_turn_ended = true
			if event.type == "card_played":
				surcharges += int(int(info.get("surcharge", 0)) > 0)
			if event.target_side == 0:
				absorbed += int(info.get("blocked", 0))
				if event.type == "damage":
					incoming_hits += int(info.get("hits", 1))
			continue
		restored += int(info.get("healed", 0))
		basic = basic or event.card_id == "basic_strike"
		match event.type:
			"card_played":
				var card: CardDef = CardDatabase.get_card(event.card_id)
				if card == null:
					continue
				minimum_hp = mini(minimum_hp, int(info.get("hp_after_cost", max_hp)))
				heal_cards += int(info.get("card_heal", 0))
				cleansed += int(info.get("cleansed", 0))
				drained += int(info.get("drained", 0))
				turn_drain += int(info.get("drained", 0))
				max_drain = maxi(max_drain, turn_drain)
				if card.school_id == school:
					cards += 1
					actions += 1
					best_actions = maxi(best_actions, actions)
					palm_turns += int(actions == 5)
					var marks := int(info.get("marks", 0))
					applications += int(marks > 0) if school == "earth" else marks
					if school == "finger":
						consumed += int(info.get("seal_spent", 0))
				else:
					only_school = false
				shield_card = shield_card or card.shield_power > 0.0
			"damage":
				var amount := int(info.get("hp_damage", event.amount))
				damage += amount
				turn_damage += amount
				max_turn_damage = maxi(max_turn_damage, turn_damage)
				shielded_damage += int(info.get("shielded", 0))
				lifesteal += int(info.get("lifesteal", 0))
				converted += int(info.get("converted", 0))
				var landed := int(info.get("hits", 1))
				multi_turns += int(hits < 6 and hits + landed >= 6)
				hits += landed
				if event.card_id.begins_with(school + "_"):
					var detonated := int(info.get("detonated", 0))
					peak_consumed = maxi(peak_consumed, detonated)
					consumed += detonated
					var required: int = {"sword": 6, "palm": 5, "wind": 3}.get(school, 99)
					releases += int(int(info.get("spent_stance", 0)) >= required)
			"status_tick", "bleed_tick":
				damage += int(info.get("hp_damage", 0))
				burn += int(info.get("burn_shielded", 0))
				poison += int(info.get("poison", 0))
			"card_drawn": draw_count += int(info.get("extra", false))
	healing += restored
	var low_ratio: float = float(minimum_hp) / maxi(1, max_hp)
	var end_shield: float = float(own["shield"]) / maxi(1, max_hp)
	var rounds: int = state.round_number
	var enemy: EnemyGenome = encounter.get("enemy")
	var lord: bool = depth == 10 and enemy != null and enemy.is_boss
	var manual_duel: bool = encounter.get("manual") == id and trial_ready(profile, id)
	var tide: bool = encounter.get("kind") == "tide" and int(encounter.get("wave", 0)) == 5
	var own_ending_stance: int = SchoolCombat.stacks(own, stance)
	match id:
		"blade_s3": return int(zone == 3 and cards >= 4)
		"blade_s1": return int(lifesteal * 10 >= max_hp * 3)
		"blade_s2": return int(low_ratio < 0.25)
		"blade_s4": return multi_turns
		"blade_d1": return int(zone == 5 and lord and not shield_card)
		"blade_s5": return int(zone == 5 and cards > 0)
		"blade_s6": return int(own_ending_stance >= 4)
		"blade_d2": return int(zone in [7, 8] and cards > 0)
		"spear_s3": return int(SchoolCombat.stacks(foe, "rend") >= 3)
		"spear_s1": return int(peak_debuff >= 3)
		"spear_s2": return int(own_ending_stance >= 4)
		"spear_s4": return int(not basic)
		"spear_d1": return int(zone == 5 and lord and cards > 0 and only_school and not basic)
		"spear_s5": return int(tide and profile.map_id == "spear_village2")
		"spear_s6": return int(lord and peak_enemy_dr > 0.40)
		"spear_d2": return int(zone == 8 and enemy != null and enemy.armored)
		"sword_s3": return int(own_ending_stance >= 3)
		"sword_s1": return int(peak_consumed >= 5)
		"sword_s2": return releases
		"sword_s4": return int(zone == 4 and cards > 0 and only_school and not basic)
		"sword_d1": return int(manual_duel)
		"sword_s5": return int(zone == 7 and depth == 5)
		"sword_s6": return int(rounds >= 3 and not first_three_hurt)
		"sword_d2": return int(manual_duel and profile.deck.size() == 12 and profile.deck.all(
			func(card_id: String) -> bool: return card_id.begins_with("sword_")))
		"fist_s3": return int(end_shield > 0.20)
		"fist_s1": return int(applications >= 6)
		"fist_s2": return int(absorbed >= max_hp)
		"fist_s4": return int(zone == 4 and lord and rounds < 8)
		"fist_d1":
			if not manual_duel:
				return 0
			var quests: Dictionary = profile.campaign["quests"]
			quests["titan_waves"] = int(quests.get("titan_waves", 0)) + 1
			return int(quests["titan_waves"] == TITAN_WAVES)
		"fist_d2": return int(manual_duel)
		"fist_s5": return int(zone == 6)
		"fist_s6": return int(converted > 0)
		"palm_s3": return int(own_ending_stance >= 3)
		"palm_s1": return int(shielded_damage >= 500)
		"palm_s2": return releases
		"palm_s4": return palm_turns
		"palm_d1": return int(manual_duel)
		"palm_s5": return int(heal_cards * 10 >= max_hp * 3)
		"palm_s6":
			if zone != 6 or depth not in range(1, 11):
				return 0
			var pages: Dictionary = profile.campaign.get_or_add("scroll_page_depths", {})
			if pages.has(str(depth)):
				return 0
			pages[str(depth)] = true
			return 1
		"palm_d2": return int(applications >= 6 and consumed >= 6)
		"finger_s3": return int(drained >= 6)
		"finger_s1": return int(max_drain >= 3)
		"finger_s2": return int(applications >= 6 and consumed >= 6)
		"finger_s4": return int(rounds < 7)
		"finger_d1": return int(manual_duel)
		"finger_s5": return 0
		"finger_s6": return int(zone == 6 and lord and drained >= 10)
		"finger_d2": return int(peak_qi >= 0 and peak_qi <= 3)
		"fire_s3": return int(SchoolCombat.stacks(foe, "burn") >= 4)
		"fire_s1": return int(peak_consumed >= 6)
		"fire_s2": return int(own_ending_stance >= 5)
		"fire_s4": return int(zone == 4 and cards > 0)
		"fire_d1": return int(zone == 4 and depth >= 4)
		"fire_s5": return int(low_rounds >= 5)
		"fire_s6": return int(burn >= 800)
		"fire_d2": return int(zone == 8 and lord and rounds <= 10)
		"water_s3": return int(applications >= 3)
		"water_s1": return int(freezes >= 1)
		"water_s2": return int(peak_stance >= 5)
		"water_s4": return int(rounds >= 3 and not first_three_hurt)
		"water_d1": return 0
		"water_s5": return int(cleansed >= 5)
		"water_s6": return int(freezes >= 2)
		"water_d2": return int(manual_duel)
		"thunder_s3": return int(consumed >= 3)
		"thunder_s1": return int(own_ending_stance >= 5)
		"thunder_s2": return int(max_turn_damage >= float(foe["max_hp"]) * 0.40)
		"thunder_s4": return int(best_actions >= 4)
		"thunder_d1": return int(manual_duel and healing == 0)
		"thunder_s5": return int(zone == 6)
		"thunder_s6": return int(rounds >= 12)
		"thunder_d2": return int(manual_duel)
		"wind_s3": return int(draw_count >= 2)
		"wind_s1": return int(surcharges >= 3)
		"wind_s2": return releases
		"wind_s4": return 0
		"wind_d1": return int(zone == 5 and lord and rounds <= 6)
		"wind_s5": return int(zone == 6 and depth >= 4)
		"wind_s6": return int(rounds <= 4)
		"wind_d2": return int(zone == 8 and lord and incoming_hits <= 3)
		"earth_s3": return int(own_ending_stance >= 3)
		"earth_s1": return int(low_ratio > 0.80)
		"earth_s2": return int(applications >= 3)
		"earth_s4": return int(tide and profile.map_id == "earth_village3")
		"earth_d1": return int(zone == 6 and depth >= 4)
		"earth_s5": return int(end_shield > 0.30)
		"earth_s6": return int(zone == 7 and depth == 3)
		"earth_d2": return int(manual_duel)
		"wood_s3": return int(SchoolCombat.stacks(foe, "poison") >= 4)
		"wood_s1": return int(peak_stance >= 5)
		"wood_s2": return int(healing >= max_hp * 0.25)
		"wood_s4": return int(poison * 2 > damage)
		"wood_d1":
			if zone <= 0:
				return 0
			var seen: Dictionary = profile.campaign.get("spirit_seed_zones", {})
			var first: bool = not seen.has(str(zone))
			seen[str(zone)] = true
			profile.campaign["spirit_seed_zones"] = seen
			return int(first)
		"wood_s5": return int(low_ratio < 0.10)
		"wood_s6": return int(peak_debuff >= 8)
		"wood_d2": return int(manual_duel)
	return 0
