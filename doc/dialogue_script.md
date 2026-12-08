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

**Narrator:** Evening settles over {sect}. Your mentor sets two bowls beside a pot with a badly scorched bottom.

**{mentor}:** Eighteen years, and you still put the rice in before the water.

**{player}:** You said to commit to a decision.

**{mentor}:** I also said to listen when the pot complains.

**Ruan Qinghe:** The kitchen can spare another supper. It cannot spare another pot.

**Deng An:** I brought the gate roster. And a spoon, if that counts as an invitation.

**{mentor}:** Sit down. A table is a poor place to practice guarding a border.

**{player}:** Is that my first cultivation card under your bowl?

**{mentor}:** It is. I wanted you to remember receiving it with dinner, not orders.

**{instructor}:** Captain Duan has moved tonight's evacuation drill to the eastern road.

**{mentor}:** Then we will check the road after we eat. No one should learn the route for the first time in a fire.

**{player}:** And when I pass my first gate?

**{mentor}:** You can cook for me again. We will have water ready.

**Narrator:** The gate bell rings. Its second note breaks in the middle.

## prologue_aftermath — The broken gate

**Narrator:** The eastern gate bursts open. Beyond it, a crack runs through the light of the Twelvefold Seal.

**{mentor}:** The return ward has been cut. {instructor}, take the people through the mill road!

**{player}:** I can hold the gate with you.

**{mentor}:** You cannot bear what is pressing against it. Hold that rope. Give them a path through the smoke.

**Deng An:** There is a cart overturned behind us. I can hear a child.

**{player}:** Ruan, take the rope. Deng, with me!

**Ruan Qinghe:** I have it. Keep calling so we can find you.

**Narrator:** Your mentor takes the broken ward between both hands. The distant pressure drives stone to dust.

**{instructor}:** The fracture has reached every anchor. The remaining Pillars can hold it for thirty years. No longer.

**{player}:** Master! The road is clear. Come back!

**{mentor}:** You left room for them. Good.

**{player}:** We still owe you dinner.

**{mentor}:** Then keep a place for someone who needs it.

**Narrator:** At dawn, the gate closes. Your mentor does not rise. The Great Breach is thirty years away.

## c01_briefing — The Empty Place

**Narrator:** A clean bowl rests before your mentor's empty seat. {instructor} waits at the other side of the hall.

**{instructor}:** I will keep the school open. I cannot take your mentor's place.

**{player}:** Then help me find who opened the gate.

**Ji Mengyi:** After we count the living. Several carts never reached the shelter.

**Ruan Qinghe:** Xu Yunniang and her child are among the missing. Deng saw their cart on the eastern road.

**Deng An:** Captain Duan ordered that road cleared. He knew the alternate route.

**{player}:** He taught me to tie the rescue knots. Why would he abandon it?

**{instructor}:** Find the carts before you decide what his silence means.

**Ji Mengyi:** The remaining Pillars are holding the broken seal. Pull one away and we may lose another gate.

**{player}:** We take the mill road. People first; answers with them.

## c01_expedition — The Last Evacuation

**Ruan Qinghe:** The stranded carts are beyond this barricade. Duan's patrol has turned away every volunteer.

**Deng An:** I still have a courier's badge. Perhaps they will listen.

**{player}:** You have asked twice. Both times they took the names of the people who came with you.

**Ji Mengyi:** Keep the fight at the barricade. I need a clear lane for the injured.

**Deng An:** One guard used to share my watch. I do not want to kill him.

**{player}:** Then give him a way to lower his weapon. We need the road, not his body.

**Ruan Qinghe:** When their formation breaks, I will bring the carts through.

**Narrator:** A patrol signal rises over the barricade. The guards lower their spears.

**Deng An:** They have seen us. I am staying this time.

**{player}:** Stay beside the rope. We open the road together.

## c01_testimony — A Captain's Signature

**Xu Yunniang:** Xiaoman is asleep. She kept asking whether the rope would disappear.

**{player}:** It will be here when she wakes.

**Deng An:** The patrol carried Duan's order. It says no witnesses are to leave the eastern route.

**Ji Mengyi:** This is not an evacuation order. It is a quarantine written after the breach.

**Ruan Qinghe:** There is another page stitched inside: a debt release for the Duan household.

**{player}:** Signed before the gate opened.

**Duan Jinheng:** I asked for one empty passage. They promised there would be no one on it.

**{player}:** You were the evacuation captain. Checking was your duty.

**Duan Jinheng:** You think I have not counted them every night?

**{player}:** Counting does not bring them home. Give us the gate key and the names of the people who paid you.

## c01_challenge — The Broken Spear

**Narrator:** Duan waits at the damaged gate, his spear lashed across the only intact ward key.

**Duan Jinheng:** If I surrender that key, the magistrate will seize my family before sunset.

**{player}:** Your family is in our shelter. Ruan brought them in with everyone else.

**Duan Jinheng:** You expect me to trust that?

**Deng An:** Your little brother still sleeps with his boots on. He says you told him to be ready.

**Duan Jinheng:** I sold a route because I thought I could choose who paid for my mistake.

**{player}:** My mentor held the pressure from the Maw. They did not die because your spear was stronger.

**Duan Jinheng:** Then take it from me. I cannot walk back carrying this.

**{player}:** You can walk back in custody. You will answer to the people on that road.

**Narrator:** Duan plants his broken spear. The ward key flares behind him.

## c01_resolution — Room at the Table

**Narrator:** The broken spear lies beside the gate. Duan gives Deng the ward key and a sealed debt order.

**Duan Jinheng:** Xie Canglan signed it. He keeps the original in the refugee registry.

