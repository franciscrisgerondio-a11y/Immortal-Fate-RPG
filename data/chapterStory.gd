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
		"summary": "The list says three carts made it to safety. The people at the shelter never saw them.",
		"quests": [
			{
				"id": "c01_q01",
				"title": "The Empty Place",
				"objective": "Meet the instructor in the home Pillar Hall and check the evacuation tally.",
				"kind": "briefing",
				"scene": "c01_briefing"
			},
			{
				"id": "c01_q02",
				"title": "The Last Evacuation",
				"objective": "Speak to Deng An at the mill barricade and defeat the patrol holding the carts.",
				"kind": "expedition",
				"scene": "c01_expedition"
			},
			{
				"id": "c01_q03",
				"title": "A Captain's Signature",
				"objective": "Read the Evacuation Order at the Relief Shelter, then hear the survivors with Ruan Qinghe.",
				"kind": "testimony",
				"scene": "c01_testimony"
			},
			{
				"id": "c01_q04",
				"title": "The Broken Spear",
				"objective": "Prepare for Foundation at the home Breakthrough Altar and defeat Duan at the damaged gate.",
				"kind": "tribulation",
				"scene": "c01_challenge"
			},
			{
				"id": "c01_q05",
				"title": "Room at the Table",
				"objective": "Return to Ruan at the Relief Shelter and hear Duan's statement.",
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
		"summary": "The magistrate who paid Duan's debt controls the refugee food list. His report also blames your mentor for the broken gate.",
		"quests": [
			{
				"id": "c02_q01",
				"title": "The Unregistered",
				"objective": "Meet Ruan Qinghe at the Refugee Registry by the Needlegate Library.",
				"kind": "briefing",
				"scene": "c02_briefing"
			},
			{
				"id": "c02_q02",
				"title": "The Seized Register",
				"objective": "Speak to Deng An at the transfer office and defeat the registry escort.",
				"kind": "expedition",
				"scene": "c02_expedition"
			},
			{
				"id": "c02_q03",
				"title": "Two Copies of the Truth",
				"objective": "Read the Original Register and Copied Register, then speak to Xu Yunniang.",
				"kind": "testimony",
				"scene": "c02_testimony"
			},
			{
				"id": "c02_q04",
				"title": "The Glass Magistrate",
				"objective": "Prepare for Crystal Condensation and defeat Xie Canglan in the registry hearing room.",
				"kind": "tribulation",
				"scene": "c02_challenge"
			},
			{
				"id": "c02_q05",
				"title": "A Name Restored",
				"objective": "Return to Ruan at the Refugee Registry to reopen the ration rolls.",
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
		"summary": "The names missing from Needlegate turn up on the Cinderhold wagon lists. Ji's clinic receives medicine from the same yard.",
		"quests": [
			{
				"id": "c03_q01",
				"title": "The Price of a Pill",
				"objective": "Meet Ji Mengyi at the Furnace Convoy Yard by the Cinderhold Clinic.",
				"kind": "briefing",
				"scene": "c03_briefing"
			},
			{
				"id": "c03_q02",
				"title": "The Furnace Road",
				"objective": "Meet Ruan Qinghe at the wagon checkpoint and defeat the convoy escort.",
				"kind": "expedition",
				"scene": "c03_expedition"
			},
			{
				"id": "c03_q03",
				"title": "Years on the Ledger",
				"objective": "Read the Lifespan Ledger and Clinic Receipts, then speak to Xu Yunniang.",
				"kind": "testimony",
				"scene": "c03_testimony"
			},
			{
				"id": "c03_q04",
				"title": "The Furnace Warden",
				"objective": "Prepare for Golden Core and defeat Pei Shouyuan at the furnace controls.",
				"kind": "tribulation",
				"scene": "c03_challenge"
			},
			{
				"id": "c03_q05",
				"title": "Medicine Without Chains",
				"objective": "Return to Ji in the Furnace Convoy Yard to arrange care and trace the water shipments.",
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
		"summary": "The furnace orders name Springmere's lower sluices. The fortress has stayed dry while the lower streets call for boats.",
		"quests": [
			{
				"id": "c04_q01",
				"title": "The Lower Bells",
				"objective": "Meet Ruan Qinghe at the Lakeside Relief Post by the Springmere Inn.",
				"kind": "briefing",
				"scene": "c04_briefing"
			},
			{
				"id": "c04_q02",
				"title": "The Floodgate Road",
				"objective": "Meet Deng An at the spillway gatehouse and defeat the warden blocking the landing.",
				"kind": "expedition",
				"scene": "c04_expedition"
			},
			{
				"id": "c04_q03",
				"title": "The Waterline",
				"objective": "Read the Evacuation Route and Reserve Spillway Plan, then speak to Ji Mengyi.",
				"kind": "testimony",
				"scene": "c04_testimony"
			},
			{
				"id": "c04_q04",
				"title": "The Drowned Sage",
				"objective": "Prepare for Nascent Soul and defeat Wen Qingshu at the lake control platform.",
				"kind": "tribulation",
				"scene": "c04_challenge"
			},
			{
				"id": "c04_q05",
				"title": "A City for Everyone",
				"objective": "Return to Ruan at the Lakeside Relief Post to settle the spillway order.",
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
		"summary": "Springmere's missing grain and altered tide report both lead to Lu Hongzhao's Fangspine campaign.",
		"quests": [
			{
				"id": "c05_q01",
				"title": "An Old Comrade",
				"objective": "Meet Ruan Qinghe at the Fangspine Refuge by the Titangate Sparring Ring.",
				"kind": "briefing",
				"scene": "c05_briefing"
			},
			{
				"id": "c05_q02",
				"title": "Under a White Banner",
				"objective": "Meet Ji Mengyi at the white-stone crossing and defeat the hunters surrounding the messengers.",
				"kind": "expedition",
				"scene": "c05_expedition"
			},
			{
				"id": "c05_q03",
				"title": "Who Drove the Herds",
				"objective": "Inspect the White-Stone Track Marks and Refuge Supply Record, then hear Nhalira.",
				"kind": "testimony",
				"scene": "c05_testimony"
			},
			{
				"id": "c05_q04",
				"title": "The Beast Slayer",
				"objective": "Prepare for Spirit Severing and defeat Lu Hongzhao at the barred refuge entrance.",
				"kind": "tribulation",
				"scene": "c05_challenge"
			},
			{
				"id": "c05_q05",
				"title": "The First Safe Crossing",
				"objective": "Speak to Nhalira at Fangspine Refuge to open the crossing and collect the casualty roll.",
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
		"summary": "Both sides of Fangspine want their dead on the public roll. The Whisper Archive has returned the rolls with names missing.",
		"quests": [
			{
				"id": "c06_q01",
				"title": "The Quiet Offer",
				"objective": "Meet Deng An at the Whisper Archive by the Needlegate Pillar Hall.",
				"kind": "briefing",
				"scene": "c06_briefing"
			},
			{
				"id": "c06_q02",
				"title": "Pages in the Dark",
				"objective": "Meet Ruan Qinghe at the erasure chamber and defeat the wardens moving the witness case.",
				"kind": "expedition",
				"scene": "c06_expedition"
			},
			{
				"id": "c06_q03",
				"title": "Say It Again",
				"objective": "Read the Refused Waivers and Companion Testimony, then speak to Ji Mengyi.",
				"kind": "testimony",
				"scene": "c06_testimony"
			},
			{
				"id": "c06_q04",
				"title": "The Keeper of Erased Names",
				"objective": "Authenticate the index, prepare for Dao Comprehension, and defeat Zhao Mingxu at the witness circle.",
				"kind": "tribulation",
				"scene": "c06_challenge"
			},
			{
				"id": "c06_q05",
				"title": "What We Carry",
				"objective": "Return to Ruan in the Whisper Archive to publish the testimony and trace the orders.",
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
		"summary": "The same emergency office approved the seizures and handled complaints against them. Its wagon books can show where the supplies went.",
		"quests": [
			{
				"id": "c07_q01",
				"title": "The Council's Guest",
				"objective": "Meet Ruan Qinghe at the Relief Council by the home capital's General Shop.",
				"kind": "briefing",
				"scene": "c07_briefing"
			},
			{
				"id": "c07_q02",
				"title": "The Locked Granaries",
				"objective": "Meet Deng An at the supply road checkpoint and defeat the storehouse guard.",
				"kind": "expedition",
				"scene": "c07_expedition"
			},
			{
				"id": "c07_q03",
				"title": "The Cost of Order",
				"objective": "Read the Diverted Relief Ledger and Emergency Orders, then speak to Ruan Qinghe.",
				"kind": "testimony",
				"scene": "c07_testimony"
			},
			{
				"id": "c07_q04",
				"title": "The Hollow Regent",
				"objective": "Collect the Void anchor at the Relief Council, prepare for Void Refinement, and defeat Yan Shouque at the hearing pavilion.",
				"kind": "tribulation",
				"scene": "c07_challenge"
			},
			{
				"id": "c07_q05",
				"title": "A Council That Answers",
				"objective": "Return to Deng at the Relief Council to open the stores and read the tribunal summons.",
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
		"summary": "The masked witness has been collecting public meridian readings and combat records. Now his tribunal controls access to the Seal.",
		"quests": [
			{
				"id": "c08_q01",
				"title": "The Masked Witness",
				"objective": "Meet Deng An at the Unwritten Tribunal by the Needlegate School Hall.",
				"kind": "briefing",
				"scene": "c08_briefing"
			},
			{
				"id": "c08_q02",
				"title": "The Record Vault",
				"objective": "Meet Ruan Qinghe at the record vault and defeat the wardens before they purge the petitions.",
				"kind": "expedition",
				"scene": "c08_expedition"
			},
			{
				"id": "c08_q03",
				"title": "An Ordinary Letter",
				"objective": "Read the Public Technique Register and Personal Letter, then speak to Ji Mengyi.",
				"kind": "testimony",
				"scene": "c08_testimony"
			},
			{
				"id": "c08_q04",
				"title": "The Unwritten Judge",
				"objective": "Prepare for Ascension and defeat Gu Wuxiang at the judgment dais.",
				"kind": "tribulation",
				"scene": "c08_challenge"
			},
			{
				"id": "c08_q05",
				"title": "Permission to Refuse",
				"objective": "Return to Ruan at the Unwritten Tribunal to collect the witness wards.",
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
		"summary": "Eleven Pillars hold their anchors from home. The repaired twelfth ward and the tribunal record must reach the Throne Threshold.",
		"quests": [
			{
				"id": "c09_q01",
				"title": "Eleven Lights",
				"objective": "Meet Ruan Qinghe at the Outer Witness Line by the home Pillar Hall.",
				"kind": "briefing",
				"scene": "c09_briefing"
			},
			{
				"id": "c09_q02",
				"title": "The Last Approach",
				"objective": "Meet Deng An at the outer anchor and defeat the throne guard.",
				"kind": "expedition",
				"scene": "c09_expedition"
			},
			{
				"id": "c09_q03",
				"title": "Before the Threshold",
				"objective": "Read the Anchor Roster and Retreat Route, then speak to Ji Mengyi.",
				"kind": "testimony",
				"scene": "c09_testimony"
			},
			{
				"id": "c09_q04",
				"title": "The Ninth Oath",
				"objective": "Confirm all four Witness Wards, reach Ascension Late, and examine the Authenticated Record. Hear the witnesses and confront Ravak under your chosen oath.",
				"kind": "finale",
				"scene": "c09_revelation"
			},
			{
				"id": "c09_q05",
				"title": "The World After",
				"objective": "Go through the north passage beyond the Throne Threshold and interact with the ending marker.",
				"kind": "resolution",
				"scene": "c09_resolution"
			}
		]
	}
]

const ENDINGS: Dictionary = {
	"defy": {
		"title": "A Heaven Unowned",
		"text": "You defeat Ravak and become a Sovereign. The safe crossing opens again. The relief council still needs two signatures on every emergency order, even if you sign it.",
		"scene": "c09_ending_defy"
	},
	"bind": {
		"title": "The Last Watch",
		"text": "The repaired Twelvefold Seal traps Ravak. You remain at the Half Step and take your mentor's place at the twelfth post. A friend brings supper.",
		"scene": "c09_ending_bind"
	},
	"obey": {
		"title": "The Sovereign's Vessel",
		"text": "Your friends escape. You give up your protection, and Ravak takes back the Mortal Heart. He controls what you do from then on. By dawn, his orders reach every gate.",
		"scene": "c09_ending_obey"
	},
	"breach": {
		"title": "The Broken Sky",
		"text": "The Twelvefold Seal breaks, and beasts rush through the open gates. The shelter crews read names from the inn's guest list to find people they can still save.",
		"scene": "ending_breach"
	}
}

const SCENES: Dictionary = {
	"prologue": [
		{
			"speaker": "Narrator",
			"text": "It's your eighteenth birthday. At {sect}, the teacher who raised you sets two bowls on the table.",
			"portrait": ""
		},
		{
			"speaker": "{mentor}",
			"text": "I was going to let you cook by yourself today. Then I smelled the rice. Here, let me take the cracked bowl.",
			"portrait": "mentor"
		},
		{
			"speaker": "{player}",
			"text": "I put it at your place because I thought you'd finally throw it away.",
			"portrait": "player"
		},
		{
			"speaker": "{mentor}",
			"text": "On what you earn? Put your finger over the crack and pass me the rice.",
			"portrait": "mentor"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Set out a third bowl. Deng's been standing at the door waiting for someone to invite him.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "I'm watching the Rift Gate tonight. I only came to drop off the watch list.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{mentor}",
			"text": "You're on duty with a spoon in your sleeve, Deng. Sit.",
			"portrait": "mentor"
		},
		{
			"speaker": "{player}",
			"text": "There's a card under my bowl. Is this really my first cultivation card?",
			"portrait": "player"
		},
		{
			"speaker": "{mentor}",
			"text": "You've earned it. Tomorrow I'll show you how to use it.",
			"portrait": "mentor"
		},
		{
			"speaker": "{instructor}",
			"text": "Captain Duan changed the escape route in case the gate opens. He picked the east road, and no one else signed off on it.",
			"portrait": "instructor"
		},
		{
			"speaker": "{mentor}",
			"text": "Leave the list with me. I'll walk the new route after supper.",
			"portrait": "mentor"
		},
		{
			"speaker": "{player}",
			"text": "I was going to make you a proper supper. The rice was fine until I went looking for you.",
			"portrait": "player"
		},
		{
			"speaker": "{mentor}",
			"text": "I like the burnt part. Here, scrape it into mine.",
			"portrait": "mentor"
		},
		{
			"speaker": "Narrator",
			"text": "The Rift Gate connects your school to the Hollow Maw. Its alarm bell rings once, then cuts off. Everyone at the table stands up.",
			"portrait": ""
		}
	],
	"prologue_aftermath": [
		{
			"speaker": "Narrator",
			"text": "You run outside. The Rift Gate is open, and smoke from the Hollow Maw pours into the street. A cart tips over in the rush to escape.",
			"portrait": ""
		},
		{
			"speaker": "{mentor}",
			"text": "Someone cut the magic that keeps the gate shut. I'll hold it as long as I can. {instructor}, lead everyone to the mill!",
			"portrait": "mentor"
		},
		{
			"speaker": "{player}",
			"text": "I can see the mill from here. We can both make it. Come with me. Please.",
			"portrait": "player"
		},
		{
			"speaker": "{mentor}",
			"text": "If I let go, the gate opens wider. Take the rope, {player}. Tie it along the road so people can follow it through the smoke.",
			"portrait": "mentor"
		},
		{
			"speaker": "Deng An",
			"text": "There’s a child under the cart. I can hear her, but I can't see the wheel.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Ruan, take my end. Deng, call to her again.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I've got the rope. Go help Deng. I'll keep it tight so the others can find the road.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Narrator",
			"text": "You and Deng lift the cart off a girl named Xiaoman. Her mother, Xu Yunniang, picks her up and carries her toward the mill.",
			"portrait": ""
		},
		{
			"speaker": "Narrator",
			"text": "By dawn the gate shuts. When you go back, your mentor is still gripping the stone. Holding back the gate has cost them their life.",
			"portrait": ""
		},
		{
			"speaker": "Narrator",
			"text": "You try to lift them. Their hands are cold. You tuck one inside your coat before the instructor comes to help.",
			"portrait": ""
		},
		{
			"speaker": "{instructor}",
			"text": "Let me help. The eleven other Pillars sent word. This gate is shut for now, but the magic that keeps all our gates safe has cracked.",
			"portrait": "instructor"
		},
		{
			"speaker": "{player}",
			"text": "The Twelvefold Seal keeps Ravak and his army of beasts in the Hollow Maw. How long before it breaks?",
			"portrait": "player"
		},
		{
			"speaker": "{instructor}",
			"text": "Thirty years, if the other Pillars stay at their posts. When the seal breaks, every Rift Gate could open. We call that the Great Breach.",
			"portrait": "instructor"
		},
		{
			"speaker": "Narrator",
			"text": "Back in the kitchen the burnt rice is still in your mentor's bowl. When the instructor asks you to come to the Pillar Hall, you take the bowl.",
			"portrait": ""
		}
	],
	"c01_briefing": [
		{
			"speaker": "Narrator",
			"text": "At the Pillar Hall, {instructor} checks the list of people who fled the gate. Your mentor's handwriting stops halfway down the page.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "Did you find out who cut the ward?",
			"portrait": "player"
		},
		{
			"speaker": "{instructor}",
			"text": "I'm still looking. Right now we have three missing carts. The list says they reached the Relief Shelter, but nobody there saw them.",
			"portrait": "instructor"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I treat everyone who comes in. I can tell you who's in a bed. I can't tell you what happened to the people who never made it here.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Xu was on one of those carts with Xiaoman, the girl you pulled out. They were last seen near the mill.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "I marked the carts as safe. Duan said his patrol would bring them in. Everyone wanted news, and I wanted to tell somebody yes.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "I came past that tally on my way back. I saw your mark and kept walking, Deng.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "I know. You put your hand on my shoulder. I've been trying to tell you since.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{instructor}",
			"text": "I'll keep the hall open. Take the Relief Shelter's east exit. If the road's clear, there should be tracks all the way to the mill.",
			"portrait": "instructor"
		},
		{
			"speaker": "{player}",
			"text": "Bring the list so we know who to look for. We can talk about what happened after we find Xiaoman.",
			"portrait": "player"
		}
	],
	"c01_expedition": [
		{
			"speaker": "Deng An",
			"text": "That's Xu's cart behind the fence. I recognize the broken shaft. Duan's patrol is holding the missing families here.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Can they hear us?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "The guards won't let me close enough to call to them. They even wrote down the names of the last two people who came looking.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Who's standing at the bridge?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "My old watch partner. He let me use his coat for a pillow for two winters. Look at him trying not to see me.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "If you walk over there alone, they'll keep you too. I need the bridge clear so I can get the injured back to the shelter.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I'll get my cart up close. If anyone asks who sent it, you give them my name, Deng. You've signed enough today.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Narrator",
			"text": "Across the bridge, a guard turns his spear around and pushes a hand back through the fence.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "Stay where the drivers can see you, Deng. I'll get the patrol off the bridge.",
			"portrait": "player"
		}
	],
	"c01_testimony": [
		{
			"speaker": "Xu Yunniang",
			"text": "She fell asleep holding the rope. I couldn't get it out of her fist, so I cut her a piece.",
			"portrait": "farmer"
		},
		{
			"speaker": "Deng An",
			"text": "This order tells Duan's patrol to hold everyone who saw the gate break. That's why they fenced people in here.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "He signed it the next day. The families spent the whole night waiting for help. Then he sent guards to keep them from leaving.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "There's another sheet sewn to the order. It's a promise from Needlegate: cancel Duan's family debt in exchange for access to the east road.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "The date on that one is before the breach.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "Look at the date. The magistrate made that deal before the gate broke. Duan gave someone a way to reach the ward.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "They kept asking who cut the ward. I kept seeing your hands under that wheel. I'm sorry. I know you came for a different answer.",
			"portrait": "farmer"
		},
		{
			"speaker": "{player}",
			"text": "I'd come all this way just to hear she slept. Where did Duan go when the patrol left?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "At the damaged gate. He's still carrying the key we need to fix the ward.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Keep these papers here. If he asks to see them, he can come where everyone else had to come.",
			"portrait": "su_lanqing"
		}
	],
	"c01_challenge": [
		{
			"speaker": "Narrator",
			"text": "Duan waits beyond the mill bridge. The ward key is tied to his belt with the same knot he taught you.",
			"portrait": ""
		},
		{
			"speaker": "Duan Jinheng",
			"text": "I let someone through to the ward. I checked half the road the night before. They swore no one would be on it. I wanted that to be true.",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "{player}",
			"text": "If it had been me on watch you'd have dragged me out of bed to walk the other half.",
			"portrait": "player"
		},
		{
			"speaker": "Duan Jinheng",
			"text": "Yes. I would have.",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "{player}",
			"text": "After the gate broke, you could have sent help. Why did you order your patrol to lock the families up?",
			"portrait": "player"
		},
		{
			"speaker": "Duan Jinheng",
			"text": "Xie threatened to put the debt back if people talked. My brother would've had to work it off in the furnaces.",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "Deng An",
			"text": "Your brother's safe. Ruan brought him to the shelter. He fell asleep in his boots because you told him to be ready to run.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Duan Jinheng",
			"text": "He had the sense to go there? I thought he'd still be at the house waiting for me.",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "{player}",
			"text": "He did wait. Ruan went and got him. Come back with us. I want him to hear this from you while he's still got a brother to be angry with.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Duan closes his hand over the key. For a moment he looks down the road home. Then he levels his spear.",
			"portrait": ""
		}
	],
	"c01_resolution": [
		{
			"speaker": "Narrator",
			"text": "After the fight, Duan gives up the key. At the shelter, Deng opens a fresh page so Duan can tell everyone what he did.",
			"portrait": ""
		},
		{
			"speaker": "Duan Jinheng",
			"text": "Xie Canglan, the magistrate in Needlegate, canceled our debt. The original agreement is in his Refugee Registry.",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "Deng An",
			"text": "Start when you're ready. If you say something ugly I'll leave it in. You can watch me do it.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Duan Jinheng",
			"text": "My brother can stay here while you do this?",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "He's eaten. I'll find him somewhere to sleep without those boots.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "Xiaoman put out a bowl for you. She put one out for Deng, too. She'll wake up if you move them.",
			"portrait": "farmer"
		},
		{
			"speaker": "{player}",
			"text": "I can sit with Xiaoman. If he sits down beside me I'm going to have to get up.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Then sit by the stove. I'll be between you. Here, hold this so I can move my chair.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{instructor}",
			"text": "I'll have the watch take care of the repaired gate. When you're ready, take Duan's statement to the Refugee Registry in Needlegate.",
			"portrait": "instructor"
		},
		{
			"speaker": "Narrator",
			"text": "You leave Duan's statement drying by the stove. In the margin, Deng has written the address of the Needlegate registry.",
			"portrait": ""
		}
	],
	"c02_briefing": [
		{
			"speaker": "Narrator",
			"text": "At Needlegate's Refugee Registry, a clerk sends a woman to the back of the line. Without her name on the list, she can't collect food.",
			"portrait": ""
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "She was at my inn the night of the breach. You can put down my name if you need someone to vouch.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Xie Canglan",
			"text": "She needs to pay the fee before I put her name back. Those are the rules.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "{player}",
			"text": "This report says my mentor cut the ward. I know that little hook on the last stroke. Where did you get their signature?",
			"portrait": "player"
		},
		{
			"speaker": "Xie Canglan",
			"text": "The report was damaged. If you think my copy is wrong, bring me the original. Then I'll hear you.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "You seized the original yourself.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Xie Canglan",
			"text": "The transfer is entered in the public book. You're welcome to make a request in the usual way.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "Deng An",
			"text": "That man in the mask keeps asking people in the food line to put their wrists on a metal plate.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "He's measuring how magic moves through their bodies. My patients think he needs that to give them food.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Deng, find out where Xie sent the original report. Ruan, see if that woman has eaten.",
			"portrait": "player"
		}
	],
	"c02_expedition": [
		{
			"speaker": "Deng An",
			"text": "The first wagon has the chest with the original report. The rest are taking people to work at the furnaces.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "That woman paid me with a hairpin. I slipped it back in her bag. Now someone's written my room charge into her debt.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Two in the rear wagon can't sit upright.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "What if we let the wagons go and ask for the report when they get there?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "Then Xie can tell the hearing the original belongs to another office. He's done it before.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I'll open the rear wagon when the escort moves. Keep their spears away from it.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Narrator",
			"text": "The clerk lifts the chest by its chain. A woman in the wagon reaches for the step and the driver kicks her hand away.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "Deng, get the chest before they take it away. Keep the wax seal whole so Xie can't say we changed anything inside.",
			"portrait": "player"
		}
	],
	"c02_testimony": [
		{
			"speaker": "Xu Yunniang",
			"text": "Once more, please. Xiaoman used to ask where her father was and after a while she stopped. I thought that meant she understood.",
			"portrait": "farmer"
		},
		{
			"speaker": "Deng An",
			"text": "One list says your husband is dead. The other says he was sent to the furnaces. Same name, same village, same age.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The wagon left after they put him on the list of the dead. He could still be alive in Cinderhold.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "What did they change in the inspection?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "Your mentor signed to say the ward was safe at noon. Someone copied that signature onto a false report after the funeral.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The false report has Xie's seal. His office used the same stamp on the deal with Duan.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "I want to take it home. I know we need it here. Who'll make sure we get a copy this time?",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I know three innkeepers who'll carry them. They'll ask whether to hide them.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "Put my copy up where everyone can see it. The next person who comes looking for family should know to check both lists.",
			"portrait": "farmer"
		},
		{
			"speaker": "Narrator",
			"text": "The masked witness turns his plate over. Its rim bears a serial number, the kind stamped on entrance examinations.",
			"portrait": ""
		}
	],
	"c02_challenge": [
		{
			"speaker": "Xie Canglan",
			"text": "I kept extra grain so the city could eat this winter. Run an inn for a few years and you start thinking you know how to feed a city.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "You counted some families twice and took a sack of grain from them for each entry. Where are the extra sacks?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Xie Canglan",
			"text": "My officers will bring the accounts when the city is secure.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "Deng An",
			"text": "Two of your officers have already signed the copies. They'd like to be paid before winter too.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Read the date aloud. My mentor was already buried when your clerk added that line. I carried the coffin myself.",
			"portrait": "player"
		},
		{
			"speaker": "Xie Canglan",
			"text": "If I admit the report is false, everyone I've turned away since the gate broke will ask me to open their case again.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "They're already through the door. Look up.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Narrator",
			"text": "Xie raises a wall of glass between the witnesses and the bench. One reflection still shows the old inspection.",
			"portrait": ""
		},
		{
			"speaker": "Xie Canglan",
			"text": "This hearing is adjourned.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "{player}",
			"text": "The clerk's still here. So am I.",
			"portrait": "player"
		}
	],
	"c02_resolution": [
		{
			"speaker": "Narrator",
			"text": "With Xie defeated, the registry opens its doors again. A woman brings a stool for the next person in line.",
			"portrait": ""
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Put up a sign. From now on, people can get their names back on the list without paying.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "The clerk is putting the real report back in the book. Now everyone can see your mentor didn't cut the ward. Do you want to watch him stamp it?",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Would you? All morning I've wanted to hear him admit it. Now everybody's looking at me and I just want to go outside.",
			"portrait": "player"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "Walk with me, then. At Cinderhold, if they say my husband's dead, will you stay till I can ask to see him? Last time I just went home.",
			"portrait": "farmer"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I'll come. My clinic has been getting shipments from those furnaces.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Give me the wagon list. I'll send word ahead so there's a bed if we find him.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "I'll read the rest of the names to the people outside. Give me a hand if I get one wrong.",
			"portrait": "city_guard"
		}
	],
	"c03_briefing": [
		{
			"speaker": "Narrator",
			"text": "Outside the clinic in Cinderhold, a wagon rattles past. It came from Needlegate with another group sent to work at the furnaces.",
			"portrait": ""
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The wagon has the same stamp as the medicine in my cupboard. I signed for every delivery.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Who sent the invoices?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Pei. I'd hear that wagon and tell the mothers in the waiting room they could stop worrying. Sometimes they'd kiss my hands.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "Doctor, which door do I knock on? I've spent so long asking where he is. Now I'm scared of what they'll tell me if they open it.",
			"portrait": "farmer"
		},
		{
			"speaker": "Pei Shouyuan",
			"text": "The people on those wagons are here to work off their debts. My workers won't open their door to you.",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "{player}",
			"text": "Show her where he signed.",
			"portrait": "player"
		},
		{
			"speaker": "Pei Shouyuan",
			"text": "The registry sent me those workers. As far as I'm concerned, they agreed to the work.",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "Deng An",
			"text": "We did. They had him down as dead.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Ruan, the next wagon may already be loaded. Find out which way it leaves.",
			"portrait": "clinic_healer"
		}
	],
	"c03_expedition": [
		{
			"speaker": "Ruan Qinghe",
			"text": "The last wagon's still being loaded. I brought two empty carts and all the blankets the clinic could spare.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "How many people were on your sheet?",
			"portrait": "farmer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Forty. I nearly brought a third cart and then I thought how foolish I'd look coming back with three empty ones. I wish I'd brought it.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Those cuffs burn if anyone pulls against them. Tell the prisoners to sit still. I'll unlock them when we get the keys.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "The overseer has the keys at his hip. He's signaling the driver.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Can you hold the first cart here?",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I'll stand in the ruts. The drivers will know who I am.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Narrator",
			"text": "The overseer waves the wagon on. When it stops, he comes to see who is in the road.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "Ji, get to the back of the wagon. I'll keep him looking this way.",
			"portrait": "player"
		}
	],
	"c03_testimony": [
		{
			"speaker": "Narrator",
			"text": "You bring the freed workers to the clinic. Xu finds her husband among them. He tires before she can finish telling him about home.",
			"portrait": ""
		},
		{
			"speaker": "Xu Yunniang",
			"text": "He asked how tall Xiaoman was. I held my hand up here. When he asked again I said, “I just told you.” He apologized to me.",
			"portrait": "farmer"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Here. Put your chair where he can see you when he wakes up. How tall is she now?",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "To my shoulder. He was still carrying her on his hip when they took him.",
			"portrait": "farmer"
		},
		{
			"speaker": "{player}",
			"text": "How much can he get back?",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Some strength, if we can get him eating. The furnace took years from his life. I can't give those back.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "The ledger shows how Pei made his medicine. That column is the years he took from each worker. This is how many doses he got.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Pei signed the first page. The inspectors signed all the way down. They saw what he was doing.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "There's my signature. I recognize that blot. I had a little boy on my knee while I signed. He went home well.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Yes. A girl at the clinic needs one of those pills tonight. Her father will thank me again. This time I have to tell him how it was made.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Yes. There's a girl at the clinic who's due her next dose tonight. Her father will thank me again. This time I have to tell him where it came from.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "Tell him after she's had it. If you'd put that choice in front of me with my girl sick in bed, I'd have hated you for asking.",
			"portrait": "farmer"
		}
	],
	"c03_challenge": [
		{
			"speaker": "Pei Shouyuan",
			"text": "How many of my pills do you have left, Doctor?",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Enough for the sickest patients to last the week.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Pei Shouyuan",
			"text": "And when you run out? The soldiers on the wall will be the first to die if there are no more pills.",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "You can make the pills without the furnace. Give me the old recipe. I'll tell the families how long a batch will take.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Pei Shouyuan",
			"text": "I tried the slow formula before you opened your clinic. The orders doubled and the alchemists stayed the same.",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "{player}",
			"text": "Did the first man you put in the furnace know how many years it would take from him?",
			"portrait": "player"
		},
		{
			"speaker": "Pei Shouyuan",
			"text": "He wanted to know if his son would still owe us. I said no. I remember because I had to send for somebody who could strike the debt.",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "Narrator",
			"text": "Ji lays her receipts beside the ledger. Pei reaches for the furnace control and the vents open.",
			"portrait": ""
		},
		{
			"speaker": "Ji Mengyi",
			"text": "He's opening the furnace to start it again. Get him away from the controls and I'll shut it down.",
			"portrait": "clinic_healer"
		}
	],
	"c03_resolution": [
		{
			"speaker": "Narrator",
			"text": "The furnace goes quiet. Behind the clinic doors, Ji counts doses with a freed worker watching every mark she makes.",
			"portrait": ""
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The other inns can take anyone who doesn't need a clinic bed. I'll send for more blankets.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Xu Yunniang",
			"text": "He asked what a bed here costs. When I said nothing he started looking for a cart to mend. At home I'd have put a tool in his hand.",
			"portrait": "farmer"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Then bring him one to hold if he wants it. I'll tell him myself he's got the bed for as long as he needs it.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "Here's where Pei got his cooling water. Wen ordered Springmere to shut the gates that drain the lower streets and send the water here.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "To keep this furnace running?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "Yes. There's a second order with the same stamp. It sends Springmere's grain away too.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I know the woman who runs the Springmere boats. If the sluices are closing, I'll send her a message now.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Ask her how high the water is. If shutting those gates flooded the streets, we'll need boats.",
			"portrait": "player"
		}
	],
	"c04_briefing": [
		{
			"speaker": "Narrator",
			"text": "At the Lakeside Relief Post, wet shoes line the wall. Someone has stuffed the smallest pairs with dry grass.",
			"portrait": ""
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The boat crews want you to lead the rescue. The soldiers keep turning them away from the flooded streets.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "I'll lead the crews. Who can give orders to the soldiers?",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "They've been rowing since last night. One of them came to me shaking so hard I had to tie her coat. She wants to know who can call the soldiers off.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{instructor}",
			"text": "I can speak to the elders. They command the soldiers. What do you need them to know?",
			"portrait": "instructor"
		},
		{
			"speaker": "Deng An",
			"text": "Wen shut the gates that drain the low streets. Now the road to his fortress is dry and families below it are ringing bells for help.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Wen Qingshu",
			"text": "If that fortress floods, the next wave could drown the whole shore. Look at the water levels on my map.",
			"portrait": "echo_drowned_sage"
		},
		{
			"speaker": "{player}",
			"text": "Show me the lower roads on your map.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Wen spreads the map. Its bottom edge stops at the fortress wall.",
			"portrait": ""
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Deng, go to the spillway gatehouse. Find out how many people are still waiting for boats.",
			"portrait": "su_lanqing"
		}
	],
	"c04_expedition": [
		{
			"speaker": "Deng An",
			"text": "The boat crews can get to the lower streets if we open this landing. The warden has locked it from the dry side.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I can set up at the top of the steps. Anyone who falls in comes to me before they get back in a boat.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Can the crews hear me from the gatehouse?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "The captain says they'll be charged with sabotaging the fortress if they land.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I hired the crews. If the captain wants someone to blame for opening the landing, give him my name.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Get everyone off the steps first. They'll be looking our way when the gate opens.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "The oars go quiet one boat at a time. Above the landing, the warden draws the gate chain up behind him.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "He's pulled up the chain. We have to get past him to open the landing. There won't be another dry way in.",
			"portrait": "city_guard"
		}
	],
	"c04_testimony": [
		{
			"speaker": "Deng An",
			"text": "The first boats are back. One crew went up to a second floor and came down with five people.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Some are asking if they can go home. Can we use the old channel to drain the streets?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Let me see your wrist. The mark lit up when the magic holding the floodgate failed.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "It felt like I'd touched the gate again. For a second I thought if I turned my head they'd still be standing beside me.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Your skin feels cool. The Rift might have left that mark, or some old protection did. Tell me if it happens away from a gate.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "The old map shows a channel that drains the streets. It empties into the basin where the regent built his grain stores.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "So if we open that channel, we save the streets without flooding the fortress?",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "If the soldiers shore up the banks, yes. The water would soak the grain. There's no time to move it.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I'll get someone from the lower streets and someone from the garrison. Wen can tell both of them where he wants the water to go.",
			"portrait": "su_lanqing"
		}
	],
	"c04_challenge": [
		{
			"speaker": "Wen Qingshu",
			"text": "I know where the old channel leads. I signed the order to put the regent's grain there.",
			"portrait": "echo_drowned_sage"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Did the people who built those stores know what was under them?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Wen Qingshu",
			"text": "They knew the grain had to stay near the garrison. Do you know how much is down there?",
			"portrait": "echo_drowned_sage"
		},
		{
			"speaker": "Deng An",
			"text": "The soldiers agreed to shore up the banks. The crews will count every sack we lose so we know how much flour we need.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "There's still water rising at people's doors. We've brought some out. We haven't been able to reach them all.",
			"portrait": "player"
		},
		{
			"speaker": "Wen Qingshu",
			"text": "My first winter here a woman asked me how much husk she could grind into flour before it hurt her children. What shall I tell her this winter?",
			"portrait": "echo_drowned_sage"
		},
		{
			"speaker": "{player}",
			"text": "I don't know. We can look for flour together, Wen. Right now those people need the water to go down. Please open the old channel.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Wen grips the staff instead. Lake water climbs the platform steps one tread at a time.",
			"portrait": ""
		},
		{
			"speaker": "Wen Qingshu",
			"text": "My sister lives on the lower terrace. You think I haven't heard that bell? I hear it every time you stop talking.",
			"portrait": "echo_drowned_sage"
		}
	],
	"c04_resolution": [
		{
			"speaker": "Narrator",
			"text": "After the fight, the crews open the old channel. Water drains out of the streets. Split sacks of grain wash up along the banks.",
			"portrait": ""
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Everyone on the boat lists has a bed. I need a second page for the people who came out on their own.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Wen asked which boat brought his sister in. I couldn't tell him. He's back under guard helping the engineers hold the other gate.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "I found two reports on the beast tides in Wen's office. The newer one lists attacks the older one never mentions. It came from Fangspine.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Who signed for those figures?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "Lu Hongzhao. Your mentor wrote to him when the first pass was taken.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Lu also signed for grain that never reached us. After the flood we need to know where all those sacks went.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Give me the wagon numbers. I'll follow them to Lu's office in Titangate.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "You leave the gate keys with the boat crews. Tomorrow they'll use the landing to bring in whatever flour they can find.",
			"portrait": ""
		}
	],
	"c05_briefing": [
		{
			"speaker": "Lu Hongzhao",
			"text": "Your mentor used to take the first watch with me. Never could sleep while somebody else was standing it.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "{player}",
			"text": "Did they talk much on watch? Sorry. That's got nothing to do with why I'm here. Springmere's missing grain and your office signed for it.",
			"portrait": "player"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "I sent that grain to feed my soldiers. They're the reason the beasts haven't reached Springmere.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "Deng An",
			"text": "Your report says you burned the camps to stop an attack. The dates show your soldiers went in first. Some camps had white flags up.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "A white flag means they'll come in peace. I believed that once, when I let a group into my own camp. We can talk about the grain.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "We will. And Ji has a message from people at the white stones.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Their leader, Nhalira, sent witnesses and grain. Her messengers want to meet us at the white stones under a flag of truce.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "My patrols have standing orders. They see a track cross the ridge, they follow it.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "{player}",
			"text": "Then we'd better get to the white stones before they do.",
			"portrait": "player"
		}
	],
	"c05_expedition": [
		{
			"speaker": "Ji Mengyi",
			"text": "Two messengers at the white stones. The one kneeling has an arrow through his sleeve. I can't see his arm.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "Lu's soldiers took their list of supplies. They said the names on it were some kind of secret signal.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Is the grain still there?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "One sack. They cut it open to check for weapons.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Will the messengers move if we open the crossing?",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Let me go first. He keeps trying to show us his hands. I want him to see mine empty when I come up to him.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Narrator",
			"text": "An arrow takes the bottom corner off the white cloth. The kneeling messenger folds his free hand over the stone to get up.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "I'll draw off Lu's soldiers. Ji, go to the messengers as soon as their side of the road is clear.",
			"portrait": "player"
		}
	],
	"c05_testimony": [
		{
			"speaker": "Nhalira",
			"text": "Those hoofprints leave my burned camp. The drag marks are where we carried the ones who couldn't keep up.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Deng An",
			"text": "Lu's report says the herds were coming from here to attack us. Look at the tracks. They ran toward the human gates after his soldiers set the fires.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Nhalira",
			"text": "Ravak took fighters from us. After that we slept where we could keep our children out of reach of both armies.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "{player}",
			"text": "You have good reason to be angry with us. Why send grain to Springmere?",
			"portrait": "player"
		},
		{
			"speaker": "Nhalira",
			"text": "We have spare barley. Springmere has fever medicine. My youngest needs some, and so does the boy who stole a sack from me last winter.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Two wagons of supplies each way. People from both sides check the loads so nobody can claim they're full of weapons.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Some of my patients will ask who attacked their village.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Nhalira",
			"text": "Ask them which village. If I know who did it I'll tell them. Some are men whose mothers will come to my door about it afterwards.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "{player}",
			"text": "Will you say all of this in front of Lu?",
			"portrait": "player"
		},
		{
			"speaker": "Nhalira",
			"text": "Yes. First I'm going to see if my messenger can move his fingers.",
			"portrait": "queen_vell"
		}
	],
	"c05_challenge": [
		{
			"speaker": "Lu Hongzhao",
			"text": "My daughter took broth to men who came under a white flag. She came back for another spoon. I was washing it when they killed her.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "{player}",
			"text": "Were either of those messengers there?",
			"portrait": "player"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "I don't know. I was so sure I'd know their faces if I saw them again. I couldn't pick one out now.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "Deng An",
			"text": "You could see which way the herds ran. You drew the arrows the other way to make it look like the camps started the attack.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "The council sent troops when I told them an attack was coming. I needed those troops to stay on the ridge.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The next report will say who fired first at the crossing. I pulled the arrow out myself.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "Your mentor would've known what I meant to prevent.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "{player}",
			"text": "I wish I could ask them. You got to know them before I was born. Please don't spend the last thing you know about them on winning this argument.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Lu slides the bar across the refuge entrance. His hand stays on the wood until the blade in his other hand stops shaking.",
			"portrait": ""
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "If you want that crossing, you'll have to open it yourself.",
			"portrait": "echo_beast_slayer"
		}
	],
	"c05_resolution": [
		{
			"speaker": "Narrator",
			"text": "After Lu falls, the two sides agree to stop fighting on the road. At the white stones, their clerks argue over the weight of a sack.",
			"portrait": ""
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Let them weigh it again. When both have signed, the grain can head for Springmere.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Nhalira",
			"text": "The boy at the crossing asks if Ji can come tomorrow. He wants his mother to see him move his hand.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I'll go when the carts go. I used most of my clean bandages in his camp.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "Lu wanted these letters back. Your mentor's hand is on every one.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Let him have the letters. I want to read every one. That's exactly why I shouldn't open them. Keep the reports for the inquiry.",
			"portrait": "player"
		},
		{
			"speaker": "Nhalira",
			"text": "The Whisper Archive keeps lists of people who died. We sent them our list. Look what came back. Every name was rubbed out.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "They did the same to the list of our dead. Take both originals and ask the keeper who erased them.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Tell the keeper we're coming with both. I want to see where he files them.",
			"portrait": "player"
		}
	],
	"c06_briefing": [
		{
			"speaker": "Narrator",
			"text": "The Whisper Archive keeps the official records. In one line, people look up names. In the other, they ask for help forgetting painful things.",
			"portrait": ""
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "I can find the lists of the dead from Fangspine. Your courier asked about our other service.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "Deng An",
			"text": "I asked about a chair. I never said I wanted treatment. Do you tell everybody who comes in what the last person asked you?",
			"portrait": "city_guard"
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "You both hear the gate bell in your sleep. I can take away part of the memory so it stops waking you.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "{player}",
			"text": "Would I still remember the person who was there with me? My mentor?",
			"portrait": "player"
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "It can soften the good parts too. A man came back because he'd forgotten what his wife sounded like when she was cross. He missed that.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Can someone ask you to stop halfway through?",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Narrator",
			"text": "Zhao puts a form on the counter asking permission to change your memory. The space for a witness is already signed.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "Show me the forms from Fangspine. Did the people who brought you those names agree to have them erased?",
			"portrait": "player"
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "The restricted stacks are through the inner door. People seldom ask for their papers back.",
			"portrait": "echo_silent_scribe"
		}
	],
	"c06_expedition": [
		{
			"speaker": "Ruan Qinghe",
			"text": "They're taking the box with the Fangspine records into the room where they erase them. We have to get there first.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "I copied the shelf marks. If the lamps go out, the chalk'll still be here.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The guards can erase writing with those strips on their wrists. Stay back if one of them takes hold of your sleeve.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Will the pages survive if we get it out of the room?",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I'll take it as soon as you clear the door. Let me be the one to open it.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Deng, come back a step. You were staring at the case.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "I wrote it myself. Look, there's chalk on my thumb. Could you tell me what I was supposed to do next without making me guess?",
			"portrait": "city_guard"
		},
		{
			"speaker": "Narrator",
			"text": "A guard lifts his wrist. As the letters on the nearest shelf fade, Deng struggles to remember why he came.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "Ruan, stay with Deng. I'll stop the guards so Ji can get the box out.",
			"portrait": "player"
		}
	],
	"c06_testimony": [
		{
			"speaker": "Deng An",
			"text": "This copy says a woman dropped her complaint. On the original she put her thumbprint by the words “I do not agree.”",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Someone turned her refusal into permission. They did the same to the forms that came with the Fangspine lists.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Here's my furnace receipt. Put it with the complaints. The patients who got those doses should be able to find it, too.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "All right. I'll help make the copies.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "What did I say the cart sounded like when it went over? I can see it, but there's no sound.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "A pot going downstairs. You said you were hungry for half a second when you heard it. You made me promise never to tell.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "That's something I'd say. I know that's something I'd say. Why does it sound like a story you told me about somebody else?",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Deng, you can put it down. If you want to keep reading I'll sit here. Either way, give me half that bench.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Narrator",
			"text": "Deng reads until a person across the table answers. Ruan turns the page for him.",
			"portrait": ""
		}
	],
	"c06_challenge": [
		{
			"speaker": "Zhao Mingxu",
			"text": "The woman at the counter came to me because she couldn't sleep. Did you ask if she wanted everyone reading her complaint?",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I did. She wants sleep. She wants the clerk to stop telling her she withdrew her son's complaint.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "I can give her one of those things today.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "{player}",
			"text": "Give her the choice yourself, Zhao. And let her keep her own papers so she can decide what happens to them.",
			"portrait": "player"
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "You're close to reaching Spirit Severing. I can hurry it along. Give me your hand and I'll take away the memory that frightens you most.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "Narrator",
			"text": "Zhao draws a scroll across the doorway. You stop hearing the rain. For a moment you can't remember why the gate bell scares you.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "My jaw's stopped hurting. I didn't know I was holding it so tight. Deng, can you still hear me?",
			"portrait": "player"
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "It can last, if you'll let it.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "Narrator",
			"text": "You almost give him your hand. From the other side of the scroll, Deng taps twice on the table.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "Take it down, please. I miss my mentor. I want to be able to remember why.",
			"portrait": "player"
		}
	],
	"c06_resolution": [
		{
			"speaker": "Narrator",
			"text": "When Zhao falls, his scroll tears. The witnesses can read their original complaints and take copies home.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "Yan Shouque's office sent every refusal back to Zhao to be changed. The same office sent the orders that flooded Springmere.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Yan's name keeps coming up. We have his orders for the medicine, the grain, and the raids. Let's lay them out by date for the council.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Leave the receipts where we agreed. We may need witnesses of our own when this reaches the council.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "I'll take my copy with yours.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "I nearly gave Zhao the page with my mark by Xu's cart. For a minute I thought it would be enough if you remembered what I'd done.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Bring it, then. And sit down a minute. There's rice left.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "I was angry enough to want you to carry it forever. I didn't know what that meant till I saw you trying to remember.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Outside, a courier waits to take the papers to the Relief Council at your home hall. Deng adds the page with his own name on it.",
			"portrait": ""
		}
	],
	"c07_briefing": [
		{
			"speaker": "Narrator",
			"text": "The Relief Council hears your case against Regent Yan Shouque. The Pillars put Yan in charge of emergency supplies when they took up the watch.",
			"portrait": ""
		},
		{
			"speaker": "Yan Shouque",
			"text": "When the Pillars went to their anchors, I had six towns asking for the same wagon. Which one of you would like to tell me where it should have gone?",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I borrowed my sister's wedding money to pay those drivers. You charged me for six wagons. Only three came through my yard.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Yan Shouque",
			"text": "You have carts today because I put down money when nobody would lend it.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "{player}",
			"text": "We brought receipts from the towns you charged. They paid for food and medicine they never got.",
			"portrait": "player"
		},
		{
			"speaker": "Yan Shouque",
			"text": "You've lost a furnace, damaged a grain reserve and given supplies to people across the Maw. I still have a front to feed.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "So do I. The wall clinic has half a cupboard, and apparently you've already sent them enough to fill it twice.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{instructor}",
			"text": "The Pillars asked you to keep the roads open. They can still read what you signed.",
			"portrait": "instructor"
		},
		{
			"speaker": "Yan Shouque",
			"text": "Then bring the original accounts. I want to see the storehouse book that says where all those wagons went.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Deng An",
			"text": "Ruan, the clerk just left by the supply road. He was holding the ledger we came for.",
			"portrait": "city_guard"
		}
	],
	"c07_expedition": [
		{
			"speaker": "Deng An",
			"text": "The clerk took the storehouse book through that door. Now there's smoke under it. We need to get him out before it spreads.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Those sacks have Springmere marks. Yan told us this morning there wasn't a sack left to send.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "There are medicine crates beside the oil. Get the door clear and I'll move them inside the courtyard.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Who can count the sacks without getting blamed for taking them?",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Two workers who loaded this store are outside. They can count the supplies and sign the list together.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "The council gave us an order to search the store, but the guard captain won't let us past the door.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "My eyes are starting to sting out here. How long's that clerk been breathing it in there? Get everyone clear of the door.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "The guard captain shoulders the door shut. The smoke changes color.",
			"portrait": ""
		}
	],
	"c07_testimony": [
		{
			"speaker": "Ruan Qinghe",
			"text": "We saved the book. Here are the wagons Yan says reached my inn. The numbers match the wagons that unloaded at his private store.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Yan Shouque",
			"text": "How many wagons could you send out this week if I stopped paying to keep those roads open?",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Two. Maybe three if my sister lends to me again. I haven't told the drivers yet. Yes, put that in the hearing too.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "Your office paid Duan's debt, ordered Pei to make more pills, and paid for the false reports Lu used to get more troops.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Yan Shouque",
			"text": "I paid for an open road, an armed garrison and medicine at the front.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Someone warned you Pei was taking years from prisoners' lives. Here's the note you sent back. You told Pei to keep making pills.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Narrator",
			"text": "Yan reaches for one of the orders. The clerk turns it around so he can read it without taking it.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "Ruan put her own accounts on the table so everyone could check them. Will you let the council check the rest of yours?",
			"portrait": "player"
		},
		{
			"speaker": "Yan Shouque",
			"text": "Bring the order to the council pavilion. I'll give them my answer there.",
			"portrait": "echo_empty_sovereign"
		}
	],
	"c07_challenge": [
		{
			"speaker": "Yan Shouque",
			"text": "Do you remember where you were the first night the gates failed?",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "{player}",
			"text": "At the mill.",
			"portrait": "player"
		},
		{
			"speaker": "Yan Shouque",
			"text": "I was at a desk with a pen that didn't write. I sent the last grain wagon out with my blood on the order.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Give up the storehouse keys, Yan. The council can take charge of the food. You can stay and tell us where the next wagon needs to go.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Yan Shouque",
			"text": "You'd let me stay? Ruan, I used to come to your kitchen because it was the only place nobody asked me to sign anything.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "You can eat there tomorrow. You can even have your old seat. Hand over the keys while I still mean it.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Yan, if you give her the keys now, everyone here will see you do it. No one's going to say we took them off you.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "I had six people outside my door before breakfast every day. When that chair's empty, see who gets up early enough to hear the first one.",
			"portrait": ""
		},
		{
			"speaker": "Yan Shouque",
			"text": "I used to have six people outside my door before breakfast. When that chair's empty, see who gets up early enough to take the first complaint.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "{player}",
			"text": "I'll come early. If they're asking where their flour went, I'd like you there with me. They're owed an answer from both of us.",
			"portrait": "player"
		}
	],
	"c07_resolution": [
		{
			"speaker": "Narrator",
			"text": "The chair is still empty when the stores open. A porter uses the regent's footstool to reach the first shelf.",
			"portrait": ""
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Every town gets a copy of the supply count. From now on, two people must sign an emergency order. Anyone can ask them why they signed.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "I wanted Yan out of that chair. I don't want to be the only one with the keys either. Give them to the new council.",
			"portrait": "player"
		},
		{
			"speaker": "{instructor}",
			"text": "The elders need someone to tell them where the troops are needed. The shopkeepers can ask us in the open from now on.",
			"portrait": "instructor"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Tell the wall clinic the real count. They'll have patients waiting for the delivery you announced yesterday.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "The masked man from Needlegate left a summons. His court wants to test who can be trusted to go through the Seal and face Ravak.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "What does his court know about how we fight?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "His list includes every public trial and fight it has recorded. Look, the number from my test is here too.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Then let's ask why he took those readings in a food line. We should see what he wrote down before he judges anybody.",
			"portrait": "su_lanqing"
		}
	],
	"c08_briefing": [
		{
			"speaker": "Gu Wuxiang",
			"text": "I am Gu Wuxiang, judge of the Unwritten Tribunal. At the Needlegate hearing, you kept your left hand closed. Why is it open now?",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{player}",
			"text": "I remember you. What happened to the people whose wrists you put on that plate?",
			"portrait": "player"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "Their complaints went into the vault. The readings I took of their magic went into the public record.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Deng An",
			"text": "They thought they were waiting for rations.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "The court built me to learn from those readings and from recorded fights. I can copy any move I can find in the record, including yours.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Can the register tell you why the woman ahead of us was sent to the back of the queue?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "No. I counted her twice. She stood in the queue, lifted a child onto her hip and went to the back. I thought it was a second claim.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{player}",
			"text": "Show me the complaints that went with the readings.",
			"portrait": "player"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "They are in the vault with the plates and the belongings of your dead mentor. The clerk has not approved a request to take them out.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Deng An",
			"text": "Since when? Bring me the book you use to count the wait.",
			"portrait": "city_guard"
		}
	],
	"c08_expedition": [
		{
			"speaker": "Ruan Qinghe",
			"text": "The complaints and plates are behind that door. The guards are lighting lamps to burn the records before we can read them.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "Your mentor's belongings are on the list. They're in a container here called a Void Relic.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "We sent for that after the funeral.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "Yan ordered the clerk to keep it here. I carried your request back twice. Both times they told me to wait outside.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The metal plates can stand the heat. Get the paper complaints out first or we'll lose them.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Take the bags with names first. If I go looking for mine I'm going to spend the whole time on my knees in there.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I know the knot on that bag. Leave it to me. When we get outside you can be the one to open it.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Narrator",
			"text": "A lamp catches. The nearest warden draws a blade and its twin moves a heartbeat later.",
			"portrait": ""
		}
	],
	"c08_testimony": [
		{
			"speaker": "Narrator",
			"text": "You find the same exam numbers on the metal plates as on Gu's list of moves. Inside your mentor's bag, you find a letter in their handwriting.",
			"portrait": ""
		},
		{
			"speaker": "Narrator",
			"text": "There's a tea leaf caught in the fold. You take it out and begin to read your mentor's words.",
			"portrait": ""
		},
		{
			"speaker": "{mentor}",
			"text": "{player}, if a tile comes loose there's roof money in the bad tea. Don't use your own. I've seen what you call a repair.",
			"portrait": "mentor"
		},
		{
			"speaker": "{mentor}",
			"text": "I heard you telling Ruan you'd eat in town if you lost the trial. I was just outside the door. I should have come in.",
			"portrait": "mentor"
		},
		{
			"speaker": "{mentor}",
			"text": "Come home for supper however it goes. I can see how you've got the idea you have to earn your place here. That one's on me.",
			"portrait": "mentor"
		},
		{
			"speaker": "Narrator",
			"text": "The rest of the page is blank. You turn it over and find a ring left by a cup.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "I did eat in town that night. I sat there for an hour hoping they'd come and get me. I'd have come back if I'd known they'd heard me.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "They kept lifting the lid off the rice. I was cross with them for letting the steam out. I could go back and kick myself.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Wait a minute before you take the plates. I want to read it again while I can still hear how they'd say it.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "Gu learned our moves from these plates. The people in the food line gave him readings the same way we did in the trial halls.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I need the plates for the hearing. You can keep the letter in your sleeve if you want.",
			"portrait": "clinic_healer"
		}
	],
	"c08_challenge": [
		{
			"speaker": "Gu Wuxiang",
			"text": "I can copy your moves. I cannot trust you to follow an order. If I let you through the Seal, will you do as the court asks?",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{player}",
			"text": "Give me one you think I ought to have followed.",
			"portrait": "player"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "Wen ordered you to keep the landing shut. Following that order would have protected the grain stores.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Can you find the people he left on the flooded steps in your record?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "It gives the number of households at risk.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "One mother handed me her son. He was so scared he called me Mum all the way across. I'll tell you their names if you'll write them down.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Narrator",
			"text": "Gu opens his hand in the stance you used at the landing. A mark under his thumb matches the number Deng read from the plate.",
			"portrait": ""
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "Before you can face Ravak, you must pass my test. Let me see what you do when I use your own moves against you.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{player}",
			"text": "All right. Put down that I asked you to read the names first.",
			"portrait": "player"
		}
	],
	"c08_resolution": [
		{
			"speaker": "Gu Wuxiang",
			"text": "I recorded that you broke Wen's order. I also recorded that opening the landing saved lives. I have no reason to hold that choice against you.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Deng An",
			"text": "Can the clerk let it stand that way?",
			"portrait": "city_guard"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "Yes. You passed the trial. The clerk will open the route and give you the witness wards to take to Ravak's throne.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "What do we do with the witness wards once we get there?",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "They'll open the original record of how the Seal was made. It takes all twelve Pillars' marks to prove you're seeing the real record.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{instructor}",
			"text": "Eleven Pillars have to stay at their posts to hold the Seal. Take the repaired twelfth ward to the Outer Witness Line near our Pillar Hall.",
			"portrait": "instructor"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I'll be at the sign. Leave the heavy crates for the carts.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "This one's light. Here, feel it. All that time we spent asking for it and you can hardly tell there's anything in the bag.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "You slide the letter into your sleeve. For the first time since the vault, nobody asks to see it.",
			"portrait": ""
		}
	],
	"c09_briefing": [
		{
			"speaker": "Narrator",
			"text": "At the Outer Witness Line, eleven lights shine back in answer to your repaired ward. Each light shows a Pillar still holding part of the Seal.",
			"portrait": ""
		},
		{
			"speaker": "{instructor}",
			"text": "The Pillars will hold the Seal while you cross into the Maw. Get to Ravak's throne before he can break it.",
			"portrait": "instructor"
		},
		{
			"speaker": "Deng An",
			"text": "Xu sent the ropes. Her husband mended this cart himself. He told me to listen for the left wheel.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Does it sound wrong?",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "He said if I can still hear it, the wheel's still on.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "They asked how many beds to save on the way back. I gave them the whole count. I couldn't bring myself to knock a single one off.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Nhalira",
			"text": "My clans will watch the covered road. Tell the bearers to leave their weapons sheathed when they come through.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "{player}",
			"text": "Once we get those wards into place, can everyone who carried them get out safely?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "Yes, if we clear the road first. Ravak's guard has been chasing off anyone who gets close to the place where the wards go.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Show me where they come down. Let's give the wagons a chance to get past.",
			"portrait": "player"
		}
	],
	"c09_expedition": [
		{
			"speaker": "Deng An",
			"text": "The guard is coming for the wagons again. The lead driver's stopped just short of the outer anchor.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Nhalira",
			"text": "They'll try to drive us off the path. Keep somebody where the driver can see them.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "That's me. Deng, can you and Ji move the wards one at a time?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Once the guard is looking elsewhere, we'll set the wards into their stone holders. They stay there when we leave.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "I'll keep Ravak's guard on this side of the wagon. Call to the driver when the road opens.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "The left wheel squeals once and stops. Beyond it something much heavier has come onto the road.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "At the mill I couldn't see past my own hand. I knew where to put my feet because you kept talking. Can you do that again?",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "I'll try. If I run out of things to say, tell me about the wheel.",
			"portrait": "player"
		}
	],
	"c09_testimony": [
		{
			"speaker": "Deng An",
			"text": "The wards are in place. Take the list and check all four witness towers. We need every tower ready before you cross.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The marks on this list match the ones Gu gave us. Check them at the towers and the wards can open the record at the Throne Threshold.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Nhalira",
			"text": "The covered road is clear for anyone coming back. If you lose sight of the next person, use the rope to find your way.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "You've been rubbing ink off your thumb for a while.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Did I thank them for that birthday card? I can remember the rice catching and Deng hiding his spoon. I can't remember saying thank you.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I don't remember either. I remember the look on your face when you turned it over. They leaned halfway across me to see it.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Ruan, if it goes wrong in there, get the people out. Leave the wards where they are.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "I've had to write your name on the return list twice now. The ink keeps smudging.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Leave my name there, Deng. It does me good to think somebody's expecting me back.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Check the four towers past the checkpoint. Once you've checked them all, the east passage takes you to the Throne Threshold.",
			"portrait": ""
		}
	],
	"c09_revelation": [
		{
			"speaker": "Narrator",
			"text": "At the Throne Threshold, all twelve marks match. The witness wards show you what happened at a Rift Gate eighteen years ago.",
			"portrait": ""
		},
		{
			"speaker": "Narrator",
			"text": "You see Ravak cut out his Mortal Heart and cast it through the gate. On the other side, it takes the shape of a baby.",
			"portrait": ""
		},
		{
			"speaker": "Ravak",
			"text": "I cut away the part of me that could feel fear or pity. That night I became a Sovereign, strong enough to command armies of beasts.",
			"portrait": "ravak"
		},
		{
			"speaker": "Narrator",
			"text": "The mark on your wrist shows you a second memory. You see that same gate from the baby's eyes. Your mentor reaches down to pick you up.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "I know that thumb. I bit it once, when they pulled a thorn out of my foot. They let me think the scar was mine for years.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Both memories show the same moment. The mark on your wrist matches the magic on the baby. That baby was you.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ravak",
			"text": "You grew up from the Mortal Heart I threw away. How long did it take that teacher of yours to give you a name?",
			"portrait": "ravak"
		},
		{
			"speaker": "{player}",
			"text": "All those times I asked where they found me. They must have gone over that answer alone before I was old enough to ask.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Your mentor put a ward on you as a baby. It hid your mark from Ravak and kept his will from taking over yours.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "So the Seal kept him on this side of the gate, and my mentor's ward kept him from finding me?",
			"portrait": "player"
		},
		{
			"speaker": "Ravak",
			"text": "Yes. And now you've walked right up to my throne. I can feel the heart even through that ward.",
			"portrait": "ravak"
		},
		{
			"speaker": "Deng An",
			"text": "The thirty years were about how long the cracked Seal could hold. We got the same warning from all eleven Pillars.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Narrator",
			"text": "Your wrist pulls toward the throne. Your mentor's ward still holds. You can pull back when Ravak reaches for you.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "They did give me a name. Everybody who came across that road knows it. If you want me to turn around when you call, ask one of them.",
			"portrait": "player"
		}
	],
	"c09_choice": [
		{
			"speaker": "Ravak",
			"text": "My power is fading. Give me the heart and I'll be strong enough to take control of every Rift Gate.",
			"portrait": "ravak"
		},
		{
			"speaker": "{player}",
			"text": "Including the people trying to get out behind me?",
			"portrait": "player"
		},
		{
			"speaker": "Ravak",
			"text": "Especially them. You know the sound of somebody calling from the far bank after you've put the boat away. I can spare you hearing it again.",
			"portrait": "ravak"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I want to tell you to come home with us. I know I'm asking you to risk everything either way. Tell us what you need.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "If you Defy him, you must win twice. He'll fight again after his throne breaks. Beat him both times and you'll become a Sovereign yourself.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "If you Bind him, you trap him behind the Seal. You stay at the Half Step and take your mentor's place at the twelfth post. I'll visit.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "And if I Obey? Ji, look at me when you say it. I need to hear it from someone who knows me.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "If you Obey, you give him the heart. He'll control what you do and say. I could call your name and you couldn't even turn around.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ravak",
			"text": "Your friends are still on the road behind you. Choose whatever you like. I'll attack the wards before they can get away.",
			"portrait": "ravak"
		},
		{
			"speaker": "Deng An",
			"text": "The wards are fixed in place. Two people are still on the road. Hold him here until I call back that they're safe.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Go. Whichever oath I choose, I'll fight him first to give you time to reach the other side.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "The chamber floor shifts toward the throne. For a moment, the sound is almost the gate bell.",
			"portrait": ""
		}
	],
	"c09_resolution": [
		{
			"speaker": "Narrator",
			"text": "The people who carried the wards reach the far side of the crossing. The lamps along the rope have nearly burned out.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "I can count the people from here. Can someone at the far end check my list?",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Count the ones we brought back through the clinic as well. They always get left off the list.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Nhalira",
			"text": "My people are waiting on that bank. I'll send their count over with yours.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The kitchen's open. Anybody who gets in from the road tonight can have whatever's left.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "Will you check my count? The second time I got one more. I think I keep counting the person I want to see.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Give it here. You take the lamp and go down to the bank with Nhalira. I can check a sheet all by myself.",
			"portrait": "su_lanqing"
		}
	],
	"c09_ending_defy": [
		{
			"speaker": "Narrator",
			"text": "The throne breaks. Ravak gets back up and attacks again. This time, when he falls, his hand goes still.",
			"portrait": ""
		},
		{
			"speaker": "Ravak",
			"text": "I remember what it felt like to be afraid. It's been so long.",
			"portrait": "ravak"
		},
		{
			"speaker": "{player}",
			"text": "I was afraid too. At the gate, I wanted my teacher to run with me. I didn't want to be the one left behind.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Ravak dies. You reach the Sovereign realm with your own will. The fight is over, and the gates stop shaking.",
			"portrait": ""
		},
		{
			"speaker": "Nhalira",
			"text": "When his hold broke one of my guards asked permission to go home. I started to give it. Then we both stood there laughing like fools.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Send her with the next cart. We still need a second clerk at the crossing.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "The council sent you an order. There's a space for only one name because they thought you'd want to sign it yourself.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Give it back. Tell them I'm coming to hear what the second signer thinks.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Back home, Xiaoman sets a bowl in front of you. It's the one with the crack. Somebody has mended it with a crooked line of glaze.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "I used to keep a finger over that spot. Look, my hand still does it. Who mended it?",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Xiaoman. Three tries. She's been dying to see whether it holds, so for pity's sake let her pour.",
			"portrait": "su_lanqing"
		}
	],
	"c09_ending_bind": [
		{
			"speaker": "Narrator",
			"text": "You hold Ravak back until everyone is across. Then you take hold of the twelfth ward and close the Seal around him.",
			"portrait": ""
		},
		{
			"speaker": "Ravak",
			"text": "I can wait longer than you can.",
			"portrait": "ravak"
		},
		{
			"speaker": "{player}",
			"text": "Maybe. Today you're staying on that side. And I'm staying here.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "You stay at the Half Step and take your mentor's place as the twelfth Pillar. Keeping watch here is your part of holding the Seal shut.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "I just walked back from the shelter. There's a way in without stepping over the rope.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Good. Ask the masons to leave room for a stove. We'll need somewhere to put it when the wind changes.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Give me one hand at a time. I can wrap them while you hold on. Tomorrow we'll work out how you're going to wash your face.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Nhalira",
			"text": "We can bring the flour as far as the covered way. One of the old camps is growing barley again.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "{player}",
			"text": "Would one of you stay until I'm asleep? All day I've been thinking of things to ask for so nobody would go yet.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "Deng pulls his bench up against yours. Later you wake to a cold bowl against your knee and his head heavy on your shoulder.",
			"portrait": ""
		}
	],
	"c09_ending_obey": [
		{
			"speaker": "Narrator",
			"text": "You fight Ravak back from the wards. From the covered road, Deng calls that the last person who helped place them is safe.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "Your turn. The rope's still here.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "I heard. I've got the end in my hand. I'm going to put it down now. Please don't come back for it.",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "You still have a way out. I'm keeping a bed at the shelter for you. I want you to come home and use it.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "At the mill I went back for one voice and heard another farther in. I'm so tired, Ruan. I want to believe he can keep the gates shut for good.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Then listen to what he's promising before you let go.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ravak",
			"text": "By dawn, each gate will answer when I call.",
			"portrait": "ravak"
		},
		{
			"speaker": "Narrator",
			"text": "You let your mentor's protection go. Ravak takes the heart. When Deng calls your name again, you try to turn. Ravak keeps you facing the throne.",
			"portrait": ""
		},
		{
			"speaker": "Narrator",
			"text": "By dawn, the roads are closed. Ravak will open them only when the guards promise to serve him.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "The new roll came with your name crossed out. I started to copy it. I got halfway through the stroke before I saw what I was doing.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Bring me both rolls, Deng. When Xiaoman asks what happened at the crossing, I want her to have a page with that name still on it.",
			"portrait": "su_lanqing"
		}
	],
	"ending_breach": [
		{
			"speaker": "Narrator",
			"text": "The Seal gives out at dawn. The last light goes dark, and the Rift Gates open. Beasts are already coming through.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "The east road's gone. I can still see the shelter roof.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Use the list from the inn. If someone answers, bring the people in from their house too.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Leave the heavy chests. Get the patients who can walk onto the road first. They'll make room for the carts.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Deng? I thought I had the other end but the rope just keeps coming. Say something so I know where you are.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "Here. You can hear me, then? Good. I'll keep talking. There's a step down just past my voice.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Narrator",
			"text": "The sky tears open over the shelter. There are still people missing. Someone calls the next name on the list.",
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
