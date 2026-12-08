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

**Narrator:** It's your eighteenth birthday. At {sect}, the teacher who raised you sets two bowls on the table.

**{mentor}:** I was going to let you cook by yourself today. Then I smelled the rice. Here, let me take the cracked bowl.

**{player}:** I put it at your place because I thought you'd finally throw it away.

**{mentor}:** On what you earn? Put your finger over the crack and pass me the rice.

**Ruan Qinghe:** Set out a third bowl. Deng's been standing at the door waiting for someone to invite him.

**Deng An:** I'm watching the Rift Gate tonight. I only came to drop off the watch list.

**{mentor}:** You're on duty with a spoon in your sleeve, Deng. Sit.

**{player}:** There's a card under my bowl. Is this really my first cultivation card?

**{mentor}:** You've earned it. Tomorrow I'll show you how to use it.

**{instructor}:** Captain Duan changed the escape route in case the gate opens. He picked the east road, and no one else signed off on it.

**{mentor}:** Leave the list with me. I'll walk the new route after supper.

**{player}:** I was going to make you a proper supper. The rice was fine until I went looking for you.

**{mentor}:** I like the burnt part. Here, scrape it into mine.

**Narrator:** The Rift Gate connects your school to the Hollow Maw. Its alarm bell rings once, then cuts off. Everyone at the table stands up.

## prologue_aftermath — The broken gate

**Narrator:** You run outside. The Rift Gate is open, and smoke from the Hollow Maw pours into the street. A cart tips over in the rush to escape.

**{mentor}:** Someone cut the magic that keeps the gate shut. I'll hold it as long as I can. {instructor}, lead everyone to the mill!

**{player}:** I can see the mill from here. We can both make it. Come with me. Please.

**{mentor}:** If I let go, the gate opens wider. Take the rope, {player}. Tie it along the road so people can follow it through the smoke.

**Deng An:** There’s a child under the cart. I can hear her, but I can't see the wheel.

**{player}:** Ruan, take my end. Deng, call to her again.

**Ruan Qinghe:** I've got the rope. Go help Deng. I'll keep it tight so the others can find the road.

**Narrator:** You and Deng lift the cart off a girl named Xiaoman. Her mother, Xu Yunniang, picks her up and carries her toward the mill.

**Narrator:** By dawn the gate shuts. When you go back, your mentor is still gripping the stone. Holding back the gate has cost them their life.

**Narrator:** You try to lift them. Their hands are cold. You tuck one inside your coat before the instructor comes to help.

**{instructor}:** Let me help. The eleven other Pillars sent word. This gate is shut for now, but the magic that keeps all our gates safe has cracked.

**{player}:** The Twelvefold Seal keeps Ravak and his army of beasts in the Hollow Maw. How long before it breaks?

**{instructor}:** Thirty years, if the other Pillars stay at their posts. When the seal breaks, every Rift Gate could open. We call that the Great Breach.

**Narrator:** Back in the kitchen the burnt rice is still in your mentor's bowl. When the instructor asks you to come to the Pillar Hall, you take the bowl.

## c01_briefing — The Empty Place

**Narrator:** At the Pillar Hall, {instructor} checks the list of people who fled the gate. Your mentor's handwriting stops halfway down the page.

**{player}:** Did you find out who cut the ward?

**{instructor}:** I'm still looking. Right now we have three missing carts. The list says they reached the Relief Shelter, but nobody there saw them.

**Ji Mengyi:** I treat everyone who comes in. I can tell you who's in a bed. I can't tell you what happened to the people who never made it here.

**Ruan Qinghe:** Xu was on one of those carts with Xiaoman, the girl you pulled out. They were last seen near the mill.

**Deng An:** I marked the carts as safe. Duan said his patrol would bring them in. Everyone wanted news, and I wanted to tell somebody yes.

**{player}:** I came past that tally on my way back. I saw your mark and kept walking, Deng.

**Deng An:** I know. You put your hand on my shoulder. I've been trying to tell you since.

**{instructor}:** I'll keep the hall open. Take the Relief Shelter's east exit. If the road's clear, there should be tracks all the way to the mill.

**{player}:** Bring the list so we know who to look for. We can talk about what happened after we find Xiaoman.

## c01_expedition — The Last Evacuation

**Deng An:** That's Xu's cart behind the fence. I recognize the broken shaft. Duan's patrol is holding the missing families here.

**Ruan Qinghe:** Can they hear us?

**Deng An:** The guards won't let me close enough to call to them. They even wrote down the names of the last two people who came looking.

**{player}:** Who's standing at the bridge?

**Deng An:** My old watch partner. He let me use his coat for a pillow for two winters. Look at him trying not to see me.

**Ji Mengyi:** If you walk over there alone, they'll keep you too. I need the bridge clear so I can get the injured back to the shelter.

**Ruan Qinghe:** I'll get my cart up close. If anyone asks who sent it, you give them my name, Deng. You've signed enough today.

**Narrator:** Across the bridge, a guard turns his spear around and pushes a hand back through the fence.

**{player}:** Stay where the drivers can see you, Deng. I'll get the patrol off the bridge.

## c01_testimony — A Captain's Signature

**Xu Yunniang:** She fell asleep holding the rope. I couldn't get it out of her fist, so I cut her a piece.

**Deng An:** This order tells Duan's patrol to hold everyone who saw the gate break. That's why they fenced people in here.

**Ji Mengyi:** He signed it the next day. The families spent the whole night waiting for help. Then he sent guards to keep them from leaving.

**Ruan Qinghe:** There's another sheet sewn to the order. It's a promise from Needlegate: cancel Duan's family debt in exchange for access to the east road.

**{player}:** The date on that one is before the breach.

**Deng An:** Look at the date. The magistrate made that deal before the gate broke. Duan gave someone a way to reach the ward.

**Xu Yunniang:** They kept asking who cut the ward. I kept seeing your hands under that wheel. I'm sorry. I know you came for a different answer.

**{player}:** I'd come all this way just to hear she slept. Where did Duan go when the patrol left?

**Deng An:** At the damaged gate. He's still carrying the key we need to fix the ward.

**Ruan Qinghe:** Keep these papers here. If he asks to see them, he can come where everyone else had to come.

## c01_challenge — The Broken Spear

**Narrator:** Duan waits beyond the mill bridge. The ward key is tied to his belt with the same knot he taught you.

**Duan Jinheng:** I let someone through to the ward. I checked half the road the night before. They swore no one would be on it. I wanted that to be true.

**{player}:** If it had been me on watch you'd have dragged me out of bed to walk the other half.

**Duan Jinheng:** Yes. I would have.

**{player}:** After the gate broke, you could have sent help. Why did you order your patrol to lock the families up?

**Duan Jinheng:** Xie threatened to put the debt back if people talked. My brother would've had to work it off in the furnaces.