**Deng An:** I will deliver your statement. I will not leave out what you did.

**Duan Jinheng:** Do not leave out the people who helped me either.

**Ruan Qinghe:** Your family stays under our roof. That is not your pardon.

**Xu Yunniang:** Xiaoman saved a bowl for the person who held the rope.

**{player}:** There are several people she should invite.

**{instructor}:** A foundation must bear more than its owner's weight. You have begun to understand that.

**{player}:** Then our first promise is simple: no one is left outside because they cannot pay.

**Narrator:** With the road secure, you prepare to cross into Foundation. The magistrate's seal waits on the next page.

## c02_briefing — The Unregistered

**Narrator:** At the registry, refugees queue beneath a board charging a fee for every restored name.

**Xie Canglan:** Duan's paper concerns a private debt. Your mentor's negligence remains a public matter.

**{player}:** My mentor died holding a ward someone cut.

**Xie Canglan:** A moving claim. Bring the original registry and perhaps the court will accept it.

**Ruan Qinghe:** Your officers confiscated that registry.

**Xie Canglan:** And until it is recovered, these people have no recognized homes or ration claims.

**Deng An:** A masked court witness is recording everyone's meridians. What does that have to do with their names?

**Xie Canglan:** Security. A proper record prevents dangerous people from passing as refugees.

**Ji Mengyi:** The council cannot annul a dominion's civil register on an accusation. We need its own evidence.

**{player}:** Then we recover the page you are making everyone pay to forget.

## c02_expedition — The Seized Register

**Deng An:** The confiscated register leaves in that convoy. The route ends at a furnace labor office.

**Ruan Qinghe:** There are names in it that I have been feeding for weeks. They are being transferred as unpaid debts.

**Ji Mengyi:** And people in the wagons who are too ill to travel.

**{player}:** What happens if the convoy reaches the next jurisdiction?

**Deng An:** The magistrate can claim the record is no longer his to produce.

**Ruan Qinghe:** Then we stop it here, with witnesses.

**{player}:** Deng, keep the seals intact. Ji, bring the passengers behind us.

**Ji Mengyi:** That works if you draw the escort away from the wagons.

**Narrator:** The escort forms a ring around the clerk's iron document chest.

**{player}:** Break the ring. The chest and the people leave together.

## c02_testimony — Two Copies of the Truth

**Deng An:** The original says the east return ward passed inspection. This later copy says your mentor disabled it.

**Ruan Qinghe:** The later signature was stamped after the funeral.

**{player}:** So Xie changed the cause, then billed the survivors for it.

**Xu Yunniang:** My husband is listed as dead. That is why the clerk would not look for him.

**Ji Mengyi:** This transfer sheet lists the same man as a furnace worker. Both entries earned someone money.

**Deng An:** I found the pressure seal used on Duan's debt order. It matches the registry seal.

**{player}:** Make copies for three dominions. He must not be able to erase one witness and call it settled.

**Ruan Qinghe:** I have innkeepers who will carry them. Quietly, if you want.

**{player}:** Openly. Let the people in the queue know what we found.

**Narrator:** Outside, the masked witness records the testimony without speaking.

## c02_challenge — The Glass Magistrate

**Xie Canglan:** You have dismantled an administration without learning how it feeds a city.

**Ruan Qinghe:** It fed the city twice on paper. The second ration never reached a person.

**Xie Canglan:** A reserve is necessary. Panic empties granaries faster than corruption ever could.

**{player}:** Then show the reserve.

**Xie Canglan:** I will not hand a city's stores to a grieving disciple with a borrowed following.

**Deng An:** The court has your original seals. Your own officers have witnessed the copies.

**Xie Canglan:** Paper cannot remove me from this hall.

**{player}:** No. But it has taken away your right to hide behind it.

**Narrator:** Glass panels rise around the magistrate. Every reflected warrant bears a different charge.

**{player}:** You will face the people whose names you sold.

## c02_resolution — A Name Restored

**Narrator:** The glass warrants shatter. The registry clerks reopen the doors under a witnessed order.

**Ruan Qinghe:** No fees for restored names. Rations follow people, not the debt written beside them.

**Deng An:** Your mentor's inspection has been entered into the public record.

**{player}:** I wanted that to make the empty seat hurt less.

**Ji Mengyi:** Truth does not replace them. It gives us somewhere sound to put the grief.

**Xu Yunniang:** And somewhere to start looking for my husband.

**Ruan Qinghe:** The missing people were sent to Pei Shouyuan's furnaces. We have the transfer lists.

**{player}:** Then we take every name with us.

**Deng An:** I used to carry orders without opening them. I will read these aloud.

**Narrator:** You prepare to enter Crystal Condensation. Beyond the reopened registry, the furnace road continues.

## c03_briefing — The Price of a Pill

**Narrator:** The transfer list leads to a furnace compound. Its wall bears a promise: medicine for every defender.

**Ji Mengyi:** These pills reached my clinic. I signed the receipts.

**Ruan Qinghe:** You did not know where they came from.

**Ji Mengyi:** I know now. That makes the next choice mine.

**Pei Shouyuan:** If you close my furnaces, wounded defenders will die waiting for your conscience to produce medicine.

**{player}:** Let us speak to the workers.

**Pei Shouyuan:** They owe labor under lawful contracts. You have no authority to remove them.

**Deng An:** The contracts name people your magistrate declared dead.

**Xu Yunniang:** My husband's name is there. I am not leaving with another stamped refusal.

**{player}:** We find the workers. Then everyone hears what this medicine costs.

## c03_expedition — The Furnace Road

