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

**{mentor}:** Take the one with the crack. You always put it at my place when you think I'm looking away.

**{player}:** It leaks.

**{mentor}:** Only if you give me enough to fill it.

**Ruan Qinghe:** Set out a third. That boy at the door has been waiting for someone to invite him.

**Deng An:** I'm on duty. I only came to leave the gate roster.

**{mentor}:** You're on duty with a spoon in your sleeve, Deng. Sit.

**{player}:** There's a card under my bowl.

**{mentor}:** Your first. You can look at it after you eat.

**{instructor}:** Duan moved the evacuation drill to the east road. I can't find a second signature on the roster.

**{mentor}:** Leave it with me. I'll walk the road after supper.

**{player}:** Next time, can I cook without you standing over the pot?

**{mentor}:** Next time I'll bring my own bowl.

**Narrator:** The first stroke of the gate bell rattles the spoons. The second cuts off before Deng has left his chair.

## prologue_aftermath — The broken gate

**Narrator:** Smoke blows inward through the Rift Gate. Something on the other side presses against the twelve strands of the Seal.

**{mentor}:** The return ward's been cut. {instructor}, get them out by the mill!

**{player}:** Give me your hand. I can take some of it.

**{mentor}:** Take the rope. They can't see the road.

**Deng An:** There’s a child under the cart. I can hear her, but I can't see the wheel.

**{player}:** Ruan, take my end. Deng, call to her again.

**Ruan Qinghe:** I've got you. If you let go, tell me first.

**Narrator:** You and Deng lift the cart enough to free the child. Her mother carries her toward the mill while you go back for the rope.

**Narrator:** Your mentor holds the ward until the smoke clears. When the gate closes at dawn, you have to pry their fingers from the stone.

**{instructor}:** The other Pillars answered. The crack reached every anchor.

**{player}:** How long can they hold it?

**{instructor}:** Thirty years. That's what we're telling the other halls. I wish I had a different number.

**Narrator:** Someone brought the bowls in from the kitchen. Your mentor's is clean. You pick it up and set it down again.

## c01_briefing — The Empty Place

**Narrator:** {instructor} is pinning the duty roster to the Pillar Hall door. Your mentor's handwriting stops halfway down the page.

**{player}:** Did you find out who cut the ward?

**{instructor}:** I found this. The last three carts were checked off before they reached the shelter.

**Ji Mengyi:** I've asked every patient here. Nobody saw them come in.

**Ruan Qinghe:** Xu Yunniang took Xiaoman down the east road after you lifted the cart. The mill was the last place anyone saw them.

**Deng An:** I signed the tally. Duan told me the rest of his patrol would bring them through.

**{player}:** He taught me to check a rope with my own hands.

**Deng An:** He taught me, too.

**{instructor}:** I'll keep the hall open. Take the Relief Shelter's east exit. If the road's clear, there should be tracks all the way to the mill.

**{player}:** Deng, bring the tally. We need to know who we're looking for.

## c01_expedition — The Last Evacuation

**Deng An:** That's Xu's cart behind the fence. I can see the broken shaft.

**Ruan Qinghe:** Can they hear us?

**Deng An:** The patrol won't even let me shout. They wrote down the names of the last two people I brought.

**{player}:** Who's standing at the bridge?

**Deng An:** A man I shared watch with. He'd let me through if I came alone.

**Ji Mengyi:** And they'd keep you with the others. I need that bridge clear to move anyone who can't walk.

**Ruan Qinghe:** I've got a cart on this side. A good one this time.

**Narrator:** Across the bridge, a guard turns his spear around and pushes a hand back through the fence.

**{player}:** Stay where the drivers can see you, Deng. I'll get the patrol off the bridge.

## c01_testimony — A Captain's Signature

**Xu Yunniang:** She fell asleep holding the rope. I couldn't get it out of her fist, so I cut her a piece.

**Deng An:** Here's Duan's order. It says to hold everybody on the road until they can be questioned.

**Ji Mengyi:** The date is after the breach. Those people had already spent a night out there.

**Ruan Qinghe:** Look under the stitching. Someone fastened a debt release to the patrol's copy.

**{player}:** The date on that one is before the breach.

**Deng An:** I've carried papers with this seal. The magistrate doesn't cancel a debt for a favor he's already received.

**Xu Yunniang:** They asked what I'd seen at the gate. I told them I saw your hands under the wheel. They asked again.

**{player}:** Duan was supposed to check that route himself. Where is he?