**Deng An:** Your brother's safe. Ruan brought him to the shelter. He fell asleep in his boots because you told him to be ready to run.

**Duan Jinheng:** He had the sense to go there? I thought he'd still be at the house waiting for me.

**{player}:** He did wait. Ruan went and got him. Come back with us. I want him to hear this from you while he's still got a brother to be angry with.

**Narrator:** Duan closes his hand over the key. For a moment he looks down the road home. Then he levels his spear.

## c01_resolution — Room at the Table

**Narrator:** After the fight, Duan gives up the key. At the shelter, Deng opens a fresh page so Duan can tell everyone what he did.

**Duan Jinheng:** Xie Canglan, the magistrate in Needlegate, canceled our debt. The original agreement is in his Refugee Registry.

**Deng An:** Start when you're ready. If you say something ugly I'll leave it in. You can watch me do it.

**Duan Jinheng:** My brother can stay here while you do this?

**Ruan Qinghe:** He's eaten. I'll find him somewhere to sleep without those boots.

**Xu Yunniang:** Xiaoman put out a bowl for you. She put one out for Deng, too. She'll wake up if you move them.

**{player}:** I can sit with Xiaoman. If he sits down beside me I'm going to have to get up.

**Ruan Qinghe:** Then sit by the stove. I'll be between you. Here, hold this so I can move my chair.

**{instructor}:** I'll have the watch take care of the repaired gate. When you're ready, take Duan's statement to the Refugee Registry in Needlegate.

**Narrator:** You leave Duan's statement drying by the stove. In the margin, Deng has written the address of the Needlegate registry.

## c02_briefing — The Unregistered

**Narrator:** At Needlegate's Refugee Registry, a clerk sends a woman to the back of the line. Without her name on the list, she can't collect food.

**Ruan Qinghe:** She was at my inn the night of the breach. You can put down my name if you need someone to vouch.

**Xie Canglan:** She needs to pay the fee before I put her name back. Those are the rules.

**{player}:** This report says my mentor cut the ward. I know that little hook on the last stroke. Where did you get their signature?

**Xie Canglan:** The report was damaged. If you think my copy is wrong, bring me the original. Then I'll hear you.

**Ruan Qinghe:** You seized the original yourself.

**Xie Canglan:** The transfer is entered in the public book. You're welcome to make a request in the usual way.

**Deng An:** That man in the mask keeps asking people in the food line to put their wrists on a metal plate.

**Ji Mengyi:** He's measuring how magic moves through their bodies. My patients think he needs that to give them food.

**{player}:** Deng, find out where Xie sent the original report. Ruan, see if that woman has eaten.

## c02_expedition — The Seized Register

**Deng An:** The first wagon has the chest with the original report. The rest are taking people to work at the furnaces.

**Ruan Qinghe:** That woman paid me with a hairpin. I slipped it back in her bag. Now someone's written my room charge into her debt.

**Ji Mengyi:** Two in the rear wagon can't sit upright.

**{player}:** What if we let the wagons go and ask for the report when they get there?

**Deng An:** Then Xie can tell the hearing the original belongs to another office. He's done it before.

**Ji Mengyi:** I'll open the rear wagon when the escort moves. Keep their spears away from it.

**Narrator:** The clerk lifts the chest by its chain. A woman in the wagon reaches for the step and the driver kicks her hand away.

**{player}:** Deng, get the chest before they take it away. Keep the wax seal whole so Xie can't say we changed anything inside.

## c02_testimony — Two Copies of the Truth

**Xu Yunniang:** Once more, please. Xiaoman used to ask where her father was and after a while she stopped. I thought that meant she understood.

**Deng An:** One list says your husband is dead. The other says he was sent to the furnaces. Same name, same village, same age.

**Ji Mengyi:** The wagon left after they put him on the list of the dead. He could still be alive in Cinderhold.

**{player}:** What did they change in the inspection?

**Deng An:** Your mentor signed to say the ward was safe at noon. Someone copied that signature onto a false report after the funeral.

**Ruan Qinghe:** The false report has Xie's seal. His office used the same stamp on the deal with Duan.

**{player}:** I want to take it home. I know we need it here. Who'll make sure we get a copy this time?

**Ruan Qinghe:** I know three innkeepers who'll carry them. They'll ask whether to hide them.

**Xu Yunniang:** Put my copy up where everyone can see it. The next person who comes looking for family should know to check both lists.

**Narrator:** The masked witness turns his plate over. Its rim bears a serial number, the kind stamped on entrance examinations.

## c02_challenge — The Glass Magistrate

**Xie Canglan:** I kept extra grain so the city could eat this winter. Run an inn for a few years and you start thinking you know how to feed a city.

**Ruan Qinghe:** You counted some families twice and took a sack of grain from them for each entry. Where are the extra sacks?

**Xie Canglan:** My officers will bring the accounts when the city is secure.

**Deng An:** Two of your officers have already signed the copies. They'd like to be paid before winter too.

**{player}:** Read the date aloud. My mentor was already buried when your clerk added that line. I carried the coffin myself.

**Xie Canglan:** If I admit the report is false, everyone I've turned away since the gate broke will ask me to open their case again.

**Ruan Qinghe:** They're already through the door. Look up.

**Narrator:** Xie raises a wall of glass between the witnesses and the bench. One reflection still shows the old inspection.

**Xie Canglan:** This hearing is adjourned.

**{player}:** The clerk's still here. So am I.

## c02_resolution — A Name Restored

**Narrator:** With Xie defeated, the registry opens its doors again. A woman brings a stool for the next person in line.

**Ruan Qinghe:** Put up a sign. From now on, people can get their names back on the list without paying.

**Deng An:** The clerk is putting the real report back in the book. Now everyone can see your mentor didn't cut the ward. Do you want to watch him stamp it?

**{player}:** Would you? All morning I've wanted to hear him admit it. Now everybody's looking at me and I just want to go outside.

**Xu Yunniang:** Walk with me, then. At Cinderhold, if they say my husband's dead, will you stay till I can ask to see him? Last time I just went home.

**Ji Mengyi:** I'll come. My clinic has been getting shipments from those furnaces.

**Ruan Qinghe:** Give me the wagon list. I'll send word ahead so there's a bed if we find him.

**Deng An:** I'll read the rest of the names to the people outside. Give me a hand if I get one wrong.

## c03_briefing — The Price of a Pill

**Narrator:** Outside the clinic in Cinderhold, a wagon rattles past. It came from Needlegate with another group sent to work at the furnaces.

**Ji Mengyi:** The wagon has the same stamp as the medicine in my cupboard. I signed for every delivery.

**Ruan Qinghe:** Who sent the invoices?

**Ji Mengyi:** Pei. I'd hear that wagon and tell the mothers in the waiting room they could stop worrying. Sometimes they'd kiss my hands.

