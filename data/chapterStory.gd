class_name ChapterStory
extends RefCounted

## The Ninth Oath. Player-visible story data; the private canon is in doc/story.md.
## Display names and portraits are independent. Keep legacy asset keys stable.
const TITLE = "The Ninth Oath"

const CHAPTERS: Array[Dictionary] = [
	{
		"id": "c01",
		"realm": 0,
		"title": "The Gate Left Open",
		"boss_name": "Duan Jinheng, the Broken Spear",
		"boss_asset": "echo_hollow_disciple",
		"summary": "Recover the people and promises scattered by the broken home gate.",
		"quests": [
			{
				"id": "c01_q01",
				"title": "The Empty Place",
				"objective": "Meet the living instructor and count the survivors of the home-gate breach.",
				"kind": "briefing",
				"scene": "c01_briefing"
			},
			{
				"id": "c01_q02",
				"title": "The Last Evacuation",
				"objective": "Escort the stranded refugees through the evacuation route and win its story encounter.",
				"kind": "expedition",
				"scene": "c01_expedition"
			},
			{
				"id": "c01_q03",
				"title": "A Captain's Signature",
				"objective": "Hear the survivors and compare the evacuation order with the gate damage.",
				"kind": "testimony",
				"scene": "c01_testimony"
			},
			{
				"id": "c01_q04",
				"title": "The Broken Spear",
				"objective": "Reach Late Qi Gathering, prepare the Foundation gate, and confront Duan Jinheng.",
				"kind": "tribulation",
				"scene": "c01_challenge"
			},
			{
				"id": "c01_q05",
				"title": "Room at the Table",
				"objective": "Resolve Duan's defeat and secure the refugees before entering Foundation.",
				"kind": "resolution",
				"scene": "c01_resolution"
			}
		]
	},
	{
		"id": "c02",
		"realm": 1,
		"title": "A Price for Every Name",
		"boss_name": "Xie Canglan, the Glass Magistrate",
		"boss_asset": "echo_glass_elder",
		"summary": "Challenge a magistrate who turns missing people into profitable debts.",
		"quests": [
			{
				"id": "c02_q01",
				"title": "The Unregistered",
				"objective": "Bring Duan's debt order to the refugee registry and hear Xie Canglan's terms.",
				"kind": "briefing",
				"scene": "c02_briefing"
			},
			{
				"id": "c02_q02",
				"title": "The Seized Register",
				"objective": "Recover the original refugee register from its guarded transfer.",
				"kind": "expedition",
				"scene": "c02_expedition"
			},
			{
				"id": "c02_q03",
				"title": "Two Copies of the Truth",
				"objective": "Compare the original register with the charge against your mentor.",
				"kind": "testimony",
				"scene": "c02_testimony"
			},
			{
				"id": "c02_q04",
				"title": "The Glass Magistrate",
				"objective": "Reach Late Foundation, prepare the Crystal gate, and confront Xie Canglan.",
				"kind": "tribulation",
				"scene": "c02_challenge"
			},
			{
				"id": "c02_q05",
				"title": "A Name Restored",
				"objective": "Restore the refugees' standing and follow the missing names to the furnaces.",
				"kind": "resolution",
				"scene": "c02_resolution"
			}
		]
	},
	{
		"id": "c03",
		"realm": 2,
		"title": "The Furnace of Borrowed Years",
		"boss_name": "Pei Shouyuan, the Furnace Warden",
		"boss_asset": "echo_furnace_warden",
		"summary": "Free the people whose lives have become fuel for the war's medicine.",
		"quests": [
			{
				"id": "c03_q01",
				"title": "The Price of a Pill",
				"objective": "Trace the registry transfers to Pei Shouyuan's war-pill furnaces.",
				"kind": "briefing",
				"scene": "c03_briefing"
			},
			{
				"id": "c03_q02",
				"title": "The Furnace Road",
				"objective": "Break the prisoner convoy's escort and bring the workers out alive.",
				"kind": "expedition",
				"scene": "c03_expedition"
			},
			{
				"id": "c03_q03",
				"title": "Years on the Ledger",
				"objective": "Hear the freed workers and expose the source of the furnace's power.",
				"kind": "testimony",
				"scene": "c03_testimony"
			},
			{
				"id": "c03_q04",
				"title": "The Furnace Warden",
				"objective": "Reach Late Crystal Condensation, prepare the Golden Core gate, and confront Pei Shouyuan.",
				"kind": "tribulation",
				"scene": "c03_challenge"
			},
			{
				"id": "c03_q05",
				"title": "Medicine Without Chains",
				"objective": "Close the forced-labor furnace and arrange care for the freed workers.",
				"kind": "resolution",
				"scene": "c03_resolution"
			}
		]
	},
	{
		"id": "c04",
		"realm": 3,
		"title": "The City Beneath the Lake",
		"boss_name": "Wen Qingshu, the Drowned Sage",
		"boss_asset": "echo_drowned_sage",
		"summary": "Keep a relief effort alive while a city sacrifices its poorest districts.",
		"quests": [
			{
				"id": "c04_q01",
				"title": "The Lower Bells",
				"objective": "Follow the furnace's supply maps to the threatened lake settlements.",
				"kind": "briefing",
				"scene": "c04_briefing"
			},
			{
				"id": "c04_q02",
				"title": "The Floodgate Road",
				"objective": "Defeat the force blocking the relief boats and recover the floodgate controls.",
				"kind": "expedition",
				"scene": "c04_expedition"
			},
			{
				"id": "c04_q03",
				"title": "The Waterline",
				"objective": "Compare the evacuation routes with Wen Qingshu's flood order.",
				"kind": "testimony",
				"scene": "c04_testimony"
			},
			{
				"id": "c04_q04",
				"title": "The Drowned Sage",
				"objective": "Reach Late Golden Core, prepare the Nascent Soul gate, and confront Wen Qingshu.",
				"kind": "tribulation",
				"scene": "c04_challenge"
			},
			{
				"id": "c04_q05",
				"title": "A City for Everyone",
				"objective": "Settle the flood dispute and carry its war requisitions to Fangspine Ridge.",
				"kind": "resolution",
				"scene": "c04_resolution"
			}
		]
	},
	{
		"id": "c05",
		"realm": 4,
		"title": "The Mercy of Beasts",
		"boss_name": "Lu Hongzhao, the Beast Slayer",
		"boss_asset": "echo_beast_slayer",
		"summary": "Investigate whether a celebrated campaign is feeding the tides it promises to end.",
		"quests": [
			{
				"id": "c05_q01",
				"title": "An Old Comrade",
				"objective": "Question Lu Hongzhao, your mentor's former comrade, about the Fangspine campaign.",
				"kind": "briefing",
				"scene": "c05_briefing"
			},
			{
				"id": "c05_q02",
				"title": "Under a White Banner",
				"objective": "Protect the ceasefire messengers and win the encounter on their approach.",
				"kind": "expedition",
				"scene": "c05_expedition"
			},
			{
				"id": "c05_q03",
				"title": "Who Drove the Herds",
				"objective": "Hear the neutral clans and compare their losses with the human tide reports.",
				"kind": "testimony",
				"scene": "c05_testimony"
			},
			{
				"id": "c05_q04",
				"title": "The Beast Slayer",
				"objective": "Reach Late Nascent Soul, prepare the Spirit Severing gate, and confront Lu Hongzhao.",
				"kind": "tribulation",
				"scene": "c05_challenge"
			},
			{
				"id": "c05_q05",
				"title": "The First Safe Crossing",
				"objective": "Protect the ceasefire and follow the missing casualty records into the Whisper Archive.",
				"kind": "resolution",
				"scene": "c05_resolution"
			}
		]
	},
	{
		"id": "c06",
		"realm": 5,
		"title": "The Names We Keep",
		"boss_name": "Zhao Mingxu, Keeper of Erased Names",
		"boss_asset": "echo_silent_scribe",
		"summary": "Recover the testimony a keeper offers to erase in exchange for painless advancement.",
		"quests": [
			{
				"id": "c06_q01",
				"title": "The Quiet Offer",
				"objective": "Enter the Whisper Archive and hear Zhao Mingxu's terms for access.",
				"kind": "briefing",
				"scene": "c06_briefing"
			},
			{
				"id": "c06_q02",
				"title": "Pages in the Dark",
				"objective": "Recover the sealed witness pages from the archive's guarded stacks.",
				"kind": "expedition",
				"scene": "c06_expedition"
			},
			{
				"id": "c06_q03",
				"title": "Say It Again",
				"objective": "Restore the witnesses' names and challenge the archive's false account.",
				"kind": "testimony",
				"scene": "c06_testimony"
			},
			{
				"id": "c06_q04",
				"title": "The Keeper of Erased Names",
				"objective": "Reach Late Spirit Severing, prepare the Dao gate, and confront Zhao Mingxu.",
				"kind": "tribulation",
				"scene": "c06_challenge"
			},
			{
				"id": "c06_q05",
				"title": "What We Carry",
				"objective": "Preserve the testimony and send the linked orders to the Lantern Council.",
				"kind": "resolution",
				"scene": "c06_resolution"
			}
		]
	},
	{
		"id": "c07",
		"realm": 6,
		"title": "A Heaven Without Masters",
		"boss_name": "Yan Shouque, the Hollow Regent",
		"boss_asset": "echo_empty_sovereign",
		"summary": "Expose the ruler whose emergency system made suffering into policy.",
		"quests": [
			{
				"id": "c07_q01",
				"title": "The Council's Guest",
				"objective": "Present the linked orders to Yan Shouque and the council's witnesses.",
				"kind": "briefing",
				"scene": "c07_briefing"
			},
			{
				"id": "c07_q02",
				"title": "The Locked Granaries",
				"objective": "Take the sealed supply ledger from the regent's guarded storehouses.",
				"kind": "expedition",
				"scene": "c07_expedition"
			},
			{
				"id": "c07_q03",
				"title": "The Cost of Order",
				"objective": "Bring together the registry, furnace, flood, and archive evidence.",
				"kind": "testimony",
				"scene": "c07_testimony"
			},
			{
				"id": "c07_q04",
				"title": "The Hollow Regent",
				"objective": "Reach Late Dao Comprehension, prepare the Void gate, and confront Yan Shouque.",
				"kind": "tribulation",
				"scene": "c07_challenge"
			},
			{
				"id": "c07_q05",
				"title": "A Council That Answers",
				"objective": "Return the emergency powers to public oversight and answer the tribunal's summons.",
				"kind": "resolution",
				"scene": "c07_resolution"
			}
		]
	},
	{
		"id": "c08",
		"realm": 7,
		"title": "The Unwritten Judgment",
		"boss_name": "Gu Wuxiang, the Unwritten Judge",
		"boss_asset": "echo_of_the_seed",
		"summary": "Face a tribunal that mistakes a perfect record of technique for a complete account of a person.",
		"quests": [
			{
				"id": "c08_q01",
				"title": "The Masked Witness",
				"objective": "Enter the tribunal and demand the source of its copied techniques.",
				"kind": "briefing",
				"scene": "c08_briefing"
			},
			{
				"id": "c08_q02",
				"title": "The Record Vault",
				"objective": "Recover the tribunal's training records and your mentor's sealed relic.",
				"kind": "expedition",
				"scene": "c08_expedition"
			},
			{
				"id": "c08_q03",
				"title": "An Ordinary Letter",
				"objective": "Read the relic's letter and test the tribunal's records against living testimony.",
				"kind": "testimony",
				"scene": "c08_testimony"
			},
			{
				"id": "c08_q04",
				"title": "The Unwritten Judge",
				"objective": "Reach Late Void Refinement, prepare the Ascension gate, and confront Gu Wuxiang.",
				"kind": "tribulation",
				"scene": "c08_challenge"
			},
			{
				"id": "c08_q05",
				"title": "Permission to Refuse",
				"objective": "Win an independent hearing and carry the Twelvefold witness wards to the Throne Maw.",
				"kind": "resolution",
				"scene": "c08_resolution"
			}
		]
	},
	{
		"id": "c09",
		"realm": 8,
		"title": "The Ninth Oath",
		"boss_name": "Ravak, the Myriad Beast God",
		"boss_asset": "ravak",
		"summary": "Bring the surviving wards to the Throne Maw before the Great Breach.",
		"quests": [
			{
				"id": "c09_q01",
				"title": "Eleven Lights",
				"objective": "Coordinate with the surviving Pillars and gather the ward bearers who will hold the route behind you.",
				"kind": "briefing",
				"scene": "c09_briefing"
			},
			{
				"id": "c09_q02",
				"title": "The Last Approach",
				"objective": "Defend the witness wards on the approach to Ravak's throne.",
				"kind": "expedition",
				"scene": "c09_expedition"
			},
			{
				"id": "c09_q03",
				"title": "Before the Threshold",
				"objective": "Confirm the wards, hear your companions, and prepare the final crossing.",
				"kind": "testimony",
				"scene": "c09_testimony"
			},
			{
				"id": "c09_q04",
				"title": "The Ninth Oath",
				"objective": "Reach Late Ascension, hear the final testimony, choose your oath, and confront Ravak.",
				"kind": "finale",
				"scene": "c09_revelation"
			},
			{
				"id": "c09_q05",
				"title": "The World After",
				"objective": "Witness the ending and resolve the consequences of your chosen oath.",
				"kind": "resolution",
				"scene": "c09_resolution"
			}
		]
	}
]

