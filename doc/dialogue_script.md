# The Ninth Oath: complete dialogue script

**Author document — includes the final revelation and all endings.**

Generated from [ChapterStory](../data/chapterStory.gd). The [story bible](story.md) explains the plot, character arcs and quest consequences; [chapter rules](chapters.md) explain when each scene can play.

The tokens `{player}`, `{mentor}`, `{instructor}`, `{sect}` and `{school}` resolve at runtime to the chosen character and school. A mentor's quoted letter is a reading of that letter, not a resurrection of the mentor.

There are 52 authored arrays. `c09_resolution` is a fallback; the three playable final routes use their own ending scenes. The current Great Breach outcome uses its concise summary rather than playing the additional `ending_breach` array. All other main-quest scenes are reached through their saved quest requirements.

Regenerate after editing dialogue:

```sh
godot --headless --path . --script res://tools/exportDialogue.gd
```

## prologue — Before the bell

**Narrator:** On your eighteenth birthday, the kitchen at {sect} smells of scorched rice. Your mentor sets out two bowls anyway.

**{mentor}:** Here, switch with me. You've been drinking out of the cracked one all winter. Did you think I hadn't noticed?

**{player}:** I thought if I put it on your side you'd finally throw it away.

**{mentor}:** On what you earn? Put your finger over the crack and pass me the rice.

**Ruan Qinghe:** Set out a third. That boy at the door has been waiting for someone to invite him.

**Deng An:** I'm on duty. I only came to leave the gate roster.

**{mentor}:** You're on duty with a spoon in your sleeve, Deng. Sit.

**{player}:** There's a card under my bowl.

**{mentor}:** Turn it over. Go on. I've waited all week to see your face.

**{instructor}:** Duan moved the evacuation drill to the east road. I can't find a second signature on the roster.

**{mentor}:** Leave it with me. I'll walk the road after supper.

**{player}:** I was going to make you a proper supper. The rice was fine until I went looking for you.

**{mentor}:** I like the burnt part. Here, scrape it into mine.

**Narrator:** The first stroke of the gate bell rattles the spoons. The second cuts off before Deng has left his chair.

## prologue_aftermath — The broken gate

**Narrator:** Smoke blows inward through the Rift Gate. Something on the other side presses against the twelve strands of the Seal.

**{mentor}:** The return ward's been cut. {instructor}, get them out by the mill!

**{player}:** I can see the mill from here. We can both make it. Will you please look at me?

**{mentor}:** I am looking at you. Take the rope, love. There's a whole road of people who can't see what you can.

**Deng An:** There’s a child under the cart. I can hear her, but I can't see the wheel.

**{player}:** Ruan, take my end. Deng, call to her again.

**Ruan Qinghe:** I've got you. If you let go, tell me first.

**Narrator:** You and Deng lift the cart enough to free the child. Her mother carries her toward the mill while you go back for the rope.

**Narrator:** At dawn the gate shuts. You work your mentor's fingers loose one at a time. You keep their hand inside your coat until the others find you.

**{instructor}:** Let me take the weight. Just the arm, if that's all right. The other eleven have answered. They felt the crack too.

**{player}:** Yesterday I would've asked how long we had and waited for them to answer. I'm still waiting.

**{instructor}:** Thirty years, as near as the other halls can tell. Here. You can keep hold of their hand while I lift.

**Narrator:** Back in the kitchen the burnt rice is still in your mentor's bowl. Someone offers to wash it. You shake your head.

## c01_briefing — The Empty Place

**Narrator:** {instructor} is pinning the duty roster to the Pillar Hall door. Your mentor's handwriting stops halfway down the page.

**{player}:** Did you find out who cut the ward?

**{instructor}:** I found this. The last three carts were checked off before they reached the shelter.

**Ji Mengyi:** I've asked every patient here. Nobody saw them come in.

**Ruan Qinghe:** Xu Yunniang took Xiaoman down the east road after you lifted the cart. The mill was the last place anyone saw them.

**Deng An:** I signed. Duan said his people had the last carts, and everyone behind me was asking for news. I wanted to tell somebody yes.

**{player}:** I came past that tally on my way back. I saw your mark and kept walking, Deng.

**Deng An:** I know. You put your hand on my shoulder. I've been trying to tell you since.

**{instructor}:** I'll keep the hall open. Take the Relief Shelter's east exit. If the road's clear, there should be tracks all the way to the mill.

**{player}:** Bring it with you. I can't talk about what you did just now. I need to find that little girl.

## c01_expedition — The Last Evacuation

**Deng An:** That's Xu's cart behind the fence. I can see the broken shaft.

**Ruan Qinghe:** Can they hear us?

**Deng An:** The patrol won't even let me shout. They wrote down the names of the last two people I brought.

**{player}:** Who's standing at the bridge?

**Deng An:** My old watch partner. He let me use his coat for a pillow for two winters. Look at him trying not to see me.

**Ji Mengyi:** And they'd keep you with the others. I need that bridge clear to move anyone who can't walk.

**Ruan Qinghe:** I'll get my cart up close. If anyone asks who sent it, you give them my name, Deng. You've signed enough today.

**Narrator:** Across the bridge, a guard turns his spear around and pushes a hand back through the fence.

**{player}:** Stay where the drivers can see you, Deng. I'll get the patrol off the bridge.

## c01_testimony — A Captain's Signature

**Xu Yunniang:** She fell asleep holding the rope. I couldn't get it out of her fist, so I cut her a piece.

**Deng An:** Here's Duan's order. It says to hold everybody on the road until they can be questioned.

**Ji Mengyi:** The date is after the breach. Those people had already spent a night out there.

**Ruan Qinghe:** Look under the stitching. Someone fastened a debt release to the patrol's copy.

**{player}:** The date on that one is before the breach.

**Deng An:** I've carried papers with this seal. The magistrate doesn't cancel a debt for a favor he's already received.

**Xu Yunniang:** They kept asking who cut the ward. I kept seeing your hands under that wheel. I'm sorry. I know you came for a different answer.

**{player}:** I'd come all this way just to hear she slept. Where did Duan go when the patrol left?

**Deng An:** At the gate. He took the ward key with him when the patrol pulled back.

**Ruan Qinghe:** Keep these papers here. If he asks to see them, he can come where everyone else had to come.

## c01_challenge — The Broken Spear

**Narrator:** Duan waits beyond the mill bridge. The ward key is tied to his belt with the same knot he taught you.