**Xu Yunniang:** Doctor, which door do I knock on? I've spent so long asking where he is. Now I'm scared of what they'll tell me if they open it.

**Pei Shouyuan:** The people on those wagons are here to work off their debts. My workers won't open their door to you.

**{player}:** Show her where he signed.

**Pei Shouyuan:** The registry sent me those workers. As far as I'm concerned, they agreed to the work.

**Deng An:** We did. They had him down as dead.

**Ji Mengyi:** Ruan, the next wagon may already be loaded. Find out which way it leaves.

## c03_expedition — The Furnace Road

**Ruan Qinghe:** The last wagon's still being loaded. I brought two empty carts and all the blankets the clinic could spare.

**Xu Yunniang:** How many people were on your sheet?

**Ruan Qinghe:** Forty. I nearly brought a third cart and then I thought how foolish I'd look coming back with three empty ones. I wish I'd brought it.

**Ji Mengyi:** Those cuffs burn if anyone pulls against them. Tell the prisoners to sit still. I'll unlock them when we get the keys.

**Deng An:** The overseer has the keys at his hip. He's signaling the driver.

**{player}:** Can you hold the first cart here?

**Ruan Qinghe:** I'll stand in the ruts. The drivers will know who I am.

**Narrator:** The overseer waves the wagon on. When it stops, he comes to see who is in the road.

**{player}:** Ji, get to the back of the wagon. I'll keep him looking this way.

## c03_testimony — Years on the Ledger

**Narrator:** You bring the freed workers to the clinic. Xu finds her husband among them. He tires before she can finish telling him about home.

**Xu Yunniang:** He asked how tall Xiaoman was. I held my hand up here. When he asked again I said, “I just told you.” He apologized to me.

**Ji Mengyi:** Here. Put your chair where he can see you when he wakes up. How tall is she now?

**Xu Yunniang:** To my shoulder. He was still carrying her on his hip when they took him.

**{player}:** How much can he get back?

**Ji Mengyi:** Some strength, if we can get him eating. The furnace took years from his life. I can't give those back.

**Deng An:** The ledger shows how Pei made his medicine. That column is the years he took from each worker. This is how many doses he got.

**Ruan Qinghe:** Pei signed the first page. The inspectors signed all the way down. They saw what he was doing.

**Ji Mengyi:** There's my signature. I recognize that blot. I had a little boy on my knee while I signed. He went home well.

**{player}:** Yes. A girl at the clinic needs one of those pills tonight. Her father will thank me again. This time I have to tell him how it was made.

**Ji Mengyi:** Yes. There's a girl at the clinic who's due her next dose tonight. Her father will thank me again. This time I have to tell him where it came from.

**Xu Yunniang:** Tell him after she's had it. If you'd put that choice in front of me with my girl sick in bed, I'd have hated you for asking.

## c03_challenge — The Furnace Warden

**Pei Shouyuan:** How many of my pills do you have left, Doctor?

**Ji Mengyi:** Enough for the sickest patients to last the week.

**Pei Shouyuan:** And when you run out? The soldiers on the wall will be the first to die if there are no more pills.

**Ji Mengyi:** You can make the pills without the furnace. Give me the old recipe. I'll tell the families how long a batch will take.

**Pei Shouyuan:** I tried the slow formula before you opened your clinic. The orders doubled and the alchemists stayed the same.

**{player}:** Did the first man you put in the furnace know how many years it would take from him?

**Pei Shouyuan:** He wanted to know if his son would still owe us. I said no. I remember because I had to send for somebody who could strike the debt.

**Narrator:** Ji lays her receipts beside the ledger. Pei reaches for the furnace control and the vents open.

**Ji Mengyi:** He's opening the furnace to start it again. Get him away from the controls and I'll shut it down.

## c03_resolution — Medicine Without Chains

**Narrator:** The furnace goes quiet. Behind the clinic doors, Ji counts doses with a freed worker watching every mark she makes.

**Ruan Qinghe:** The other inns can take anyone who doesn't need a clinic bed. I'll send for more blankets.

**Xu Yunniang:** He asked what a bed here costs. When I said nothing he started looking for a cart to mend. At home I'd have put a tool in his hand.

**Ji Mengyi:** Then bring him one to hold if he wants it. I'll tell him myself he's got the bed for as long as he needs it.

**Deng An:** Here's where Pei got his cooling water. Wen ordered Springmere to shut the gates that drain the lower streets and send the water here.

**{player}:** To keep this furnace running?

**Deng An:** Yes. There's a second order with the same stamp. It sends Springmere's grain away too.

**Ruan Qinghe:** I know the woman who runs the Springmere boats. If the sluices are closing, I'll send her a message now.

**{player}:** Ask her how high the water is. If shutting those gates flooded the streets, we'll need boats.

## c04_briefing — The Lower Bells

**Narrator:** At the Lakeside Relief Post, wet shoes line the wall. Someone has stuffed the smallest pairs with dry grass.

**Ruan Qinghe:** The boat crews want you to lead the rescue. The soldiers keep turning them away from the flooded streets.

**{player}:** I'll lead the crews. Who can give orders to the soldiers?

**Ruan Qinghe:** They've been rowing since last night. One of them came to me shaking so hard I had to tie her coat. She wants to know who can call the soldiers off.

**{instructor}:** I can speak to the elders. They command the soldiers. What do you need them to know?

**Deng An:** Wen shut the gates that drain the low streets. Now the road to his fortress is dry and families below it are ringing bells for help.

**Wen Qingshu:** If that fortress floods, the next wave could drown the whole shore. Look at the water levels on my map.

**{player}:** Show me the lower roads on your map.

**Narrator:** Wen spreads the map. Its bottom edge stops at the fortress wall.

**Ruan Qinghe:** Deng, go to the spillway gatehouse. Find out how many people are still waiting for boats.

## c04_expedition — The Floodgate Road

**Deng An:** The boat crews can get to the lower streets if we open this landing. The warden has locked it from the dry side.

**Ji Mengyi:** I can set up at the top of the steps. Anyone who falls in comes to me before they get back in a boat.

**Ruan Qinghe:** Can the crews hear me from the gatehouse?

**Deng An:** The captain says they'll be charged with sabotaging the fortress if they land.

**Ruan Qinghe:** I hired the crews. If the captain wants someone to blame for opening the landing, give him my name.

**{player}:** Get everyone off the steps first. They'll be looking our way when the gate opens.

**Narrator:** The oars go quiet one boat at a time. Above the landing, the warden draws the gate chain up behind him.

**Deng An:** He's pulled up the chain. We have to get past him to open the landing. There won't be another dry way in.

## c04_testimony — The Waterline

**Deng An:** The first boats are back. One crew went up to a second floor and came down with five people.

