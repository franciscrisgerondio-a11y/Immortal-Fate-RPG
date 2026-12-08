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
		"summary": "Three carts are marked safe on the evacuation tally. None reached the shelter.",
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
		"summary": "Duan's debt release leads to the magistrate who controls the refugee rolls and the official account of the breach.",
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
		"text": "Ravak falls and you reach Sovereign. The crossing reopens under its old agreement. The council still needs two signatures, even when one of them is yours.",
		"scene": "c09_ending_defy"
	},
	"bind": {
		"title": "The Last Watch",
		"text": "The repaired Twelvefold Seal holds Ravak. You remain at the Half Step and keep the twelfth watch. By evening, there is a second bowl beside the ward.",
		"scene": "c09_ending_bind"
	},
	"obey": {
		"title": "The Sovereign's Vessel",
		"text": "Your companions reach safety before you release the ward. Ravak reclaims the Mortal Heart and your will disappears into his. By dawn, every watch has orders to swear allegiance.",
		"scene": "c09_ending_obey"
	},
	"breach": {
		"title": "The Broken Sky",
		"text": "The last anchor goes dark. As the Great Breach opens, the shelter crews use the inn rolls to find whoever can still answer. There are names left on every page.",
		"scene": "ending_breach"
	}
}

const SCENES: Dictionary = {
	"prologue": [
		{
			"speaker": "Narrator",
			"text": "On your eighteenth birthday, the kitchen at {sect} smells of scorched rice. Your mentor sets out two bowls anyway.",
			"portrait": ""
		},
		{
			"speaker": "{mentor}",
			"text": "Here, switch with me. You've been drinking out of the cracked one all winter. Did you think I hadn't noticed?",
			"portrait": "mentor"
		},
		{
			"speaker": "{player}",
			"text": "I thought if I put it on your side you'd finally throw it away.",
			"portrait": "player"
		},
		{
			"speaker": "{mentor}",
			"text": "On what you earn? Put your finger over the crack and pass me the rice.",
			"portrait": "mentor"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Set out a third. That boy at the door has been waiting for someone to invite him.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "I'm on duty. I only came to leave the gate roster.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{mentor}",
			"text": "You're on duty with a spoon in your sleeve, Deng. Sit.",
			"portrait": "mentor"
		},
		{
			"speaker": "{player}",
			"text": "There's a card under my bowl.",
			"portrait": "player"
		},
		{
			"speaker": "{mentor}",
			"text": "Turn it over. Go on. I've waited all week to see your face.",
			"portrait": "mentor"
		},
		{
			"speaker": "{instructor}",
			"text": "Duan moved the evacuation drill to the east road. I can't find a second signature on the roster.",
			"portrait": "instructor"
		},
		{
			"speaker": "{mentor}",
			"text": "Leave it with me. I'll walk the road after supper.",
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
			"text": "The first stroke of the gate bell rattles the spoons. The second cuts off before Deng has left his chair.",
			"portrait": ""
		}
	],
	"prologue_aftermath": [
		{
			"speaker": "Narrator",
			"text": "Smoke blows inward through the Rift Gate. Something on the other side presses against the twelve strands of the Seal.",
			"portrait": ""
		},
		{
			"speaker": "{mentor}",
			"text": "The return ward's been cut. {instructor}, get them out by the mill!",
			"portrait": "mentor"
		},
		{
			"speaker": "{player}",
			"text": "I can see the mill from here. We can both make it. Will you please look at me?",
			"portrait": "player"
		},
		{
			"speaker": "{mentor}",
			"text": "I am looking at you. Take the rope, love. There's a whole road of people who can't see what you can.",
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
			"text": "I've got you. If you let go, tell me first.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Narrator",
			"text": "You and Deng lift the cart enough to free the child. Her mother carries her toward the mill while you go back for the rope.",
			"portrait": ""
		},
		{
			"speaker": "Narrator",
			"text": "At dawn the gate shuts. You work your mentor's fingers loose one at a time. You keep their hand inside your coat until the others find you.",
			"portrait": ""
		},
		{
			"speaker": "{instructor}",
			"text": "Let me take the weight. Just the arm, if that's all right. The other eleven have answered. They felt the crack too.",
			"portrait": "instructor"
		},
		{
			"speaker": "{player}",
			"text": "Yesterday I would've asked how long we had and waited for them to answer. I'm still waiting.",
			"portrait": "player"
		},
		{
			"speaker": "{instructor}",
			"text": "Thirty years, as near as the other halls can tell. Here. You can keep hold of their hand while I lift.",
			"portrait": "instructor"
		},
		{
			"speaker": "Narrator",
			"text": "Back in the kitchen the burnt rice is still in your mentor's bowl. Someone offers to wash it. You shake your head.",
			"portrait": ""
		}
	],
	"c01_briefing": [
		{
			"speaker": "Narrator",
			"text": "{instructor} is pinning the duty roster to the Pillar Hall door. Your mentor's handwriting stops halfway down the page.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "Did you find out who cut the ward?",
			"portrait": "player"
		},
		{
			"speaker": "{instructor}",
			"text": "I found this. The last three carts were checked off before they reached the shelter.",
			"portrait": "instructor"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I've asked every patient here. Nobody saw them come in.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Xu Yunniang took Xiaoman down the east road after you lifted the cart. The mill was the last place anyone saw them.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "I signed. Duan said his people had the last carts, and everyone behind me was asking for news. I wanted to tell somebody yes.",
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
			"text": "Bring it with you. I can't talk about what you did just now. I need to find that little girl.",
			"portrait": "player"
		}
	],
	"c01_expedition": [
		{
			"speaker": "Deng An",
			"text": "That's Xu's cart behind the fence. I can see the broken shaft.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Can they hear us?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "The patrol won't even let me shout. They wrote down the names of the last two people I brought.",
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
			"text": "And they'd keep you with the others. I need that bridge clear to move anyone who can't walk.",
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
			"text": "Here's Duan's order. It says to hold everybody on the road until they can be questioned.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The date is after the breach. Those people had already spent a night out there.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Look under the stitching. Someone fastened a debt release to the patrol's copy.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "The date on that one is before the breach.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "I've carried papers with this seal. The magistrate doesn't cancel a debt for a favor he's already received.",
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
			"text": "At the gate. He took the ward key with him when the patrol pulled back.",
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
			"text": "They said the road would be empty. I walked half of it the night before. I keep telling myself that as if it gets me the rest of the way.",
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
			"text": "And the quarantine?",
			"portrait": "player"
		},
		{
			"speaker": "Duan Jinheng",
			"text": "Xie said he'd put the debt back. My brother would've gone to the furnaces.",
			"portrait": "echo_hollow_disciple"
		},
		{
			"speaker": "Deng An",
			"text": "He's asleep at the shelter. Boots on. He said you'd told him to be ready to run.",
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
			"text": "At the shelter Duan lays the ward key beside a sealed paper. Deng opens a fresh page for his statement.",
			"portrait": ""
		},
		{
			"speaker": "Duan Jinheng",
			"text": "Xie Canglan signed the release. You'll find the original in his registry in Needlegate.",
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
			"text": "When you're ready, come tell me where the school can send blankets. I'll have the altar ready.",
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
			"text": "At the Refugee Registry in Needlegate, a clerk sends a woman to the back of the queue. The coin in her palm hasn't changed.",
			"portrait": ""
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "She was at my inn the night of the breach. You can put down my name if you need someone to vouch.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Xie Canglan",
			"text": "It's her name I need. The one on the roll, with the entry fee.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "{player}",
			"text": "That's my mentor's name. I know the little hook they made on the last stroke. Where did you get that signature?",
			"portrait": "player"
		},
		{
			"speaker": "Xie Canglan",
			"text": "You can see what it cost the clerk to put that sheet back together. Bring me the original inspection and I'll hear you.",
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
			"text": "That man in the mask keeps asking refugees to lay their wrists on a plate.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "He's recording meridians. My patients think it's part of their ration claim.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Deng, find out where that transfer goes. Ruan, see if the woman has eaten.",
			"portrait": "player"
		}
	],
	"c02_expedition": [
		{
			"speaker": "Deng An",
			"text": "There's the iron chest, in the first wagon. The rest are bound for the furnace labor office.",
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
			"text": "Can we bring the transfer back after it crosses the border?",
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
			"text": "Deng, go for the chest. Keep its seal whole. I'll give you room.",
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
			"text": "The death roll has him here. His name is on the furnace wagon list too. Same village, same age.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The transfer is later. There may still be time.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "What did they change in the inspection?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "The original says the ward passed at noon. The copy puts your mentor at the cut. The amendment is dated after the funeral.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "They used the registry seal. It's the same one on Duan's debt release.",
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
			"text": "Put mine where the queue can read it. Let the next woman know to look in both books.",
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
			"text": "A reserve lets a city survive winter. I didn't expect to have to explain that to an innkeeper.",
			"portrait": "echo_glass_elder"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I know what a reserve looks like. Where's the second sack from every family entered twice?",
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
			"text": "Read the date aloud. I know exactly where my mentor was that morning. I had to help carry them there.",
			"portrait": "player"
		},
		{
			"speaker": "Xie Canglan",
			"text": "If I concede your amendment, every claim I've closed since the breach comes back through that door.",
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
			"text": "The clerk pushes the broken glass out of the doorway. The first claimant to come in brings a stool for the next.",
			"portrait": ""
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "No more restoration fee. Put it high enough that people can see it from the queue.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "Your mentor’s inspection has been entered again. Do you want to watch him stamp it?",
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
			"text": "A furnace wagon rolls past the Cinderhold Clinic. From a distance the rattling sounds like empty pill jars.",
			"portrait": ""
		},
		{
			"speaker": "Ji Mengyi",
			"text": "I signed for these. The lot numbers match the ones in my cupboard.",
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
			"text": "Doctor. The workers' door or the front? I've been standing here long enough to try both. I'm afraid he'll be behind one.",
			"portrait": "farmer"
		},
		{
			"speaker": "Pei Shouyuan",
			"text": "The transfers have contracts. You wouldn't get an answer at the workers' door.",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "{player}",
			"text": "Show her where he signed.",
			"portrait": "player"
		},
		{
			"speaker": "Pei Shouyuan",
			"text": "The registry guaranteed the debts. Take your complaint to the registry.",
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
			"text": "See how the cuffs flare when somebody pulls? Tell them to sit still. I'll open the cuffs once we've got the keys.",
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
			"text": "Some strength, if we can get him eating. The ledger is right about the years.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "One column for years, one for doses. A blank on the next line means they sent for another worker.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Pei initialed the first one. There are inspectors' marks all the way down.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "There's my signature. I recognize that blot. I had a little boy on my knee while I signed. He went home well.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "Can you use what he's already sent?",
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
			"text": "Enough to get the worst cases through the week.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Pei Shouyuan",
			"text": "And after that? Perhaps the men on the wall will appreciate what you've done here while they bleed out.",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Give me the slow formula, Pei. I'll tell the families myself how long it'll take. You can be in the room.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Pei Shouyuan",
			"text": "I tried the slow formula before you opened your clinic. The orders doubled and the alchemists stayed the same.",
			"portrait": "echo_furnace_warden"
		},
		{
			"speaker": "{player}",
			"text": "Did the first man you put in there know that's what you'd decided?",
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
			"text": "I'll stay by the controls. If you get him away from them, I can shut the intake.",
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
			"text": "The cooling-water receipts say Springmere. The order closes its lower sluices before the next shipment.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "To keep this furnace running?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "That was the reason on the copy here. The same seal is on the transport order for its grain.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I know the woman who runs the Springmere boats. If the sluices are closing, I'll send her a message now.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Tell her what the order says. Ask her what the water's doing.",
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
			"text": "The boat crews want one name on their orders. I said I'd ask you.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Do they want a name or someone who knows the lake?",
			"portrait": "player"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "They've been rowing since last night. One of them came to me shaking so hard I had to tie her coat. She wants to know who can call the soldiers off.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{instructor}",
			"text": "The elders still command the garrison. I can get their ears. What shall I ask them?",
			"portrait": "instructor"
		},
		{
			"speaker": "Deng An",
			"text": "Ask why the fortress gets a dry approach while half of Springmere rings for boats.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Wen Qingshu",
			"text": "If I flood the fortress, the next tide takes the whole shore. I can show you the figures.",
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
			"text": "Deng, go to the spillway gatehouse. Bring me back a count from somebody who's actually been below it.",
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
			"text": "I hired them. Give him my name. And Deng, tell the captain I remember what I owe him even if they take the boat.",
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
			"text": "He's cutting us off from the controls. This is the last dry approach.",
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
			"text": "Some are asking if they can go home. See if the old spillway is still there before I tell them anything.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Give me your wrist a moment. You were holding it when the ward went down.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "It felt like I'd touched the gate again. For a second I thought if I turned my head they'd still be standing beside me.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "No heat in the skin. It could be exposure or an old protective ward. Tell me if it happens away from a Rift.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "The old spillway is on this plan. Somebody built the regent's grain stores in its flood basin.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Could we open it without taking down the fortress?",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "If the garrison holds the banks. The grain goes first. There's no moving that much grain with the road underwater.",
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
			"text": "I know what the old outlet does. I signed the order putting the stores there.",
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
			"text": "Enough that the crews will count every sack we lose. The garrison's agreed to shore up the banks.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "We've got most of the lower terrace out. The water's still rising at their doors.",
			"portrait": "player"
		},
		{
			"speaker": "Wen Qingshu",
			"text": "My first winter here a woman asked me how much husk she could grind into flour before it hurt her children. What shall I tell her this winter?",
			"portrait": "echo_drowned_sage"
		},
		{
			"speaker": "{player}",
			"text": "I don't know. If her boat can't reach the landing tonight, we won't get to ask her what she needs. Please give us the release.",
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
			"text": "The reserve spillway opens. By evening, the lower bells are quiet and split sacks of grain are washing against the embankment.",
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
			"text": "I found two tide forecasts in his office. The later one's stamped at the Fangspine campaign office. The peaks move the wrong way.",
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
			"text": "His office also drew grain we never saw. Ask about that before you ask whether he remembers your mentor.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Give me the wagon numbers. If the grain passed through Titangate, somebody there had to unload it.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "You leave the boat crews the gate keys. In the morning they'll use the landing to bring flour in.",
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
			"text": "Feeding the people who hold the ridge. Springmere would have fewer mouths left to feed without them.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "Deng An",
			"text": "The dates on your reports come after the camps were burned. Some flew truce cloth.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "I let a party under one of those cloths into my own camp once. We can talk about the grain.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "We will. And Ji has a message from people at the white stones.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Nhalira wants to send witnesses and supplies. Her messengers asked where they could put down their weapons.",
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
			"text": "The hunting detachment took their supply list for a signal code. I've tried telling them what it says.",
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
			"text": "Wait for Ji. I'll draw the hunters off the crossing.",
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
			"text": "Lu's report has the herds moving the other way. It calls the camp a staging ground.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Nhalira",
			"text": "Ravak took fighters from us. After that we slept where we could keep our children out of reach of both armies.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "{player}",
			"text": "Why send grain to Springmere?",
			"portrait": "player"
		},
		{
			"speaker": "Nhalira",
			"text": "My youngest has the fever. So does the boy who stole barley from me last winter. I've got grain enough for both houses. Neither has bark.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Two wagons each way. People from both sides count them. We can settle the next trip when the first is home.",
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
			"text": "My girl took them broth. Came back for another spoon because there were six of them. I was washing it when the shouting started.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "{player}",
			"text": "Were either of those messengers there?",
			"portrait": "player"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "No. I'd like to be able to say yes to that. I couldn't pick one of them out if you brought them here.",
			"portrait": "echo_beast_slayer"
		},
		{
			"speaker": "Deng An",
			"text": "But you could tell which way the herds ran. You changed it on the map yourself.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Lu Hongzhao",
			"text": "The council kept sending men to the places I marked. I needed them on the ridge.",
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
			"text": "The bar comes off the refuge entrance. At the white stones, two clerks argue over the weight of a sack.",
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
			"text": "Take this copy of our dead. The Whisper Archive returned it with the names rubbed out. We kept the original.",
			"portrait": "queen_vell"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Our casualty clerk got hers back the same way.",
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
			"text": "There are two queues in the Whisper Archive. In one, people give their names. In the other, an attendant asks them to speak softly.",
			"portrait": ""
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "I can find the rolls from Fangspine. Your courier mentioned another matter.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "Deng An",
			"text": "I asked about a chair. I never said I wanted treatment. Do you tell everybody who comes in what the last person asked you?",
			"portrait": "city_guard"
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "You both hear the gate bell in your sleep. I can give you a night without it. The first one's small enough to take right here.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "{player}",
			"text": "A whole night? If I wake up and think about them in the morning, will it still feel like I knew them?",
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
			"text": "Zhao sets a waiver on the counter. The space for a witness is already stamped.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "I'd like to see the waivers from Fangspine.",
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
			"text": "The case came out of the stacks. They're bringing it straight to the erasure chamber.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "I copied the shelf marks. If the lamps go out, the chalk'll still be here.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "See the paper on their wrists? When those seals open, don't try to read the shelves beside them. Keep your eyes on the case.",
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
			"text": "A warden raises his wrist. The shelf mark nearest him fades down to a single stroke.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "Ruan, stay with Deng. Ji, get ready for the case.",
			"portrait": "player"
		}
	],
	"c06_testimony": [
		{
			"speaker": "Deng An",
			"text": "This one says they withdrew the complaint. The paper underneath has a thumbprint by declined.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "No initials beside the amendment. It's the same on the Fangspine pages.",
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
			"text": "The woman at the counter waited three days for a quiet night. Did you ask whether she wanted these shelves opened?",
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
			"text": "Then ask her which one she came for, and let her take her papers home.",
			"portrait": "player"
		},
		{
			"speaker": "Zhao Mingxu",
			"text": "You're close to severing. I can hear how it frightens you. I could take your hand and end that part now.",
			"portrait": "echo_silent_scribe"
		},
		{
			"speaker": "Narrator",
			"text": "He stretches a blank scroll across the door. The rain outside goes silent.",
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
			"text": "Open it, please. If you keep it like this much longer I'm afraid I'll ask you to leave it shut.",
			"portrait": "player"
		}
	],
	"c06_resolution": [
		{
			"speaker": "Narrator",
			"text": "The scroll tears. By the time Deng reaches the public shelves, three people have asked to carry a copy home.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "All the refusals came back through Yan Shouque's emergency office. Same routing clause as the flood orders.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Furnace, rations, raids. We can put the orders in date order now.",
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
			"text": "Outside, the courier for the home Relief Council waits for a second bundle. Deng asks him to wait for a third.",
			"portrait": ""
		}
	],
	"c07_briefing": [
		{
			"speaker": "Yan Shouque",
			"text": "When the Pillars went to their anchors, I had six towns asking for the same wagon. Which one of you would like to tell me where it should have gone?",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "I borrowed my sister's wedding money to pay those drivers. Three wagons came through my yard. Where are the three you charged me for?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Yan Shouque",
			"text": "You have carts today because I put down money when nobody would lend it.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "{player}",
			"text": "I brought the receipts. They're from the people you charged for that money.",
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
			"text": "Then bring me the original accounts. We have more than enough copies in this room.",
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
			"text": "The clerk's behind that door. I saw him carry the duplicate ledger in. Now there's smoke under the sill.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "The warehouse is full of sacks with Springmere marks. He read out a shortage this morning.",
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
			"text": "Two of the people who filled the store are outside. They agreed to put their names down if we open it.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "The guard commander says the council's warrant ends at the step.",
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
			"text": "Three wagons marked delivered at my yard. Same wagon numbers on these warehouse receipts. You can ask the drivers.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Yan Shouque",
			"text": "How many wagons could you send out this week if I stopped underwriting your roads?",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Two. Maybe three if my sister lends to me again. I haven't told the drivers yet. Yes, put that in the hearing too.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "Your office paid for Duan's debt. It raised Pei's quotas, and it bought the forecast that justified Lu's raids.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Yan Shouque",
			"text": "I paid for an open road, an armed garrison and medicine at the front.",
			"portrait": "echo_empty_sovereign"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "You were told what was in the furnace wagons. Here's your order sending the complaint back to Pei.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Narrator",
			"text": "Yan reaches for one of the orders. The clerk turns it around so he can read it without taking it.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "The next page is Ruan's audit. She agreed to open her books. Will you open yours?",
			"portrait": "player"
		},
		{
			"speaker": "Yan Shouque",
			"text": "Tell the clerk to bring the warrant to the pavilion. I'll answer there.",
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
			"text": "Give us the keys, Yan. You can stay to tell us which road needs that wagon tonight.",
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
			"text": "The guards step away from the chair. Yan lays the emergency warrant across his knees, and a ring of ward blades rises.",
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
			"text": "Each district gets a copy of the count. Two seals on emergency orders, and both signers answer at the public desk.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "Yesterday I'd have taken the chair just to get his hands off it. If anyone's already put my name there, scrape it off.",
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
			"text": "The masked witness left this summons. The Unwritten Tribunal wants to decide who can go through the Seal.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Who's been telling it what we can do?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "Anybody who's ever entered an examination or fought in front of a public seal. Look at the numbers. Mine's on there too.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Then start with the record he took at Needlegate. Let's ask him why a ration queue needed a meridian plate.",
			"portrait": "su_lanqing"
		}
	],
	"c08_briefing": [
		{
			"speaker": "Gu Wuxiang",
			"text": "Your left hand was closed at the Needlegate hearing. It is open now. Is that an intentional change?",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{player}",
			"text": "I remember you. What happened to the people whose wrists you put on that plate?",
			"portrait": "player"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "Their complaints were filed. Their meridian readings entered the public register.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Deng An",
			"text": "They thought they were waiting for rations.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "Their purpose did not affect the readings. I was assembled from examinations and public bouts, including yours.",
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
			"text": "They remain in the vault with the plates and the estates of the fallen Pillars. A release request is pending.",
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
			"text": "The petitions and the plates are behind the same inner door. The warden's brought out the purge lamps.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Deng An",
			"text": "Your mentor's things are on that inventory. The clerk called the container a Void Relic.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "We sent for that after the funeral.",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "The regent impounded it. I carried your request back twice. Both times they told me to wait outside.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The plates can take the heat. The paper petitions can't.",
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
			"text": "The technique plates carry public examination numbers. In the recovered container there is a folded letter with a tea leaf caught in the crease.",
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
			"text": "I can account for every move on Gu's list. The registry was a collection point, the same as the trial halls.",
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
			"text": "Your objections have been entered. I can reproduce your technique. I cannot predict when you will decline an order.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{player}",
			"text": "Give me one you think I ought to have followed.",
			"portrait": "player"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "Wen Qingshu ordered the lower landing closed. Keeping it closed preserved his stores.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "Which part of the record lists the people on the stairs?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "It gives the number of households at risk.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Ruan Qinghe",
			"text": "She handed her boy up to me and he called me Mum all the way across. I'll tell you her name. Can you put it beside the number?",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Narrator",
			"text": "Gu opens his hand in the stance you used at the landing. A mark under his thumb matches the number Deng read from the plate.",
			"portrait": ""
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "If I cannot predict your response, I must test it here.",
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
			"text": "I have entered the refusal. The finding form requires an error. I cannot give it one.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Deng An",
			"text": "Can the clerk let it stand that way?",
			"portrait": "city_guard"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "Yes. I am instructing him to. The route is open and the witness wards can leave the vault.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "What can we read with the wards in place?",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Gu Wuxiang",
			"text": "The original compact, at the source it binds. All twelve impressions have to agree. A copy will show where it was changed.",
			"portrait": "echo_of_the_seed"
		},
		{
			"speaker": "{instructor}",
			"text": "The eleven Pillars must stay at their anchors. Take the repaired twelfth ward to the Outer Witness Line near our Pillar Hall.",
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
			"text": "Eleven distant anchor lights answer the repaired twelfth. Down at the wagons, someone asks for help lifting a wheel.",
			"portrait": ""
		},
		{
			"speaker": "{instructor}",
			"text": "The Pillars can hold the line from our halls. When you cross, look for the lights behind you.",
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
			"text": "Can you get all the way out if the outer anchor falls?",
			"portrait": "player"
		},
		{
			"speaker": "Deng An",
			"text": "Once we move the wards into their sockets, yes. The guard's been breaking up every group that tries.",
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
			"text": "Once the guard's looking elsewhere. Each one stays in its socket after we set it.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "I'll meet them on this side of the wagon. Call to the driver when the road opens.",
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
			"text": "There's your anchor roster. Compare it to the four witness towers. We still have to confirm each of them before you cross.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The signatures agree. We'll see what they open when you reach the Throne Threshold.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Nhalira",
			"text": "The covered way on that route sheet is clear. Follow the rope if you can't see the next person.",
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
			"text": "Four towers stand past the checkpoint. Beyond them, the east passage leads to the Throne Threshold.",
			"portrait": ""
		}
	],
	"c09_revelation": [
		{
			"speaker": "Narrator",
			"text": "The Authenticated Record opens. Twelve impressions agree. Ravak's face appears in the oldest layer, next to an open Rift.",
			"portrait": ""
		},
		{
			"speaker": "Narrator",
			"text": "You watch him cut out his Mortal Heart. Something with a pulse falls through the Rift and lands on the other side as a child.",
			"portrait": ""
		},
		{
			"speaker": "Ravak",
			"text": "When I cut it out, I could go on giving orders after I'd counted the dead. Sovereignty came that night.",
			"portrait": "ravak"
		},
		{
			"speaker": "Narrator",
			"text": "A second memory rises from your Riftmark. You see the same bank from the ground, and your mentor reaching down with a strip of cloth.",
			"portrait": ""
		},
		{
			"speaker": "{player}",
			"text": "I know that thumb. I bit it once, when they pulled a thorn out of my foot. They let me think the scar was mine for years.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Both records show the same riverbank and the same child. The seals hold. In your memory I can see the mark take hold.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ravak",
			"text": "You are the Mortal Heart I left there. How long did it take them to give you a name?",
			"portrait": "ravak"
		},
		{
			"speaker": "{player}",
			"text": "All those times I asked where they found me. They must have gone over that answer alone before I was old enough to ask.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "The sanctuary ward is theirs. They laid it over your signature while the Seal was still new.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "{player}",
			"text": "You knew where to look. Why couldn't you cross before?",
			"portrait": "player"
		},
		{
			"speaker": "Ravak",
			"text": "The Seal kept my power out and your mentor kept your mark quiet. You've brought it to the broken root for me.",
			"portrait": "ravak"
		},
		{
			"speaker": "Deng An",
			"text": "The thirty years came from the fracture. I wrote the figures down from all eleven halls. Nobody was measuring you.",
			"portrait": "city_guard"
		},
		{
			"speaker": "Narrator",
			"text": "Your Riftmark pulls toward the throne. Under the pull, you can still feel the ward your mentor left.",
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
			"text": "Heaven wears my power down a little at a time. Give back the heart and I'll be strong enough to put every gate under one order.",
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
			"text": "I want to tell you what to do so badly my teeth hurt. If I start, remind me whose life we're talking about.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "If you Defy, you'll have to beat him at the throne and again when the throne breaks. Win both and you reach Sovereign with a will of your own.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Deng An",
			"text": "Bind him and the Seal holds. You stay at the Half Step. I can visit the twelfth watch. I can't take a shift there for you. I wish I could.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "And if I Obey? Ji, look at me when you say it. I need to hear it from someone who knows me.",
			"portrait": "player"
		},
		{
			"speaker": "Ji Mengyi",
			"text": "Take down the ward and he takes the heart back. I'd still see you breathing. I could call your name till I was hoarse and you couldn't answer me.",
			"portrait": "clinic_healer"
		},
		{
			"speaker": "Ravak",
			"text": "The people at your back are still within reach. I can take the wards down before they clear the passage.",
			"portrait": "ravak"
		},
		{
			"speaker": "Deng An",
			"text": "The wards are fixed in place. Two bearers left to get across. Keep him here until you hear me.",
			"portrait": "city_guard"
		},
		{
			"speaker": "{player}",
			"text": "Go. Whatever I choose, I'll hold him here first.",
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
			"text": "By the time the witnesses can hear each other again, the lamps on the return rope have burned low.",
			"portrait": ""
		},
		{
			"speaker": "Deng An",
			"text": "I can count the ward bearers from here. I'll need somebody on the far bank to check.",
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
			"text": "Will you check the first line? I've counted them twice. The second time I got one more and I know who I want it to be.",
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
			"text": "The throne splits. Ravak comes through the wreckage unbound. You withstand the second assault, and his hand goes still.",
			"portrait": ""
		},
		{
			"speaker": "Ravak",
			"text": "I remember taking that heart out.",
			"portrait": "ravak"
		},
		{
			"speaker": "{player}",
			"text": "Do you remember carrying anyone after that?",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "He does not answer. With Ravak fallen, you pass into Sovereign as yourself. At the outer wards, the pressure drops.",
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
			"text": "The council sent an order with nowhere for a second seal. They thought you'd want to sign it yourself.",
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
			"text": "You hold Ravak back while the bearers clear the crossing. Then you take the twelfth ward in both hands. The Seal closes around him.",
			"portrait": ""
		},
		{
			"speaker": "Ravak",
			"text": "I can wait longer than you can.",
			"portrait": "ravak"
		},
		{
			"speaker": "{player}",
			"text": "Probably. You've never had to wait for a friend who's said they'll come, though. I have. I'm fairly good at it.",
			"portrait": "player"
		},
		{
			"speaker": "Narrator",
			"text": "You remain at the Half Step. The ward settles against your palms and stays there as the sky begins to lighten.",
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
			"text": "You repel Ravak's assault at the fixed wards. From the covered way, Deng calls that the last bearer is across.",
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
			"text": "I know you can hear him. Listen to me too. I'm still saving you a bed. I want to be allowed to keep doing that.",
			"portrait": "su_lanqing"
		},
		{
			"speaker": "{player}",
			"text": "At the mill I could hear a woman asking me to go back. I went. There was another voice farther in. Ruan, I can't do another thirty years of that.",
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
			"text": "You release the sanctuary ward. When Ravak reclaims the heart, the next breath answers a will you can no longer resist.",
			"portrait": ""
		},
		{
			"speaker": "Narrator",
			"text": "By dawn his first order reaches every gate. The relief roads shut until the watch can swear allegiance.",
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
			"text": "At dawn the twelfth anchor goes dark. Before the watch can send a rider, the other lights go out too.",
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
			"text": "The sky opens while there are still names left on the list. From the shelter, somebody calls the next one.",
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