**Deng An:** At the gate. He took the ward key with him when the patrol pulled back.

**Ruan Qinghe:** Keep these papers here. If he asks to see them, he can come where everyone else had to come.

## c01_challenge — The Broken Spear

**Narrator:** Duan waits beyond the mill bridge. The ward key is tied to his belt with the same knot he taught you.

**Duan Jinheng:** I asked for one empty road. They told me the carts would be gone.

**{player}:** You could have walked it in the time it took to write the order.

**Duan Jinheng:** I know.

**{player}:** And the quarantine?

**Duan Jinheng:** Xie said he'd put the debt back. My brother would've gone to the furnaces.

**Deng An:** He's asleep at the shelter. Boots on. He said you'd told him to be ready to run.

**Duan Jinheng:** You went to the house?

**{player}:** Ruan did. You can come back with us and tell the people at the shelter whose order you took.

**Narrator:** Duan closes his hand over the key. For a moment he looks down the road home. Then he levels his spear.

## c01_resolution — Room at the Table

**Narrator:** At the shelter Duan lays the ward key beside a sealed paper. Deng opens a fresh page for his statement.

**Duan Jinheng:** Xie Canglan signed the release. You'll find the original in his registry in Needlegate.

**Deng An:** Start with who brought it to you. I'll write it the way you say it.

**Duan Jinheng:** My brother can stay here while you do this?

**Ruan Qinghe:** He's eaten. I'll find him somewhere to sleep without those boots.

**Xu Yunniang:** Xiaoman put out a bowl for you. She put one out for Deng, too. She'll wake up if you move them.

**{player}:** I wasn't sure I could sit down in here.

**Ruan Qinghe:** Then hold the soup while I clear a space.

**{instructor}:** When you're ready, come tell me where the school can send blankets. I'll have the altar ready.

**Narrator:** You leave Duan's statement drying by the stove. In the margin, Deng has written the address of the Needlegate registry.

## c02_briefing — The Unregistered

**Narrator:** At the Refugee Registry in Needlegate, a clerk sends a woman to the back of the queue. The coin in her palm hasn't changed.

**Ruan Qinghe:** She was at my inn the night of the breach. You can put down my name if you need someone to vouch.

**Xie Canglan:** It's her name I need. The one on the roll, with the entry fee.

**{player}:** You found a place on the roll for my mentor. It says they opened the ward.

**Xie Canglan:** Bring the original inspection and I'll hear you. I can't amend the register on the word of a disciple in mourning.

**Ruan Qinghe:** You seized the original yourself.

**Xie Canglan:** The transfer is entered in the public book. You're welcome to make a request in the usual way.

**Deng An:** That man in the mask keeps asking refugees to lay their wrists on a plate.

**Ji Mengyi:** He's recording meridians. My patients think it's part of their ration claim.

**{player}:** Deng, find out where that transfer goes. Ruan, see if the woman has eaten.

## c02_expedition — The Seized Register

**Deng An:** There's the iron chest, in the first wagon. The rest are bound for the furnace labor office.

**Ruan Qinghe:** I know the woman on the step. The registry charged her for the bed I gave her.

**Ji Mengyi:** Two in the rear wagon can't sit upright.

**{player}:** Can we bring the transfer back after it crosses the border?

**Deng An:** Then Xie can tell the hearing the original belongs to another office. He's done it before.

**Ji Mengyi:** I'll open the rear wagon when the escort moves. Keep their spears away from it.

**Narrator:** The clerk lifts the chest by its chain. A woman in the wagon reaches for the step and the driver kicks her hand away.

**{player}:** Deng, go for the chest. Keep its seal whole. I'll give you room.

## c02_testimony — Two Copies of the Truth

**Xu Yunniang:** Read his name again. Every time I went to that window, they told me there was no one to look for.

**Deng An:** The death roll has him here. His name is on the furnace wagon list too. Same village, same age.

**Ji Mengyi:** The transfer is later. There may still be time.

**{player}:** What did they change in the inspection?

**Deng An:** The original says the ward passed at noon. The copy puts your mentor at the cut. The amendment is dated after the funeral.

**Ruan Qinghe:** They used the registry seal. It's the same one on Duan's debt release.

**{player}:** Who can keep a copy if Xie sends someone for this one?

**Ruan Qinghe:** I know three innkeepers who'll carry them. They'll ask whether to hide them.

**Xu Yunniang:** Put mine where the queue can read it. Let the next woman know to look in both books.

