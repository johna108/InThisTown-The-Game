# Episode 01: Thursday Jars

**Logline:** *In this town, nobody ever yells—because whenever you get mad, scared, or jealous, you breathe it into a mason jar and leave it on the curb for the Thursday truck.*  
**Tone:** Dual-Ending (Gneef-style Reversal main route + Kip-style Dark Inheritance secret route + Conformity fail)  
**Target Playtime:** ~7–9 minutes (4 distinct Acts + 30s Playable Epilogue)  
**Core Mechanic Identity:** Emotion-Jar Alchemy & Label Pranks (Act I) → Acoustic Decoy Stealth & Investigation (Act II) → Moving-Truck Crate Balance Stealth (Act III) → Surge-Control Valve Struggle + Playable Epilogue (Act IV)  
**Setting Anchor:** Kitchen & Maple Street → Neighbors' Yards & Night Mart → Moving Milk Truck → Harbor Pier Icehouse  

---

## 1. The Rule, The Object & Depth Hooks

- **Central Object / Ritual:** Clear glass **Mason Jars** with two-click brass screw lids. Exhaling into an open jar traps one raw emotion as swirling colored vapor (**Ember-Red** = anger, **Cold Violet** = dread, **Pale Blue** = grief, **Gold-Spark** = pettiness) and leaves the breather blissfully polite.
- **Everyday Convenience:**
  1. Mom burns dinner—*hiss, click-click*—two seconds later she hums cheerfully over blackened meatloaf.
  2. Kids get mason jars instead of detention; best friends dare each other to **swap paper labels on porch jars** so neighbors open someone else's petty fury at breakfast.
- **Household Warning & Forbidden Tool:** Dad's rule: *"Two clicks shut. Never open someone else's jar after dark, and never look in the back of the Thursday truck."* Your own empty **Mason Jar** (plus Dad's **notched rubber lid-wrench** in the kitchen drawer) are your physical tools.
- **Hidden Clue in Plain Sight:** In Act I, when the white milk truck glides silently past Night Mart, **a thin puff of winter frost leaks out from beneath the Quiet Man's starched collar** every time his brass handbell rings.
- **Optional Depth Secrets (Cross-Act Ripples):**
  1. **The Hedge Feud (Act I → II & IV):** If you swap **Mrs. Finch's** *"Dropped Groceries"* jar with **Mr. Pike's** *"Burnt Baguettes"* jar in Act I, they spend all evening bickering over a missing wheel of cheese—meaning at 11:30 PM Mrs. Finch is **still awake**, leaving her side gate unlatched as a stealth shortcut in Act II, and shouting *"Give back my gouda!"* at sunrise in Act IV.
  2. **Milo's Blue Marble (Act I → II & IV):** Winning or playing Milo's lamppost marble-flick game in Act I earns his trust; finding the dropped marble on his porch in Act II and carrying it to the pier triggers Milo snapping awake earlier at 50% in Act IV's climax.
  3. **Mr. Vale's Jar Ledger (Act II → Ending C):** Inspecting Mr. Vale's hidden ledger behind Night Mart's counter reveals that **empty jars never leave the truck—only full ones go into the cab**, hinting at the secret solo cab-socket ending.

---

## 2. Cast & Living World

- **Leo (Protagonist / Narrator — Adam voice):** 11 years old. Carries an empty mason jar on his belt loop. Expressive, curious, refuses to throw away real memories.
- **Milo (Best Friend):** Two doors down. Keeps a **chipped blue marble** he clicks against metal lampposts whenever annoyed. Refuses jars: *"If I bottle my mad, Leo, how do I know who owes me a quarter?"*
- **Mom & Dad:** Treat emotion-bottling like taking out trash. Mom's burnt-roast kitchen opens the story; Dad's locked pantry hides the rubber lid-wrench.
- **Mrs. Finch & Mr. Pike (Neighbors):** Living proof of the town's comedy. Normally unnervingly polite; popping or swapping their jars instantly restores messy, hilarious human bickering.
- **Mr. Vale (Night Mart Keeper):** Wears bright yellow foam earplugs every Thursday night, refuses to speak after 11:00 PM, and slides handwritten warnings across the counter.
- **The Quiet Man (The Collector):** Towering, spotless white milkman driving an electric milk truck packed with glowing glass crates. Never speaks; rings a silver tuning bell. Beneath his high starched collar sits a **frosted, unlabelled Master Jar** screwed into a brass socket at his throat.

---

## 3. Reel Cutscene & Camera Bible