**Deng An:** The next convoy leaves before dawn. Its escort carries the keys to the workers' restraints.

**Ji Mengyi:** Those restraints draw vitality whenever a prisoner struggles. Do not ask them to run yet.

**{player}:** We draw the escort away and take the keys first.

**Ruan Qinghe:** I have carts and blankets behind the ridge. Enough for everyone on the list.

**Xu Yunniang:** There may be people who never reached the list.

**Ruan Qinghe:** Then we make another journey.

**Ji Mengyi:** I will release the restraints when the escort falls back. Keep the furnace guards occupied.

**Deng An:** Their captain is moving the first wagon. We cannot wait for another warrant.

**{player}:** We have living witnesses in chains. That is enough reason to stand here.

**Narrator:** The escort turns toward you. Behind its formation, the prisoners' lamps burn pale.

## c03_testimony — Years on the Ledger

**Xu Yunniang:** I found him. He knew my voice before he could open his eyes.

**Ji Mengyi:** The restraints are off. I cannot give him back the years they took.

**{player}:** Can he recover?

**Ji Mengyi:** Some strength. Time, food, company. No promise I have the right to make beyond that.

**Deng An:** The ledger counts lifespan as fuel. Each sick worker was replaced with another registry transfer.

**Ruan Qinghe:** Pei knew the cost before the first batch.

**Ji Mengyi:** So did the inspectors. Their marks are on every page.

**{player}:** We keep the medicine already made for the patients who need it. No one else goes into those restraints.

**Ji Mengyi:** And when those supplies run out?

**{player}:** We will have to build something harder than a furnace with a locked door.

## c03_challenge — The Furnace Warden

**Pei Shouyuan:** You freed a hundred workers. My last shipment kept a thousand soldiers on their feet.

**Ji Mengyi:** You made those lives enemies of one another, then called the arithmetic inevitable.

**Pei Shouyuan:** You used my pills. Do not come here wearing clean hands.

**Ji Mengyi:** I have brought my receipts. They will go into the same inquiry as yours.

**{player}:** Unlock the remaining wards and surrender the formula.

**Pei Shouyuan:** Without the borrowed vitality, the formula is too slow. The front will not wait.

**Ruan Qinghe:** Then the front must stop spending people faster than we can save them.

**Narrator:** Pei opens the furnace vents. A guard of burning pill ash rises around him.

**Pei Shouyuan:** If you insist on shutting it down, you will do it through me.

**{player}:** We came to end the chains. We are not leaving them on anyone.

## c03_resolution — Medicine Without Chains

**Narrator:** The extraction wards go dark. Ji inventories the remaining medicine in front of the freed workers.

**Ji Mengyi:** Every patient gets a dose by need. Every worker gets to refuse the rebuilding work.

**Ruan Qinghe:** The relief houses will take the injured. I have already asked the other inns.

**Deng An:** Pei's water accounts point to the lake districts. An emergency order diverted their clean supply here.

**{player}:** We break one cruel bargain and find another holding it up.

**Ji Mengyi:** Then we follow it. But we leave doctors here, not just a proclamation.

**Xu Yunniang:** My husband asked whether he can mend the carts when his hands stop shaking.

**Ruan Qinghe:** Tell him we will ask again when he can say no without fear.

**{player}:** Their years are their own. Our next realm will not be built out of stolen ones.

**Narrator:** You carry the water accounts toward the lake, ready for the Golden Core gate.

## c04_briefing — The Lower Bells

**Ruan Qinghe:** The lakeside shelters have chosen you as relief steward. I said yes only if you agreed.

**{player}:** I can organize boats. I cannot command an army.

**{instructor}:** The elders retain military command. The shelters need someone who answers when they knock.

**Deng An:** Wen Qingshu is closing the lower spillways. The fortress districts will stay dry.

**Ji Mengyi:** The settlements below them will not.

**Wen Qingshu:** The fortress protects the whole shore. Lose it, and a tide takes every district.

**{player}:** Your evacuation map has no route out of the lower wards.

**Wen Qingshu:** I had hours to choose. You have the luxury of judging what survived.

**Ruan Qinghe:** The lower bells are still ringing. Those people are not an outcome yet.

**{player}:** We take the relief boats through before the last spillway closes.

## c04_expedition — The Floodgate Road

**Narrator:** Relief boats crowd the bank below the gatehouse. Armed wardens hold the landing.

**Deng An:** They have the controls and the only dry road to the lower shelters.

**Ruan Qinghe:** Break their blockade and the boat crews can move both ways.

**Ji Mengyi:** I will keep the landing clear. No one jumps into that current wearing armor.

**{player}:** We do not need to hold the whole district. We need one usable crossing.

**Deng An:** The captain says opening it will count as sabotaging the fortress.

**Ruan Qinghe:** Write down my name. I hired the boats.

**Ji Mengyi:** Mine too. I have already moved the clinic.

**{player}:** Stay with the landing. I will take the gatehouse guard.

**Narrator:** The wardens advance before the last boat can reach shore.

## c04_testimony — The Waterline

**Deng An:** The landing is ours. The boat crews are bringing people out under the reopened controls.

**Ruan Qinghe:** The lower shelters are empty. Some of their homes are already underwater.

**Ji Mengyi:** Your Riftmark burned when the old gate ward failed. Let me see it.

**{player}:** It stopped when the pressure eased. Do you know why?

**Ji Mengyi:** No. Rift exposure could do this. So could an old protective ward. I will not turn a guess into a diagnosis.

**Deng An:** There is a second spill route on the original plan. It empties into the regent's grain stores.

**Ruan Qinghe:** So the choice was also houses or stored grain. The families never got to hear that part.