**Narrator:** The masked witness turns his plate over. Its rim bears a serial number, the kind stamped on entrance examinations.

## c02_challenge — The Glass Magistrate

**Xie Canglan:** A reserve lets a city survive winter. I didn't expect to have to explain that to an innkeeper.

**Ruan Qinghe:** I know what a reserve looks like. Where's the second sack from every family entered twice?

**Xie Canglan:** My officers will bring the accounts when the city is secure.

**Deng An:** Two of your officers have already signed the copies. They'd like to be paid before winter too.

**{player}:** And the inspection my mentor supposedly signed? Would you read it with the dates this time?

**Xie Canglan:** If I concede your amendment, every claim I've closed since the breach comes back through that door.

**Ruan Qinghe:** They're already through the door. Look up.

**Narrator:** Xie raises a wall of glass between the witnesses and the bench. One reflection still shows the old inspection.

**Xie Canglan:** This hearing is adjourned.

**{player}:** The clerk's still here. So am I.

## c02_resolution — A Name Restored

**Narrator:** The clerk pushes the broken glass out of the doorway. The first claimant to come in brings a stool for the next.

**Ruan Qinghe:** No more restoration fee. Put it high enough that people can see it from the queue.

**Deng An:** Your mentor’s inspection has been entered again. Do you want to watch him stamp it?

**{player}:** I thought I would. Can you bring me a copy later?

**Xu Yunniang:** Will you come to Cinderhold? If they tell me my husband's gone, I want someone else to hear them say it.

**Ji Mengyi:** I'll come. My clinic has been getting shipments from those furnaces.

**Ruan Qinghe:** Give me the wagon list. I'll send word ahead so there's a bed if we find him.

**Deng An:** I'll read the rest of the names to the people outside. Give me a hand if I get one wrong.

## c03_briefing — The Price of a Pill

**Narrator:** A furnace wagon rolls past the Cinderhold Clinic. From a distance the rattling sounds like empty pill jars.

**Ji Mengyi:** I signed for these. The lot numbers match the ones in my cupboard.

**Ruan Qinghe:** Who sent the invoices?

**Ji Mengyi:** Pei. I used to be glad when his seal meant another week's supply.

**Xu Yunniang:** My husband was on the Needlegate list. Which door do I knock on?

**Pei Shouyuan:** The transfers have contracts. You wouldn't get an answer at the workers' door.

**{player}:** Show her where he signed.

**Pei Shouyuan:** The registry guaranteed the debts. Take your complaint to the registry.

**Deng An:** We did. They had him down as dead.

**Ji Mengyi:** Ruan, the next wagon may already be loaded. Find out which way it leaves.

## c03_expedition — The Furnace Road

**Ruan Qinghe:** The last wagon's still being loaded. I brought two empty carts and all the blankets the clinic could spare.

**Xu Yunniang:** How many people were on your sheet?

**Ruan Qinghe:** Forty. We'll go back as many times as we have to.

**Ji Mengyi:** See how the cuffs flare when somebody pulls? Tell them to sit still. I'll open the cuffs once we've got the keys.

**Deng An:** The overseer has the keys at his hip. He's signaling the driver.

**{player}:** Can you hold the first cart here?

**Ruan Qinghe:** I'll stand in the ruts. The drivers will know who I am.

**Narrator:** The overseer waves the wagon on. When it stops, he comes to see who is in the road.

**{player}:** Ji, get to the back of the wagon. I'll keep him looking this way.

## c03_testimony — Years on the Ledger

**Xu Yunniang:** He heard me and asked how tall Xiaoman was. Then he asked the same thing again. He kept forgetting I'd answered.

**Ji Mengyi:** Leave the water where he can reach it. His hands might be steadier when he wakes.

**{player}:** How much can he get back?

**Ji Mengyi:** Some strength, if we can get him eating. The ledger is right about the years.

**Deng An:** One column for years, one for doses. A blank on the next line means they sent for another worker.

**Ruan Qinghe:** Pei initialed the first one. There are inspectors' marks all the way down.

**Ji Mengyi:** And my name on the receipts. Keep the lot numbers with them.

**{player}:** Can you use what he's already sent?

**Ji Mengyi:** I have patients who won't last the week without it. After that, I'll have to tell the families what we actually have.

**Xu Yunniang:** Tell them. Just don't leave them standing at a window.

## c03_challenge — The Furnace Warden

**Pei Shouyuan:** How many of my pills do you have left, Doctor?

**Ji Mengyi:** Enough to get the worst cases through the week.