**Duan Jinheng:** They said the road would be empty. I walked half of it the night before. I keep telling myself that as if it gets me the rest of the way.

**{player}:** If it had been me on watch you'd have dragged me out of bed to walk the other half.

**Duan Jinheng:** Yes. I would have.

**{player}:** And the quarantine?

**Duan Jinheng:** Xie said he'd put the debt back. My brother would've gone to the furnaces.

**Deng An:** He's asleep at the shelter. Boots on. He said you'd told him to be ready to run.

**Duan Jinheng:** He had the sense to go there? I thought he'd still be at the house waiting for me.

**{player}:** He did wait. Ruan went and got him. Come back with us. I want him to hear this from you while he's still got a brother to be angry with.

**Narrator:** Duan closes his hand over the key. For a moment he looks down the road home. Then he levels his spear.

## c01_resolution — Room at the Table

**Narrator:** At the shelter Duan lays the ward key beside a sealed paper. Deng opens a fresh page for his statement.

**Duan Jinheng:** Xie Canglan signed the release. You'll find the original in his registry in Needlegate.

**Deng An:** Start when you're ready. If you say something ugly I'll leave it in. You can watch me do it.

**Duan Jinheng:** My brother can stay here while you do this?

**Ruan Qinghe:** He's eaten. I'll find him somewhere to sleep without those boots.

**Xu Yunniang:** Xiaoman put out a bowl for you. She put one out for Deng, too. She'll wake up if you move them.

**{player}:** I can sit with Xiaoman. If he sits down beside me I'm going to have to get up.

**Ruan Qinghe:** Then sit by the stove. I'll be between you. Here, hold this so I can move my chair.

**{instructor}:** When you're ready, come tell me where the school can send blankets. I'll have the altar ready.

**Narrator:** You leave Duan's statement drying by the stove. In the margin, Deng has written the address of the Needlegate registry.

## c02_briefing — The Unregistered

**Narrator:** At the Refugee Registry in Needlegate, a clerk sends a woman to the back of the queue. The coin in her palm hasn't changed.

**Ruan Qinghe:** She was at my inn the night of the breach. You can put down my name if you need someone to vouch.

**Xie Canglan:** It's her name I need. The one on the roll, with the entry fee.

**{player}:** That's my mentor's name. I know the little hook they made on the last stroke. Where did you get that signature?

**Xie Canglan:** You can see what it cost the clerk to put that sheet back together. Bring me the original inspection and I'll hear you.

**Ruan Qinghe:** You seized the original yourself.

**Xie Canglan:** The transfer is entered in the public book. You're welcome to make a request in the usual way.

**Deng An:** That man in the mask keeps asking refugees to lay their wrists on a plate.

**Ji Mengyi:** He's recording meridians. My patients think it's part of their ration claim.

**{player}:** Deng, find out where that transfer goes. Ruan, see if the woman has eaten.

## c02_expedition — The Seized Register

**Deng An:** There's the iron chest, in the first wagon. The rest are bound for the furnace labor office.

**Ruan Qinghe:** That woman paid me with a hairpin. I slipped it back in her bag. Now someone's written my room charge into her debt.

**Ji Mengyi:** Two in the rear wagon can't sit upright.

**{player}:** Can we bring the transfer back after it crosses the border?

**Deng An:** Then Xie can tell the hearing the original belongs to another office. He's done it before.

**Ji Mengyi:** I'll open the rear wagon when the escort moves. Keep their spears away from it.

**Narrator:** The clerk lifts the chest by its chain. A woman in the wagon reaches for the step and the driver kicks her hand away.

**{player}:** Deng, go for the chest. Keep its seal whole. I'll give you room.

## c02_testimony — Two Copies of the Truth

**Xu Yunniang:** Once more, please. Xiaoman used to ask where her father was and after a while she stopped. I thought that meant she understood.

**Deng An:** The death roll has him here. His name is on the furnace wagon list too. Same village, same age.

**Ji Mengyi:** The transfer is later. There may still be time.

**{player}:** What did they change in the inspection?

**Deng An:** The original says the ward passed at noon. The copy puts your mentor at the cut. The amendment is dated after the funeral.

**Ruan Qinghe:** They used the registry seal. It's the same one on Duan's debt release.

**{player}:** I want to take it home. I know we need it here. Who'll make sure we get a copy this time?

**Ruan Qinghe:** I know three innkeepers who'll carry them. They'll ask whether to hide them.

**Xu Yunniang:** Put mine where the queue can read it. Let the next woman know to look in both books.

**Narrator:** The masked witness turns his plate over. Its rim bears a serial number, the kind stamped on entrance examinations.

## c02_challenge — The Glass Magistrate

**Xie Canglan:** A reserve lets a city survive winter. I didn't expect to have to explain that to an innkeeper.

**Ruan Qinghe:** I know what a reserve looks like. Where's the second sack from every family entered twice?

**Xie Canglan:** My officers will bring the accounts when the city is secure.

**Deng An:** Two of your officers have already signed the copies. They'd like to be paid before winter too.

**{player}:** Read the date aloud. I know exactly where my mentor was that morning. I had to help carry them there.

**Xie Canglan:** If I concede your amendment, every claim I've closed since the breach comes back through that door.

**Ruan Qinghe:** They're already through the door. Look up.

**Narrator:** Xie raises a wall of glass between the witnesses and the bench. One reflection still shows the old inspection.

**Xie Canglan:** This hearing is adjourned.

**{player}:** The clerk's still here. So am I.

## c02_resolution — A Name Restored

**Narrator:** The clerk pushes the broken glass out of the doorway. The first claimant to come in brings a stool for the next.

**Ruan Qinghe:** No more restoration fee. Put it high enough that people can see it from the queue.

**Deng An:** Your mentor’s inspection has been entered again. Do you want to watch him stamp it?

**{player}:** Would you? All morning I've wanted to hear him admit it. Now everybody's looking at me and I just want to go outside.

**Xu Yunniang:** Walk with me, then. At Cinderhold, if they say my husband's dead, will you stay till I can ask to see him? Last time I just went home.

**Ji Mengyi:** I'll come. My clinic has been getting shipments from those furnaces.

**Ruan Qinghe:** Give me the wagon list. I'll send word ahead so there's a bed if we find him.

**Deng An:** I'll read the rest of the names to the people outside. Give me a hand if I get one wrong.

## c03_briefing — The Price of a Pill

**Narrator:** A furnace wagon rolls past the Cinderhold Clinic. From a distance the rattling sounds like empty pill jars.