const ENDINGS: Dictionary = {
	"defy": {
		"title": "A Heaven Unowned",
		"text": "Ravak falls after the second confrontation. You cross into Sovereign without taking ownership of the people who helped you live. Tianxu begins the difficult work of peace.",
		"scene": "c09_ending_defy"
	},
	"bind": {
		"title": "The Last Watch",
		"text": "You bind Ravak within the repaired Twelvefold Seal and remain at the Half Step. Your companions keep the crossings open and return to share the watch.",
		"scene": "c09_ending_bind"
	},
	"obey": {
		"title": "The Sovereign's Vessel",
		"text": "After securing your companions' retreat, you surrender your protection to Ravak. He reclaims the Mortal Heart. The person your friends knew is submerged beneath his command.",
		"scene": "c09_ending_obey"
	},
	"breach": {
		"title": "The Broken Sky",
		"text": "The thirty-year limit passes before the final preparations are complete. The Twelvefold Seal collapses. Your companions lead whoever they can toward the last shelters as the Great Breach opens.",
		"scene": "ending_breach"
	}
}

const SCENES: Dictionary = {
	"prologue": [
		{
			"speaker": "Narrator",
			"text": "Evening settles over {sect}. Your mentor sets two bowls beside a pot with a badly scorched bottom.",
			"portrait": ""
		},
		{
			"speaker": "{mentor}",
			"text": "Eighteen years, and you still put the rice in before the water.",
			"portrait": "mentor"
		},
		{
			"speaker": "{player}",
			"text": "You said to commit to a decision.",
			"portrait": "player"
		},
		{
			"speaker": "{mentor}",
			"text": "I also said to listen when the pot complains.",
			"portrait": "mentor"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The kitchen can spare another supper. It cannot spare another pot.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "I brought the gate roster. And a spoon, if that counts as an invitation.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{mentor}",
			"text": "Sit down. A table is a poor place to practice guarding a border.",
			"portrait": "mentor"
		},
		{
			"speaker": "{player}",
			"text": "Is that my first cultivation card under your bowl?",
			"portrait": "player"
		},
		{
			"speaker": "{mentor}",
			"text": "It is. I wanted you to remember receiving it with dinner, not orders.",
			"portrait": "mentor"
		},
		{
			"speaker": "{instructor}",
			"text": "Captain Duan has moved tonight's evacuation drill to the eastern road.",
			"portrait": "instructor"
		},
		{
			"speaker": "{mentor}",
			"text": "Then we will check the road after we eat. No one should learn the route for the first time in a fire.",
			"portrait": "mentor"
		},
		{
			"speaker": "{player}",
			"text": "And when I pass my first gate?",
			"portrait": "player"
		},
		{
			"speaker": "{mentor}",
			"text": "You can cook for me again. We will have water ready.",
			"portrait": "mentor"
		},
		{
			"speaker": "Narrator",
			"text": "The gate bell rings. Its second note breaks in the middle.",
			"portrait": ""
		}
	],
	"prologue_aftermath": [
		{
			"speaker": "Narrator",
			"text": "The eastern gate bursts open. Beyond it, a crack runs through the light of the Twelvefold Seal.",
			"portrait": ""
		},
		{
			"speaker": "{mentor}",
			"text": "The return ward has been cut. {instructor}, take the people through the mill road!",
			"portrait": "mentor"
		},
		{
			"speaker": "{player}",
			"text": "I can hold the gate with you.",
			"portrait": "player"
		},
		{
			"speaker": "{mentor}",
			"text": "You cannot bear what is pressing against it. Hold that rope. Give them a path through the smoke.",
			"portrait": "mentor"
		},
		{
			"speaker": "Deng An",
			"text": "There is a cart overturned behind us. I can hear a child.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Ruan, take the rope. Deng, with me!",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I have it. Keep calling so we can find you.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Narrator",
			"text": "Your mentor takes the broken ward between both hands. The distant pressure drives stone to dust.",
			"portrait": ""
		},
		{
			"speaker": "{instructor}",
			"text": "The fracture has reached every anchor. The remaining Pillars can hold it for thirty years. No longer.",
			"portrait": "instructor"
		},
		{
			"speaker": "{player}",
			"text": "Master! The road is clear. Come back!",
			"portrait": "player"
		},
		{
			"speaker": "{mentor}",
			"text": "You left room for them. Good.",
			"portrait": "mentor"
		},
		{
			"speaker": "{player}",
			"text": "We still owe you dinner.",
			"portrait": "player"
		},
		{
			"speaker": "{mentor}",
			"text": "Then keep a place for someone who needs it.",
			"portrait": "mentor"
		},
		{
			"speaker": "Narrator",
			"text": "At dawn, the gate closes. Your mentor does not rise. The Great Breach is thirty years away.",
			"portrait": ""
		}
	],
	"c01_briefing": [
		{
			"speaker": "Narrator",
			"text": "A clean bowl rests before your mentor's empty seat. {instructor} waits at the other side of the hall.",
			"portrait": ""
		},
		{
			"speaker": "{instructor}",
			"text": "I will keep the school open. I cannot take your mentor's place.",
			"portrait": "instructor"
		},
		{
			"speaker": "{player}",
			"text": "Then help me find who opened the gate.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "After we count the living. Several carts never reached the shelter.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Xu Yunniang and her child are among the missing. Deng saw their cart on the eastern road.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "Captain Duan ordered that road cleared. He knew the alternate route.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "He taught me to tie the rescue knots. Why would he abandon it?",
			"portrait": "player"
		},
		{
			"speaker": "{instructor}",
			"text": "Find the carts before you decide what his silence means.",
			"portrait": "instructor"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The remaining Pillars are holding the broken seal. Pull one away and we may lose another gate.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "We take the mill road. People first; answers with them.",
			"portrait": "player"
		}
	],
	"c01_expedition": [
		{
			"speaker": "Ruan Qinghe",
			"text": "The stranded carts are beyond this barricade. Duan's patrol has turned away every volunteer.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "I still have a courier's badge. Perhaps they will listen.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "You have asked twice. Both times they took the names of the people who came with you.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Keep the fight at the barricade. I need a clear lane for the injured.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "One guard used to share my watch. I do not want to kill him.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Then give him a way to lower his weapon. We need the road, not his body.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "When their formation breaks, I will bring the carts through.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Narrator",
			"text": "A patrol signal rises over the barricade. The guards lower their spears.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "They have seen us. I am staying this time.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Stay beside the rope. We open the road together.",
			"portrait": "player"
		}
	],
	"c01_testimony": [
		{
			"speaker": "Xu Yunniang",
			"text": "Xiaoman is asleep. She kept asking whether the rope would disappear.",
			"portrait": "farmer"
		},
		{
			"speaker": "{player}",
			"text": "It will be here when she wakes.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "The patrol carried Duan's order. It says no witnesses are to leave the eastern route.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "This is not an evacuation order. It is a quarantine written after the breach.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "There is another page stitched inside: a debt release for the Duan household.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Signed before the gate opened.",
			"portrait": "player"
		},
		{
			"speaker": "Duan Jinheng",
			"text": "I asked for one empty passage. They promised there would be no one on it.",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "{player}",
			"text": "You were the evacuation captain. Checking was your duty.",
			"portrait": "player"
		},
		{
			"speaker": "Duan Jinheng",
			"text": "You think I have not counted them every night?",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "{player}",
			"text": "Counting does not bring them home. Give us the gate key and the names of the people who paid you.",
			"portrait": "player"
		}
	],
	"c01_challenge": [
		{
			"speaker": "Narrator",
			"text": "Duan waits at the damaged gate, his spear lashed across the only intact ward key.",
			"portrait": ""
		},
		{
			"speaker": "Duan Jinheng",
			"text": "If I surrender that key, the magistrate will seize my family before sunset.",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "{player}",
			"text": "Your family is in our shelter. Ruan brought them in with everyone else.",
			"portrait": "player"
		},
		{
			"speaker": "Duan Jinheng",
			"text": "You expect me to trust that?",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "Deng An",
			"text": "Your little brother still sleeps with his boots on. He says you told him to be ready.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Duan Jinheng",
			"text": "I sold a route because I thought I could choose who paid for my mistake.",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "{player}",
			"text": "My mentor held the pressure from the Maw. They did not die because your spear was stronger.",
			"portrait": "player"
		},
		{
			"speaker": "Duan Jinheng",
			"text": "Then take it from me. I cannot walk back carrying this.",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "{player}",
			"text": "You can walk back in custody. You will answer to the people on that road.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Duan plants his broken spear. The ward key flares behind him.",
			"portrait": ""
		}
	],
	"c01_resolution": [
		{
			"speaker": "Narrator",
			"text": "The broken spear lies beside the gate. Duan gives Deng the ward key and a sealed debt order.",
			"portrait": ""
		},
		{
			"speaker": "Duan Jinheng",
			"text": "Xie Canglan signed it. He keeps the original in the refugee registry.",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "Deng An",
			"text": "I will deliver your statement. I will not leave out what you did.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Duan Jinheng",
			"text": "Do not leave out the people who helped me either.",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Your family stays under our roof. That is not your pardon.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "Xiaoman saved a bowl for the person who held the rope.",
			"portrait": "farmer"
		},
		{
			"speaker": "{player}",
			"text": "There are several people she should invite.",
			"portrait": "player"
		},
		{
			"speaker": "{instructor}",
			"text": "A foundation must bear more than its owner's weight. You have begun to understand that.",
			"portrait": "instructor"
		},
		{
			"speaker": "{player}",
			"text": "Then our first promise is simple: no one is left outside because they cannot pay.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "With the road secure, you prepare to cross into Foundation. The magistrate's seal waits on the next page.",
			"portrait": ""
		}
	],
	"c02_briefing": [
		{
			"speaker": "Narrator",
			"text": "At the registry, refugees queue beneath a board charging a fee for every restored name.",
			"portrait": ""
		},
		{
			"speaker": "Xie Canglan",
			"text": "Duan's paper concerns a private debt. Your mentor's negligence remains a public matter.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "{player}",
			"text": "My mentor died holding a ward someone cut.",
			"portrait": "player"
		},
		{
			"speaker": "Xie Canglan",
			"text": "A moving claim. Bring the original registry and perhaps the court will accept it.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Your officers confiscated that registry.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Xie Canglan",
			"text": "And until it is recovered, these people have no recognized homes or ration claims.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "Deng An",
			"text": "A masked court witness is recording everyone's meridians. What does that have to do with their names?",
			"portrait": "city_guard"
		},
		{
			"speaker": "Xie Canglan",
			"text": "Security. A proper record prevents dangerous people from passing as refugees.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The council cannot annul a dominion's civil register on an accusation. We need its own evidence.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Then we recover the page you are making everyone pay to forget.",
			"portrait": "player"
		}
	],
	"c02_expedition": [
		{
			"speaker": "Deng An",
			"text": "The confiscated register leaves in that convoy. The route ends at a furnace labor office.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "There are names in it that I have been feeding for weeks. They are being transferred as unpaid debts.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "And people in the wagons who are too ill to travel.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "What happens if the convoy reaches the next jurisdiction?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "The magistrate can claim the record is no longer his to produce.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Then we stop it here, with witnesses.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Deng, keep the seals intact. Ji, bring the passengers behind us.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "That works if you draw the escort away from the wagons.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Narrator",
			"text": "The escort forms a ring around the clerk's iron document chest.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "Break the ring. The chest and the people leave together.",
			"portrait": "player"
		}
	],
	"c02_testimony": [
		{
			"speaker": "Deng An",
			"text": "The original says the east return ward passed inspection. This later copy says your mentor disabled it.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The later signature was stamped after the funeral.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "So Xie changed the cause, then billed the survivors for it.",
			"portrait": "player"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "My husband is listed as dead. That is why the clerk would not look for him.",
			"portrait": "farmer"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "This transfer sheet lists the same man as a furnace worker. Both entries earned someone money.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "I found the pressure seal used on Duan's debt order. It matches the registry seal.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Make copies for three dominions. He must not be able to erase one witness and call it settled.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I have innkeepers who will carry them. Quietly, if you want.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Openly. Let the people in the queue know what we found.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Outside, the masked witness records the testimony without speaking.",
			"portrait": ""
		}
	],
	"c02_challenge": [
		{
			"speaker": "Xie Canglan",
			"text": "You have dismantled an administration without learning how it feeds a city.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "It fed the city twice on paper. The second ration never reached a person.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Xie Canglan",
			"text": "A reserve is necessary. Panic empties granaries faster than corruption ever could.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "{player}",
			"text": "Then show the reserve.",
			"portrait": "player"
		},
		{
			"speaker": "Xie Canglan",
			"text": "I will not hand a city's stores to a grieving disciple with a borrowed following.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "Deng An",
			"text": "The court has your original seals. Your own officers have witnessed the copies.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Xie Canglan",
			"text": "Paper cannot remove me from this hall.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "{player}",
			"text": "No. But it has taken away your right to hide behind it.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Glass panels rise around the magistrate. Every reflected warrant bears a different charge.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "You will face the people whose names you sold.",
			"portrait": "player"
		}
	],
	"c02_resolution": [
		{
			"speaker": "Narrator",
			"text": "The glass warrants shatter. The registry clerks reopen the doors under a witnessed order.",
			"portrait": ""
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "No fees for restored names. Rations follow people, not the debt written beside them.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "Your mentor's inspection has been entered into the public record.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "I wanted that to make the empty seat hurt less.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Truth does not replace them. It gives us somewhere sound to put the grief.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "And somewhere to start looking for my husband.",
			"portrait": "farmer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The missing people were sent to Pei Shouyuan's furnaces. We have the transfer lists.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Then we take every name with us.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "I used to carry orders without opening them. I will read these aloud.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Narrator",
			"text": "You prepare to enter Crystal Condensation. Beyond the reopened registry, the furnace road continues.",
			"portrait": ""
		}
	],
	"c03_briefing": [
		{
			"speaker": "Narrator",
			"text": "The transfer list leads to a furnace compound. Its wall bears a promise: medicine for every defender.",
			"portrait": ""
		},
		{
			"speaker": "Ji Mengyi",
			"text": "These pills reached my clinic. I signed the receipts.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "You did not know where they came from.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I know now. That makes the next choice mine.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Pei Shouyuan",
			"text": "If you close my furnaces, wounded defenders will die waiting for your conscience to produce medicine.",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "{player}",
			"text": "Let us speak to the workers.",
			"portrait": "player"
		},
		{
			"speaker": "Pei Shouyuan",
			"text": "They owe labor under lawful contracts. You have no authority to remove them.",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "Deng An",
			"text": "The contracts name people your magistrate declared dead.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "My husband's name is there. I am not leaving with another stamped refusal.",
			"portrait": "farmer"
		},
		{
			"speaker": "{player}",
			"text": "We find the workers. Then everyone hears what this medicine costs.",
			"portrait": "player"
		}
	],
	"c03_expedition": [
		{
			"speaker": "Deng An",
			"text": "The next convoy leaves before dawn. Its escort carries the keys to the workers' restraints.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Those restraints draw vitality whenever a prisoner struggles. Do not ask them to run yet.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "We draw the escort away and take the keys first.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I have carts and blankets behind the ridge. Enough for everyone on the list.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "There may be people who never reached the list.",
			"portrait": "farmer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Then we make another journey.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I will release the restraints when the escort falls back. Keep the furnace guards occupied.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "Their captain is moving the first wagon. We cannot wait for another warrant.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "We have living witnesses in chains. That is enough reason to stand here.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "The escort turns toward you. Behind its formation, the prisoners' lamps burn pale.",
			"portrait": ""
		}
	],
	"c03_testimony": [
		{
			"speaker": "Xu Yunniang",
			"text": "I found him. He knew my voice before he could open his eyes.",
			"portrait": "farmer"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The restraints are off. I cannot give him back the years they took.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Can he recover?",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Some strength. Time, food, company. No promise I have the right to make beyond that.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "The ledger counts lifespan as fuel. Each sick worker was replaced with another registry transfer.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Pei knew the cost before the first batch.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "So did the inspectors. Their marks are on every page.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "We keep the medicine already made for the patients who need it. No one else goes into those restraints.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "And when those supplies run out?",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "We will have to build something harder than a furnace with a locked door.",
			"portrait": "player"
		}
	],
	"c03_challenge": [
		{
			"speaker": "Pei Shouyuan",
			"text": "You freed a hundred workers. My last shipment kept a thousand soldiers on their feet.",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "You made those lives enemies of one another, then called the arithmetic inevitable.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Pei Shouyuan",
			"text": "You used my pills. Do not come here wearing clean hands.",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I have brought my receipts. They will go into the same inquiry as yours.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Unlock the remaining wards and surrender the formula.",
			"portrait": "player"
		},
		{
			"speaker": "Pei Shouyuan",
			"text": "Without the borrowed vitality, the formula is too slow. The front will not wait.",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Then the front must stop spending people faster than we can save them.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Narrator",
			"text": "Pei opens the furnace vents. A guard of burning pill ash rises around him.",
			"portrait": ""
		},
		{
			"speaker": "Pei Shouyuan",
			"text": "If you insist on shutting it down, you will do it through me.",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "{player}",
			"text": "We came to end the chains. We are not leaving them on anyone.",
			"portrait": "player"
		}
	],
	"c03_resolution": [
		{
			"speaker": "Narrator",
			"text": "The extraction wards go dark. Ji inventories the remaining medicine in front of the freed workers.",
			"portrait": ""
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Every patient gets a dose by need. Every worker gets to refuse the rebuilding work.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The relief houses will take the injured. I have already asked the other inns.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "Pei's water accounts point to the lake districts. An emergency order diverted their clean supply here.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "We break one cruel bargain and find another holding it up.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Then we follow it. But we leave doctors here, not just a proclamation.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "My husband asked whether he can mend the carts when his hands stop shaking.",
			"portrait": "farmer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Tell him we will ask again when he can say no without fear.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Their years are their own. Our next realm will not be built out of stolen ones.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "You carry the water accounts toward the lake, ready for the Golden Core gate.",
			"portrait": ""
		}
	],
	"c04_briefing": [
		{
			"speaker": "Ruan Qinghe",
			"text": "The lakeside shelters have chosen you as relief steward. I said yes only if you agreed.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "I can organize boats. I cannot command an army.",
			"portrait": "player"
		},
		{
			"speaker": "{instructor}",
			"text": "The elders retain military command. The shelters need someone who answers when they knock.",
			"portrait": "instructor"
		},
		{
			"speaker": "Deng An",
			"text": "Wen Qingshu is closing the lower spillways. The fortress districts will stay dry.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The settlements below them will not.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Wen Qingshu",
			"text": "The fortress protects the whole shore. Lose it, and a tide takes every district.",
			"portrait": "echo_drowned_sage"
		},
		{
			"speaker": "{player}",
			"text": "Your evacuation map has no route out of the lower wards.",
			"portrait": "player"
		},
		{
			"speaker": "Wen Qingshu",
			"text": "I had hours to choose. You have the luxury of judging what survived.",
			"portrait": "echo_drowned_sage"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The lower bells are still ringing. Those people are not an outcome yet.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "We take the relief boats through before the last spillway closes.",
			"portrait": "player"
		}
	],
	"c04_expedition": [
		{
			"speaker": "Narrator",
			"text": "Relief boats crowd the bank below the gatehouse. Armed wardens hold the landing.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "They have the controls and the only dry road to the lower shelters.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Break their blockade and the boat crews can move both ways.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I will keep the landing clear. No one jumps into that current wearing armor.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "We do not need to hold the whole district. We need one usable crossing.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "The captain says opening it will count as sabotaging the fortress.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Write down my name. I hired the boats.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Mine too. I have already moved the clinic.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Stay with the landing. I will take the gatehouse guard.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "The wardens advance before the last boat can reach shore.",
			"portrait": ""
		}
	],
	"c04_testimony": [
		{
			"speaker": "Deng An",
			"text": "The landing is ours. The boat crews are bringing people out under the reopened controls.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The lower shelters are empty. Some of their homes are already underwater.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Your Riftmark burned when the old gate ward failed. Let me see it.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "It stopped when the pressure eased. Do you know why?",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "No. Rift exposure could do this. So could an old protective ward. I will not turn a guess into a diagnosis.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "There is a second spill route on the original plan. It empties into the regent's grain stores.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "So the choice was also houses or stored grain. The families never got to hear that part.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Can the fortress hold if we use it?",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "With the relief crews reinforcing the banks, yes. The stores will be lost.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Then Wen faces the full choice in front of the people who bear it.",
			"portrait": "player"
		}
	],
	"c04_challenge": [
		{
			"speaker": "Wen Qingshu",
			"text": "You would drown a season's reserve to save a district we cannot defend.",
			"portrait": "echo_drowned_sage"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "We brought the district out. We are asking you to stop flooding the next one.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Wen Qingshu",
			"text": "And who feeds the survivors through winter?",
			"portrait": "echo_drowned_sage"
		},
		{
			"speaker": "{player}",
			"text": "We carry that debt together. You do not settle it by making people disappear.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "The relief plan has three district seals. The garrison has agreed to hold the banks.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Wen Qingshu",
			"text": "Their agreement does not relieve me of responsibility.",
			"portrait": "echo_drowned_sage"
		},
		{
			"speaker": "{player}",
			"text": "Neither does refusing to share it.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Wen lifts the lake's ward staff. Water climbs the chamber walls and closes the doors.",
			"portrait": ""
		},
		{
			"speaker": "Wen Qingshu",
			"text": "Then show me you can hold a line when the water reaches you.",
			"portrait": "echo_drowned_sage"
		},
		{
			"speaker": "{player}",
			"text": "We have been holding one below your windows.",
			"portrait": "player"
		}
	],
	"c04_resolution": [
		{
			"speaker": "Narrator",
			"text": "With Wen defeated, the witnessed relief order opens the reserve spillway. The lower bells fall silent.",
			"portrait": ""
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Everyone on the evacuation lists has a shelter. Now we have to find grain.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Put the ruined stores beside the names of the homes we saved. No triumphant report that hides the cost.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Wen is helping the engineers. Under guard, and with the lower districts watching.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "His tide forecasts were altered by the Fangspine campaign office.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Who commands it?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "Lu Hongzhao. The comrade your mentor used to speak of.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "He requested the grain that never reached our shelters.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Then we ask him where it went. Being grateful to a hero cannot mean being afraid to question one.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "The relief crews keep their work. You take the altered forecasts toward Nascent Soul and Fangspine Ridge.",
			"portrait": ""
		}
	],
	"c05_briefing": [
		{
			"speaker": "Lu Hongzhao",
			"text": "Your mentor once held a pass beside me for six nights. I heard you held a gate.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "{player}",
			"text": "They held it. I brought people out.",
			"portrait": "player"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "Then keep bringing our people out. I will make sure the beasts cannot follow.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "Deng An",
			"text": "Your campaign burns camps before they join a tide. Some are flying truce banners.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "I have seen white cloth used to hide teeth.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I have seen a uniform used to hide a debt collector. Neither settles who is in this camp.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "Your dead would have less patience.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "{player}",
			"text": "My mentor taught me to check a road before calling it empty.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "A matriarch named Nhalira has asked to bring witnesses. Let us hear them.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "Hear them if you must. My patrols have orders to stop anything crossing the ridge.",
			"portrait": "echo_beast_slayer"
		}
	],
	"c05_expedition": [
		{
			"speaker": "Deng An",
			"text": "Nhalira's messengers are at the white stones. A hunting detachment has surrounded them.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "They brought grain samples and a map. The hunters took both for a war signal.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I treated wounds from Lu's raids. The marks match our weapons.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Can the messengers reach cover if we open a gap?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "Yes. They agreed to keep their weapons sheathed while we approach.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "They are trusting us with more than a map.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Then we meet that trust. Keep the witnesses behind the stones.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "A warning arrow strikes the truce banner. The hunting detachment moves to close the gap.",
			"portrait": ""
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I am ready at the crossing. Bring the injured to me, whichever side they come from.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "We stop the hunters here.",
			"portrait": "player"
		}
	],
	"c05_testimony": [
		{
			"speaker": "Nhalira",
			"text": "Ravak takes the strong for his tides. Your commander burns the camps where the others hide.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "{player}",
			"text": "Why bring us grain?",
			"portrait": "player"
		},
		{
			"speaker": "Nhalira",
			"text": "Because your lake settlements have hungry children. Because mine need somewhere a patrol will not follow.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "We can make a market at the crossing, watched by both sides.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "The herd tracks begin at the burned camps. The attacks pushed them toward the human gates.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Lu's reports called those movements a new invasion.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Nhalira",
			"text": "Some of my clans have attacked your villages. I will name them. I will not let that make every child a soldier.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "{player}",
			"text": "Then our agreement names conduct, not blood.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "That will anger people who lost family.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "They deserve witnesses and answers. We will not buy their silence with another funeral.",
			"portrait": "player"
		}
	],
	"c05_challenge": [
		{
			"speaker": "Lu Hongzhao",
			"text": "I buried my daughter after a truce opened our camp. You bring me another banner and call it proof.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "{player}",
			"text": "I brought survivors, tracks, and your altered reports.",
			"portrait": "player"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "I changed the reports so the council would send enough people to finish this.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "Deng An",
			"text": "You sent hungry herds toward towns and called the towns evidence that you needed more raids.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "I will not leave that work to another generation.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Then stop teaching them that every wound needs a new victim.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "Your mentor would have stood with me.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "{player}",
			"text": "They stood beside you once. You do not get to make every later choice in their name.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Lu unhooks the campaign blade. Behind him, the truce road remains barred.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "Open the crossing. Or answer for keeping it closed.",
			"portrait": "player"
		}
	],
	"c05_resolution": [
		{
			"speaker": "Narrator",
			"text": "Lu's blade falls. Human couriers and Maw messengers cross the white stones under the same witnesses.",
			"portrait": ""
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The first grain carts are going to the lake shelters.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Nhalira",
			"text": "And the first human healer has entered my camp without a chain behind her.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Two camps, actually. The second needed more bandages.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "Lu kept letters from your mentor. None of them asked him to avenge every loss.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Let him read them while he waits for the hearing.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Several campaign casualty lists have vanished from the public archive.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Nhalira",
			"text": "Our names disappeared first. Then yours did.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "{player}",
			"text": "We will carry both sets to the keeper. No one gets erased to make a victory look clean.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "The ceasefire needs daily work. You leave people you trust at the crossing and turn toward Spirit Severing.",
			"portrait": ""
		}
	],
	"c06_briefing": [
		{
			"speaker": "Narrator",
			"text": "The Whisper Archive has a counter for restored memories and another for memories surrendered.",
			"portrait": ""
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "You brought names from both sides of the war. That is a heavy collection to keep carrying.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "{player}",
			"text": "We need the casualty rolls Lu's office removed.",
			"portrait": "player"
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "I can return them. I can also take away the nights you hear the gate bell.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "Deng An",
			"text": "What would you want in exchange?",
			"portrait": "city_guard"
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "Nothing painful. The loyalties tied to those memories. A clean passage through Spirit Severing.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "A person can ask for relief without consenting to become someone easier to govern.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "I have kept the screams of three wars. Do not mistake exhaustion for cruelty.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "{player}",
			"text": "Then let the people who made those memories choose what happens to them.",
			"portrait": "player"
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "Their requests are sealed in the restricted stacks. Bring them, if you can endure the noise.",
			"portrait": "echo_silent_scribe"
		}
	],
	"c06_expedition": [
		{
			"speaker": "Deng An",
			"text": "The witness pages are in that locked case. The archive wardens are moving it to the erasure room.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Zhao gave us access to the stacks, not permission to keep what we find.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The wardens carry blanking seals. If they reach the case, names and statements go together.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Then we take the case before they cross the inner door.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "I have copied the shelf numbers. If the halls shift, follow my chalk marks.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "You used to hate opening official packages.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "I still do. Now I know who pays when I leave them closed.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Narrator",
			"text": "The wardens lift their seals. The lettering on the nearest shelves begins to thin.",
			"portrait": ""
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I will steady the pages once you break their formation.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Keep the witnesses' voices with the pages. We are taking both out.",
			"portrait": "player"
		}
	],
	"c06_testimony": [
		{
			"speaker": "Deng An",
			"text": "The workers refused the memory waivers. Someone changed every refusal into consent.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Here are the lower-district families. Here are Nhalira's missing messengers.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "And here is my signature on the furnace receipts. Keep that page visible.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "It does not make you the person who chained them.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "It makes me someone who has to explain why I did not ask sooner.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "I can no longer remember the sound of the cart at the gate. Did the ward take it?",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "You told me it sounded like a pot rolling down stairs. You hated that it made you think of supper.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "Yes. Yes, that was it.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Say the names aloud. We will hold what the archive tried to take from one of us.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "One by one, the recovered pages answer to living voices.",
			"portrait": ""
		}
	],
	"c06_challenge": [
		{
			"speaker": "Zhao Mingxu",
			"text": "You restored the pain and called it justice. What will you do when they ask for quiet again?",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Listen. Offer care. Let a refusal remain a refusal.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "Crossing beyond Spirit Severing means letting something go.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "{player}",
			"text": "Then I let go of the belief that grief gives you authority over me.",
			"portrait": "player"
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "You would carry every attachment into a realm meant to free you?",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "{player}",
			"text": "I can end a command without ending the love someone used to enforce it.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "The pages are copied. Breaking the originals will not end the hearing.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Narrator",
			"text": "Zhao draws a blank scroll across the doorway. The room loses the sound of its own rain.",
			"portrait": ""
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "I can still give you one moment without the bell.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "{player}",
			"text": "I know. You still need my permission.",
			"portrait": "player"
		}
	],
	"c06_resolution": [
		{
			"speaker": "Narrator",
			"text": "The blank scroll tears. The recovered testimony remains readable, and the archive doors open.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "The linked orders all pass through Yan Shouque's emergency office.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The registry, furnaces, flood reserves, and raids. Separate hands drawing from the same account.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Separate choices, too. No one is excused because a regent rewarded them.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "We will present the whole chain. Including what we failed to see.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "I was afraid you would ask me to forget the gate once I became useful.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "You were useful when you held the rope. You did not have to become anything else first.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Come eat before we leave. Grief is not improved by an empty stomach.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Keep the names. Share the weight.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "As you prepare for Dao Comprehension, witnesses set out for the Lantern Council.",
			"portrait": ""
		}
	],
	"c07_briefing": [
		{
			"speaker": "Yan Shouque",
			"text": "The council appointed me to keep supplies moving while the Pillars held the seal. I did.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "{player}",
			"text": "And when the numbers failed, your offices made people into numbers that could be removed.",
			"portrait": "player"
		},
		{
			"speaker": "Yan Shouque",
			"text": "Your victories have closed a registry, a furnace, a reserve, and a campaign. I inherit the shortages.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "We have brought replacement accounts and the people doing the work.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Yan Shouque",
			"text": "You have brought a coalition held together by your presence. What happens when you leave?",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Deng An",
			"text": "Public records. Shared keys. People allowed to challenge an order before it kills them.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Yan Shouque",
			"text": "An excellent speech for a calm season.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "{instructor}",
			"text": "The Pillars cannot leave their anchors to govern every dispute. That never made your emergency powers permanent.",
			"portrait": "instructor"
		},
		{
			"speaker": "Yan Shouque",
			"text": "Then prove I used them for myself.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "{player}",
			"text": "Open the granary accounts. Let your own stores answer.",
			"portrait": "player"
		}
	],
	"c07_expedition": [
		{
			"speaker": "Deng An",
			"text": "The regent's clerk is destroying the duplicate supply ledger. That one links all four emergency accounts.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The storehouse is full. He announced a shortage this morning.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Reserve medicine is inside too. Keep the fighting away from the lamp oil.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "We need the ledger intact and the stores witnessed.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "The guard commander says council authority ends at this door.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The clerks who helped fill these shelves are waiting outside. They will count with us.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Once the guard falls back, bring them in. No looting, no private seizure.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "That includes your allies. Hunger does not make a stampede safe.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Narrator",
			"text": "The storehouse guard closes ranks while smoke slips beneath the records-room door.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "We reach that room before the last account burns.",
			"portrait": "player"
		}
	],
	"c07_testimony": [
		{
			"speaker": "Deng An",
			"text": "Here is Duan's debt cancellation. Here are the furnace quotas and the payments for altered tide reports.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Each office earned more authority when the emergency grew.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Yan Shouque",
			"text": "I rewarded results. I did not dictate every method.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "You received warnings naming those methods. Your seal denied every inquiry.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Yan Shouque",
			"text": "If each dominion had turned on its officers, the war effort would have collapsed.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "{player}",
			"text": "The war effort was eating the people it claimed to protect.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The coalition has opened its relief accounts to inspection. Will you do the same?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Yan Shouque",
			"text": "You would put the realm's survival to a vote?",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "{player}",
			"text": "No. We would stop letting you treat disagreement as treason.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "The witnesses place the unbroken chain of orders before the council's empty anchor seats.",
			"portrait": ""
		}
	],
	"c07_challenge": [
		{
			"speaker": "Yan Shouque",
			"text": "I was a quartermaster when the Pillars went to the seal. Someone had to sit in the chair they left.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "{player}",
			"text": "You were asked to serve from it.",
			"portrait": "player"
		},
		{
			"speaker": "Yan Shouque",
			"text": "A servant who must decide which border gets its last wagon becomes a ruler, whatever the title says.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "And a ruler can still be removed.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Yan Shouque",
			"text": "Only if someone stronger can keep the roads open afterward.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Deng An",
			"text": "The roads have people on them. They are not waiting to be owned.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Narrator",
			"text": "Yan draws the emergency warrant into a circle of ward blades. The council guards withdraw from his order.",
			"portrait": ""
		},
		{
			"speaker": "Yan Shouque",
			"text": "They may abandon me. My cultivation is still my own.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "{player}",
			"text": "So is the choice you make with it.",
			"portrait": "player"
		},
		{
			"speaker": "Yan Shouque",
			"text": "Then come take the chair you say no one should possess.",
			"portrait": "echo_empty_sovereign"
		}
	],
	"c07_resolution": [
		{
			"speaker": "Narrator",
			"text": "The emergency warrant falls in two pieces. The witnesses leave the regent's chair empty.",
			"portrait": ""
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The dominions will share the store keys. Emergency orders need a second seal and a public account.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Do not give me his permanent authority because I defeated him.",
			"portrait": "player"
		},
		{
			"speaker": "{instructor}",
			"text": "The relief councils keep their work. The elders keep military command. Both will answer questions.",
			"portrait": "instructor"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "There will still be shortages. At least now people can see them before they become graves.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "The masked witness has delivered a summons. The tribunal is judging who may take the final route through the seal.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "On whose evidence?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "Every public battle record and meridian examination since the breach. Including ours.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Then we will ask who built the witness from those records.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Narrator",
			"text": "The road to Void Refinement opens with a hearing still to face.",
			"portrait": ""
		}
	],
	"c08_briefing": [
		{
			"speaker": "Gu Wuxiang",
			"text": "I am Gu Wuxiang, tribunal witness and instrument of judgment. Your record is extensive.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{player}",
			"text": "You stood at the registry and the relief hearings. Were you watching the people or only my techniques?",
			"portrait": "player"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "Both were recorded. Only one can be reproduced without error.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Deng An",
			"text": "That is why you collected the meridian plates.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "I was constructed from public examination and combat records. I can test a petitioner's technique without favor.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "A technique does not tell you whether its owner was opening a road or closing one.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "Intent is disputed. Outcomes can be counted.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{player}",
			"text": "So could the furnace's output. Show us the records that trained you.",
			"portrait": "player"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "They remain in the tribunal vault beside the estates of fallen Pillars.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{player}",
			"text": "Then we begin with the evidence you have kept out of the hearing.",
			"portrait": "player"
		}
	],
	"c08_expedition": [
		{
			"speaker": "Deng An",
			"text": "The vault wardens have locked the training records and the intercepted petitions in the same chamber.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Your mentor's Void Relic is listed among the impounded estate pieces.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Why was it never returned to the school?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "The regent called it possible evidence. Then every request for release was postponed.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The relic can survive the vault's pressure. The paper petitions cannot survive its purge.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "We stop the wardens before they clear the chamber.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I will gather the petitions. Deng, take the record plates.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "And you take the relic. You should be the one to open it.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Narrator",
			"text": "The vault wardens raise their copying blades. The purge lamps begin to brighten.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "Hold the doorway. We bring the whole record back to the hearing.",
			"portrait": "player"
		}
	],
	"c08_testimony": [
		{
			"speaker": "Narrator",
			"text": "The recovered plates list the public trials used to build Gu Wuxiang. The Void Relic holds a folded letter.",
			"portrait": ""
		},
		{
			"speaker": "{mentor}",
			"text": "If you are reading this, I have finally failed to keep my desk in order.",
			"portrait": "mentor"
		},
		{
			"speaker": "{mentor}",
			"text": "Ruan knows which jar holds the good tea. The others are for guests who complain.",
			"portrait": "mentor"
		},
		{
			"speaker": "{mentor}",
			"text": "I hope you have people who tell you when you are being foolish. Listen before you decide they are wrong.",
			"portrait": "mentor"
		},
		{
			"speaker": "{mentor}",
			"text": "You once thought growing stronger would mean never needing help. I hope I taught you better than that.",
			"portrait": "mentor"
		},
		{
			"speaker": "{mentor}",
			"text": "Whatever your rank, eat while the food is warm. Leave room at the table. I was happy to have you at mine.",
			"portrait": "mentor"
		},
		{
			"speaker": "{player}",
			"text": "It is just a letter.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "It was always allowed to be.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "These plates account for every move Gu copied. Each one came from a public trial or examination.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "And this letter proves nothing to a court. You can keep it anyway.",
			"portrait": "clinic_healer"
		}
	],
	"c08_challenge": [
		{
			"speaker": "Gu Wuxiang",
			"text": "I have accepted the corrected record. Your technique remains reproducible. Your judgment remains inconsistent.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{player}",
			"text": "I changed my mind when people showed me what I had missed.",
			"portrait": "player"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "A final guardian must be predictable.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "To whom? The people depending on them, or the people giving them orders?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "A guardian who refuses command may endanger every life beyond the seal.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{player}",
			"text": "A guardian who cannot refuse can be ordered to do the same.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Gu's stance shifts through techniques copied from your public trials. Every movement has a recorded source.",
			"portrait": ""
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "Then demonstrate the judgment no record can settle.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{player}",
			"text": "I will answer for my choices. I will not surrender them in advance.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "The tribunal circle closes. Beyond it, your companions keep the corrected record open.",
			"portrait": ""
		}
	],
	"c08_resolution": [
		{
			"speaker": "Gu Wuxiang",
			"text": "The test is concluded. I can record your refusal. I cannot declare it an error merely because it was not commanded.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Deng An",
			"text": "Will the tribunal release the route?",
			"portrait": "city_guard"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "Yes. And the Twelvefold witness wards. Their original compact can be read only at the source it binds.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "At Ravak's throne.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "The wards compare all twelve founding seals. A substituted record will fail the comparison.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{player}",
			"text": "Then we bring a record he cannot simply rewrite.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "And people he cannot pretend were never there.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{instructor}",
			"text": "The eleven remaining Pillars will hold their anchors. You carry the repaired twelfth ward.",
			"portrait": "instructor"
		},
		{
			"speaker": "{player}",
			"text": "I will carry my mentor's letter too. It can be useful without being a weapon.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "At the Ascension threshold, the final route opens. The Great Breach still draws nearer.",
			"portrait": ""
		}
	],
	"c09_briefing": [
		{
			"speaker": "Narrator",
			"text": "Eleven distant anchor lights answer the repaired twelfth ward. The Pillars remain at their stations.",
			"portrait": ""
		},
		{
			"speaker": "{instructor}",
			"text": "We can hold the route while you cross. We cannot march away from the anchors beside you.",
			"portrait": "instructor"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The relief houses have their own stewards now. They will keep working when we leave.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "Xu Yunniang sent new ropes. Her husband mended the carts that brought the ward bearers.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I have left the clinic accounts open, including the furnace receipts.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Nhalira",
			"text": "My clans will guard the return path. No one who comes back unarmed is to be hunted.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "{player}",
			"text": "You have all made lives that do not depend on me standing in the room.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "That was the point. We still want you in the room.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "The tribunal wards are ready. First we have to carry them past the throne's outer guard.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Then we make a road home before we make our last advance.",
			"portrait": "player"
		}
	],
	"c09_expedition": [
		{
			"speaker": "Deng An",
			"text": "The witness wards must reach the inner boundary intact. The throne guard is striking at their bearers.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Their attack is keeping the ward formation from settling. We cannot read anything under this pressure.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "I will hold the guard here. Move the wards into the sheltered channel.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The return crews are staying with us. I have counted every bearer twice.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Nhalira",
			"text": "Ravak's guard will try to scatter the line. Keep your people where they can hear one another.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Deng An",
			"text": "We learned that at the first gate.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Call the names. If someone falls, close the space around them.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "And let the healer decide whether a person can stand. Courage is not a diagnosis.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Narrator",
			"text": "The throne guard advances. Behind you, twelve ward lights begin to find their places.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "They need time to settle. We give them that time.",
			"portrait": "player"
		}
	],
	"c09_testimony": [
		{
			"speaker": "Narrator",
			"text": "The outer guard is driven back. The witness wards stand in the same order as the original Twelvefold Seal.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "All twelve signatures match the tribunal record. The comparison will open at the throne.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The wards can verify what is shown there. They cannot promise we will like the answer.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "You have gone quiet.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "I keep thinking about the first supper. How ordinary the room was before the bell.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "It was ordinary afterward too. We still had to wash the bowls.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Nhalira",
			"text": "There are people on both sides of this boundary who want another ordinary evening.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "{player}",
			"text": "Then whatever happens inside, get the ward bearers back to them.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "You are on my return list too.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Narrator",
			"text": "At Late Ascension, the final threshold can be crossed. Beyond it waits Ravak, the Myriad Beast God.",
			"portrait": ""
		}
	],
	"c09_revelation": [
		{
			"speaker": "Narrator",
			"text": "At the throne, all twelve witness wards agree. An unaltered record opens between Ravak and your Riftmark.",
			"portrait": ""
		},
		{
			"speaker": "Narrator",
			"text": "It shows Ravak cutting out his Mortal Heart. Cast through a Rift, the living heart takes the form of an infant.",
			"portrait": ""
		},
		{
			"speaker": "Ravak",
			"text": "I removed mercy and fear to reach Sovereign. I believed what I discarded would cease to matter.",
			"portrait": "ravak"
		},
		{
			"speaker": "Narrator",
			"text": "The heart's oldest memory answers the record: your mentor finding the infant and hiding its signature beneath a sanctuary ward.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "The infant was me.",
			"portrait": "player"
		},
		{
			"speaker": "Ravak",
			"text": "You are my discarded Mortal Heart. Every year you lived apart was a defect I intend to correct.",
			"portrait": "ravak"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The original seals and the memory agree. This is not his claim alone.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "My mentor knew. All that time, they knew.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Yes. And the life you lived with us is still a life. He cannot make it disappear by naming where it began.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Why could you not take me before now?",
			"portrait": "player"
		},
		{
			"speaker": "Ravak",
			"text": "The seal barred my Sovereign signature. Your mentor concealed yours. Here, at the broken root of the seal, neither can keep us apart.",
			"portrait": "ravak"
		},
		{
			"speaker": "Deng An",
			"text": "The thirty years measured the fracture. You did not set that clock by being alive.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Narrator",
			"text": "The sanctuary ward still protects your separate will. It can be broken, sustained, or willingly released.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "You cast this heart away. The person who grew around it does not belong to you.",
			"portrait": "player"
		}
	],
	"c09_choice": [
		{
			"speaker": "Ravak",
			"text": "Without the Mortal Heart, Heaven's judgment is wearing my Sovereignty away. Yield it, and my rule becomes whole.",
			"portrait": "ravak"
		},
		{
			"speaker": "{player}",
			"text": "My mentor should have told me.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Yes. Loving you did not make that silence right. The choice belongs to you now.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The sanctuary ward protects your will. It does not decide what you must do with it.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Nhalira",
			"text": "Defy him, and you must break the throne's power, then face Ravak unbound.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "If you win both confrontations, you can cross into an independent Sovereignty. Failure gives him the opening he wants.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "Bind him, and the repaired seal can hold. You remain at the Half Step and keep the last watch.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Obey, and he reclaims the heart. Your independent will ends beneath his. There is no promise of freedom in that bargain.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ravak",
			"text": "I will crush the witness wards and anyone still sheltering behind them. No court will bind me again.",
			"portrait": "ravak"
		},
		{
			"speaker": "{player}",
			"text": "Then you face me while the last bearers leave. Whatever I choose, they get their road.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "The wards are fixed. We need time to bring the last bearer back through.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I will not choose for you. I will remember that you were allowed to.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Narrator",
			"text": "Ravak gathers his power against the ward line. Every path begins by resisting that assault.",
			"portrait": ""
		},
		{
			"speaker": "Narrator",
			"text": "The sanctuary ward holds for one final decision. No oath has yet been sworn.",
			"portrait": ""
		}
	],
	"c09_resolution": [
		{
			"speaker": "Narrator",
			"text": "The final oath has been witnessed. Its consequences pass beyond the throne into the lives of the people who reached it.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "The record will include the road, the wards, and the people who carried them.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Include the people who could not walk it.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Nhalira",
			"text": "And those who were once counted only as enemies.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I will keep the empty place at the table. It can mean waiting, remembering, or making room.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "Do we call the account a victory?",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "We tell what happened. Let the people living with it decide what comes next.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Narrator",
			"text": "The story of the ninth oath enters the record beside the names that made it possible.",
			"portrait": ""
		}
	],
	"c09_ending_defy": [
		{
			"speaker": "Narrator",
			"text": "The throne breaks. You withstand Ravak's unbound power and end the second confrontation without yielding your will.",
			"portrait": ""
		},
		{
			"speaker": "Ravak",
			"text": "That heart was mine.",
			"portrait": "ravak"
		},
		{
			"speaker": "{player}",
			"text": "It became a life you did not live.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Ravak falls. Heaven's pressure passes through a will that has learned to answer for its choices. You stand as Sovereign.",
			"portrait": ""
		},
		{
			"speaker": "Nhalira",
			"text": "My clans are free of his command. That does not make our neighbors trust us.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Then we keep the crossing open tomorrow. Peace will need people at work.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "The council asks what authority you claim over Tianxu.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "None that the people cannot question. I did not come here to inherit his chair.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Good. I would hate to discover that treating a Sovereign requires filling out another warrant.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Narrator",
			"text": "Back at the school, there is water in the pot before the rice. Someone has left room at the table.",
			"portrait": ""
		}
	],
	"c09_ending_bind": [
		{
			"speaker": "Narrator",
			"text": "You turn Ravak's assault aside and hold the repaired twelfth ward in place. The Twelvefold Seal closes around him.",
			"portrait": ""
		},
		{
			"speaker": "Ravak",
			"text": "You choose a prison beside mine.",
			"portrait": "ravak"
		},
		{
			"speaker": "{player}",
			"text": "I choose the people beyond it. You do not get to name that choice for me.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "The final threshold remains a Half Step away. Your power stays with the seal, and the last watch begins.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "I have drawn up the return route. Not an evacuation route this time. A visiting route.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "There will be a kitchen by the outer ward. You are not being excused from supper.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Or from examinations. Holding a seal is not a treatment plan.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Nhalira",
			"text": "My people will keep the far crossing. No clan owes you worship for it.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "{player}",
			"text": "Good. Send news instead. Tell me what grows where the camps burned.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "The watch is long. It is not empty. Along the ward line, other lights answer yours.",
			"portrait": ""
		}
	],
	"c09_ending_obey": [
		{
			"speaker": "Narrator",
			"text": "You repel Ravak's assault long enough for the last ward bearers to withdraw. The return road clears.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "Everyone is through. Come back with us.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Keep going. Keep the names.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "You do not owe him this because he made part of you.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "I know. I am afraid of the next war. I am choosing the certainty he offers, and I know its price.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Then let the record say we asked you to stay.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Narrator",
			"text": "You release the sanctuary ward. Ravak takes the Mortal Heart into his rule, and your separate voice begins to vanish.",
			"portrait": ""
		},
		{
			"speaker": "Ravak",
			"text": "At last, no will within me refuses.",
			"portrait": "ravak"
		},
		{
			"speaker": "Narrator",
			"text": "A familiar hand closes under another command. The promised certainty reaches Tianxu as an order to submit.",
			"portrait": ""
		},
		{
			"speaker": "Narrator",
			"text": "Far from the throne, your companions preserve your name. Ravak possesses the heart; he cannot make their memories call this freedom.",
			"portrait": ""
		}
	],
	"ending_breach": [
		{
			"speaker": "Narrator",
			"text": "The thirtieth year reaches its limit before the final preparations are complete. The Twelvefold Seal begins to fail.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "The eastern anchors are dark. The roads on my old map are gone.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Then use the shelter lists. Call the places where someone is still answering.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The wounded go first. Anyone who can walk carries something for someone who cannot.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "I will hold this crossing while you move.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "I am staying at the rope.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Narrator",
			"text": "The last anchor breaks. Above Tianxu, the Great Breach opens across a sky no ward can close.",
			"portrait": ""
		},
		{
			"speaker": "Narrator",
			"text": "There is no final answer in the falling light. Only names being called, and people trying to bring one another home.",
			"portrait": ""
		}
	],
}


static func chapter(realm: int) -> Dictionary:
	if realm < 0 or realm >= CHAPTERS.size():
		return {}
	return CHAPTERS[realm].duplicate(true)


static func scene(id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry: Dictionary in SCENES.get(id, []):
		result.append(entry.duplicate(true))
	return result


static func boss_name(realm: int) -> String:
	if realm < 0 or realm >= CHAPTERS.size():
		return ""
	return str(CHAPTERS[realm]["boss_name"])


static func ending(id: String) -> Dictionary:
	return ENDINGS.get(id, {}).duplicate(true)