**Ruan Qinghe:** Some are asking if they can go home. Can we use the old channel to drain the streets?

**Ji Mengyi:** Let me see your wrist. The mark lit up when the magic holding the floodgate failed.

**{player}:** It felt like I'd touched the gate again. For a second I thought if I turned my head they'd still be standing beside me.

**Ji Mengyi:** Your skin feels cool. The Rift might have left that mark, or some old protection did. Tell me if it happens away from a gate.

**Deng An:** The old map shows a channel that drains the streets. It empties into the basin where the regent built his grain stores.

**{player}:** So if we open that channel, we save the streets without flooding the fortress?

**Ji Mengyi:** If the soldiers shore up the banks, yes. The water would soak the grain. There's no time to move it.

**Ruan Qinghe:** I'll get someone from the lower streets and someone from the garrison. Wen can tell both of them where he wants the water to go.

## c04_challenge — The Drowned Sage

**Wen Qingshu:** I know where the old channel leads. I signed the order to put the regent's grain there.

**Ruan Qinghe:** Did the people who built those stores know what was under them?

**Wen Qingshu:** They knew the grain had to stay near the garrison. Do you know how much is down there?

**Deng An:** The soldiers agreed to shore up the banks. The crews will count every sack we lose so we know how much flour we need.

**{player}:** There's still water rising at people's doors. We've brought some out. We haven't been able to reach them all.

**Wen Qingshu:** My first winter here a woman asked me how much husk she could grind into flour before it hurt her children. What shall I tell her this winter?

**{player}:** I don't know. We can look for flour together, Wen. Right now those people need the water to go down. Please open the old channel.

**Narrator:** Wen grips the staff instead. Lake water climbs the platform steps one tread at a time.

**Wen Qingshu:** My sister lives on the lower terrace. You think I haven't heard that bell? I hear it every time you stop talking.

## c04_resolution — A City for Everyone

**Narrator:** After the fight, the crews open the old channel. Water drains out of the streets. Split sacks of grain wash up along the banks.

**Ruan Qinghe:** Everyone on the boat lists has a bed. I need a second page for the people who came out on their own.

**Ji Mengyi:** Wen asked which boat brought his sister in. I couldn't tell him. He's back under guard helping the engineers hold the other gate.

**Deng An:** I found two reports on the beast tides in Wen's office. The newer one lists attacks the older one never mentions. It came from Fangspine.

**{player}:** Who signed for those figures?

**Deng An:** Lu Hongzhao. Your mentor wrote to him when the first pass was taken.

**Ruan Qinghe:** Lu also signed for grain that never reached us. After the flood we need to know where all those sacks went.

**{player}:** Give me the wagon numbers. I'll follow them to Lu's office in Titangate.

**Narrator:** You leave the gate keys with the boat crews. Tomorrow they'll use the landing to bring in whatever flour they can find.

## c05_briefing — An Old Comrade

**Lu Hongzhao:** Your mentor used to take the first watch with me. Never could sleep while somebody else was standing it.

**{player}:** Did they talk much on watch? Sorry. That's got nothing to do with why I'm here. Springmere's missing grain and your office signed for it.

**Lu Hongzhao:** I sent that grain to feed my soldiers. They're the reason the beasts haven't reached Springmere.

**Deng An:** Your report says you burned the camps to stop an attack. The dates show your soldiers went in first. Some camps had white flags up.

**Lu Hongzhao:** A white flag means they'll come in peace. I believed that once, when I let a group into my own camp. We can talk about the grain.

**Ruan Qinghe:** We will. And Ji has a message from people at the white stones.

**Ji Mengyi:** Their leader, Nhalira, sent witnesses and grain. Her messengers want to meet us at the white stones under a flag of truce.

**Lu Hongzhao:** My patrols have standing orders. They see a track cross the ridge, they follow it.

**{player}:** Then we'd better get to the white stones before they do.

## c05_expedition — Under a White Banner

**Ji Mengyi:** Two messengers at the white stones. The one kneeling has an arrow through his sleeve. I can't see his arm.

**Deng An:** Lu's soldiers took their list of supplies. They said the names on it were some kind of secret signal.

**Ruan Qinghe:** Is the grain still there?

**Deng An:** One sack. They cut it open to check for weapons.

**{player}:** Will the messengers move if we open the crossing?

**Ji Mengyi:** Let me go first. He keeps trying to show us his hands. I want him to see mine empty when I come up to him.

**Narrator:** An arrow takes the bottom corner off the white cloth. The kneeling messenger folds his free hand over the stone to get up.

**{player}:** I'll draw off Lu's soldiers. Ji, go to the messengers as soon as their side of the road is clear.

## c05_testimony — Who Drove the Herds

**Nhalira:** Those hoofprints leave my burned camp. The drag marks are where we carried the ones who couldn't keep up.

**Deng An:** Lu's report says the herds were coming from here to attack us. Look at the tracks. They ran toward the human gates after his soldiers set the fires.

**Nhalira:** Ravak took fighters from us. After that we slept where we could keep our children out of reach of both armies.

**{player}:** You have good reason to be angry with us. Why send grain to Springmere?

**Nhalira:** We have spare barley. Springmere has fever medicine. My youngest needs some, and so does the boy who stole a sack from me last winter.

**Ruan Qinghe:** Two wagons of supplies each way. People from both sides check the loads so nobody can claim they're full of weapons.

**Ji Mengyi:** Some of my patients will ask who attacked their village.

**Nhalira:** Ask them which village. If I know who did it I'll tell them. Some are men whose mothers will come to my door about it afterwards.

**{player}:** Will you say all of this in front of Lu?

**Nhalira:** Yes. First I'm going to see if my messenger can move his fingers.

## c05_challenge — The Beast Slayer

**Lu Hongzhao:** My daughter took broth to men who came under a white flag. She came back for another spoon. I was washing it when they killed her.

**{player}:** Were either of those messengers there?

**Lu Hongzhao:** I don't know. I was so sure I'd know their faces if I saw them again. I couldn't pick one out now.

**Deng An:** You could see which way the herds ran. You drew the arrows the other way to make it look like the camps started the attack.

**Lu Hongzhao:** The council sent troops when I told them an attack was coming. I needed those troops to stay on the ridge.

**Ji Mengyi:** The next report will say who fired first at the crossing. I pulled the arrow out myself.

**Lu Hongzhao:** Your mentor would've known what I meant to prevent.

**{player}:** I wish I could ask them. You got to know them before I was born. Please don't spend the last thing you know about them on winning this argument.

**Narrator:** Lu slides the bar across the refuge entrance. His hand stays on the wood until the blade in his other hand stops shaking.

**Lu Hongzhao:** If you want that crossing, you'll have to open it yourself.

## c05_resolution — The First Safe Crossing