**{player}:** Can the fortress hold if we use it?

**Ji Mengyi:** With the relief crews reinforcing the banks, yes. The stores will be lost.

**{player}:** Then Wen faces the full choice in front of the people who bear it.

## c04_challenge — The Drowned Sage

**Wen Qingshu:** You would drown a season's reserve to save a district we cannot defend.

**Ruan Qinghe:** We brought the district out. We are asking you to stop flooding the next one.

**Wen Qingshu:** And who feeds the survivors through winter?

**{player}:** We carry that debt together. You do not settle it by making people disappear.

**Deng An:** The relief plan has three district seals. The garrison has agreed to hold the banks.

**Wen Qingshu:** Their agreement does not relieve me of responsibility.

**{player}:** Neither does refusing to share it.

**Narrator:** Wen lifts the lake's ward staff. Water climbs the chamber walls and closes the doors.

**Wen Qingshu:** Then show me you can hold a line when the water reaches you.

**{player}:** We have been holding one below your windows.

## c04_resolution — A City for Everyone

**Narrator:** With Wen defeated, the witnessed relief order opens the reserve spillway. The lower bells fall silent.

**Ruan Qinghe:** Everyone on the evacuation lists has a shelter. Now we have to find grain.

**{player}:** Put the ruined stores beside the names of the homes we saved. No triumphant report that hides the cost.

**Ji Mengyi:** Wen is helping the engineers. Under guard, and with the lower districts watching.

**Deng An:** His tide forecasts were altered by the Fangspine campaign office.

**{player}:** Who commands it?

**Deng An:** Lu Hongzhao. The comrade your mentor used to speak of.

**Ruan Qinghe:** He requested the grain that never reached our shelters.

**{player}:** Then we ask him where it went. Being grateful to a hero cannot mean being afraid to question one.

**Narrator:** The relief crews keep their work. You take the altered forecasts toward Nascent Soul and Fangspine Ridge.

## c05_briefing — An Old Comrade

**Lu Hongzhao:** Your mentor once held a pass beside me for six nights. I heard you held a gate.

**{player}:** They held it. I brought people out.

**Lu Hongzhao:** Then keep bringing our people out. I will make sure the beasts cannot follow.

**Deng An:** Your campaign burns camps before they join a tide. Some are flying truce banners.

**Lu Hongzhao:** I have seen white cloth used to hide teeth.

**Ruan Qinghe:** I have seen a uniform used to hide a debt collector. Neither settles who is in this camp.

**Lu Hongzhao:** Your dead would have less patience.

**{player}:** My mentor taught me to check a road before calling it empty.

**Ji Mengyi:** A matriarch named Nhalira has asked to bring witnesses. Let us hear them.

**Lu Hongzhao:** Hear them if you must. My patrols have orders to stop anything crossing the ridge.

## c05_expedition — Under a White Banner

**Deng An:** Nhalira's messengers are at the white stones. A hunting detachment has surrounded them.

**Ruan Qinghe:** They brought grain samples and a map. The hunters took both for a war signal.

**Ji Mengyi:** I treated wounds from Lu's raids. The marks match our weapons.

**{player}:** Can the messengers reach cover if we open a gap?

**Deng An:** Yes. They agreed to keep their weapons sheathed while we approach.

**Ruan Qinghe:** They are trusting us with more than a map.

**{player}:** Then we meet that trust. Keep the witnesses behind the stones.

**Narrator:** A warning arrow strikes the truce banner. The hunting detachment moves to close the gap.

**Ji Mengyi:** I am ready at the crossing. Bring the injured to me, whichever side they come from.

**{player}:** We stop the hunters here.

## c05_testimony — Who Drove the Herds

**Nhalira:** Ravak takes the strong for his tides. Your commander burns the camps where the others hide.

**{player}:** Why bring us grain?

**Nhalira:** Because your lake settlements have hungry children. Because mine need somewhere a patrol will not follow.

**Ruan Qinghe:** We can make a market at the crossing, watched by both sides.

**Deng An:** The herd tracks begin at the burned camps. The attacks pushed them toward the human gates.

**Ji Mengyi:** Lu's reports called those movements a new invasion.

**Nhalira:** Some of my clans have attacked your villages. I will name them. I will not let that make every child a soldier.

**{player}:** Then our agreement names conduct, not blood.

**Ruan Qinghe:** That will anger people who lost family.

**{player}:** They deserve witnesses and answers. We will not buy their silence with another funeral.

## c05_challenge — The Beast Slayer

**Lu Hongzhao:** I buried my daughter after a truce opened our camp. You bring me another banner and call it proof.

**{player}:** I brought survivors, tracks, and your altered reports.

**Lu Hongzhao:** I changed the reports so the council would send enough people to finish this.

**Deng An:** You sent hungry herds toward towns and called the towns evidence that you needed more raids.

**Lu Hongzhao:** I will not leave that work to another generation.

**Ji Mengyi:** Then stop teaching them that every wound needs a new victim.

**Lu Hongzhao:** Your mentor would have stood with me.

**{player}:** They stood beside you once. You do not get to make every later choice in their name.

**Narrator:** Lu unhooks the campaign blade. Behind him, the truce road remains barred.

**{player}:** Open the crossing. Or answer for keeping it closed.

## c05_resolution — The First Safe Crossing

**Narrator:** Lu's blade falls. Human couriers and Maw messengers cross the white stones under the same witnesses.

**Ruan Qinghe:** The first grain carts are going to the lake shelters.

**Nhalira:** And the first human healer has entered my camp without a chain behind her.

**Ji Mengyi:** Two camps, actually. The second needed more bandages.