**Pei Shouyuan:** And after that? Perhaps the men on the wall will appreciate what you've done here while they bleed out.

**Ji Mengyi:** Give me the formula. I'll have two alchemists working on it by nightfall.

**Pei Shouyuan:** I tried the slow formula before you opened your clinic. The orders doubled and the alchemists stayed the same.

**{player}:** That's when you started taking people from Needlegate?

**Pei Shouyuan:** That's when the front stopped sending back its wounded.

**Narrator:** Ji lays her receipts beside the ledger. Pei reaches for the furnace control and the vents open.

**Ji Mengyi:** I'll stay by the controls. If you get him away from them, I can shut the intake.

## c03_resolution — Medicine Without Chains

**Narrator:** The furnace goes quiet. Behind the clinic doors, Ji counts doses with a freed worker watching every mark she makes.

**Ruan Qinghe:** The other inns can take anyone who doesn't need a clinic bed. I'll send for more blankets.

**Xu Yunniang:** My husband asked if he could mend the carts. He used to do it without looking.

**Ji Mengyi:** Ask him again in a few weeks. Right now he needs to know the bed is his either way.

**Deng An:** The cooling-water receipts say Springmere. The order closes its lower sluices before the next shipment.

**{player}:** To keep this furnace running?

**Deng An:** That was the reason on the copy here. The same seal is on the transport order for its grain.

**Ruan Qinghe:** I know the woman who runs the Springmere boats. If the sluices are closing, I'll send her a message now.

**{player}:** Tell her what the order says. Ask her what the water's doing.

## c04_briefing — The Lower Bells

**Narrator:** At the Lakeside Relief Post, wet shoes line the wall. Someone has stuffed the smallest pairs with dry grass.

**Ruan Qinghe:** The boat crews want one name on their orders. I said I'd ask you.

**{player}:** Do they want a name or someone who knows the lake?

**Ruan Qinghe:** They know the lake. They need somebody the garrison will listen to.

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

**Ruan Qinghe:** I hired them. Tell him which name to put on the charge.

**{player}:** Get everyone off the steps first. They'll be looking our way when the gate opens.

**Narrator:** The oars go quiet one boat at a time. Above the landing, the warden draws the gate chain up behind him.

**Deng An:** He's cutting us off from the controls. This is the last dry approach.

## c04_testimony — The Waterline

**Deng An:** The first boats are back. One crew went up to a second floor and came down with five people.

**Ruan Qinghe:** Some are asking if they can go home. See if the old spillway is still there before I tell them anything.

**Ji Mengyi:** Give me your wrist a moment. You were holding it when the ward went down.

**{player}:** It felt like a burn. It's gone now.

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

**Wen Qingshu:** When the first frost comes, they'll ask why there isn't flour. I hope you remember the answer.

**{player}:** I'll be there when they ask. Give the crews the release.

**Narrator:** Wen grips the staff instead. Lake water climbs the platform steps one tread at a time.

**Wen Qingshu:** See how far your promises carry you when you can't touch the bottom.

## c04_resolution — A City for Everyone

**Narrator:** The reserve spillway opens. By evening, the lower bells are quiet and split sacks of grain are washing against the embankment.

**Ruan Qinghe:** Everyone on the boat lists has a bed. I need a second page for the people who came out on their own.

**Ji Mengyi:** Wen's with the engineers under guard. They need him to keep the other gate steady overnight.

**Deng An:** I found two tide forecasts in his office. The later one's stamped at the Fangspine campaign office. The peaks move the wrong way.

**{player}:** Who signed for those figures?

**Deng An:** Lu Hongzhao. Your mentor wrote to him when the first pass was taken.

**Ruan Qinghe:** His office also drew grain we never saw. Ask about that before you ask whether he remembers your mentor.

**{player}:** Give me the wagon numbers. If the grain passed through Titangate, somebody there had to unload it.

**Narrator:** You leave the boat crews the gate keys. In the morning they'll use the landing to bring flour in.

## c05_briefing — An Old Comrade

**Lu Hongzhao:** Your mentor used to take the first watch with me. Never could sleep while somebody else was standing it.

**{player}:** I came about the grain and the tide reports. Where are the missing wagons?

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

**Ji Mengyi:** If I go first. They said they would leave their blades sheathed.

**Narrator:** An arrow takes the bottom corner off the white cloth. The kneeling messenger folds his free hand over the stone to get up.

**{player}:** Wait for Ji. I'll draw the hunters off the crossing.