**Ji Mengyi:** I signed for these. The lot numbers match the ones in my cupboard.

**Ruan Qinghe:** Who sent the invoices?

**Ji Mengyi:** Pei. I'd hear that wagon and tell the mothers in the waiting room they could stop worrying. Sometimes they'd kiss my hands.

**Xu Yunniang:** Doctor. The workers' door or the front? I've been standing here long enough to try both. I'm afraid he'll be behind one.

**Pei Shouyuan:** The transfers have contracts. You wouldn't get an answer at the workers' door.

**{player}:** Show her where he signed.

**Pei Shouyuan:** The registry guaranteed the debts. Take your complaint to the registry.

**Deng An:** We did. They had him down as dead.

**Ji Mengyi:** Ruan, the next wagon may already be loaded. Find out which way it leaves.

## c03_expedition — The Furnace Road

**Ruan Qinghe:** The last wagon's still being loaded. I brought two empty carts and all the blankets the clinic could spare.

**Xu Yunniang:** How many people were on your sheet?

**Ruan Qinghe:** Forty. I nearly brought a third cart and then I thought how foolish I'd look coming back with three empty ones. I wish I'd brought it.

**Ji Mengyi:** See how the cuffs flare when somebody pulls? Tell them to sit still. I'll open the cuffs once we've got the keys.

**Deng An:** The overseer has the keys at his hip. He's signaling the driver.

**{player}:** Can you hold the first cart here?

**Ruan Qinghe:** I'll stand in the ruts. The drivers will know who I am.

**Narrator:** The overseer waves the wagon on. When it stops, he comes to see who is in the road.

**{player}:** Ji, get to the back of the wagon. I'll keep him looking this way.

## c03_testimony — Years on the Ledger

**Xu Yunniang:** He asked how tall Xiaoman was. I held my hand up here. When he asked again I said, “I just told you.” He apologized to me.

**Ji Mengyi:** Here. Put your chair where he can see you when he wakes up. How tall is she now?

**Xu Yunniang:** To my shoulder. He was still carrying her on his hip when they took him.

**{player}:** How much can he get back?

**Ji Mengyi:** Some strength, if we can get him eating. The ledger is right about the years.

**Deng An:** One column for years, one for doses. A blank on the next line means they sent for another worker.

**Ruan Qinghe:** Pei initialed the first one. There are inspectors' marks all the way down.

**Ji Mengyi:** There's my signature. I recognize that blot. I had a little boy on my knee while I signed. He went home well.

**{player}:** Can you use what he's already sent?

**Ji Mengyi:** Yes. There's a girl at the clinic who's due her next dose tonight. Her father will thank me again. This time I have to tell him where it came from.

**Xu Yunniang:** Tell him after she's had it. If you'd put that choice in front of me with my girl sick in bed, I'd have hated you for asking.

## c03_challenge — The Furnace Warden

**Pei Shouyuan:** How many of my pills do you have left, Doctor?

**Ji Mengyi:** Enough to get the worst cases through the week.

**Pei Shouyuan:** And after that? Perhaps the men on the wall will appreciate what you've done here while they bleed out.

**Ji Mengyi:** Give me the slow formula, Pei. I'll tell the families myself how long it'll take. You can be in the room.

**Pei Shouyuan:** I tried the slow formula before you opened your clinic. The orders doubled and the alchemists stayed the same.

**{player}:** Did the first man you put in there know that's what you'd decided?

**Pei Shouyuan:** He wanted to know if his son would still owe us. I said no. I remember because I had to send for somebody who could strike the debt.

**Narrator:** Ji lays her receipts beside the ledger. Pei reaches for the furnace control and the vents open.

**Ji Mengyi:** I'll stay by the controls. If you get him away from them, I can shut the intake.

## c03_resolution — Medicine Without Chains

**Narrator:** The furnace goes quiet. Behind the clinic doors, Ji counts doses with a freed worker watching every mark she makes.

**Ruan Qinghe:** The other inns can take anyone who doesn't need a clinic bed. I'll send for more blankets.

**Xu Yunniang:** He asked what a bed here costs. When I said nothing he started looking for a cart to mend. At home I'd have put a tool in his hand.

**Ji Mengyi:** Then bring him one to hold if he wants it. I'll tell him myself he's got the bed for as long as he needs it.

**Deng An:** The cooling-water receipts say Springmere. The order closes its lower sluices before the next shipment.

**{player}:** To keep this furnace running?

**Deng An:** That was the reason on the copy here. The same seal is on the transport order for its grain.

**Ruan Qinghe:** I know the woman who runs the Springmere boats. If the sluices are closing, I'll send her a message now.

**{player}:** Tell her what the order says. Ask her what the water's doing.

## c04_briefing — The Lower Bells

**Narrator:** At the Lakeside Relief Post, wet shoes line the wall. Someone has stuffed the smallest pairs with dry grass.

**Ruan Qinghe:** The boat crews want one name on their orders. I said I'd ask you.

**{player}:** Do they want a name or someone who knows the lake?

**Ruan Qinghe:** They've been rowing since last night. One of them came to me shaking so hard I had to tie her coat. She wants to know who can call the soldiers off.

**{instructor}:** The elders still command the garrison. I can get their ears. What shall I ask them?

**Deng An:** Ask why the fortress gets a dry approach while half of Springmere rings for boats.

**Wen Qingshu:** If I flood the fortress, the next tide takes the whole shore. I can show you the figures.

**{player}:** Show me the lower roads on your map.

**Narrator:** Wen spreads the map. Its bottom edge stops at the fortress wall.

**Ruan Qinghe:** Deng, go to the spillway gatehouse. Bring me back a count from somebody who's actually been below it.

## c04_expedition — The Floodgate Road

**Deng An:** The boat crews can get to the lower streets if we open this landing. The warden has locked it from the dry side.

**Ji Mengyi:** I can set up at the top of the steps. Anyone who falls in comes to me before they get back in a boat.

**Ruan Qinghe:** Can the crews hear me from the gatehouse?

**Deng An:** The captain says they'll be charged with sabotaging the fortress if they land.

**Ruan Qinghe:** I hired them. Give him my name. And Deng, tell the captain I remember what I owe him even if they take the boat.

**{player}:** Get everyone off the steps first. They'll be looking our way when the gate opens.

**Narrator:** The oars go quiet one boat at a time. Above the landing, the warden draws the gate chain up behind him.