**Narrator:** After Lu falls, the two sides agree to stop fighting on the road. At the white stones, their clerks argue over the weight of a sack.

**Ruan Qinghe:** Let them weigh it again. When both have signed, the grain can head for Springmere.

**Nhalira:** The boy at the crossing asks if Ji can come tomorrow. He wants his mother to see him move his hand.

**Ji Mengyi:** I'll go when the carts go. I used most of my clean bandages in his camp.

**Deng An:** Lu wanted these letters back. Your mentor's hand is on every one.

**{player}:** Let him have the letters. I want to read every one. That's exactly why I shouldn't open them. Keep the reports for the inquiry.

**Nhalira:** The Whisper Archive keeps lists of people who died. We sent them our list. Look what came back. Every name was rubbed out.

**Ruan Qinghe:** They did the same to the list of our dead. Take both originals and ask the keeper who erased them.

**{player}:** Tell the keeper we're coming with both. I want to see where he files them.

## c06_briefing — The Quiet Offer

**Narrator:** The Whisper Archive keeps the official records. In one line, people look up names. In the other, they ask for help forgetting painful things.

**Zhao Mingxu:** I can find the lists of the dead from Fangspine. Your courier asked about our other service.

**Deng An:** I asked about a chair. I never said I wanted treatment. Do you tell everybody who comes in what the last person asked you?

**Zhao Mingxu:** You both hear the gate bell in your sleep. I can take away part of the memory so it stops waking you.

**{player}:** Would I still remember the person who was there with me? My mentor?

**Zhao Mingxu:** It can soften the good parts too. A man came back because he'd forgotten what his wife sounded like when she was cross. He missed that.

**Ji Mengyi:** Can someone ask you to stop halfway through?

**Narrator:** Zhao puts a form on the counter asking permission to change your memory. The space for a witness is already signed.

**{player}:** Show me the forms from Fangspine. Did the people who brought you those names agree to have them erased?

**Zhao Mingxu:** The restricted stacks are through the inner door. People seldom ask for their papers back.

## c06_expedition — Pages in the Dark

**Ruan Qinghe:** They're taking the box with the Fangspine records into the room where they erase them. We have to get there first.

**Deng An:** I copied the shelf marks. If the lamps go out, the chalk'll still be here.

**Ji Mengyi:** The guards can erase writing with those strips on their wrists. Stay back if one of them takes hold of your sleeve.

**{player}:** Will the pages survive if we get it out of the room?

**Ji Mengyi:** I'll take it as soon as you clear the door. Let me be the one to open it.

**Ruan Qinghe:** Deng, come back a step. You were staring at the case.

**Deng An:** I wrote it myself. Look, there's chalk on my thumb. Could you tell me what I was supposed to do next without making me guess?

**Narrator:** A guard lifts his wrist. As the letters on the nearest shelf fade, Deng struggles to remember why he came.

**{player}:** Ruan, stay with Deng. I'll stop the guards so Ji can get the box out.

## c06_testimony — Say It Again

**Deng An:** This copy says a woman dropped her complaint. On the original she put her thumbprint by the words “I do not agree.”

**Ruan Qinghe:** Someone turned her refusal into permission. They did the same to the forms that came with the Fangspine lists.

**Ji Mengyi:** Here's my furnace receipt. Put it with the complaints. The patients who got those doses should be able to find it, too.

**{player}:** All right. I'll help make the copies.

**Deng An:** What did I say the cart sounded like when it went over? I can see it, but there's no sound.

**Ruan Qinghe:** A pot going downstairs. You said you were hungry for half a second when you heard it. You made me promise never to tell.

**Deng An:** That's something I'd say. I know that's something I'd say. Why does it sound like a story you told me about somebody else?

**Ji Mengyi:** Deng, you can put it down. If you want to keep reading I'll sit here. Either way, give me half that bench.

**Narrator:** Deng reads until a person across the table answers. Ruan turns the page for him.

## c06_challenge — The Keeper of Erased Names

**Zhao Mingxu:** The woman at the counter came to me because she couldn't sleep. Did you ask if she wanted everyone reading her complaint?

**Ji Mengyi:** I did. She wants sleep. She wants the clerk to stop telling her she withdrew her son's complaint.

**Zhao Mingxu:** I can give her one of those things today.

**{player}:** Give her the choice yourself, Zhao. And let her keep her own papers so she can decide what happens to them.

**Zhao Mingxu:** You're close to reaching Spirit Severing. I can hurry it along. Give me your hand and I'll take away the memory that frightens you most.

**Narrator:** Zhao draws a scroll across the doorway. You stop hearing the rain. For a moment you can't remember why the gate bell scares you.

**{player}:** My jaw's stopped hurting. I didn't know I was holding it so tight. Deng, can you still hear me?

**Zhao Mingxu:** It can last, if you'll let it.

**Narrator:** You almost give him your hand. From the other side of the scroll, Deng taps twice on the table.

**{player}:** Take it down, please. I miss my mentor. I want to be able to remember why.

## c06_resolution — What We Carry

**Narrator:** When Zhao falls, his scroll tears. The witnesses can read their original complaints and take copies home.

**Deng An:** Yan Shouque's office sent every refusal back to Zhao to be changed. The same office sent the orders that flooded Springmere.

**Ruan Qinghe:** Yan's name keeps coming up. We have his orders for the medicine, the grain, and the raids. Let's lay them out by date for the council.

**Ji Mengyi:** Leave the receipts where we agreed. We may need witnesses of our own when this reaches the council.

**{player}:** I'll take my copy with yours.

**Deng An:** I nearly gave Zhao the page with my mark by Xu's cart. For a minute I thought it would be enough if you remembered what I'd done.

**Ruan Qinghe:** Bring it, then. And sit down a minute. There's rice left.

**{player}:** I was angry enough to want you to carry it forever. I didn't know what that meant till I saw you trying to remember.

**Narrator:** Outside, a courier waits to take the papers to the Relief Council at your home hall. Deng adds the page with his own name on it.

## c07_briefing — The Council's Guest

**Narrator:** The Relief Council hears your case against Regent Yan Shouque. The Pillars put Yan in charge of emergency supplies when they took up the watch.

**Yan Shouque:** When the Pillars went to their anchors, I had six towns asking for the same wagon. Which one of you would like to tell me where it should have gone?

**Ruan Qinghe:** I borrowed my sister's wedding money to pay those drivers. You charged me for six wagons. Only three came through my yard.

**Yan Shouque:** You have carts today because I put down money when nobody would lend it.

**{player}:** We brought receipts from the towns you charged. They paid for food and medicine they never got.

**Yan Shouque:** You've lost a furnace, damaged a grain reserve and given supplies to people across the Maw. I still have a front to feed.