## c05_testimony — Who Drove the Herds

**Nhalira:** Those hoofprints leave my burned camp. The drag marks are where we carried the ones who couldn't keep up.

**Deng An:** Lu's report has the herds moving the other way. It calls the camp a staging ground.

**Nhalira:** Ravak took fighters from us. After that we slept where we could keep our children out of reach of both armies.

**{player}:** Why send grain to Springmere?

**Nhalira:** Because I have grain and Ji has fever bark. If you'd rather have a monument to our friendship, I have very little stone to spare.

**Ruan Qinghe:** Two wagons each way. People from both sides count them. We can settle the next trip when the first is home.

**Ji Mengyi:** Some of my patients will ask who attacked their village.

**Nhalira:** Give me the names of the villages. Some of the people who did it are mine. I'll bring the ones I can answer for.

**{player}:** Will you say all of this in front of Lu?

**Nhalira:** Yes. First I'm going to see if my messenger can move his fingers.

## c05_challenge — The Beast Slayer

**Lu Hongzhao:** My daughter was carrying broth when the truce party came through. She was the first one they met.

**{player}:** Were either of those messengers there?

**Lu Hongzhao:** I couldn't tell you.

**Deng An:** But you could tell which way the herds ran. You changed it on the map yourself.

**Lu Hongzhao:** The council kept sending men to the places I marked. I needed them on the ridge.

**Ji Mengyi:** The next report will say who fired first at the crossing. I pulled the arrow out myself.

**Lu Hongzhao:** Your mentor would've known what I meant to prevent.

**{player}:** They would've walked down to the stones and looked.

**Narrator:** Lu slides the bar across the refuge entrance. His hand stays on the wood until the blade in his other hand stops shaking.

**Lu Hongzhao:** If you want that crossing, you'll have to open it yourself.

## c05_resolution — The First Safe Crossing

**Narrator:** The bar comes off the refuge entrance. At the white stones, two clerks argue over the weight of a sack.

**Ruan Qinghe:** Let them weigh it again. When both have signed, the grain can head for Springmere.

**Nhalira:** The boy at the crossing asks if Ji can come tomorrow. He wants his mother to see him move his hand.

**Ji Mengyi:** I'll go when the carts go. I used most of my clean bandages in his camp.

**Deng An:** Lu wanted these letters back. Your mentor's hand is on every one.

**{player}:** Give them to him. Keep his altered reports for the inquiry.

**Nhalira:** Take this copy of our dead. The Whisper Archive returned it with the names rubbed out. We kept the original.

**Ruan Qinghe:** Our casualty clerk got hers back the same way.

**{player}:** Tell the keeper we're coming with both. I want to see where he files them.

## c06_briefing — The Quiet Offer

**Narrator:** There are two queues in the Whisper Archive. In one, people give their names. In the other, an attendant asks them to speak softly.

**Zhao Mingxu:** I can find the rolls from Fangspine. Your courier mentioned another matter.

**Deng An:** I asked where visitors were allowed to sit. That was all.

**Zhao Mingxu:** You both hear the gate bell in your sleep. I can give you a night without it. The first one's small enough to take right here.

**{player}:** What else goes with it?

**Zhao Mingxu:** Some of what makes the bell matter. The teacher, the road, the feeling that somebody ought to pay. A gentler passage to the next realm.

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

**Deng An:** I know. For a second I couldn't remember what I was meant to write on it.

**Narrator:** A warden raises his wrist. The shelf mark nearest him fades down to a single stroke.

**{player}:** Ruan, stay with Deng. Ji, get ready for the case.

## c06_testimony — Say It Again

**Deng An:** This one says they withdrew the complaint. The paper underneath has a thumbprint by declined.

**Ruan Qinghe:** No initials beside the amendment. It's the same on the Fangspine pages.

**Ji Mengyi:** Here's my furnace receipt. Put it with the complaints. The patients who got those doses should be able to find it, too.

**{player}:** All right. I'll help make the copies.

**Deng An:** What did I say the cart sounded like when it went over? I can see it, but there's no sound.

**Ruan Qinghe:** A pot rolling down the stairs. You said the thing you hated was that it made you think of supper.

**Deng An:** A pot. Yes. That's what I said.

**Ji Mengyi:** Sit a moment. We can do one name at a time.

**Narrator:** Deng reads until a person across the table answers. Ruan turns the page for him.

## c06_challenge — The Keeper of Erased Names