**Deng An:** He's cutting us off from the controls. This is the last dry approach.

## c04_testimony — The Waterline

**Deng An:** The first boats are back. One crew went up to a second floor and came down with five people.

**Ruan Qinghe:** Some are asking if they can go home. See if the old spillway is still there before I tell them anything.

**Ji Mengyi:** Give me your wrist a moment. You were holding it when the ward went down.

**{player}:** It felt like I'd touched the gate again. For a second I thought if I turned my head they'd still be standing beside me.

**Ji Mengyi:** No heat in the skin. It could be exposure or an old protective ward. Tell me if it happens away from a Rift.

**Deng An:** The old spillway is on this plan. Somebody built the regent's grain stores in its flood basin.

**{player}:** Could we open it without taking down the fortress?

**Ji Mengyi:** If the garrison holds the banks. The grain goes first. There's no moving that much grain with the road underwater.

**Ruan Qinghe:** I'll get someone from the lower streets and someone from the garrison. Wen can tell both of them where he wants the water to go.

## c04_challenge — The Drowned Sage

**Wen Qingshu:** I know what the old outlet does. I signed the order putting the stores there.

**Ruan Qinghe:** Did the people who built those stores know what was under them?

**Wen Qingshu:** They knew the grain had to stay near the garrison. Do you know how much is down there?

**Deng An:** Enough that the crews will count every sack we lose. The garrison's agreed to shore up the banks.

**{player}:** We've got most of the lower terrace out. The water's still rising at their doors.

**Wen Qingshu:** My first winter here a woman asked me how much husk she could grind into flour before it hurt her children. What shall I tell her this winter?

**{player}:** I don't know. If her boat can't reach the landing tonight, we won't get to ask her what she needs. Please give us the release.

**Narrator:** Wen grips the staff instead. Lake water climbs the platform steps one tread at a time.

**Wen Qingshu:** My sister lives on the lower terrace. You think I haven't heard that bell? I hear it every time you stop talking.

## c04_resolution — A City for Everyone

**Narrator:** The reserve spillway opens. By evening, the lower bells are quiet and split sacks of grain are washing against the embankment.

**Ruan Qinghe:** Everyone on the boat lists has a bed. I need a second page for the people who came out on their own.

**Ji Mengyi:** Wen asked which boat brought his sister in. I couldn't tell him. He's back under guard helping the engineers hold the other gate.

**Deng An:** I found two tide forecasts in his office. The later one's stamped at the Fangspine campaign office. The peaks move the wrong way.

**{player}:** Who signed for those figures?

**Deng An:** Lu Hongzhao. Your mentor wrote to him when the first pass was taken.

**Ruan Qinghe:** His office also drew grain we never saw. Ask about that before you ask whether he remembers your mentor.

**{player}:** Give me the wagon numbers. If the grain passed through Titangate, somebody there had to unload it.

**Narrator:** You leave the boat crews the gate keys. In the morning they'll use the landing to bring flour in.

## c05_briefing — An Old Comrade

**Lu Hongzhao:** Your mentor used to take the first watch with me. Never could sleep while somebody else was standing it.

**{player}:** Did they talk much on watch? Sorry. That's got nothing to do with why I'm here. Springmere's missing grain and your office signed for it.

**Lu Hongzhao:** Feeding the people who hold the ridge. Springmere would have fewer mouths left to feed without them.

**Deng An:** The dates on your reports come after the camps were burned. Some flew truce cloth.

**Lu Hongzhao:** I let a party under one of those cloths into my own camp once. We can talk about the grain.

**Ruan Qinghe:** We will. And Ji has a message from people at the white stones.

**Ji Mengyi:** Nhalira wants to send witnesses and supplies. Her messengers asked where they could put down their weapons.

**Lu Hongzhao:** My patrols have standing orders. They see a track cross the ridge, they follow it.

**{player}:** Then we'd better get to the white stones before they do.

## c05_expedition — Under a White Banner

**Ji Mengyi:** Two messengers at the white stones. The one kneeling has an arrow through his sleeve. I can't see his arm.

**Deng An:** The hunting detachment took their supply list for a signal code. I've tried telling them what it says.

**Ruan Qinghe:** Is the grain still there?

**Deng An:** One sack. They cut it open to check for weapons.

**{player}:** Will the messengers move if we open the crossing?

**Ji Mengyi:** Let me go first. He keeps trying to show us his hands. I want him to see mine empty when I come up to him.

**Narrator:** An arrow takes the bottom corner off the white cloth. The kneeling messenger folds his free hand over the stone to get up.

**{player}:** Wait for Ji. I'll draw the hunters off the crossing.

## c05_testimony — Who Drove the Herds

**Nhalira:** Those hoofprints leave my burned camp. The drag marks are where we carried the ones who couldn't keep up.

**Deng An:** Lu's report has the herds moving the other way. It calls the camp a staging ground.

**Nhalira:** Ravak took fighters from us. After that we slept where we could keep our children out of reach of both armies.

**{player}:** Why send grain to Springmere?

**Nhalira:** My youngest has the fever. So does the boy who stole barley from me last winter. I've got grain enough for both houses. Neither has bark.

**Ruan Qinghe:** Two wagons each way. People from both sides count them. We can settle the next trip when the first is home.

**Ji Mengyi:** Some of my patients will ask who attacked their village.

**Nhalira:** Ask them which village. If I know who did it I'll tell them. Some are men whose mothers will come to my door about it afterwards.

**{player}:** Will you say all of this in front of Lu?

**Nhalira:** Yes. First I'm going to see if my messenger can move his fingers.

## c05_challenge — The Beast Slayer

**Lu Hongzhao:** My girl took them broth. Came back for another spoon because there were six of them. I was washing it when the shouting started.

**{player}:** Were either of those messengers there?

**Lu Hongzhao:** No. I'd like to be able to say yes to that. I couldn't pick one of them out if you brought them here.

**Deng An:** But you could tell which way the herds ran. You changed it on the map yourself.

**Lu Hongzhao:** The council kept sending men to the places I marked. I needed them on the ridge.

**Ji Mengyi:** The next report will say who fired first at the crossing. I pulled the arrow out myself.

**Lu Hongzhao:** Your mentor would've known what I meant to prevent.

**{player}:** I wish I could ask them. You got to know them before I was born. Please don't spend the last thing you know about them on winning this argument.

**Narrator:** Lu slides the bar across the refuge entrance. His hand stays on the wood until the blade in his other hand stops shaking.