**Ji Mengyi:** So do I. The wall clinic has half a cupboard, and apparently you've already sent them enough to fill it twice.

**{instructor}:** The Pillars asked you to keep the roads open. They can still read what you signed.

**Yan Shouque:** Then bring the original accounts. I want to see the storehouse book that says where all those wagons went.

**Deng An:** Ruan, the clerk just left by the supply road. He was holding the ledger we came for.

## c07_expedition — The Locked Granaries

**Deng An:** The clerk took the storehouse book through that door. Now there's smoke under it. We need to get him out before it spreads.

**Ruan Qinghe:** Those sacks have Springmere marks. Yan told us this morning there wasn't a sack left to send.

**Ji Mengyi:** There are medicine crates beside the oil. Get the door clear and I'll move them inside the courtyard.

**{player}:** Who can count the sacks without getting blamed for taking them?

**Ruan Qinghe:** Two workers who loaded this store are outside. They can count the supplies and sign the list together.

**Deng An:** The council gave us an order to search the store, but the guard captain won't let us past the door.

**{player}:** My eyes are starting to sting out here. How long's that clerk been breathing it in there? Get everyone clear of the door.

**Narrator:** The guard captain shoulders the door shut. The smoke changes color.

## c07_testimony — The Cost of Order

**Ruan Qinghe:** We saved the book. Here are the wagons Yan says reached my inn. The numbers match the wagons that unloaded at his private store.

**Yan Shouque:** How many wagons could you send out this week if I stopped paying to keep those roads open?

**Ruan Qinghe:** Two. Maybe three if my sister lends to me again. I haven't told the drivers yet. Yes, put that in the hearing too.

**Deng An:** Your office paid Duan's debt, ordered Pei to make more pills, and paid for the false reports Lu used to get more troops.

**Yan Shouque:** I paid for an open road, an armed garrison and medicine at the front.

**Ji Mengyi:** Someone warned you Pei was taking years from prisoners' lives. Here's the note you sent back. You told Pei to keep making pills.

**Narrator:** Yan reaches for one of the orders. The clerk turns it around so he can read it without taking it.

**{player}:** Ruan put her own accounts on the table so everyone could check them. Will you let the council check the rest of yours?

**Yan Shouque:** Bring the order to the council pavilion. I'll give them my answer there.

## c07_challenge — The Hollow Regent

**Yan Shouque:** Do you remember where you were the first night the gates failed?

**{player}:** At the mill.

**Yan Shouque:** I was at a desk with a pen that didn't write. I sent the last grain wagon out with my blood on the order.

**Ruan Qinghe:** Give up the storehouse keys, Yan. The council can take charge of the food. You can stay and tell us where the next wagon needs to go.

**Yan Shouque:** You'd let me stay? Ruan, I used to come to your kitchen because it was the only place nobody asked me to sign anything.

**Ruan Qinghe:** You can eat there tomorrow. You can even have your old seat. Hand over the keys while I still mean it.

**{player}:** Yan, if you give her the keys now, everyone here will see you do it. No one's going to say we took them off you.

**Narrator:** I had six people outside my door before breakfast every day. When that chair's empty, see who gets up early enough to hear the first one.

**Yan Shouque:** I used to have six people outside my door before breakfast. When that chair's empty, see who gets up early enough to take the first complaint.

**{player}:** I'll come early. If they're asking where their flour went, I'd like you there with me. They're owed an answer from both of us.

## c07_resolution — A Council That Answers

**Narrator:** The chair is still empty when the stores open. A porter uses the regent's footstool to reach the first shelf.

**Ruan Qinghe:** Every town gets a copy of the supply count. From now on, two people must sign an emergency order. Anyone can ask them why they signed.

**{player}:** I wanted Yan out of that chair. I don't want to be the only one with the keys either. Give them to the new council.

**{instructor}:** The elders need someone to tell them where the troops are needed. The shopkeepers can ask us in the open from now on.

**Ji Mengyi:** Tell the wall clinic the real count. They'll have patients waiting for the delivery you announced yesterday.

**Deng An:** The masked man from Needlegate left a summons. His court wants to test who can be trusted to go through the Seal and face Ravak.

**{player}:** What does his court know about how we fight?

**Deng An:** His list includes every public trial and fight it has recorded. Look, the number from my test is here too.

**Ruan Qinghe:** Then let's ask why he took those readings in a food line. We should see what he wrote down before he judges anybody.

## c08_briefing — The Masked Witness

**Gu Wuxiang:** I am Gu Wuxiang, judge of the Unwritten Tribunal. At the Needlegate hearing, you kept your left hand closed. Why is it open now?

**{player}:** I remember you. What happened to the people whose wrists you put on that plate?

**Gu Wuxiang:** Their complaints went into the vault. The readings I took of their magic went into the public record.

**Deng An:** They thought they were waiting for rations.

**Gu Wuxiang:** The court built me to learn from those readings and from recorded fights. I can copy any move I can find in the record, including yours.

**Ruan Qinghe:** Can the register tell you why the woman ahead of us was sent to the back of the queue?

**Gu Wuxiang:** No. I counted her twice. She stood in the queue, lifted a child onto her hip and went to the back. I thought it was a second claim.

**{player}:** Show me the complaints that went with the readings.

**Gu Wuxiang:** They are in the vault with the plates and the belongings of your dead mentor. The clerk has not approved a request to take them out.

**Deng An:** Since when? Bring me the book you use to count the wait.

## c08_expedition — The Record Vault

**Ruan Qinghe:** The complaints and plates are behind that door. The guards are lighting lamps to burn the records before we can read them.

**Deng An:** Your mentor's belongings are on the list. They're in a container here called a Void Relic.

**{player}:** We sent for that after the funeral.

**Deng An:** Yan ordered the clerk to keep it here. I carried your request back twice. Both times they told me to wait outside.

**Ji Mengyi:** The metal plates can stand the heat. Get the paper complaints out first or we'll lose them.

**{player}:** Take the bags with names first. If I go looking for mine I'm going to spend the whole time on my knees in there.

**Ruan Qinghe:** I know the knot on that bag. Leave it to me. When we get outside you can be the one to open it.

**Narrator:** A lamp catches. The nearest warden draws a blade and its twin moves a heartbeat later.

## c08_testimony — An Ordinary Letter

**Narrator:** You find the same exam numbers on the metal plates as on Gu's list of moves. Inside your mentor's bag, you find a letter in their handwriting.

**Narrator:** There's a tea leaf caught in the fold. You take it out and begin to read your mentor's words.

**{mentor}:** {player}, if a tile comes loose there's roof money in the bad tea. Don't use your own. I've seen what you call a repair.

**{mentor}:** I heard you telling Ruan you'd eat in town if you lost the trial. I was just outside the door. I should have come in.

**{mentor}:** Come home for supper however it goes. I can see how you've got the idea you have to earn your place here. That one's on me.