**Zhao Mingxu:** The woman at the counter waited three days for a quiet night. Did you ask whether she wanted these shelves opened?

**Ji Mengyi:** I did. She wants sleep. She wants the clerk to stop telling her she withdrew her son's complaint.

**Zhao Mingxu:** I can give her one of those things today.

**{player}:** Then ask her which one she came for, and let her take her papers home.

**Zhao Mingxu:** You're close to severing. I can hear how it frightens you. I could take your hand and end that part now.

**Narrator:** He stretches a blank scroll across the door. The rain outside goes silent.

**{player}:** Wait. Is that how it feels?

**Zhao Mingxu:** It can last, if you'll let it.

**Narrator:** You almost give him your hand. From the other side of the scroll, Deng taps twice on the table.

**{player}:** Open the door, Zhao. They'll be waiting for me.

## c06_resolution — What We Carry

**Narrator:** The scroll tears. By the time Deng reaches the public shelves, three people have asked to carry a copy home.

**Deng An:** All the refusals came back through Yan Shouque's emergency office. Same routing clause as the flood orders.

**Ruan Qinghe:** Furnace, rations, raids. We can put the orders in date order now.

**Ji Mengyi:** Leave the receipts where we agreed. We may need witnesses of our own when this reaches the council.

**{player}:** I'll take my copy with yours.

**Deng An:** I kept the first page. The one where I checked off Xu's cart. I could've gone back to look for her sooner.

**Ruan Qinghe:** Bring it, then. And sit down a minute. There's rice left.

**{player}:** You can tell me about the pot again while we eat.

**Narrator:** Outside, the courier for the home Relief Council waits for a second bundle. Deng asks him to wait for a third.

## c07_briefing — The Council's Guest

**Yan Shouque:** When the Pillars went to their anchors, I had six towns asking for the same wagon. Which one of you would like to tell me where it should have gone?

**Ruan Qinghe:** I can tell you where six wagons went last week. Three came through my yard. You charged us for all six.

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

**{player}:** Tell him the clerks can bring their own stools. We need the ledger while there's still something left to count.

**Narrator:** The guard captain shoulders the door shut. The smoke changes color.

## c07_testimony — The Cost of Order

**Ruan Qinghe:** Three wagons marked delivered at my yard. Same wagon numbers on these warehouse receipts. You can ask the drivers.

**Yan Shouque:** How many wagons could you send out this week if I stopped underwriting your roads?

**Ruan Qinghe:** Fewer than I need. Bring that to the hearing too.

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

**Yan Shouque:** And when a dominion refuses to send any, whose name do you put under the order?

**{player}:** Two names, to start with. The people at the door can watch them sign.

**Narrator:** The guards step away from the chair. Yan lays the emergency warrant across his knees, and a ring of ward blades rises.

**Yan Shouque:** Stay and see how many of them come back tomorrow.

**{player}:** I'll be here.

## c07_resolution — A Council That Answers

**Narrator:** The chair is still empty when the stores open. A porter uses the regent's footstool to reach the first shelf.

**Ruan Qinghe:** Each district gets a copy of the count. Two seals on emergency orders, and both signers answer at the public desk.

**{player}:** If my name's already on the new chair, scrape it off.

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

**Gu Wuxiang:** No. I have an accurate record of the time she was made to wait.

**{player}:** Show me the complaints that went with the readings.

**Gu Wuxiang:** They remain in the vault with the plates and the estates of the fallen Pillars. A release request is pending.

**Deng An:** Since when? Bring me the book you use to count the wait.

## c08_expedition — The Record Vault

**Ruan Qinghe:** The petitions and the plates are behind the same inner door. The warden's brought out the purge lamps.

**Deng An:** Your mentor's things are on that inventory. The clerk called the container a Void Relic.

**{player}:** We sent for that after the funeral.

**Deng An:** The regent impounded it. I carried your request back twice. Both times they told me to wait outside.

**Ji Mengyi:** The plates can take the heat. The paper petitions can't.

**{player}:** Take the bags with names on them first. If we get time, I'll look for mine.

**Ruan Qinghe:** I can see it from here. I'll bring it out with the rest.

**Narrator:** A lamp catches. The nearest warden draws a blade and its twin moves a heartbeat later.

## c08_testimony — An Ordinary Letter

**Narrator:** The technique plates carry public examination numbers. In the recovered container there is a folded letter with a tea leaf caught in the crease.

**{mentor}:** {player}, there is money for the roof in the jar with the bad tea. Ruan knows which one. I owe her for two bags of rice.