**Deng An:** Lu kept letters from your mentor. None of them asked him to avenge every loss.

**{player}:** Let him read them while he waits for the hearing.

**Ruan Qinghe:** Several campaign casualty lists have vanished from the public archive.

**Nhalira:** Our names disappeared first. Then yours did.

**{player}:** We will carry both sets to the keeper. No one gets erased to make a victory look clean.

**Narrator:** The ceasefire needs daily work. You leave people you trust at the crossing and turn toward Spirit Severing.

## c06_briefing — The Quiet Offer

**Narrator:** The Whisper Archive has a counter for restored memories and another for memories surrendered.

**Zhao Mingxu:** You brought names from both sides of the war. That is a heavy collection to keep carrying.

**{player}:** We need the casualty rolls Lu's office removed.

**Zhao Mingxu:** I can return them. I can also take away the nights you hear the gate bell.

**Deng An:** What would you want in exchange?

**Zhao Mingxu:** Nothing painful. The loyalties tied to those memories. A clean passage through Spirit Severing.

**Ji Mengyi:** A person can ask for relief without consenting to become someone easier to govern.

**Zhao Mingxu:** I have kept the screams of three wars. Do not mistake exhaustion for cruelty.

**{player}:** Then let the people who made those memories choose what happens to them.

**Zhao Mingxu:** Their requests are sealed in the restricted stacks. Bring them, if you can endure the noise.

## c06_expedition — Pages in the Dark

**Deng An:** The witness pages are in that locked case. The archive wardens are moving it to the erasure room.

**Ruan Qinghe:** Zhao gave us access to the stacks, not permission to keep what we find.

**Ji Mengyi:** The wardens carry blanking seals. If they reach the case, names and statements go together.

**{player}:** Then we take the case before they cross the inner door.

**Deng An:** I have copied the shelf numbers. If the halls shift, follow my chalk marks.

**Ruan Qinghe:** You used to hate opening official packages.

**Deng An:** I still do. Now I know who pays when I leave them closed.

**Narrator:** The wardens lift their seals. The lettering on the nearest shelves begins to thin.

**Ji Mengyi:** I will steady the pages once you break their formation.

**{player}:** Keep the witnesses' voices with the pages. We are taking both out.

## c06_testimony — Say It Again

**Deng An:** The workers refused the memory waivers. Someone changed every refusal into consent.

**Ruan Qinghe:** Here are the lower-district families. Here are Nhalira's missing messengers.

**Ji Mengyi:** And here is my signature on the furnace receipts. Keep that page visible.

**{player}:** It does not make you the person who chained them.

**Ji Mengyi:** It makes me someone who has to explain why I did not ask sooner.

**Deng An:** I can no longer remember the sound of the cart at the gate. Did the ward take it?

**Ruan Qinghe:** You told me it sounded like a pot rolling down stairs. You hated that it made you think of supper.

**Deng An:** Yes. Yes, that was it.

**{player}:** Say the names aloud. We will hold what the archive tried to take from one of us.

**Narrator:** One by one, the recovered pages answer to living voices.

## c06_challenge — The Keeper of Erased Names

**Zhao Mingxu:** You restored the pain and called it justice. What will you do when they ask for quiet again?

**Ji Mengyi:** Listen. Offer care. Let a refusal remain a refusal.

**Zhao Mingxu:** Crossing beyond Spirit Severing means letting something go.

**{player}:** Then I let go of the belief that grief gives you authority over me.

**Zhao Mingxu:** You would carry every attachment into a realm meant to free you?

**{player}:** I can end a command without ending the love someone used to enforce it.

**Deng An:** The pages are copied. Breaking the originals will not end the hearing.

**Narrator:** Zhao draws a blank scroll across the doorway. The room loses the sound of its own rain.

**Zhao Mingxu:** I can still give you one moment without the bell.

**{player}:** I know. You still need my permission.

## c06_resolution — What We Carry

**Narrator:** The blank scroll tears. The recovered testimony remains readable, and the archive doors open.

**Deng An:** The linked orders all pass through Yan Shouque's emergency office.

**Ruan Qinghe:** The registry, furnaces, flood reserves, and raids. Separate hands drawing from the same account.

**Ji Mengyi:** Separate choices, too. No one is excused because a regent rewarded them.

**{player}:** We will present the whole chain. Including what we failed to see.

**Deng An:** I was afraid you would ask me to forget the gate once I became useful.

**{player}:** You were useful when you held the rope. You did not have to become anything else first.

**Ruan Qinghe:** Come eat before we leave. Grief is not improved by an empty stomach.

**{player}:** Keep the names. Share the weight.

**Narrator:** As you prepare for Dao Comprehension, witnesses set out for the Lantern Council.

## c07_briefing — The Council's Guest

**Yan Shouque:** The council appointed me to keep supplies moving while the Pillars held the seal. I did.

**{player}:** And when the numbers failed, your offices made people into numbers that could be removed.

**Yan Shouque:** Your victories have closed a registry, a furnace, a reserve, and a campaign. I inherit the shortages.

**Ruan Qinghe:** We have brought replacement accounts and the people doing the work.

**Yan Shouque:** You have brought a coalition held together by your presence. What happens when you leave?

**Deng An:** Public records. Shared keys. People allowed to challenge an order before it kills them.

**Yan Shouque:** An excellent speech for a calm season.

**{instructor}:** The Pillars cannot leave their anchors to govern every dispute. That never made your emergency powers permanent.

**Yan Shouque:** Then prove I used them for myself.

**{player}:** Open the granary accounts. Let your own stores answer.

## c07_expedition — The Locked Granaries