**Narrator:** The rest of the page is blank. You turn it over and find a ring left by a cup.

**{player}:** I did eat in town that night. I sat there for an hour hoping they'd come and get me. I'd have come back if I'd known they'd heard me.

**Ruan Qinghe:** They kept lifting the lid off the rice. I was cross with them for letting the steam out. I could go back and kick myself.

**{player}:** Wait a minute before you take the plates. I want to read it again while I can still hear how they'd say it.

**Deng An:** Gu learned our moves from these plates. The people in the food line gave him readings the same way we did in the trial halls.

**Ji Mengyi:** I need the plates for the hearing. You can keep the letter in your sleeve if you want.

## c08_challenge — The Unwritten Judge

**Gu Wuxiang:** I can copy your moves. I cannot trust you to follow an order. If I let you through the Seal, will you do as the court asks?

**{player}:** Give me one you think I ought to have followed.

**Gu Wuxiang:** Wen ordered you to keep the landing shut. Following that order would have protected the grain stores.

**Ruan Qinghe:** Can you find the people he left on the flooded steps in your record?

**Gu Wuxiang:** It gives the number of households at risk.

**Ruan Qinghe:** One mother handed me her son. He was so scared he called me Mum all the way across. I'll tell you their names if you'll write them down.

**Narrator:** Gu opens his hand in the stance you used at the landing. A mark under his thumb matches the number Deng read from the plate.

**Gu Wuxiang:** Before you can face Ravak, you must pass my test. Let me see what you do when I use your own moves against you.

**{player}:** All right. Put down that I asked you to read the names first.

## c08_resolution — Permission to Refuse

**Gu Wuxiang:** I recorded that you broke Wen's order. I also recorded that opening the landing saved lives. I have no reason to hold that choice against you.

**Deng An:** Can the clerk let it stand that way?

**Gu Wuxiang:** Yes. You passed the trial. The clerk will open the route and give you the witness wards to take to Ravak's throne.

**Ji Mengyi:** What do we do with the witness wards once we get there?

**Gu Wuxiang:** They'll open the original record of how the Seal was made. It takes all twelve Pillars' marks to prove you're seeing the real record.

**{instructor}:** Eleven Pillars have to stay at their posts to hold the Seal. Take the repaired twelfth ward to the Outer Witness Line near our Pillar Hall.

**Ruan Qinghe:** I'll be at the sign. Leave the heavy crates for the carts.

**{player}:** This one's light. Here, feel it. All that time we spent asking for it and you can hardly tell there's anything in the bag.

**Narrator:** You slide the letter into your sleeve. For the first time since the vault, nobody asks to see it.

## c09_briefing — Eleven Lights

**Narrator:** At the Outer Witness Line, eleven lights shine back in answer to your repaired ward. Each light shows a Pillar still holding part of the Seal.

**{instructor}:** The Pillars will hold the Seal while you cross into the Maw. Get to Ravak's throne before he can break it.

**Deng An:** Xu sent the ropes. Her husband mended this cart himself. He told me to listen for the left wheel.

**Ji Mengyi:** Does it sound wrong?

**Deng An:** He said if I can still hear it, the wheel's still on.

**Ruan Qinghe:** They asked how many beds to save on the way back. I gave them the whole count. I couldn't bring myself to knock a single one off.

**Nhalira:** My clans will watch the covered road. Tell the bearers to leave their weapons sheathed when they come through.

**{player}:** Once we get those wards into place, can everyone who carried them get out safely?

**Deng An:** Yes, if we clear the road first. Ravak's guard has been chasing off anyone who gets close to the place where the wards go.

**{player}:** Show me where they come down. Let's give the wagons a chance to get past.

## c09_expedition — The Last Approach

**Deng An:** The guard is coming for the wagons again. The lead driver's stopped just short of the outer anchor.

**Nhalira:** They'll try to drive us off the path. Keep somebody where the driver can see them.

**Ruan Qinghe:** That's me. Deng, can you and Ji move the wards one at a time?

**Ji Mengyi:** Once the guard is looking elsewhere, we'll set the wards into their stone holders. They stay there when we leave.

**{player}:** I'll keep Ravak's guard on this side of the wagon. Call to the driver when the road opens.

**Narrator:** The left wheel squeals once and stops. Beyond it something much heavier has come onto the road.

**Deng An:** At the mill I couldn't see past my own hand. I knew where to put my feet because you kept talking. Can you do that again?

**{player}:** I'll try. If I run out of things to say, tell me about the wheel.

## c09_testimony — Before the Threshold

**Deng An:** The wards are in place. Take the list and check all four witness towers. We need every tower ready before you cross.

**Ji Mengyi:** The marks on this list match the ones Gu gave us. Check them at the towers and the wards can open the record at the Throne Threshold.

**Nhalira:** The covered road is clear for anyone coming back. If you lose sight of the next person, use the rope to find your way.

**Ruan Qinghe:** You've been rubbing ink off your thumb for a while.

**{player}:** Did I thank them for that birthday card? I can remember the rice catching and Deng hiding his spoon. I can't remember saying thank you.

**Ruan Qinghe:** I don't remember either. I remember the look on your face when you turned it over. They leaned halfway across me to see it.

**{player}:** Ruan, if it goes wrong in there, get the people out. Leave the wards where they are.

**Deng An:** I've had to write your name on the return list twice now. The ink keeps smudging.

**{player}:** Leave my name there, Deng. It does me good to think somebody's expecting me back.

**Narrator:** Check the four towers past the checkpoint. Once you've checked them all, the east passage takes you to the Throne Threshold.

## c09_revelation — The Ninth Oath

**Narrator:** At the Throne Threshold, all twelve marks match. The witness wards show you what happened at a Rift Gate eighteen years ago.

**Narrator:** You see Ravak cut out his Mortal Heart and cast it through the gate. On the other side, it takes the shape of a baby.

**Ravak:** I cut away the part of me that could feel fear or pity. That night I became a Sovereign, strong enough to command armies of beasts.

**Narrator:** The mark on your wrist shows you a second memory. You see that same gate from the baby's eyes. Your mentor reaches down to pick you up.

**{player}:** I know that thumb. I bit it once, when they pulled a thorn out of my foot. They let me think the scar was mine for years.

**Ji Mengyi:** Both memories show the same moment. The mark on your wrist matches the magic on the baby. That baby was you.

**Ravak:** You grew up from the Mortal Heart I threw away. How long did it take that teacher of yours to give you a name?

**{player}:** All those times I asked where they found me. They must have gone over that answer alone before I was old enough to ask.

**Ji Mengyi:** Your mentor put a ward on you as a baby. It hid your mark from Ravak and kept his will from taking over yours.

**{player}:** So the Seal kept him on this side of the gate, and my mentor's ward kept him from finding me?