**{mentor}:** If you've learned enough by now to disagree with me, I should be pleased. Give me a little time if I don't look it.

**{mentor}:** Come and eat here even if you lose your next trial. I meant to say this to your face. We keep talking about the trial instead.

**Narrator:** The rest of the page is blank. You turn it over and find a ring left by a cup.

**{player}:** I thought they'd have left instructions.

**Ruan Qinghe:** They did. There's the roof.

**Deng An:** I can account for every move on Gu's list. The registry was a collection point, the same as the trial halls.

**Ji Mengyi:** I need the plates for the hearing. You can keep the letter in your sleeve if you want.

## c08_challenge — The Unwritten Judge

**Gu Wuxiang:** Your objections have been entered. I can reproduce your technique. I cannot predict when you will decline an order.

**{player}:** Give me one you think I ought to have followed.

**Gu Wuxiang:** Wen Qingshu ordered the lower landing closed. Keeping it closed preserved his stores.

**Ruan Qinghe:** Which part of the record lists the people on the stairs?

**Gu Wuxiang:** It gives the number of households at risk.

**Ruan Qinghe:** Then start with the first name. I'll tell you what happened to them.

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

**{player}:** I think I'll keep this one with me.

**Narrator:** You slide the letter into your sleeve. For the first time since the vault, nobody asks to see it.

## c09_briefing — Eleven Lights

**Narrator:** Eleven distant anchor lights answer the repaired twelfth. Down at the wagons, someone asks for help lifting a wheel.

**{instructor}:** The Pillars can hold the line from our halls. When you cross, look for the lights behind you.

**Deng An:** Xu sent the ropes. Her husband mended this cart himself. He told me to listen for the left wheel.

**Ji Mengyi:** Does it sound wrong?

**Deng An:** He said if I can still hear it, the wheel's still on.

**Ruan Qinghe:** Our stewards have the shelter keys. They asked me how many beds to save for the way back.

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

**Deng An:** I remember how far your voice carried at the mill. It's the same distance here.

**{player}:** Then keep calling to me.

## c09_testimony — Before the Threshold

**Deng An:** There's your anchor roster. Compare it to the four witness towers. We still have to confirm each of them before you cross.

**Ji Mengyi:** The signatures agree. We'll see what they open when you reach the Throne Threshold.

**Nhalira:** The covered way on that route sheet is clear. Follow the rope if you can't see the next person.

**Ruan Qinghe:** You've been rubbing ink off your thumb for a while.

**{player}:** I was thinking about the kitchen. I can't remember if I thanked my mentor for the card.

**Ruan Qinghe:** You didn't have time. They'd have brought that up for years if they could.

**{player}:** Ruan, if it goes wrong in there, get the people out. Leave the wards where they are.

**Deng An:** I've had to write your name on the return list twice now. The ink keeps smudging.

**{player}:** Let it dry this time.

**Narrator:** Four towers stand past the checkpoint. Beyond them, the east passage leads to the Throne Threshold.

## c09_revelation — The Ninth Oath

**Narrator:** The Authenticated Record opens. Twelve impressions agree. Ravak's face appears in the oldest layer, next to an open Rift.

**Narrator:** You watch him cut out his Mortal Heart. Something with a pulse falls through the Rift and lands on the other side as a child.

**Ravak:** When I cut it out, I could go on giving orders after I'd counted the dead. Sovereignty came that night.

**Narrator:** A second memory rises from your Riftmark. You see the same bank from the ground, and your mentor reaching down with a strip of cloth.

**{player}:** Those hands. I knew those hands.

**Ji Mengyi:** Both records show the same riverbank and the same child. The seals hold. In your memory I can see the mark take hold.

**Ravak:** You are the Mortal Heart I left there. How long did it take them to give you a name?

**{player}:** They never told me. Did they know what they were hiding?

**Ji Mengyi:** The sanctuary ward is theirs. They laid it over your signature while the Seal was still new.

**{player}:** You knew where to look. Why couldn't you cross before?

**Ravak:** The Seal kept my power out and your mentor kept your mark quiet. You've brought it to the broken root for me.

**Deng An:** The thirty years came from the fracture. I wrote the figures down from all eleven halls. Nobody was measuring you.

**Narrator:** Your Riftmark pulls toward the throne. Under the pull, you can still feel the ward your mentor left.

**{player}:** Don't call me that again. You can ask me my name.

## c09_choice — The informed choice