**Deng An:** The regent's clerk is destroying the duplicate supply ledger. That one links all four emergency accounts.

**Ruan Qinghe:** The storehouse is full. He announced a shortage this morning.

**Ji Mengyi:** Reserve medicine is inside too. Keep the fighting away from the lamp oil.

**{player}:** We need the ledger intact and the stores witnessed.

**Deng An:** The guard commander says council authority ends at this door.

**Ruan Qinghe:** The clerks who helped fill these shelves are waiting outside. They will count with us.

**{player}:** Once the guard falls back, bring them in. No looting, no private seizure.

**Ji Mengyi:** That includes your allies. Hunger does not make a stampede safe.

**Narrator:** The storehouse guard closes ranks while smoke slips beneath the records-room door.

**{player}:** We reach that room before the last account burns.

## c07_testimony — The Cost of Order

**Deng An:** Here is Duan's debt cancellation. Here are the furnace quotas and the payments for altered tide reports.

**Ruan Qinghe:** Each office earned more authority when the emergency grew.

**Yan Shouque:** I rewarded results. I did not dictate every method.

**Ji Mengyi:** You received warnings naming those methods. Your seal denied every inquiry.

**Yan Shouque:** If each dominion had turned on its officers, the war effort would have collapsed.

**{player}:** The war effort was eating the people it claimed to protect.

**Ruan Qinghe:** The coalition has opened its relief accounts to inspection. Will you do the same?

**Yan Shouque:** You would put the realm's survival to a vote?

**{player}:** No. We would stop letting you treat disagreement as treason.

**Narrator:** The witnesses place the unbroken chain of orders before the council's empty anchor seats.

## c07_challenge — The Hollow Regent

**Yan Shouque:** I was a quartermaster when the Pillars went to the seal. Someone had to sit in the chair they left.

**{player}:** You were asked to serve from it.

**Yan Shouque:** A servant who must decide which border gets its last wagon becomes a ruler, whatever the title says.

**Ruan Qinghe:** And a ruler can still be removed.

**Yan Shouque:** Only if someone stronger can keep the roads open afterward.

**Deng An:** The roads have people on them. They are not waiting to be owned.

**Narrator:** Yan draws the emergency warrant into a circle of ward blades. The council guards withdraw from his order.

**Yan Shouque:** They may abandon me. My cultivation is still my own.

**{player}:** So is the choice you make with it.

**Yan Shouque:** Then come take the chair you say no one should possess.

## c07_resolution — A Council That Answers

**Narrator:** The emergency warrant falls in two pieces. The witnesses leave the regent's chair empty.

**Ruan Qinghe:** The dominions will share the store keys. Emergency orders need a second seal and a public account.

**{player}:** Do not give me his permanent authority because I defeated him.

**{instructor}:** The relief councils keep their work. The elders keep military command. Both will answer questions.

**Ji Mengyi:** There will still be shortages. At least now people can see them before they become graves.

**Deng An:** The masked witness has delivered a summons. The tribunal is judging who may take the final route through the seal.

**{player}:** On whose evidence?

**Deng An:** Every public battle record and meridian examination since the breach. Including ours.

**Ruan Qinghe:** Then we will ask who built the witness from those records.

**Narrator:** The road to Void Refinement opens with a hearing still to face.

## c08_briefing — The Masked Witness

**Gu Wuxiang:** I am Gu Wuxiang, tribunal witness and instrument of judgment. Your record is extensive.

**{player}:** You stood at the registry and the relief hearings. Were you watching the people or only my techniques?

**Gu Wuxiang:** Both were recorded. Only one can be reproduced without error.

**Deng An:** That is why you collected the meridian plates.

**Gu Wuxiang:** I was constructed from public examination and combat records. I can test a petitioner's technique without favor.

**Ruan Qinghe:** A technique does not tell you whether its owner was opening a road or closing one.

**Gu Wuxiang:** Intent is disputed. Outcomes can be counted.

**{player}:** So could the furnace's output. Show us the records that trained you.

**Gu Wuxiang:** They remain in the tribunal vault beside the estates of fallen Pillars.

**{player}:** Then we begin with the evidence you have kept out of the hearing.

## c08_expedition — The Record Vault

**Deng An:** The vault wardens have locked the training records and the intercepted petitions in the same chamber.

**Ruan Qinghe:** Your mentor's Void Relic is listed among the impounded estate pieces.

**{player}:** Why was it never returned to the school?

**Deng An:** The regent called it possible evidence. Then every request for release was postponed.

**Ji Mengyi:** The relic can survive the vault's pressure. The paper petitions cannot survive its purge.

**{player}:** We stop the wardens before they clear the chamber.

**Ruan Qinghe:** I will gather the petitions. Deng, take the record plates.

**Deng An:** And you take the relic. You should be the one to open it.

**Narrator:** The vault wardens raise their copying blades. The purge lamps begin to brighten.

**{player}:** Hold the doorway. We bring the whole record back to the hearing.

## c08_testimony — An Ordinary Letter

**Narrator:** The recovered plates list the public trials used to build Gu Wuxiang. The Void Relic holds a folded letter.

**{mentor}:** If you are reading this, I have finally failed to keep my desk in order.

**{mentor}:** Ruan knows which jar holds the good tea. The others are for guests who complain.

**{mentor}:** I hope you have people who tell you when you are being foolish. Listen before you decide they are wrong.

**{mentor}:** You once thought growing stronger would mean never needing help. I hope I taught you better than that.

**{mentor}:** Whatever your rank, eat while the food is warm. Leave room at the table. I was happy to have you at mine.

**{player}:** It is just a letter.