**Ravak:** Yes. And now you've walked right up to my throne. I can feel the heart even through that ward.

**Deng An:** The thirty years were about how long the cracked Seal could hold. We got the same warning from all eleven Pillars.

**Narrator:** Your wrist pulls toward the throne. Your mentor's ward still holds. You can pull back when Ravak reaches for you.

**{player}:** They did give me a name. Everybody who came across that road knows it. If you want me to turn around when you call, ask one of them.

## c09_choice — The informed choice

**Ravak:** My power is fading. Give me the heart and I'll be strong enough to take control of every Rift Gate.

**{player}:** Including the people trying to get out behind me?

**Ravak:** Especially them. You know the sound of somebody calling from the far bank after you've put the boat away. I can spare you hearing it again.

**Ruan Qinghe:** I want to tell you to come home with us. I know I'm asking you to risk everything either way. Tell us what you need.

**Ji Mengyi:** If you Defy him, you must win twice. He'll fight again after his throne breaks. Beat him both times and you'll become a Sovereign yourself.

**Deng An:** If you Bind him, you trap him behind the Seal. You stay at the Half Step and take your mentor's place at the twelfth post. I'll visit.

**{player}:** And if I Obey? Ji, look at me when you say it. I need to hear it from someone who knows me.

**Ji Mengyi:** If you Obey, you give him the heart. He'll control what you do and say. I could call your name and you couldn't even turn around.

**Ravak:** Your friends are still on the road behind you. Choose whatever you like. I'll attack the wards before they can get away.

**Deng An:** The wards are fixed in place. Two people are still on the road. Hold him here until I call back that they're safe.

**{player}:** Go. Whichever oath I choose, I'll fight him first to give you time to reach the other side.

**Narrator:** The chamber floor shifts toward the throne. For a moment, the sound is almost the gate bell.

## c09_resolution — The World After

**Narrator:** The people who carried the wards reach the far side of the crossing. The lamps along the rope have nearly burned out.

**Deng An:** I can count the people from here. Can someone at the far end check my list?

**Ji Mengyi:** Count the ones we brought back through the clinic as well. They always get left off the list.

**Nhalira:** My people are waiting on that bank. I'll send their count over with yours.

**Ruan Qinghe:** The kitchen's open. Anybody who gets in from the road tonight can have whatever's left.

**Deng An:** Will you check my count? The second time I got one more. I think I keep counting the person I want to see.

**Ruan Qinghe:** Give it here. You take the lamp and go down to the bank with Nhalira. I can check a sheet all by myself.

## c09_ending_defy — A Heaven Unowned

**Narrator:** The throne breaks. Ravak gets back up and attacks again. This time, when he falls, his hand goes still.

**Ravak:** I remember what it felt like to be afraid. It's been so long.

**{player}:** I was afraid too. At the gate, I wanted my teacher to run with me. I didn't want to be the one left behind.

**Narrator:** Ravak dies. You reach the Sovereign realm with your own will. The fight is over, and the gates stop shaking.

**Nhalira:** When his hold broke one of my guards asked permission to go home. I started to give it. Then we both stood there laughing like fools.

**Ruan Qinghe:** Send her with the next cart. We still need a second clerk at the crossing.

**Deng An:** The council sent you an order. There's a space for only one name because they thought you'd want to sign it yourself.

**{player}:** Give it back. Tell them I'm coming to hear what the second signer thinks.

**Narrator:** Back home, Xiaoman sets a bowl in front of you. It's the one with the crack. Somebody has mended it with a crooked line of glaze.

**{player}:** I used to keep a finger over that spot. Look, my hand still does it. Who mended it?

**Ruan Qinghe:** Xiaoman. Three tries. She's been dying to see whether it holds, so for pity's sake let her pour.

## c09_ending_bind — The Last Watch

**Narrator:** You hold Ravak back until everyone is across. Then you take hold of the twelfth ward and close the Seal around him.

**Ravak:** I can wait longer than you can.

**{player}:** Maybe. Today you're staying on that side. And I'm staying here.

**Narrator:** You stay at the Half Step and take your mentor's place as the twelfth Pillar. Keeping watch here is your part of holding the Seal shut.

**Deng An:** I just walked back from the shelter. There's a way in without stepping over the rope.

**Ruan Qinghe:** Good. Ask the masons to leave room for a stove. We'll need somewhere to put it when the wind changes.

**Ji Mengyi:** Give me one hand at a time. I can wrap them while you hold on. Tomorrow we'll work out how you're going to wash your face.

**Nhalira:** We can bring the flour as far as the covered way. One of the old camps is growing barley again.

**{player}:** Would one of you stay until I'm asleep? All day I've been thinking of things to ask for so nobody would go yet.

**Narrator:** Deng pulls his bench up against yours. Later you wake to a cold bowl against your knee and his head heavy on your shoulder.

## c09_ending_obey — The Sovereign's Vessel

**Narrator:** You fight Ravak back from the wards. From the covered road, Deng calls that the last person who helped place them is safe.

**Deng An:** Your turn. The rope's still here.

**{player}:** I heard. I've got the end in my hand. I'm going to put it down now. Please don't come back for it.

**Ruan Qinghe:** You still have a way out. I'm keeping a bed at the shelter for you. I want you to come home and use it.

**{player}:** At the mill I went back for one voice and heard another farther in. I'm so tired, Ruan. I want to believe he can keep the gates shut for good.

**Ji Mengyi:** Then listen to what he's promising before you let go.

**Ravak:** By dawn, each gate will answer when I call.

**Narrator:** You let your mentor's protection go. Ravak takes the heart. When Deng calls your name again, you try to turn. Ravak keeps you facing the throne.

**Narrator:** By dawn, the roads are closed. Ravak will open them only when the guards promise to serve him.

**Deng An:** The new roll came with your name crossed out. I started to copy it. I got halfway through the stroke before I saw what I was doing.

**Ruan Qinghe:** Bring me both rolls, Deng. When Xiaoman asks what happened at the crossing, I want her to have a page with that name still on it.

## ending_breach — The Broken Sky

**Narrator:** The Seal gives out at dawn. The last light goes dark, and the Rift Gates open. Beasts are already coming through.

**Deng An:** The east road's gone. I can still see the shelter roof.

**Ruan Qinghe:** Use the list from the inn. If someone answers, bring the people in from their house too.

**Ji Mengyi:** Leave the heavy chests. Get the patients who can walk onto the road first. They'll make room for the carts.

**{player}:** Deng? I thought I had the other end but the rope just keeps coming. Say something so I know where you are.

**Deng An:** Here. You can hear me, then? Good. I'll keep talking. There's a step down just past my voice.

**Narrator:** The sky tears open over the shelter. There are still people missing. Someone calls the next name on the list.