Every cutscene uses rapid Short-style cuts (`1.2–2.6s` per shot) and hands control straight back to gameplay with zero black-screen loading:

| Shot ID | Camera Setup | Motion & Framing | Narrative / Gameplay Job |
|---|---|---|---|
| `macro_lid` | `FOV 23`, 0.45m off jar rim | Snap zoom as brass lid clicks twice; vapor swirls inside | Tactile hook & clue planting |
| `kitchen_twoplane` | `FOV 30`, kitchen island | Foreground: Mom smiling over burnt roast. Background window: white truck glides past | Cozy comedy + early dread contrast |
| `low_quietman` | `FOV 48`, ankle height tilted 24° up | Slow upward tilt up white coat to smiling face & frost-puff collar | Monumental scale of the Quiet Man |
| `overhead_parade` | `FOV 38`, 9m above Maple Street | Slow lateral drift over glowing porches & synchronized pajama march | Makes town-wide rule instantly legible |
| `dread_push` | `FOV 38 → 24` dolly-in | Push onto Milo's blank eyes / empty siphoned jar | Compresses dread right before failed fix |
| `mirror_ots` | `FOV 27`, inside truck bed | Over Leo's shoulder past rattling crates straight to rear cab mirror | Live stealth tension during Act III ride |
| `handoff_follow` | `0.5s` cubic lerp to player rig | Seamless drop from Reel frame behind Leo's shoulders | Zero break between cutscene & control |

---

## 4. Act-by-Act Playable Flow & Cutscene Script (~8 Minutes)

### Act I — *Thursday Afternoon: Living in the Jar* (`~2.0 min`)
**Gameplay Mechanic:** *Tactile Jar Breathing & Social Label-Swapping Comedy*

#### Opening Reel Cutscene (`18s`)
> **[0:00 | MACRO `macro_lid` — SMOKE CURLS OVER A CHARRED ROAST; HANDS HOLD AN OPEN MASON JAR]** In this town, nobody ever slams a door.
> **[0:04 | `macro_lid` — MOM BREATHES OUT; EMBER-RED VAPOR SWIRLS INSIDE; LID CLICKS TWICE]** Whenever you feel angry, scared, or jealous, you breathe it into glass.
> **[0:09 | `kitchen_twoplane` — MOM HUMS SWEETLY AT SINK WHILE WHITE MILK TRUCK PASSES WINDOW]** Mom burns dinner? Two clicks shut, and she's humming again.
> **[0:14 | TRACKING LOW ANGLE — KIDS IN ALLEY SWAPPING JAR LABELS BEHIND BLEACHERS]** Kids swap labels just to watch their dads open middle-school panic at breakfast.
- *Seamless Handoff (`0.5s`):* Camera pulls back from the kitchen window onto Leo holding his empty jar on the front porch.

#### Playable Beats
1. **The Burnt Toast Practice (`25s`):** Mom asks you to bottle your annoyance over burnt toast before going out. Hold `E` (`1.2s`) to breathe amber vapor into your jar, or **fake-click** the lid (`Tap E` twice without sealing) to keep your grit—Mom smiles either way, assuming you bottled it.
2. **Maple Street Label Pranks (`55s`):** Roam sunny Maple Street! Walk up to **Mrs. Finch's** and **Mr. Pike's** porches. Interact (`E`) to peel and **swap their glowing jar labels** (a short tactile drag/swap prompt), then tap `F` to ring their porch bell and hide behind the hedge: watch a live Reel-framed mini-argument erupt across the fence (*"My croissants don't smell like turnips, Brenda!"*).
3. **Milo's Marble Game & Night Mart (`40s`):** Meet **Milo** by the corner lamppost. Play a quick 3-tap **Marble-Click Rhythm** (`Tap F` on the bounce) as he clicks his chipped blue marble against the post and laughs off your spare jar. Step past **Night Mart** just as the white truck glides by—camera briefly racks (`low_quietman`) onto **Mr. Vale stuffing yellow earplugs in** and a **tiny puff of frost curling from the driver's starched collar**.

---

### Act II — *11:15 PM: The Quiet Block* (`~2.5 min`)
**Gameplay Mechanic:** *Investigation, Porch Eavesdropping & Acoustic Jar-Decoy Stealth*