**Ruan Qinghe:** It was always allowed to be.

**Deng An:** These plates account for every move Gu copied. Each one came from a public trial or examination.

**Ji Mengyi:** And this letter proves nothing to a court. You can keep it anyway.

## c08_challenge — The Unwritten Judge

**Gu Wuxiang:** I have accepted the corrected record. Your technique remains reproducible. Your judgment remains inconsistent.

**{player}:** I changed my mind when people showed me what I had missed.

**Gu Wuxiang:** A final guardian must be predictable.

**Ruan Qinghe:** To whom? The people depending on them, or the people giving them orders?

**Gu Wuxiang:** A guardian who refuses command may endanger every life beyond the seal.

**{player}:** A guardian who cannot refuse can be ordered to do the same.

**Narrator:** Gu's stance shifts through techniques copied from your public trials. Every movement has a recorded source.

**Gu Wuxiang:** Then demonstrate the judgment no record can settle.

**{player}:** I will answer for my choices. I will not surrender them in advance.

**Narrator:** The tribunal circle closes. Beyond it, your companions keep the corrected record open.

## c08_resolution — Permission to Refuse

**Gu Wuxiang:** The test is concluded. I can record your refusal. I cannot declare it an error merely because it was not commanded.

**Deng An:** Will the tribunal release the route?

**Gu Wuxiang:** Yes. And the Twelvefold witness wards. Their original compact can be read only at the source it binds.

**Ji Mengyi:** At Ravak's throne.

**Gu Wuxiang:** The wards compare all twelve founding seals. A substituted record will fail the comparison.

**{player}:** Then we bring a record he cannot simply rewrite.

**Ruan Qinghe:** And people he cannot pretend were never there.

**{instructor}:** The eleven remaining Pillars will hold their anchors. You carry the repaired twelfth ward.

**{player}:** I will carry my mentor's letter too. It can be useful without being a weapon.

**Narrator:** At the Ascension threshold, the final route opens. The Great Breach still draws nearer.

## c09_briefing — Eleven Lights

**Narrator:** Eleven distant anchor lights answer the repaired twelfth ward. The Pillars remain at their stations.

**{instructor}:** We can hold the route while you cross. We cannot march away from the anchors beside you.

**Ruan Qinghe:** The relief houses have their own stewards now. They will keep working when we leave.

**Deng An:** Xu Yunniang sent new ropes. Her husband mended the carts that brought the ward bearers.

**Ji Mengyi:** I have left the clinic accounts open, including the furnace receipts.

**Nhalira:** My clans will guard the return path. No one who comes back unarmed is to be hunted.

**{player}:** You have all made lives that do not depend on me standing in the room.

**Ruan Qinghe:** That was the point. We still want you in the room.

**Deng An:** The tribunal wards are ready. First we have to carry them past the throne's outer guard.

**{player}:** Then we make a road home before we make our last advance.

## c09_expedition — The Last Approach

**Deng An:** The witness wards must reach the inner boundary intact. The throne guard is striking at their bearers.

**Ji Mengyi:** Their attack is keeping the ward formation from settling. We cannot read anything under this pressure.

**{player}:** I will hold the guard here. Move the wards into the sheltered channel.

**Ruan Qinghe:** The return crews are staying with us. I have counted every bearer twice.

**Nhalira:** Ravak's guard will try to scatter the line. Keep your people where they can hear one another.

**Deng An:** We learned that at the first gate.

**{player}:** Call the names. If someone falls, close the space around them.

**Ji Mengyi:** And let the healer decide whether a person can stand. Courage is not a diagnosis.

**Narrator:** The throne guard advances. Behind you, twelve ward lights begin to find their places.

**{player}:** They need time to settle. We give them that time.

## c09_testimony — Before the Threshold

**Narrator:** The outer guard is driven back. The witness wards stand in the same order as the original Twelvefold Seal.

**Deng An:** All twelve signatures match the tribunal record. The comparison will open at the throne.

**Ji Mengyi:** The wards can verify what is shown there. They cannot promise we will like the answer.

**Ruan Qinghe:** You have gone quiet.

**{player}:** I keep thinking about the first supper. How ordinary the room was before the bell.

**Ruan Qinghe:** It was ordinary afterward too. We still had to wash the bowls.

**Nhalira:** There are people on both sides of this boundary who want another ordinary evening.

**{player}:** Then whatever happens inside, get the ward bearers back to them.

**Deng An:** You are on my return list too.

**Narrator:** At Late Ascension, the final threshold can be crossed. Beyond it waits Ravak, the Myriad Beast God.

## c09_revelation — The Ninth Oath

**Narrator:** At the throne, all twelve witness wards agree. An unaltered record opens between Ravak and your Riftmark.

**Narrator:** It shows Ravak cutting out his Mortal Heart. Cast through a Rift, the living heart takes the form of an infant.

**Ravak:** I removed mercy and fear to reach Sovereign. I believed what I discarded would cease to matter.

**Narrator:** The heart's oldest memory answers the record: your mentor finding the infant and hiding its signature beneath a sanctuary ward.

**{player}:** The infant was me.

**Ravak:** You are my discarded Mortal Heart. Every year you lived apart was a defect I intend to correct.

**Ji Mengyi:** The original seals and the memory agree. This is not his claim alone.

**{player}:** My mentor knew. All that time, they knew.

**Ruan Qinghe:** Yes. And the life you lived with us is still a life. He cannot make it disappear by naming where it began.

**{player}:** Why could you not take me before now?

**Ravak:** The seal barred my Sovereign signature. Your mentor concealed yours. Here, at the broken root of the seal, neither can keep us apart.