**Lu Hongzhao:** If you want that crossing, you'll have to open it yourself.

## c05_resolution — The First Safe Crossing

**Narrator:** The bar comes off the refuge entrance. At the white stones, two clerks argue over the weight of a sack.

**Ruan Qinghe:** Let them weigh it again. When both have signed, the grain can head for Springmere.

**Nhalira:** The boy at the crossing asks if Ji can come tomorrow. He wants his mother to see him move his hand.

**Ji Mengyi:** I'll go when the carts go. I used most of my clean bandages in his camp.

**Deng An:** Lu wanted these letters back. Your mentor's hand is on every one.

**{player}:** Let him have the letters. I want to read every one. That's exactly why I shouldn't open them. Keep the reports for the inquiry.

**Nhalira:** Take this copy of our dead. The Whisper Archive returned it with the names rubbed out. We kept the original.

**Ruan Qinghe:** Our casualty clerk got hers back the same way.

**{player}:** Tell the keeper we're coming with both. I want to see where he files them.

## c06_briefing — The Quiet Offer

**Narrator:** There are two queues in the Whisper Archive. In one, people give their names. In the other, an attendant asks them to speak softly.

**Zhao Mingxu:** I can find the rolls from Fangspine. Your courier mentioned another matter.

**Deng An:** I asked about a chair. I never said I wanted treatment. Do you tell everybody who comes in what the last person asked you?

**Zhao Mingxu:** You both hear the gate bell in your sleep. I can give you a night without it. The first one's small enough to take right here.

**{player}:** A whole night? If I wake up and think about them in the morning, will it still feel like I knew them?

**Zhao Mingxu:** It can soften the good parts too. A man came back because he'd forgotten what his wife sounded like when she was cross. He missed that.

**Ji Mengyi:** Can someone ask you to stop halfway through?

**Narrator:** Zhao sets a waiver on the counter. The space for a witness is already stamped.

**{player}:** I'd like to see the waivers from Fangspine.

**Zhao Mingxu:** The restricted stacks are through the inner door. People seldom ask for their papers back.

## c06_expedition — Pages in the Dark

**Ruan Qinghe:** The case came out of the stacks. They're bringing it straight to the erasure chamber.

**Deng An:** I copied the shelf marks. If the lamps go out, the chalk'll still be here.

**Ji Mengyi:** See the paper on their wrists? When those seals open, don't try to read the shelves beside them. Keep your eyes on the case.

**{player}:** Will the pages survive if we get it out of the room?

**Ji Mengyi:** I'll take it as soon as you clear the door. Let me be the one to open it.

**Ruan Qinghe:** Deng, come back a step. You were staring at the case.

**Deng An:** I wrote it myself. Look, there's chalk on my thumb. Could you tell me what I was supposed to do next without making me guess?

**Narrator:** A warden raises his wrist. The shelf mark nearest him fades down to a single stroke.

**{player}:** Ruan, stay with Deng. Ji, get ready for the case.

## c06_testimony — Say It Again

**Deng An:** This one says they withdrew the complaint. The paper underneath has a thumbprint by declined.

**Ruan Qinghe:** No initials beside the amendment. It's the same on the Fangspine pages.

**Ji Mengyi:** Here's my furnace receipt. Put it with the complaints. The patients who got those doses should be able to find it, too.

**{player}:** All right. I'll help make the copies.

**Deng An:** What did I say the cart sounded like when it went over? I can see it, but there's no sound.

**Ruan Qinghe:** A pot going downstairs. You said you were hungry for half a second when you heard it. You made me promise never to tell.

**Deng An:** That's something I'd say. I know that's something I'd say. Why does it sound like a story you told me about somebody else?

**Ji Mengyi:** Deng, you can put it down. If you want to keep reading I'll sit here. Either way, give me half that bench.

**Narrator:** Deng reads until a person across the table answers. Ruan turns the page for him.

## c06_challenge — The Keeper of Erased Names

**Zhao Mingxu:** The woman at the counter waited three days for a quiet night. Did you ask whether she wanted these shelves opened?

**Ji Mengyi:** I did. She wants sleep. She wants the clerk to stop telling her she withdrew her son's complaint.

**Zhao Mingxu:** I can give her one of those things today.

**{player}:** Then ask her which one she came for, and let her take her papers home.

**Zhao Mingxu:** You're close to severing. I can hear how it frightens you. I could take your hand and end that part now.

**Narrator:** He stretches a blank scroll across the door. The rain outside goes silent.

**{player}:** My jaw's stopped hurting. I didn't know I was holding it so tight. Deng, can you still hear me?

**Zhao Mingxu:** It can last, if you'll let it.

**Narrator:** You almost give him your hand. From the other side of the scroll, Deng taps twice on the table.

**{player}:** Open it, please. If you keep it like this much longer I'm afraid I'll ask you to leave it shut.

## c06_resolution — What We Carry

**Narrator:** The scroll tears. By the time Deng reaches the public shelves, three people have asked to carry a copy home.

**Deng An:** All the refusals came back through Yan Shouque's emergency office. Same routing clause as the flood orders.

**Ruan Qinghe:** Furnace, rations, raids. We can put the orders in date order now.

**Ji Mengyi:** Leave the receipts where we agreed. We may need witnesses of our own when this reaches the council.

**{player}:** I'll take my copy with yours.

**Deng An:** I nearly gave Zhao the page with my mark by Xu's cart. For a minute I thought it would be enough if you remembered what I'd done.

**Ruan Qinghe:** Bring it, then. And sit down a minute. There's rice left.

**{player}:** I was angry enough to want you to carry it forever. I didn't know what that meant till I saw you trying to remember.

**Narrator:** Outside, the courier for the home Relief Council waits for a second bundle. Deng asks him to wait for a third.

## c07_briefing — The Council's Guest

**Yan Shouque:** When the Pillars went to their anchors, I had six towns asking for the same wagon. Which one of you would like to tell me where it should have gone?

**Ruan Qinghe:** I borrowed my sister's wedding money to pay those drivers. Three wagons came through my yard. Where are the three you charged me for?

**Yan Shouque:** You have carts today because I put down money when nobody would lend it.

**{player}:** I brought the receipts. They're from the people you charged for that money.

**Yan Shouque:** You've lost a furnace, damaged a grain reserve and given supplies to people across the Maw. I still have a front to feed.

**Ji Mengyi:** So do I. The wall clinic has half a cupboard, and apparently you've already sent them enough to fill it twice.

