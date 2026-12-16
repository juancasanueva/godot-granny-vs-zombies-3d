# Survival: The Last Evacuation

**Granny vs Zombies 3D · Survival design and implementation notes · Desktop source build**

**Play from source:** choose **Survival** on the title screen. See the [controls and route guide](../README.md#survival-the-last-evacuation). The design below records the original targets, not a release announcement.

Ravenwood currently fits all twelve neighborhoods into a continuous 78 × 104 m street grid. The [on-foot test](../tests/survival_escape_test.gd) follows a known route with live patrols, makes the tower call, collects rooftop supplies, fights through the siege and boards without altering player stats. On seed 4321 the sprint route to the beacon takes about 21 seconds, followed by the full 90 seconds until landing. This is a compact layout, **not** the proposed 10–15 minute walk. First-time player pacing, balance and physical iPhone/iPad measurements remain open.

Granny starts at home, unarmed, on a stormy night. She must find food and water, contact a rescue team and reach the roof of Ravenwood General Hospital. She can outrun a zombie, lose it around a corner or draw it away with a noise. **Only the rooftop beacon unlocks combat.** Success means getting aboard the helicopter alive.

| Status | Scope |
|---|---|
| Core decisions | A separate Survival mode, unarmed exploration, the current isometric camera, permanent night with storms, visible sight cones, pursuit and escape, scavenging and a rooftop last stand. |
| Design direction | A story with a fixed destination but several ways to get there. The systems below describe the proposed implementation, not changes to Play or Endless. |
| Playtest targets | Map size, timings, distances, loot quantities, difficulty and inventory limits are starting values. Test them before building the full town. |

**Start here:** [Play through a run](#a-run-through-ravenwood) · [Build the first playable route](#implementation-order) · [Check the result](#acceptance-checks)

## A run through Ravenwood

Granny wakes to a storm. An emergency broadcast interrupts the television:

> Attention all remaining survivors. This is the final evacuation notice. Rescue helicopters will be operating from Ravenwood General Hospital. Establish radio contact to request extraction. Stay indoors whenever possible. Do not travel alone.

The television cuts out. The power fails. The player takes control in Granny's house.

| Stage | What the player does | Completion rule |
|---|---|---|
| Prepare | Pick up the handbag, flashlight, basic supplies and town map. Learn to crouch, search and hide in the house. | The player can leave immediately. The introductory search is guidance, not a locked door. |
| Make contact | Find a working radio using **one** of the routes below. | A rescue operator acknowledges the call and identifies the hospital rooftop. Record contact once. |
| Reach the hospital | Choose a route, scavenge, evade patrols and enter the hospital. | Reach the roof by a clearly marked access point. Visiting early is allowed; the beacon explains any missing prerequisite. |
| Signal rescue | Activate the rooftop beacon after making contact. | Start one **90-second** arrival countdown. Repeated interactions cannot restart it. |
| Hold off the hordes | Collect the crate and defend the roof against waves from the stairs and walls. | At zero the helicopter lands. The player must still reach it alive and board. |
| Extract | Board the helicopter. | Show the flight over the stormy town, then the run results. Award completion only once. |

### Three ways to call for help

| Route | Required action | Tradeoff |
|---|---|---|
| Portable radio | Find a portable radio and a compatible battery, in either order, then transmit. | Flexible route, uncertain search time. |
| Police station | Reach the emergency radio and use it in place. | No equipment needed, but a dangerous building to enter. |
| Communications tower | Restore power at the tower and transmit from its console. | A longer detour with a predictable destination. |

The player can switch plans at any time. All three routes set the same contact flag. Do not require the player to collect every part, visit every landmark or complete a side objective. A distraction radio must never consume the last viable rescue route.

**Example:** Granny finds a radio but no battery. Outside the supermarket, she throws a bottle down an alley. Two Walkers investigate; a third stays by the door. She waits for thunder, slips through the back entrance and drinks water straight from a fridge. A car alarm blocks her planned exit. She abandons the battery search and heads for the police station.

### Optional objectives and results

Rescue stranded survivors, find Granny's missing cat, restore power to a neighborhood, recover survivor diaries, discover hidden supply caches or investigate the outbreak's origin. These are optional stories and rewards, never extraction requirements.

Show survival time, distance traveled, zombies avoided, times detected, buildings explored, supplies collected, safe houses discovered and a final survival rank. Show rooftop kills separately. Reward evasion and exploration, not kills.

### Hospital rooftop siege

The beacon triggers **HOLD OFF THE HORDES!**, thunder and a camera pullback. The 18 × 12 m roof becomes the arena. The supply case opens beside the beacon. Walking up to it or using it nearby grants Blueberry Blitz, Honeycomb, Pepper Pop and Lime Zest together, without taking bag slots.

| Time left | What changes |
|---|---|
| 90–85 s | Collect supplies. Street patrols stop and the stairs close to Granny. |
| 85–65 s | The first groups arrive via the stairs. |
| 65–45 s | Watch for hands on the ledges. Climbers become dangerous once they vault onto the deck. |
| 45–25 s | Runners join the waves from all four sides. |
| 25–10 s | Larger groups arrive more often. Rescue lights sweep the roof on approach. |
| 10–0 s | The final rush continues at full strength even after landing. |

Save & Quit preserves the countdown, crate, ammo, enemies, projectiles and kill count. Retrying from a pre-beacon checkpoint restores the unarmed journey. There is no kill quota.

## One continuous town

Use a handcrafted street plan so players can learn shortcuts. Change the circumstances on each run, not the location of every landmark. No loading screen, teleport or pursuit reset at a neighborhood boundary.

**Proposed layout, north at the top.** Each cell is a neighborhood, not an isolated level. The tower is a landmark within the industrial area. Roads, alleys and paths should connect across the grid in more than one direction.

| West | Central | East |
|---|---|---|
| Cemetery | **Hospital · extraction** | Forest |
| Industrial area · tower | Downtown | Shopping mall |
| School | Park | Police station |
| Farmland | **Granny's house · start** | Gas station |

| Area | Reason to visit | Initial danger |
|---|---|---|
| Granny's house and farmland | Starting gear, food and water | Low |
| Park, school and gas station | Fountains, backpacks, snacks, drinks and a possible radio battery | Medium |
| Cemetery and forest | Alternate paths around busy streets; test sight lines among trees and monuments | To tune |
| Industrial area and police station | Fixed radio alternatives | High |
| Downtown and shopping mall | Concentrated supplies, more patrols, fewer quiet exits | High |
| Hospital | Medical supplies, rooftop beacon and extraction | Extreme |

Target **10–15 minutes** for an unobstructed crossing on foot and **20–30 minutes** for a typical successful run. Test actual walking time, not just map dimensions. Empty streets that add time without decisions should be shortened.

### What changes each run

- Keep Granny's house, the hospital, streets, rivers, bridges, parks, landmarks and interior layouts fixed. Reveal the map gradually as Granny explores; mark known objectives separately from unexplored rooms.
- Vary patrols, starting positions, loot, working radios, locked entrances, abandoned cars, street blockages, available safe houses, optional objectives and weather. Possible events include alarms, outages and wandering hordes. Fog is an optional experiment.
- Record a run seed and the choices it produces. Validate that at least one route connects home, a usable contact method and the rooftop, including required keys, power and batteries. Place essential food and water on reachable paths. Reject circular dependencies such as a key behind its own lock.
- Prefer two solutions and a detour around each major bottleneck. If placement fails after bounded retries, use a known playable layout. The guarantee covers the starting world, not every player decision.

### Interiors and hiding

Aim for **40–50%** of buildings to be enterable, with **2–6 rooms** per house and bespoke interiors for major locations. Begin with single-story interiors and a dedicated hospital rooftop connected by stairs. Make accessible entrances distinguishable from sealed scenery.

Keep the camera angle, zoom and movement behavior. Fade the roof and obstructing foreground walls when Granny enters. Keep unseen rooms dark. Removing a wall visually must not let Granny or zombies see through it. Remember explored geometry without revealing enemies behind closed doors.

| Location | Typical finds |
|---|---|
| Homes | Food, water, clothing, wardrobes and beds |
| Supermarkets and restaurants | Drinks, groceries, bags and kitchen supplies |
| Pharmacies and hospital | Bandages, medicine, first aid kits and rescue clues |
| Schools | Backpacks, snacks and a possible radio battery |
| Hardware stores | Flashlights, tools and lockpicks |
| Gas stations | Drinks, snacks and a possible radio battery |

Let Granny search cupboards, drawers and refrigerators; switch lights on or off; open, close or lock doors from inside; and open or climb through windows. Furniture can temporarily barricade an entrance. Zombies can follow indoors and eventually break through an ordinary barricaded door. Keep exit routes usable if a door is blocked.

Granny can hide under beds, inside wardrobes or dumpsters, or behind outdoor cover such as bushes. **Witnessed hiding is not an escape.** A zombie that saw her enter checks that spot. One that lost sight before she hid searches the last place it actually saw her. Safe houses are the sole guaranteed refuge.

## Stealth and pursuit

### Sight and awareness

Granny can spot patrols within 19 metres across cars, hedges and other non-building obstacles. Building walls and closed or barricaded openings hide patrols. An open doorway lets Granny see through the gap. This rule affects what the player sees, not what zombies detect.

Each sighted zombie has a facing direction, viewing angle, range and individual awareness meter. Draw a translucent cone clipped by walls, buildings, vehicles and other solid cover. Use the same blockers for detection and the visual cone. A solid wall fully blocks vision even at close range.

When Granny is inside the cone with an unobstructed line of sight, fill the meter above that zombie. Crouching fills it slowly, walking faster and sprinting fastest. Proximity increases the rate. Partial exposure carries over briefly and decays behind cover. A full meter confirms detection. Tune the rates so a brief mistake at the edge of a cone is recoverable.

| State | Behavior | Transition |
|---|---|---|
| Patrol / idle | Wander, stand watch or rest. Green cone. | A sound or glimpse raises suspicion. |
| Suspicious | Stop and turn toward the stimulus. Yellow cone. | Investigate credible noise, chase on confirmed sight, or settle if the cue fades. |
| Investigating | Walk to the last heard location. Orange indicator. | Confirm sight to chase; otherwise inspect the area and return. |
| Chasing | Pursue while Granny is visible. Red cone. | On losing sight, stop updating her position and go to the last seen point. |
| Searching | Check nearby routes and witnessed hiding spots. Purple indicator. | Reacquire Granny, investigate a fresh sound or return to patrol after **10–15 seconds** without evidence. |

Pair colors with icons, posture and meter changes. A player should understand the threat with audio muted or without distinguishing red from green.

### Hearing, alerts and distractions

Sound gives a zombie **a place to investigate, not Granny's live position**. Use the sound's location at emission. A broken bottle attracts attention to where it landed, not where Granny threw it.

| Sound | Starting radius in quiet conditions |
|---|---:|
| Standing still | 0 m |
| Crouching | 1 m |
| Walking | 4 m |
| Searching a container | 3 m |
| Opening a door | 5 m |
| Running | 12 m |
| Breaking a window | 20 m |
| Car alarm | 40 m |

Reduce audibility through walls and closed doors. Broken glass underfoot, splashing through puddles and rusty gates create extra noise. Show a short expanding ring for significant sounds and an ear icon over zombies that heard them. Do not reveal hidden enemies through walls.

On first confirmed detection, a zombie growls once. Nearby zombies investigate the growl's origin. **No relay:** hearing a growl is not confirmation, and investigation does not emit another alert. Avoid repeated growls when a pursuer briefly loses and regains sight during the same encounter.

Throw stones for small distractions or glass bottles for louder ones. Set an alarm clock for a delayed diversion, or leave a radio playing until switched off or out of power. These items redirect attention; they do not damage enemies.

### Proposed zombie roster

| Type | Sight | Hearing | Speed | Alert radius |
|---|---|---|---|---:|
| Walker | Normal | Normal | Slow | 15 m |
| Runner | Normal | Normal | Fast | 10 m |
| Blind Zombie | None | Excellent | Medium | 15 m |
| Watcher | Excellent | Poor | Slow | 20 m |
| Screamer | Normal | Normal | Slow | 40 m |
| Sleeper | Limited | Excellent | Medium once awake | 10 m |

Prototype the Walker first. Look for the Blind Zombie’s ivory blindfold, trailing ties and teal scrubs. Blind Zombies have no cone: they follow fresh noises but cannot visually confirm Granny. Test direct contact as their confirmation condition, rather than granting them perfect tracking. Sleepers need a readable wake-up cue. Give the Screamer a recognizable silhouette and warning sound.

## Night, weather and light

**The entire journey takes place at night.** Reuse the current rain, downpours, thunder, lightning, wind, puddles and localized outages. There is no sunrise, daylight phase or day/night difficulty cycle.

| Condition | Proposed gameplay effect |
|---|---|
| Light rain / downpour | Slightly / substantially reduce how far footsteps carry. |
| Thunder | Briefly mask movement sounds. Provide a visual cue for players using captions. |
| Lightning | Briefly illuminate the environment. Preserve the existing option to disable flashes and bolts. |
| Power outage | Reduce sight range in unlit areas, not across the whole town. |
| Wind / puddles | Wind masks some environmental sounds; running through water adds a splash. |

Granny can toggle a flashlight to inspect streets and interiors. The flashlight never needs batteries. Its beam makes her easier to notice in clear sight but must not reveal her through walls. Keep the route readable without power, and do not let an accessibility setting change detection rules.

## Survival needs and inventory

| Meter | What changes it | Player response |
|---|---|---|
| Health | Injury, including contact with a pursuing zombie | Break contact, hide and use medical supplies. Zero health ends the attempt. |
| Hunger | Time without food | Eat apples, sandwiches, canned food or chocolate. |
| Thirst | Time without a drink | Find water, juice, soda or a fountain. |
| Stamina | Sprinting | Slow down or rest to recover. Exhaustion stops sprinting, not walking. |

Start by testing gradual health loss only after hunger or thirst is depleted. Warn the player first. Tune consumption against the journey length: a supply detour should matter, but the opening minutes should teach stealth rather than punish the player.

### Carrying supplies

| Bag | Slots | Availability |
|---|---:|---|
| Granny's Handbag | 6 | Starting bag at home |
| School Backpack | 9 | Common |
| Hiking Backpack | 12 | Uncommon |
| Expedition Backpack | 15 | Rare |

Use slots, not weight. Automatically stack compatible small items. Transfer existing contents when upgrading and change the visible bag on Granny. No complex crafting in the first version.

- Carry food, drinks, bandages, first aid kits, medicine, distractions, a flashlight and lockpicks. Keep keys, the map and critical extraction items in separate protected storage.
- Show capacity, item count, effect and available actions. For example: **Water bottle · Restores 40% thirst · Drink / Drop / Close**. The amount is illustrative.
- Allow direct consumption from containers even with a full bag. Dropped items stay where left. Bind two quick-access slots to carried stacks without duplicating them.
- Pause the simulation in the backpack, including pursuit, weather, needs and the rescue countdown. Searching the world and using a quick slot happen in real time.

## Safe houses, death and saving

Distribute **four or five** active safe houses around town. Mark them with a green lantern. Granny must lose active pursuers before entering; clearly explain a refused entry. Inside she can rest, recover stamina, organize or store supplies, check the map and sometimes find provisions.

| Rule | Normal | Hardcore |
|---|---|---|
| Safe houses | Secure refuge and checkpoint | Secure refuge only |
| Death | Restore the last checkpoint, or the initial home state if none exists | End the run and begin a new journey |
| Provisions | Standard | Scarcer |
| Zombie perception and population | 18 zombies, one or two per neighborhood | 30 zombies, two or three per neighborhood, with increased awareness |
| Save & Quit | Resume the suspended run | Resume once; never a death retry |

**A checkpoint restores the whole moment.** Restore location, all four meters, inventory, stash, objectives, loot, doors, discoveries and world state together. Do not refill health for free, duplicate dropped items or silently reroll the town.

On new runs, the school, police station, industrial area, downtown, shopping mall and hospital each get one more zombie than the other six neighborhoods. The introductory Walker and both hospital sentries count toward their local totals. Noise and chases can draw zombies away. Once the search ends, they return to their patrol area even when Granny has moved on.

**Save & Quit is separate from a checkpoint.** Preserve the current run, including patrol awareness, timers and pending sounds. Restore successfully before consuming a one-use suspension. Keep a Normal checkpoint independent of the suspension. Test interruptions during save and resume on mobile.

Keep achievements, best completion time, longest distance, successful extractions, Zombiepedia discoveries and cosmetic outfits across runs. Do not carry survival gear, supplies or permanent gameplay advantages into a fresh journey.

## Controls, presentation and accessibility

Add **Survival** alongside **Play** and **Endless**, with new-run difficulty selection and a clear resume action. Give it its own nighttime menu artwork, ambient sound, soundtrack and HUD. Leave existing campaigns, records, companions, gear and control layouts intact outside Survival.

| Action | Proposed touch behavior | Desktop equivalent |
|---|---|---|
| Move, sneak, sprint | Keep the left stick; use a crouch toggle and hold-to-sprint control. | Movement keys, crouch toggle and sprint hold. |
| Interact | Contextual **Use** for doors, searching, hiding, transmitting and boarding. | Existing interaction action with the same prompt. |
| Distract | Select a quick item, aim with a drag, release to throw or cancel. | Select, point and confirm or cancel. |
| Manage supplies | Backpack button, two quick slots and flashlight toggle. | Dedicated actions with visible bindings. |
| Navigate | Map, current objective, status meters and pause. | Matching map and pause actions. |
| Defend the roof | Move with the left stick. Aim and fire with the right stick or hold **AUTO**. Tap a weapon icon to switch. | Mouse to aim, hold left click to fire or **Space** to auto-aim and fire. Switch with **1–4** or click the icons. |

Never inherit a combat loadout or companion from Play. The rooftop controls replace quick slots only during the siege. Keep threat indicators readable without crowding the play area. Check landscape iPhone and iPad safe areas, button reach, simultaneous movement and actions, paused input and focus loss.

## Implementation order

Build a short, complete escape before scaling Ravenwood. The first prototype should answer one question: **Is it satisfying to lose a pursuer without fighting?**

| Stage | Build | Ready to advance when… |
|---|---|---|
| 1. One street | Home, a shop with two exits, a parked car, one Walker, the current camera and storm lighting. | Granny can sneak past, get spotted, break sight and hide. The Walker searches the correct place. |
| 2. One complete escape | Add needs, a six-slot bag, supplies, a distraction, one working radio route, a roof, a beacon and boarding. | An unarmed journey followed by a rooftop defense can be completed or lost on desktop and touch. |
| 3. Persistence | Add a safe house, Normal checkpoints, Hardcore death and Save & Quit. | Mid-chase and mid-extraction resumes preserve state, with no reset or item duplication. |
| 4. Connected neighborhoods | Add a second neighborhood, alternate routes, indoor pursuit, weather effects and seeded placement. | Crossing a boundary never drops a chase. Validate route reachability and measure performance on iPhone and iPad before expanding. |
| 5. Full town and polish | Expand toward the 12-area plan, all contact options, roster, optional stories, results, progression and audio. | A complete run meets the acceptance checks below and the existing modes still play as before. |

### Integration with the current game

These are starting points to inspect, not a requirement to put all new behavior into existing scripts.

| Existing reference | Implementation boundary |
|---|---|
| [Game loop and camera](../street.gd), [Endless](../endless.gd) | Reuse the camera and movement conventions. Give Survival its own run lifecycle instead of starting waves, equipping gear or recording Endless scores. |
| [Districts](../district.gd), [interiors](../interiors.gd) | Reuse cutaways and interactions. Keep world state independent of loaded scenery. Activate nearby blocks and keep active pursuers simulated across boundaries. |
| [Weather](../weather.gd), [settings](../settings.gd) | Read shared storm events for perception and feedback. Keep Survival modifiers out of the other modes. |
| [HUD](../hud.gd), [touch controls](../mobile/touch_controls.gd), [touch HUD](../mobile/touch_hud.gd) | Give Survival its own actions, prompts and layout. Clear held inputs when changing mode or opening an overlay. |
| [Career](../career.gd), [Zombiepedia](../zombiepedia.gd) | Keep run snapshots separate from profile unlocks and existing saves. Use stable IDs for persistent entities, not references to loaded scenes. |

Profile frame time, peak memory and visible loading pauses during storms, dense crowds and neighborhood crossings. Compare with the existing game on the same hardware. Set the active neighborhood radius and patrol budget from measurements, not the map diagram.

## Acceptance checks

The [Survival tests](../tests/) exercise these scenarios on desktop. Keep the checklist for human playtesting; simulated touch input is not a physical device test.

- [ ] A new Survival run starts at home at night with the current camera. Granny cannot kill zombies before collecting the rooftop case.
- [ ] Confirm five seconds of preparation, all four slots, escalating stair and wall waves, manual boarding under pressure and the final kill count.
- [ ] A Walker behind an opaque wall cannot see Granny. Its drawn cone matches detection at corners. Crouching, distance and breaking sight affect awareness predictably.
- [ ] A bottle draws listeners to its landing point. One growl causes local investigation, not a map-wide chase. A Blind Zombie cannot detect a silent player visually.
- [ ] A pursuer follows through a doorway and across a neighborhood boundary. It checks a witnessed hiding spot but loses a player who hides unseen.
- [ ] A locked shop, missing flashlight or full backpack cannot permanently block extraction. Test each contact route independently and try arriving at the hospital before making contact.
- [ ] A full bag supports direct consumption, dropping and recovery. Restoring a checkpoint cannot duplicate an item across a bag, container, stash and street.
- [ ] Normal death, Hardcore death, interruption and resume follow distinct rules. Old Play and Endless saves remain usable and unchanged by the Survival run.
- [ ] Pausing freezes all gameplay timers. The beacon starts once, arrival does not auto-win, death before boarding is a loss, and boarding grants exactly one extraction.
- [ ] A muted run with lightning flashes disabled remains readable and completable. Verify touch and desktop controls, including transitions back to Play and Endless.

**First playtest:** ask someone to cross the shop street without explaining the AI. After the chase, ask what gave Granny away, where the Walker searched and what they would try next. If the player cannot tell, improve the feedback before adding more neighborhoods.