#### Act II Reel Cutscene (`16s`)
> **[0:00 | OVERHEAD `overhead_parade` — PORCHES ALONG MAPLE STREET GLOW LIKE PURPLE FIREFLIES]** Every Thursday night, the porches glow waiting for midnight.
> **[0:05 | TRACKING `dread_push` — FOUR DARK-VIOLET JARS LINED NEAT AS MILK BOTTLES ON MILO'S RAIL]** Then at eleven-fifteen, Milo's porch had four full jars on the rail.
> **[0:11 | TWO-SHOT — LEO TOSSES A PEBBLE; MILO DOESN'T FLINCH, HANDS OVER HIS BLUE MARBLE]** *"Why keep noisy things, Leo? You should try a big jar. It feels so quiet."*
- *Seamless Handoff:* Camera drops behind Leo as Milo walks smoothly toward the square, leaving his **chipped blue marble** in your hand and the Quiet Man slowly patrolling Maple Street in his milk truck.

#### Playable Beats
1. **The Failed Rescue (`30s`):** Run after Milo and tap `E` to grab his sleeve—he gently peels your fingers off (*"Don't argue, Leo"*). Run back and pop one of Milo's porch jars (`E`)—**dread push-in (`dread_push`)**: the jar hisses **empty**. Zero vapor inside. Something already siphoned it.
2. **Acoustic Decoy Stealth (`60s`):** The Quiet Man parks near the store, sweeping a pale lantern beam down the sidewalk while loading crates. To investigate without getting caught and handed an empty jar:
   - Uncap (`Tap E`) a neighbor's **Ember-Red jar** on a porch to blast a sudden loud argument (*expanding red ring for muted play*), luring the Quiet Man across the street to re-seal it!
   - *(Depth Ripple)* If you swapped Mrs. Finch's label in Act I, her **unlatched side gate** gives you a safe backyard bypass straight to Night Mart's alley.
3. **Tools & Clues (`50s`):**
   - Slip into Dad's back porch/kitchen to grab the **notched rubber lid-wrench** (boosts grip torque in Act IV).
   - Tap on **Night Mart's glass**: Mr. Vale won't speak through his earplugs, so he presses a receipt against the pane: *"CHECK HIS COLLAR WHEN HE RINGS."* Inspecting his counter ledger reveals **empty jars never leave the truck—only people do**.
   - Sneak behind the parked milk truck and peek inside (`Hold E`): **a towering glass vat** churns with every stolen color from Maple Street, wired to a wooden ramp.

---

### Act III — *11:55 PM: The Parade & The Truck Bed* (`~2.0 min`)
**Gameplay Mechanic:** *Moving-Vehicle Crate Balance & Cab-Mirror Line-of-Sight Stealth*

#### Act III Reel Cutscene (`16s`)
> **[0:00 | OVERHEAD `overhead_parade` — TRUCK HALTS IN SQUARE; SILVER BELL SENDS VISIBLE SHOCKWAVE]** At five to twelve, the driver tapped his bell once.
> **[0:06 | WIDE LOW-ANGLE — DOORS SWING OPEN; MOM, MR. PIKE & MILO MARCH UP THE RAMP SMILING]** Every front door opened. Without anger or fear left inside, nobody knew how to say no.
> **[0:12 | `mirror_ots` — LEO SLIPPING BEHIND CRATES AS THE RAMP FOLDS UP AND HEADLIGHTS CLICK ON]** Nobody was throwing our bad days away. He was emptying the street to load it.
- *Seamless Handoff:* You're crouched inside the rattling flatbed as the truck pulls away toward the Harbor Pier!

#### Playable Beats
1. **The Rolling Flatbed (`75s`):** The truck weaves down the coastal road toward the pier. Gameplay becomes **physical balance + mirror stealth**:
   - **Corner Surges:** As the truck banks left or right, glowing crates slide across the wet wooden slats. Hold `A` / `D` + `E` to **brace the crate stack** so glass doesn't smash!
   - **Cab-Mirror Checks (`mirror_ots`):** Whenever crates clink too loud (visible yellow rattle meter + shaking rings), the cab's interior mirror lights up as the Quiet Man glances back—**freeze (`release all movement`)** behind the tall crate while your camera racks subtly onto his smiling reflection in the mirror!
2. **The Collar Slip (`30s`):** Near the pier fog, the truck hits a pothole (`camera trauma 0.35`). The Quiet Man steps back onto the pier to unlatch the vat hose—and **his high starched collar catches on a hook (`macro_lid` snap-zoom)**: screwed straight into his own throat sits a **frosted, unlabelled Master Jar** glowing pure dead-white.

---

### Act IV — *Midnight at the Pier: The Loudest Morning* (`~2.0 min`)
**Gameplay Mechanic:** *Dual-Phase Pressure Valve Struggle (Hold / Release-Before-Shatter) + Choice*

#### Act IV Reel Cutscene (`12s`)
> **[0:00 | `low_quietman` — FOGHORN LOOMING OVER HARBOR PIER; VAT HOSE LOCKS INTO PLACE]** He hooked the glass vat to the harbor foghorn. One breath from him would quiet the coast forever.
> **[0:06 | `macro_lid` — FROSTED NECK JAR PULSING LIKE A HEARTBEAT]** If that lid keeps his silence inside... what happens if I open it?
- *Seamless Handoff:* Leo crouches right behind the Quiet Man at the edge of the pier, with the truck's open driver cab behind you.

#### Playable Climax (`75s`)
Choose your approach in live space—no frozen choice box:
- **Path B (The Collar Wrench — Main Climax):** Creep behind the Quiet Man and press `E` to grab the **frosted collar jar**.
  - **Surge-Control Struggle:** You don't just mash `E`—the jar fights back with pressurized blasts of stolen fury and grief! **Hold `E` + `A`/`D` counter-twist** while the glass hums steady; **release briefly when the jar flashes red-hot pressure spikes** (using Dad's rubber wrench widens your safe window!) so the glass doesn't shatter in your hands and knock you off the pier.
  - **Milo's Turn (`50%`):** If you picked up Milo's marble in Act II, the escaping noise shocks Milo awake on the ramp—he lunges across the planks and **grabs the other side of the brass lid** (*"Twist left, Leo! Twist left!"*), doubling your torque for the final burst!
- **Path C (The Cab Socket — Secret Route):** If you ignored Milo's marble/rescue in Act II and carry a **sealed full jar** of your own anger from Act I, slip past the Quiet Man into the **truck cab** and press `F` to screw your jar into the empty brass socket on the steering column.
- **Path A (Surrender / Timeout):** Let the midnight foghorn charge to 100%, or breathe your panic into your own jar when the Quiet Man turns to offer one.

---

## 5. Branching Endings & Playable Epilogues

1. **Ending B — *The Loudest Morning* (Gneef-Style Reversal)**
   - **Climax Burst:** The collar seal snaps off with a deafening thunderclap. The Quiet Man's crisp white coat collapses into harmless frost and milk-glass; the vat explodes upward into warm amber rain drifting back over town.
   - **30s Playable Epilogue:** Control returns on Maple Street at golden sunrise. **Walk down the street yourself** as doors slam open, neighbors yell across hedges and burst out laughing (*Mrs. Finch still demanding her gouda if you swapped labels!*), Mom drops a burnt pancake on the porch, swears, laughs till she cries, and hugs you—while **Milo pockets his chipped blue marble, kicks a pebble straight into a puddle**, and grins.
   - **Final Line & Card:** *"Good thing you didn't bottle that."*

2. **Ending C — *The Thursday Driver* (Kip-Style Dark Inheritance)**
   - **Climax Burst:** The Quiet Man freezes and crumbles into clean white frost on the pier planks. The truck's brass dashboard clicks warm; a crisp white milkman cap rests on the passenger seat.
   - **30s Playable Epilogue:** You sit behind the steering wheel driving slowly back up Maple Street—every house now looks **blindingly, painfully loud** (red sound-waves throbbing through bedroom windows). You tap the brass bell once, and the first porch light goes peacefully quiet.
   - **Final Line & Card:** *"Every porch down the block sounds so terribly loud. Good thing you brought crates."*

3. **Ending A — *Two Clicks Shut* (Conformity / Fail)**
   - **Climax / Epilogue:** You walk calmly up the flatbed ramp yourself in bright pastel silence. Every window is shut. Nobody raises their voice—and you can't remember why you ever carried an empty jar.

---

## 6. Pressure Test

- **Anti-Filler Check:** Every act runs ~2 minutes with a clear tonal shift and zero fetch quests: Act I (prank comedy) → Act II (decoy stealth & investigation) → Act III (moving-truck balance) → Act IV (valve struggle + playable sunrise/drive epilogue).
- **Bespoke Mechanics:** Combines label-swapping social comedy, acoustic jar decoys, flatbed crate-balancing, and pressure-spike valve wrenching—none of which rely on a generic "walk and press E on 3 relays" loop.
- **Cinematography & Silent Play:** Uses 7 distinct Reel camera setups with seamless `0.5s` gameplay handoffs; colored vapor, expanding bell shockwaves, rattle gauges, and frost leaks keep every beat readable with audio muted.
- **Friend & Clue Payoff:** Milo's marble-click habit defines Act I, his empty porch jar breaks Act II, his marble rescue halves Act IV's struggle (or unlocks Ending C when skipped), and his sunrise pebble-kick echoes Act I.