**{instructor}:** The Pillars asked you to keep the roads open. They can still read what you signed.

**Yan Shouque:** Then bring me the original accounts. We have more than enough copies in this room.

**Deng An:** Ruan, the clerk just left by the supply road. He was holding the ledger we came for.

## c07_expedition — The Locked Granaries

**Deng An:** The clerk's behind that door. I saw him carry the duplicate ledger in. Now there's smoke under the sill.

**Ruan Qinghe:** The warehouse is full of sacks with Springmere marks. He read out a shortage this morning.

**Ji Mengyi:** There are medicine crates beside the oil. Get the door clear and I'll move them inside the courtyard.

**{player}:** Who can count the sacks without getting blamed for taking them?

**Ruan Qinghe:** Two of the people who filled the store are outside. They agreed to put their names down if we open it.

**Deng An:** The guard commander says the council's warrant ends at the step.

**{player}:** My eyes are starting to sting out here. How long's that clerk been breathing it in there? Get everyone clear of the door.

**Narrator:** The guard captain shoulders the door shut. The smoke changes color.

## c07_testimony — The Cost of Order

**Ruan Qinghe:** Three wagons marked delivered at my yard. Same wagon numbers on these warehouse receipts. You can ask the drivers.

**Yan Shouque:** How many wagons could you send out this week if I stopped underwriting your roads?

**Ruan Qinghe:** Two. Maybe three if my sister lends to me again. I haven't told the drivers yet. Yes, put that in the hearing too.

**Deng An:** Your office paid for Duan's debt. It raised Pei's quotas, and it bought the forecast that justified Lu's raids.

**Yan Shouque:** I paid for an open road, an armed garrison and medicine at the front.

**Ji Mengyi:** You were told what was in the furnace wagons. Here's your order sending the complaint back to Pei.

**Narrator:** Yan reaches for one of the orders. The clerk turns it around so he can read it without taking it.

**{player}:** The next page is Ruan's audit. She agreed to open her books. Will you open yours?

**Yan Shouque:** Tell the clerk to bring the warrant to the pavilion. I'll answer there.

## c07_challenge — The Hollow Regent

**Yan Shouque:** Do you remember where you were the first night the gates failed?

**{player}:** At the mill.

**Yan Shouque:** I was at a desk with a pen that didn't write. I sent the last grain wagon out with my blood on the order.

**Ruan Qinghe:** Give us the keys, Yan. You can stay to tell us which road needs that wagon tonight.

**Yan Shouque:** You'd let me stay? Ruan, I used to come to your kitchen because it was the only place nobody asked me to sign anything.

**Ruan Qinghe:** You can eat there tomorrow. You can even have your old seat. Hand over the keys while I still mean it.

**{player}:** Yan, if you give her the keys now, everyone here will see you do it. No one's going to say we took them off you.

**Narrator:** The guards step away from the chair. Yan lays the emergency warrant across his knees, and a ring of ward blades rises.

**Yan Shouque:** I used to have six people outside my door before breakfast. When that chair's empty, see who gets up early enough to take the first complaint.

**{player}:** I'll come early. If they're asking where their flour went, I'd like you there with me. They're owed an answer from both of us.

## c07_resolution — A Council That Answers

**Narrator:** The chair is still empty when the stores open. A porter uses the regent's footstool to reach the first shelf.

**Ruan Qinghe:** Each district gets a copy of the count. Two seals on emergency orders, and both signers answer at the public desk.

**{player}:** Yesterday I'd have taken the chair just to get his hands off it. If anyone's already put my name there, scrape it off.

**{instructor}:** The elders need someone to tell them where the troops are needed. The shopkeepers can ask us in the open from now on.

**Ji Mengyi:** Tell the wall clinic the real count. They'll have patients waiting for the delivery you announced yesterday.

**Deng An:** The masked witness left this summons. The Unwritten Tribunal wants to decide who can go through the Seal.

**{player}:** Who's been telling it what we can do?

**Deng An:** Anybody who's ever entered an examination or fought in front of a public seal. Look at the numbers. Mine's on there too.

**Ruan Qinghe:** Then start with the record he took at Needlegate. Let's ask him why a ration queue needed a meridian plate.

## c08_briefing — The Masked Witness

**Gu Wuxiang:** Your left hand was closed at the Needlegate hearing. It is open now. Is that an intentional change?

**{player}:** I remember you. What happened to the people whose wrists you put on that plate?

**Gu Wuxiang:** Their complaints were filed. Their meridian readings entered the public register.

**Deng An:** They thought they were waiting for rations.

**Gu Wuxiang:** Their purpose did not affect the readings. I was assembled from examinations and public bouts, including yours.

**Ruan Qinghe:** Can the register tell you why the woman ahead of us was sent to the back of the queue?

**Gu Wuxiang:** No. I counted her twice. She stood in the queue, lifted a child onto her hip and went to the back. I thought it was a second claim.

**{player}:** Show me the complaints that went with the readings.

**Gu Wuxiang:** They remain in the vault with the plates and the estates of the fallen Pillars. A release request is pending.

**Deng An:** Since when? Bring me the book you use to count the wait.

## c08_expedition — The Record Vault

**Ruan Qinghe:** The petitions and the plates are behind the same inner door. The warden's brought out the purge lamps.

**Deng An:** Your mentor's things are on that inventory. The clerk called the container a Void Relic.

**{player}:** We sent for that after the funeral.

**Deng An:** The regent impounded it. I carried your request back twice. Both times they told me to wait outside.

**Ji Mengyi:** The plates can take the heat. The paper petitions can't.

**{player}:** Take the bags with names first. If I go looking for mine I'm going to spend the whole time on my knees in there.

**Ruan Qinghe:** I know the knot on that bag. Leave it to me. When we get outside you can be the one to open it.

**Narrator:** A lamp catches. The nearest warden draws a blade and its twin moves a heartbeat later.

## c08_testimony — An Ordinary Letter

**Narrator:** The technique plates carry public examination numbers. In the recovered container there is a folded letter with a tea leaf caught in the crease.

**{mentor}:** {player}, if a tile comes loose there's roof money in the bad tea. Don't use your own. I've seen what you call a repair.

**{mentor}:** I heard you telling Ruan you'd eat in town if you lost the trial. I was just outside the door. I should have come in.

**{mentor}:** Come home for supper however it goes. I can see how you've got the idea you have to earn your place here. That one's on me.

**Narrator:** The rest of the page is blank. You turn it over and find a ring left by a cup.