**Ravak:** Heaven wears my power down a little at a time. Give back the heart and I'll be strong enough to put every gate under one order.

**{player}:** Including the people trying to get out behind me?

**Ravak:** Especially those people. How many times would you like to go back for them?

**Ruan Qinghe:** I wish your mentor had told you. I don't know what I'd have done at that age either.

**Ji Mengyi:** If you Defy, you'll have to beat him at the throne and again when the throne breaks. Win both and you reach Sovereign with a will of your own.

**Deng An:** If you Bind, the repaired Seal can hold him. You stay at the Half Step. Somebody has to keep the twelfth watch, and that would be you.

**{player}:** And Obey?

**Ji Mengyi:** You let the sanctuary ward go. Ravak takes the heart into himself. After that you won't be able to speak or choose apart from him.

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

**Deng An:** What do I write on the first line?

**Ruan Qinghe:** How many made it across. Then we'll go and look again.

## c09_ending_defy — A Heaven Unowned

**Narrator:** The throne splits. Ravak comes through the wreckage unbound. You withstand the second assault, and his hand goes still.

**Ravak:** I remember taking that heart out.

**{player}:** Do you remember carrying anyone after that?

**Narrator:** He does not answer. With Ravak fallen, you pass into Sovereign as yourself. At the outer wards, the pressure drops.

**Nhalira:** My clans felt his command lift. One of my guards asked if she could come home. I said she could ask again when she got here.

**Ruan Qinghe:** Send her with the next cart. We still need a second clerk at the crossing.

**Deng An:** The council sent an order with nowhere for a second seal. They thought you'd want to sign it yourself.

**{player}:** Give it back. Tell them I'm coming to hear what the second signer thinks.

**Narrator:** Back home, Xiaoman sets a bowl in front of you. It's the one with the crack. Somebody has mended it with a crooked line of glaze.

**{player}:** How much do you think it'll hold now?

**Ruan Qinghe:** Sit down and we'll find out.

## c09_ending_bind — The Last Watch

**Narrator:** You hold Ravak back while the bearers clear the crossing. Then you take the twelfth ward in both hands. The Seal closes around him.

**Ravak:** I can wait longer than you can.

**{player}:** You're going to have to.

**Narrator:** You remain at the Half Step. The ward settles against your palms and stays there as the sky begins to lighten.

**Deng An:** I just walked back from the shelter. There's a way in without stepping over the rope.

**Ruan Qinghe:** Good. Ask the masons to leave room for a stove. We'll need somewhere to put it when the wind changes.

**Ji Mengyi:** And a bench. I can get here once a week if you tell me when your hands start to hurt.

**Nhalira:** We can bring the flour as far as the covered way. One of the old camps is growing barley again.

**{player}:** Bring me a little dirt from there. I want to see what's coming up.

**Narrator:** By evening, someone has set a second bowl beside the ward. For a while Deng eats with you in silence.

## c09_ending_obey — The Sovereign's Vessel

**Narrator:** You repel Ravak's assault at the fixed wards. From the covered way, Deng calls that the last bearer is across.

**Deng An:** Your turn. The rope's still here.

**{player}:** I heard you. Go on a little farther.

**Ruan Qinghe:** We can still set out another bowl. You can still change your mind.

**{player}:** I keep thinking about how many roads we had to open. I don't know if we could do it again. I want to believe he can end it.

**Ji Mengyi:** Then listen to what he's promising before you let go.

**Ravak:** By dawn, each gate will answer when I call.

**Narrator:** You release the sanctuary ward. When Ravak reclaims the heart, the next breath answers a will you can no longer resist.

**Narrator:** By dawn his first order reaches every gate. The relief roads shut until the watch can swear allegiance.

**Deng An:** The new roll came with your name crossed out.

**Ruan Qinghe:** Give me the old one. I've got a copy of the other names in the kitchen.

## ending_breach — The Broken Sky

**Narrator:** At dawn the twelfth anchor goes dark. Before the watch can send a rider, the other lights go out too.

**Deng An:** The east road's gone. I can still see the shelter roof.

**Ruan Qinghe:** Use the list from the inn. If someone answers, bring the people in from their house too.

**Ji Mengyi:** Leave the heavy chests. Get the patients who can walk onto the road first. They'll make room for the carts.

**{player}:** Deng, I need you at the rope.

**Deng An:** I'm here. Call when you've got the other end.

**Narrator:** The sky opens while there are still names left on the list. From the shelter, somebody calls the next one.