**Deng An:** The thirty years measured the fracture. You did not set that clock by being alive.

**Narrator:** The sanctuary ward still protects your separate will. It can be broken, sustained, or willingly released.

**{player}:** You cast this heart away. The person who grew around it does not belong to you.

## c09_choice — The informed choice

**Ravak:** Without the Mortal Heart, Heaven's judgment is wearing my Sovereignty away. Yield it, and my rule becomes whole.

**{player}:** My mentor should have told me.

**Ruan Qinghe:** Yes. Loving you did not make that silence right. The choice belongs to you now.

**Ji Mengyi:** The sanctuary ward protects your will. It does not decide what you must do with it.

**Nhalira:** Defy him, and you must break the throne's power, then face Ravak unbound.

**Ji Mengyi:** If you win both confrontations, you can cross into an independent Sovereignty. Failure gives him the opening he wants.

**Deng An:** Bind him, and the repaired seal can hold. You remain at the Half Step and keep the last watch.

**Ruan Qinghe:** Obey, and he reclaims the heart. Your independent will ends beneath his. There is no promise of freedom in that bargain.

**Ravak:** I will crush the witness wards and anyone still sheltering behind them. No court will bind me again.

**{player}:** Then you face me while the last bearers leave. Whatever I choose, they get their road.

**Deng An:** The wards are fixed. We need time to bring the last bearer back through.

**Ruan Qinghe:** I will not choose for you. I will remember that you were allowed to.

**Narrator:** Ravak gathers his power against the ward line. Every path begins by resisting that assault.

**Narrator:** The sanctuary ward holds for one final decision. No oath has yet been sworn.

## c09_resolution — The World After

**Narrator:** The final oath has been witnessed. Its consequences pass beyond the throne into the lives of the people who reached it.

**Deng An:** The record will include the road, the wards, and the people who carried them.

**Ji Mengyi:** Include the people who could not walk it.

**Nhalira:** And those who were once counted only as enemies.

**Ruan Qinghe:** I will keep the empty place at the table. It can mean waiting, remembering, or making room.

**Deng An:** Do we call the account a victory?

**Ruan Qinghe:** We tell what happened. Let the people living with it decide what comes next.

**Narrator:** The story of the ninth oath enters the record beside the names that made it possible.

## c09_ending_defy — A Heaven Unowned

**Narrator:** The throne breaks. You withstand Ravak's unbound power and end the second confrontation without yielding your will.

**Ravak:** That heart was mine.

**{player}:** It became a life you did not live.

**Narrator:** Ravak falls. Heaven's pressure passes through a will that has learned to answer for its choices. You stand as Sovereign.

**Nhalira:** My clans are free of his command. That does not make our neighbors trust us.

**Ruan Qinghe:** Then we keep the crossing open tomorrow. Peace will need people at work.

**Deng An:** The council asks what authority you claim over Tianxu.

**{player}:** None that the people cannot question. I did not come here to inherit his chair.

**Ji Mengyi:** Good. I would hate to discover that treating a Sovereign requires filling out another warrant.

**Narrator:** Back at the school, there is water in the pot before the rice. Someone has left room at the table.

## c09_ending_bind — The Last Watch

**Narrator:** You turn Ravak's assault aside and hold the repaired twelfth ward in place. The Twelvefold Seal closes around him.

**Ravak:** You choose a prison beside mine.

**{player}:** I choose the people beyond it. You do not get to name that choice for me.

**Narrator:** The final threshold remains a Half Step away. Your power stays with the seal, and the last watch begins.

**Deng An:** I have drawn up the return route. Not an evacuation route this time. A visiting route.

**Ruan Qinghe:** There will be a kitchen by the outer ward. You are not being excused from supper.

**Ji Mengyi:** Or from examinations. Holding a seal is not a treatment plan.

**Nhalira:** My people will keep the far crossing. No clan owes you worship for it.

**{player}:** Good. Send news instead. Tell me what grows where the camps burned.

**Narrator:** The watch is long. It is not empty. Along the ward line, other lights answer yours.

## c09_ending_obey — The Sovereign's Vessel

**Narrator:** You repel Ravak's assault long enough for the last ward bearers to withdraw. The return road clears.

**Deng An:** Everyone is through. Come back with us.

**{player}:** Keep going. Keep the names.

**Ruan Qinghe:** You do not owe him this because he made part of you.

**{player}:** I know. I am afraid of the next war. I am choosing the certainty he offers, and I know its price.

**Ji Mengyi:** Then let the record say we asked you to stay.

**Narrator:** You release the sanctuary ward. Ravak takes the Mortal Heart into his rule, and your separate voice begins to vanish.

**Ravak:** At last, no will within me refuses.

**Narrator:** A familiar hand closes under another command. The promised certainty reaches Tianxu as an order to submit.

**Narrator:** Far from the throne, your companions preserve your name. Ravak possesses the heart; he cannot make their memories call this freedom.

## ending_breach — The Broken Sky

**Narrator:** The thirtieth year reaches its limit before the final preparations are complete. The Twelvefold Seal begins to fail.

**Deng An:** The eastern anchors are dark. The roads on my old map are gone.

**Ruan Qinghe:** Then use the shelter lists. Call the places where someone is still answering.

**Ji Mengyi:** The wounded go first. Anyone who can walk carries something for someone who cannot.

**{player}:** I will hold this crossing while you move.

**Deng An:** I am staying at the rope.

**Narrator:** The last anchor breaks. Above Tianxu, the Great Breach opens across a sky no ward can close.

**Narrator:** There is no final answer in the falling light. Only names being called, and people trying to bring one another home.