**{player}:** I did eat in town that night. I sat there for an hour hoping they'd come and get me. I'd have come back if I'd known they'd heard me.

**Ruan Qinghe:** They kept lifting the lid off the rice. I was cross with them for letting the steam out. I could go back and kick myself.

**{player}:** Wait a minute before you take the plates. I want to read it again while I can still hear how they'd say it.

**Deng An:** I can account for every move on Gu's list. The registry was a collection point, the same as the trial halls.

**Ji Mengyi:** I need the plates for the hearing. You can keep the letter in your sleeve if you want.

## c08_challenge — The Unwritten Judge

**Gu Wuxiang:** Your objections have been entered. I can reproduce your technique. I cannot predict when you will decline an order.

**{player}:** Give me one you think I ought to have followed.

**Gu Wuxiang:** Wen Qingshu ordered the lower landing closed. Keeping it closed preserved his stores.

**Ruan Qinghe:** Which part of the record lists the people on the stairs?

**Gu Wuxiang:** It gives the number of households at risk.

**Ruan Qinghe:** She handed her boy up to me and he called me Mum all the way across. I'll tell you her name. Can you put it beside the number?

**Narrator:** Gu opens his hand in the stance you used at the landing. A mark under his thumb matches the number Deng read from the plate.

**Gu Wuxiang:** If I cannot predict your response, I must test it here.

**{player}:** All right. Put down that I asked you to read the names first.

## c08_resolution — Permission to Refuse

**Gu Wuxiang:** I have entered the refusal. The finding form requires an error. I cannot give it one.

**Deng An:** Can the clerk let it stand that way?

**Gu Wuxiang:** Yes. I am instructing him to. The route is open and the witness wards can leave the vault.

**Ji Mengyi:** What can we read with the wards in place?

**Gu Wuxiang:** The original compact, at the source it binds. All twelve impressions have to agree. A copy will show where it was changed.

**{instructor}:** The eleven Pillars must stay at their anchors. Take the repaired twelfth ward to the Outer Witness Line near our Pillar Hall.

**Ruan Qinghe:** I'll be at the sign. Leave the heavy crates for the carts.

**{player}:** This one's light. Here, feel it. All that time we spent asking for it and you can hardly tell there's anything in the bag.

**Narrator:** You slide the letter into your sleeve. For the first time since the vault, nobody asks to see it.

## c09_briefing — Eleven Lights

**Narrator:** Eleven distant anchor lights answer the repaired twelfth. Down at the wagons, someone asks for help lifting a wheel.

**{instructor}:** The Pillars can hold the line from our halls. When you cross, look for the lights behind you.

**Deng An:** Xu sent the ropes. Her husband mended this cart himself. He told me to listen for the left wheel.

**Ji Mengyi:** Does it sound wrong?

**Deng An:** He said if I can still hear it, the wheel's still on.

**Ruan Qinghe:** They asked how many beds to save on the way back. I gave them the whole count. I couldn't bring myself to knock a single one off.

**Nhalira:** My clans will watch the covered road. Tell the bearers to leave their weapons sheathed when they come through.

**{player}:** Can you get all the way out if the outer anchor falls?

**Deng An:** Once we move the wards into their sockets, yes. The guard's been breaking up every group that tries.

**{player}:** Show me where they come down. Let's give the wagons a chance to get past.

## c09_expedition — The Last Approach

**Deng An:** The guard is coming for the wagons again. The lead driver's stopped just short of the outer anchor.

**Nhalira:** They'll try to drive us off the path. Keep somebody where the driver can see them.

**Ruan Qinghe:** That's me. Deng, can you and Ji move the wards one at a time?

**Ji Mengyi:** Once the guard's looking elsewhere. Each one stays in its socket after we set it.

**{player}:** I'll meet them on this side of the wagon. Call to the driver when the road opens.

**Narrator:** The left wheel squeals once and stops. Beyond it something much heavier has come onto the road.

**Deng An:** At the mill I couldn't see past my own hand. I knew where to put my feet because you kept talking. Can you do that again?

**{player}:** I'll try. If I run out of things to say, tell me about the wheel.

## c09_testimony — Before the Threshold

**Deng An:** There's your anchor roster. Compare it to the four witness towers. We still have to confirm each of them before you cross.

**Ji Mengyi:** The signatures agree. We'll see what they open when you reach the Throne Threshold.

**Nhalira:** The covered way on that route sheet is clear. Follow the rope if you can't see the next person.

**Ruan Qinghe:** You've been rubbing ink off your thumb for a while.

**{player}:** Did I thank them for that birthday card? I can remember the rice catching and Deng hiding his spoon. I can't remember saying thank you.

**Ruan Qinghe:** I don't remember either. I remember the look on your face when you turned it over. They leaned halfway across me to see it.

**{player}:** Ruan, if it goes wrong in there, get the people out. Leave the wards where they are.

**Deng An:** I've had to write your name on the return list twice now. The ink keeps smudging.

**{player}:** Leave my name there, Deng. It does me good to think somebody's expecting me back.

**Narrator:** Four towers stand past the checkpoint. Beyond them, the east passage leads to the Throne Threshold.

## c09_revelation — The Ninth Oath

**Narrator:** The Authenticated Record opens. Twelve impressions agree. Ravak's face appears in the oldest layer, next to an open Rift.

**Narrator:** You watch him cut out his Mortal Heart. Something with a pulse falls through the Rift and lands on the other side as a child.

**Ravak:** When I cut it out, I could go on giving orders after I'd counted the dead. Sovereignty came that night.

**Narrator:** A second memory rises from your Riftmark. You see the same bank from the ground, and your mentor reaching down with a strip of cloth.

**{player}:** I know that thumb. I bit it once, when they pulled a thorn out of my foot. They let me think the scar was mine for years.

**Ji Mengyi:** Both records show the same riverbank and the same child. The seals hold. In your memory I can see the mark take hold.

**Ravak:** You are the Mortal Heart I left there. How long did it take them to give you a name?

**{player}:** All those times I asked where they found me. They must have gone over that answer alone before I was old enough to ask.

**Ji Mengyi:** The sanctuary ward is theirs. They laid it over your signature while the Seal was still new.

**{player}:** You knew where to look. Why couldn't you cross before?

**Ravak:** The Seal kept my power out and your mentor kept your mark quiet. You've brought it to the broken root for me.

**Deng An:** The thirty years came from the fracture. I wrote the figures down from all eleven halls. Nobody was measuring you.

**Narrator:** Your Riftmark pulls toward the throne. Under the pull, you can still feel the ward your mentor left.

**{player}:** They did give me a name. Everybody who came across that road knows it. If you want me to turn around when you call, ask one of them.

## c09_choice — The informed choice

**Ravak:** Heaven wears my power down a little at a time. Give back the heart and I'll be strong enough to put every gate under one order.

**{player}:** Including the people trying to get out behind me?

**Ravak:** Especially them. You know the sound of somebody calling from the far bank after you've put the boat away. I can spare you hearing it again.

**Ruan Qinghe:** I want to tell you what to do so badly my teeth hurt. If I start, remind me whose life we're talking about.

**Ji Mengyi:** If you Defy, you'll have to beat him at the throne and again when the throne breaks. Win both and you reach Sovereign with a will of your own.

**Deng An:** Bind him and the Seal holds. You stay at the Half Step. I can visit the twelfth watch. I can't take a shift there for you. I wish I could.

**{player}:** And if I Obey? Ji, look at me when you say it. I need to hear it from someone who knows me.

**Ji Mengyi:** Take down the ward and he takes the heart back. I'd still see you breathing. I could call your name till I was hoarse and you couldn't answer me.

**Ravak:** The people at your back are still within reach. I can take the wards down before they clear the passage.

**Deng An:** The wards are fixed in place. Two bearers left to get across. Keep him here until you hear me.

**{player}:** Go. Whatever I choose, I'll hold him here first.

**Narrator:** The chamber floor shifts toward the throne. For a moment, the sound is almost the gate bell.

## c09_resolution — The World After

**Narrator:** By the time the witnesses can hear each other again, the lamps on the return rope have burned low.

**Deng An:** I can count the ward bearers from here. I'll need somebody on the far bank to check.

**Ji Mengyi:** Count the ones we brought back through the clinic as well. They always get left off the list.

**Nhalira:** My people are waiting on that bank. I'll send their count over with yours.

**Ruan Qinghe:** The kitchen's open. Anybody who gets in from the road tonight can have whatever's left.

**Deng An:** Will you check the first line? I've counted them twice. The second time I got one more and I know who I want it to be.

**Ruan Qinghe:** Give it here. You take the lamp and go down to the bank with Nhalira. I can check a sheet all by myself.

## c09_ending_defy — A Heaven Unowned

**Narrator:** The throne splits. Ravak comes through the wreckage unbound. You withstand the second assault, and his hand goes still.

**Ravak:** I remember taking that heart out.

**{player}:** Do you remember carrying anyone after that?

**Narrator:** He does not answer. With Ravak fallen, you pass into Sovereign as yourself. At the outer wards, the pressure drops.

**Nhalira:** When his hold broke one of my guards asked permission to go home. I started to give it. Then we both stood there laughing like fools.

**Ruan Qinghe:** Send her with the next cart. We still need a second clerk at the crossing.

**Deng An:** The council sent an order with nowhere for a second seal. They thought you'd want to sign it yourself.

**{player}:** Give it back. Tell them I'm coming to hear what the second signer thinks.

**Narrator:** Back home, Xiaoman sets a bowl in front of you. It's the one with the crack. Somebody has mended it with a crooked line of glaze.

**{player}:** I used to keep a finger over that spot. Look, my hand still does it. Who mended it?

**Ruan Qinghe:** Xiaoman. Three tries. She's been dying to see whether it holds, so for pity's sake let her pour.

## c09_ending_bind — The Last Watch

**Narrator:** You hold Ravak back while the bearers clear the crossing. Then you take the twelfth ward in both hands. The Seal closes around him.

**Ravak:** I can wait longer than you can.

**{player}:** Probably. You've never had to wait for a friend who's said they'll come, though. I have. I'm fairly good at it.

**Narrator:** You remain at the Half Step. The ward settles against your palms and stays there as the sky begins to lighten.

**Deng An:** I just walked back from the shelter. There's a way in without stepping over the rope.

**Ruan Qinghe:** Good. Ask the masons to leave room for a stove. We'll need somewhere to put it when the wind changes.

**Ji Mengyi:** Give me one hand at a time. I can wrap them while you hold on. Tomorrow we'll work out how you're going to wash your face.

**Nhalira:** We can bring the flour as far as the covered way. One of the old camps is growing barley again.

**{player}:** Would one of you stay until I'm asleep? All day I've been thinking of things to ask for so nobody would go yet.

**Narrator:** Deng pulls his bench up against yours. Later you wake to a cold bowl against your knee and his head heavy on your shoulder.

## c09_ending_obey — The Sovereign's Vessel

**Narrator:** You repel Ravak's assault at the fixed wards. From the covered way, Deng calls that the last bearer is across.

**Deng An:** Your turn. The rope's still here.

**{player}:** I heard. I've got the end in my hand. I'm going to put it down now. Please don't come back for it.

**Ruan Qinghe:** I know you can hear him. Listen to me too. I'm still saving you a bed. I want to be allowed to keep doing that.

**{player}:** At the mill I could hear a woman asking me to go back. I went. There was another voice farther in. Ruan, I can't do another thirty years of that.

**Ji Mengyi:** Then listen to what he's promising before you let go.

**Ravak:** By dawn, each gate will answer when I call.

**Narrator:** You release the sanctuary ward. When Ravak reclaims the heart, the next breath answers a will you can no longer resist.

**Narrator:** By dawn his first order reaches every gate. The relief roads shut until the watch can swear allegiance.

**Deng An:** The new roll came with your name crossed out. I started to copy it. I got halfway through the stroke before I saw what I was doing.

**Ruan Qinghe:** Bring me both rolls, Deng. When Xiaoman asks what happened at the crossing, I want her to have a page with that name still on it.

## ending_breach — The Broken Sky

**Narrator:** At dawn the twelfth anchor goes dark. Before the watch can send a rider, the other lights go out too.

**Deng An:** The east road's gone. I can still see the shelter roof.

**Ruan Qinghe:** Use the list from the inn. If someone answers, bring the people in from their house too.

**Ji Mengyi:** Leave the heavy chests. Get the patients who can walk onto the road first. They'll make room for the carts.

**{player}:** Deng? I thought I had the other end but the rope just keeps coming. Say something so I know where you are.

**Deng An:** Here. You can hear me, then? Good. I'll keep talking. There's a step down just past my voice.

**Narrator:** The sky opens while there are still names left on the list. From the shelter, somebody calls the next one.
