# <img src="icon.svg" width="96" height="96" align="middle" alt=""> Granny vs Zombies 3D

Granny has a jar of jam, a helicopter on standby, and a horde of zombies between her and a quiet night. Pick a district, gear up at the depot, and see how long you can keep the undead off her lawn.

**[Download v1.6.1](#prebuilt-downloads)** · [iPhone and iPad](#iphone-and-ipad) · [Gameplay](#gameplay) · [First run](#your-first-run) · [Controls](#street-controls) · [Run from source](#run-from-source) · [Website](https://granny3d-web.vercel.app/)

## What's new in v1.6.1

- **[Themed waves](#themed-waves)** · From wave five until the boss, every campaign wave has its own theme, from Dog Pack to a Blackout that lasts the whole wave.
- **A sound for every gun** · Each gun has its own firing sound, with a slightly different pitch from shot to shot.
- **Granny Silhouette** · Turn it on in [Settings → Accessibility](#settings) to see Granny through a crowd. It’s off by default.
- **Safer saves** · If the game can’t read your saved gear, it no longer overwrites the file.

### Also in v1.6

Press **S** on the title screen to sneak across Ravenwood in **[Survival: The Last Evacuation](#survival-the-last-evacuation)**. Prefer a fight? Choose **Play** and press **Q** once from Willow Park to visit **[Midnight Mall](#midnight-mall)**. The eighth district brings the campaign to **68 waves**.

<table>
  <tr>
    <td width="50%">
      <a href=".github/images/survival-hospital.png"><img src=".github/images/survival-hospital.png" alt="Granny slips behind a zombie as its green sight cone sweeps the rainy street outside Ravenwood General"></a>
      <strong>Survival</strong> · Start unarmed. Scavenge food and water, slip past patrols and call for rescue. Then hold the hospital roof for 90 seconds and board the helicopter.
    </td>
    <td width="50%">
      <a href=".github/images/midnight-mall.png"><img src=".github/images/midnight-mall.png" alt="Granny fires at the giant rabbit Mascot beside the Pixel Palace arcade as a pink circle marks its stomp"></a>
      <strong>Midnight Mall</strong> · Search nine shops, ride the escalator down to the parking garage and use arcade cabinets for a free Jam Burst. The Mascot awaits on wave 12.
    </td>
  </tr>
</table>

## Prebuilt downloads

The **v1.6.1 desktop downloads** include the campaign, Endless and Survival. You don't need Godot or Blender to play. For iPhone and iPad, follow the [iOS build guide](docs/ios.md).

- **[Windows x64](https://github.com/juancasanueva/godot-granny-vs-zombies-3d/releases/download/v1.6.1/Granny-vs-Zombies-3D-v1.6.1-windows-x86_64.zip)** — Extract the ZIP and run `Granny-vs-Zombies-3D.exe`. This build is unsigned.
- **[Linux x86_64 (Omarchy)](https://github.com/juancasanueva/godot-granny-vs-zombies-3d/releases/download/v1.6.1/Granny-vs-Zombies-3D-v1.6.1-linux-x86_64.tar.gz)** — Extract the archive and run `./Granny-vs-Zombies-3D.x86_64` from the extracted folder.
- **[macOS 13+ (Apple Silicon)](https://github.com/juancasanueva/godot-granny-vs-zombies-3d/releases/download/v1.6.1/Granny-vs-Zombies-3D-v1.6.1-macos-arm64.zip)** — Extract the ZIP and open `Granny vs Zombies 3D.app`. The app is signed with a Developer ID and **notarized by Apple**.

On Windows and Linux, keep the `.pck` file next to the executable. Both packages were inspected but not tested natively.

[Release notes](https://github.com/juancasanueva/godot-granny-vs-zombies-3d/releases/tag/v1.6.1) · [SHA-256 checksums](https://github.com/juancasanueva/godot-granny-vs-zombies-3d/releases/download/v1.6.1/SHA256SUMS.txt)

## iPhone and iPad

Play in landscape with two thumbsticks. In the campaign and [Endless Mode](#endless-mode), aim independently or hold **Auto** while you dodge the horde.

<table>
  <tr>
    <td width="62%"><a href=".github/images/ios-iphone-title.png"><img src=".github/images/ios-iphone-title.png" alt="Granny and three zombies beside the Play and Endless buttons on the wide iPhone title screen"></a></td>
    <td width="38%"><a href=".github/images/ios-ipad-title.png"><img src=".github/images/ios-ipad-title.png" alt="The iPad title screen in landscape, with Career, Settings, Zombiepedia and About along the top"></a></td>
  </tr>
  <tr>
    <td align="center">iPhone 17 simulator</td>
    <td align="center">iPad simulator</td>
  </tr>
</table>

[Build for iOS with Godot 4.8 and Xcode](docs/ios.md). The iOS export creates an Xcode project on your Mac, not an installable IPA.

Tap **Play** for the campaign or **Endless** for unlimited waves. Use the arrows to pick a district. Walk up to a shop and tap the button at the bottom right to gear up. Tap **Board** on the helicopter and stay inside the blue ring for three seconds to launch.

<table>
  <tr>
    <td width="62%"><a href=".github/images/ios-iphone-gameplay.png"><img src=".github/images/ios-iphone-gameplay.png" alt="Willow Park on the iPhone layout. The blue movement stick points up and right while the green aiming stick points left. Auto and Burst are ready."></a></td>
    <td width="38%"><a href=".github/images/ios-ipad-gameplay.png"><img src=".github/images/ios-ipad-gameplay.png" alt="Deadwater Beach on the iPad layout. Auto is active above the right stick, and Use appears above Burst beside a crate."></a></td>
  </tr>
  <tr>
    <td><strong>iPhone · Willow Park</strong><br>Move right while firing left with the two sticks.</td>
    <td><strong>iPad · Deadwater Beach</strong><br>Hold Auto and tap Use to open a crate.</td>
  </tr>
</table>

*Captured in Godot’s touch preview. Tap either screenshot to see the controls at full size.*

| Touch control | What it does |
| --- | --- |
| Left stick | Move in any direction, even while firing the other way. |
| Right stick | Drag to aim and fire. Center or release the stick to stop manual fire. |
| **Auto** above the right stick | Hold to aim and fire automatically. The right stick overrides Auto until you let go of the stick. |
| **Use** above Burst | Tap to interact with a nearby crate or object. The button appears only when an action is available. |
| **Burst** | Tap to send jam in every direction. The ring and countdown show when it's ready again. |
| Bottom slots and pause | Tap a slot to switch gear. Tap the two bars at the top right to pause. |

## Gameplay

<a href=".github/images/deadwater-beach.png"><img src=".github/images/deadwater-beach.png" alt="Granny faces a Surfer and a Lifeguard on the sand beside a lifeguard tower and an ice cream stand"></a>

**[Deadwater Beach](#deadwater-beach)** · On wave four, Granny has a Surfer on one side and a Lifeguard on the other. The spare surfboard at her feet can knock them down.

<a href=".github/images/central-station.png"><img src=".github/images/central-station.png" alt="The express passes the clock hall as a Necromancer, a Spider Zombie and a Firefighter close in on Granny beside a blue-lit underpass"></a>

**Central Station** · The express arrives on wave four. Follow the blue lights to cross under the tracks.

<table>
  <tr>
    <td width="50%">
      <a href=".github/images/conductor.png"><img src=".github/images/conductor.png" alt="The Conductor and three undead passengers face Granny in front of the train on wave ten"></a>
      <strong>Wave 10</strong> · The Conductor calls in passengers
    </td>
    <td width="50%">
      <a href=".github/images/new-zombies.png"><img src=".github/images/new-zombies.png" alt="The Zombiepedia shows the hooded Necromancer, its revival ability and Granny’s tip"></a>
      <strong>Zombiepedia</strong> · Meet the Necromancer
    </td>
  </tr>
  <tr>
    <td width="50%">
      <a href=".github/images/companions.png"><img src=".github/images/companions.png" alt="The depot roster shows the Dog, Cat, Drone and Medic with the Dog’s color and upgrade options"></a>
      <strong>Companions</strong> · Choose your sidekick at the depot
    </td>
    <td width="50%">
      <a href=".github/images/inside.png"><img src=".github/images/inside.png" alt="The roof cuts away as Granny searches a cabinet beside a fridge and bookcase in Willow Park"></a>
      <strong>Willow Park</strong> · Searching a house for supplies
    </td>
  </tr>
  <tr>
    <td width="50%">
      <a href=".github/images/willow-park-roadblock.jpg"><img src=".github/images/willow-park-roadblock.jpg" alt="An oil barrel explodes beside a roadblock as zombies close in on Granny"></a>
      <strong>Willow Park</strong> · Clearing the roadblock
    </td>
    <td width="50%">
      <a href=".github/images/willow-park-fountain.jpg"><img src=".github/images/willow-park-fountain.jpg" alt="A golden ring of Jam Burst shots spreads out from Granny beside the glowing park fountain"></a>
      <strong>Willow Park</strong> · Jam Burst at the fountain
    </td>
  </tr>
  <tr>
    <td width="50%">
      <a href=".github/images/motor-row.jpg"><img src=".github/images/motor-row.jpg" alt="Granny fights through zombies between parked cars and shopping carts in the rain"></a>
      <strong>Motor Row</strong> · Parking lot ambush
    </td>
    <td width="50%">
      <a href=".github/images/hollow-hill.jpg"><img src=".github/images/hollow-hill.jpg" alt="Zombies surround Granny on a candlelit path between headstones during wave five"></a>
      <strong>Hollow Hill</strong> · Last stand in the graveyard
    </td>
  </tr>
  <tr>
    <td colspan="2">
      <a href=".github/images/downtown.png"><img src=".github/images/downtown.png" alt="The Foreman raises his fists as three glowing orange cracks fan out toward Granny outside Night Mart"></a>
      <strong>Downtown</strong> · The Foreman’s ground slam outside Night Mart
    </td>
  </tr>
  <tr>
    <td colspan="2">
      <a href=".github/images/abandoned-carnival.png"><img src=".github/images/abandoned-carnival.png" alt="Granny fires at approaching zombies beneath the glowing Ferris wheel, with a ticket booth and a popcorn truck nearby"></a>
      <strong>Abandoned Carnival</strong> · First wave under the Ferris wheel
    </td>
  </tr>
</table>

### Run from source

Use **Godot 4.8 stable** for development, tests and exports on every platform. Desktop uses **Forward+**; [iPhone and iPad](docs/ios.md) use **Mobile**. The 3D models are included, so you don't need Blender to play.

1. Download or clone this repository.
2. In Godot's Project Manager, import [project.godot](project.godot) and wait for the assets to finish importing.
3. On desktop, press **F5** to run the game, then **Enter** to visit the depot. For iPhone or iPad, follow the [iOS export and signing instructions](docs/ios.md).

If `godot` is on your path, you can also start from a terminal:

```sh
git clone https://github.com/juancasanueva/godot-granny-vs-zombies-3d.git
cd godot-granny-vs-zombies-3d
godot --headless --editor --path . --import
godot --path .
```

### Your first run

On the title screen, select **Zombiepedia** to meet the enemies and bosses. Choose a portrait and drag the model to turn it. Each entry shows when the enemy appears, its stats, and Granny’s advice. On the [desktop title screen](.github/images/title.png), press **Z** to open it, use **A/D** or the arrow keys to browse, and press **Esc** to return.

Choose **Play** and use **Q / R** on desktop or tap the arrows on iOS to select a district at the depot. Each district adds one wave. You can start in any district.

| District | Difficulty | Waves | Final boss |
| --- | --- | ---: | --- |
| Willow Park | Normal | 5 | The Gardener |
| Motor Row | Hard | 6 | Big Joe |
| Hollow Hill | Nightmare | 7 | The Undertaker |
| Downtown | Chaos | 8 | The Foreman |
| Abandoned Carnival | Mayhem | 9 | The Ringmaster |
| [Central Station](#central-station) | Last Stop | 10 | The Conductor |
| [Deadwater Beach](#deadwater-beach) | High Tide | 11 | The Captain |
| [Midnight Mall](#midnight-mall) | After Hours | 12 | Mascot |

- **E** opens the Armory. Pick up to four weapons for your loadout. Press **R** in the Armory to buy ammo or fuel for the selected weapon.
- **F** opens the Perks stand. Try **Quick Feet** for faster movement or **Magnet** to collect drops from farther away.
- **Enter** puts Granny in the blue boarding ring. Stay inside for three seconds to launch, or step out to cancel.
- Press **Esc** or click **BACK ESC** in the top-right corner of the depot to return to the title screen.
- On **Game Over**, **District Saved**, or **Town Saved**, click **BACK TO TITLE** or press **Esc** to return to the title screen. **TO DEPOT** takes you back to gear up.

### Around the depot

Click a station or its label, use its shortcut, or walk up and press **Space**. Use the arrow keys to browse, **Enter** to confirm, and **Esc** to go back.

| Key | Station | What you can do |
| --- | --- | --- |
| **G** | Wardrobe | Try on any outfit. Unlock Sunflower at 10 kills, Night Shift at level 2, and District Queen by winning a district. Your choice is cosmetic and saved locally. |
| **V** | Soda Pop | Spend $30 on one drink for your next run. Its 45 seconds start on landing and freeze during pause. |
| **B** | Mission board | Select up to two contracts, check the daily bonus or skip missions. |
| **T** | Trophy cabinet | Check all eight achievement goals. Each unlocked achievement replaces a padlock with a gold cup. |

**Lime Dash** adds 25% movement speed, **Berry Rush** halves the Jam Burst cooldown, and **Peach Pull** extends pickup range by 1.5 m. Drinks work alongside permanent perks. An unused drink stays queued between sessions, but leftover time doesn't carry over to another run.

### Companions

In the depot, press **C** or click **Companions**. Choose a card with the mouse, **1–4** or the arrow keys. Press **Enter** to equip one companion for Play and Endless, or confirm the equipped card to go solo. **Esc** closes the roster without changing who comes along.

- **Dog** runs up to zombies within 4.5 m and bites for 2 / 3 / 4 damage every 1.5 seconds.
- **Cat** collects dropped cash within 5 / 7 / 9 m, including your cash perk bonus. Other pickups stay on the ground.
- **Drone** automatically zaps a visible zombie within 9 m for 1 / 2 / 3 damage every 1.8 seconds.
- **Medic** restores 4 / 6 / 8 HP every 6 seconds, up to Granny’s maximum health.

All four are free. Use **X** or click a swatch to change the selected companion’s color. Press **U** or click **Upgrade** to buy tier 2 ($150) and tier 3 ($300). Colors and upgrades save immediately, even when browsing a companion you haven't equipped.

### Armory upgrades

Open the Armory with **E**, select an item you own, then press **U** or click **Upgrade**. You can upgrade all nine items without changing your loadout. The stars on each card and the colored bands on Granny's gear show its tier.

| Finish | Price for this tier | Attack speed vs. base | Extra capacity vs. base |
| --- | ---: | ---: | ---: |
| Mint | $150 | +10% | 1 pack |
| Grape | $300 | +20% | 2 packs |
| Gold | $500 | +30% | 3 packs |

Upgrades carry over between runs. They increase how much ammo or fuel you can carry, but don't refill it. Press **R** to buy a refill.

### Optional missions

Press **B** at the depot to open the mission board. Browse with the arrows or click a row. **Enter** sets your primary contract (mint). **Space** adds or replaces a second contract (gold); select it again and press **Space** to remove it. Choose **No mission** and press **Enter** to clear both. **Tab** or a click on the depot card still cycles the primary.

**Daily challenge:** The board highlights one contract worth an extra **$250**. Finish it in either slot for the bonus, once per day per profile. The featured mission rotates at midnight UTC. A run keeps the challenge it started with.

| Mission | Objective | Cash | Extra reward |
| --- | --- | ---: | --- |
| Rescue Crew | Stay with each of 3 survivors for **5 uninterrupted seconds**. Leaving resets only the current rescue. Rescued survivors follow Granny. | $150 | +25 HP |
| Hold the Fort | Defend the marked building for **60 seconds**. Time outside the ring doesn't count. | $300 | One ammo pack for the equipped weapon |
| Medical Run | Collect 10 marked medical bags in order. | $200 | Full health |
| Lights On | Repair 5 generators, one per blackout. Stay beside each for 1.5 seconds during the outage. | $125 | One pack for every owned weapon |
| Extraction | Reach the helipad within 22 seconds of starting the run. | $175 | +500 points |
| Safe Passage | Pick up the survivor, then lead them to the helipad. Both of you must reach the ring. | $225 | +50 bonus XP |

Each completed contract pays once, awards 50 base XP and recharges Jam Burst. Follow the matching arrows and minimap rings. Survivors can't be hurt. Health and ammo rewards stop at capacity.

After the final wave, you get **120 seconds** to finish active objectives, or **200 seconds** if Lights On is still active. Press **Enter** to finish early. You keep the win even if time runs out. With only cash left, the usual eight-second collection window applies. **Endless** has no missions.

### Career and achievements

Press **C** or click **Career** on the title screen. Click a tab or use **← / →**, **A / D**, or **Tab** to switch pages. Press **Esc** to go back.

- **Overview** shows your level, lifetime totals, eight achievements, and best star rating for each district.
- **Records** shows total active playtime, longest survival, best score and most defeats in a single run across Play and Endless. Menus, pauses and the death animation don't count. Your favorite equipment is the item used for the most attacks. A triple volley or a chainsaw sweep counts once.
- **Zombies** breaks down credited defeats by enemy type, including bosses. Zombies raised by a Necromancer don't count twice.
- **Survival** shows successful escapes, fastest escape, furthest distance in a run, badges and zombie sightings across Normal and Hardcore. It reads your existing Field Journal without changing Play or Endless totals.

District progress is the percentage of campaign waves you cleared in your best run there. A win is 100%, regardless of stars. Campaign scores and Endless wave and score records are listed separately. Older saves keep their totals, wins and Endless records. Previously untracked history starts with your next run, and earlier defeats are shown separately rather than assigned to a type.

Play and Endless earn XP. Each zombie is worth **5 XP** (a boss is worth **50 XP** instead). Clear a wave for **25 XP**, complete a mission for **50 XP**, and win a district for another **50 XP**. Every **500 XP** earns a level and **$100** to spend at the depot.

In **Play**, win a district for one star. Earn one extra star for completing at least one mission and another for finishing with at least half your max health. For all three, do both in the same winning run. Only your best rating counts.

Career progress saves locally in `user://career.cfg` at wave checkpoints and when you leave a run. Your existing gear and Endless records stay separate.

### Exploring buildings

Look for the teal house with a red garage northeast of the **Willow Park** fountain or east of the fountain in **Motor Row**’s northern park. Walk through the open front door. The roof cuts away, but the wave keeps going and zombies can follow you inside.

- **E** operates the garage from either side. Clear the doorway before closing it. The bay window also breaks after two hits.
- Search a lit fridge for health or a cabinet for ammo and cash. Walk over the supplies to collect them. Each container restocks on your next run.
- Push the red ottoman by walking into it. If you spot brass tracks under a bookcase, slide it aside with **E** and step inside for a hidden cache.

### Downtown

From Willow Park, press **R** three times at the depot to select **Downtown** (Chaos) in either mode. Look for the police cruiser outside Night Mart. Two hits from the Preserver break a storefront pane, opening a way into the shop for Granny **and** the horde. Explosions can take out several panes at once. All five shops have searchable storage. Check Night Mart for a secret room. Starting a new run restores the glass.

The other blocks have boarded-up shops, gas stations, and construction sites. When the neon goes dark during a storm, the police and ambulance lights keep flashing.

**The Foreman** closes Downtown’s final wave. When he lifts his fists, step between the orange lanes before the pavement erupts. At half health he marks five lanes instead of three. Back away to give yourself more room.

### Abandoned Carnival

Select **Abandoned Carnival** (Mayhem) at the depot. The Ferris wheel turns above the entrance. Follow the flickering lights to the haunted house, bumper cars, food trucks and ticket booths. Breaking an attraction opens a shortcut for Granny **and** the horde. The rides return on the next run.

Listen for *Last Ride at Midnight*, a music-box waltz that builds as the crowd closes in.

**The Ringmaster** enters at the end of the Carnival’s final wave. This giant clown calls two miniature Clowns on arrival and three more at half health. When the pink and gold arrows appear, move sideways. He charges along the marked line and stops to recover.

### Central Station

From Willow Park, press **Q** three times to reach **Central Station**. Look for the clock hall, flickering departure boards and abandoned luggage. Break ticket booths to open shortcuts, or follow the blue lights down the two underpasses.

When you hear the station announcement, look for arrows along the rails. The horn sounds one second before the express enters. Lead the horde onto the marked track: trains take out ordinary zombies, but spare Granny, bosses and anyone underground.

On **wave 10**, **The Conductor** calls a train and summons three passengers. At half health he calls another train and four more passengers. Sidestep his charge, then strike while he recovers.

### Deadwater Beach

Press **Q** twice from Willow Park to reach **Deadwater Beach** in Play or Endless. Look for the beachfront hotels and abandoned seafood restaurants.

Walk into a striped beach ball to kick it, or send a surfboard or ice cream cart through a crowd to knock zombies down. Push a lounger across a gap for a temporary barricade. Knock over an umbrella and the wind can roll it away.

Break a hotel window to get into the lobby. Tip over suitcases for loot, crack open coolers for cash or health, and knock coconuts loose to stun nearby zombies. Break through a lifeguard tower to open a route or smash an ice cream stand to leave a patch of slush that slows the horde.

Watch the minimap. When **TIDE RISING!** appears, the shortcuts turn gold. Move to the road before the water rises. Blue crossings are closed to Granny and the horde until the tide goes out.

Watch the inflatable flamingos drift through the flooded crossings. The water washes away sandcastles and leaves driftwood and treasure chests along the banks. Walk up to a chest to collect its cash.

- **Wave 1 · Surfer** — Step sideways once the board lines up with you.
- **Wave 2 · Lifeguard** — The whistle speeds up nearby zombies. Look for the red visor.
- **Wave 11 · The Captain** — Leave the turquoise ring before the surf hits. Keep a way out when the tide is high.

### Midnight Mall

From Willow Park, press **Q** once or tap the left district arrow in the depot. Choose Play for a 12-wave run or Endless to start the boss rotation with the **Mascot**.

Follow the flickering neon to the food court in the northeast. In the northwest, ride the down escalator to underground parking and take its neighbor back up. Push shopping carts, ride-on cars and luggage carts along the concourse, kick basketballs or knock over sale boards.

Explore **nine shops** through their open doors or smash the display windows. Press **E** or tap **Use** to open a $10 gift in each shop. At the concession counters, popcorn restores 15 HP and soda recharges Jam Burst. Gifts and stands restock at the start of each run.

Each of the five arcade machines near the entrance has one free play per run. Stand beside a cabinet and press **E** or tap **Use** for a free Jam Burst, even during cooldown.

- **Wave 1 · Security Guard** — The whistle speeds up the crowd. Watch for the uniform.
- **Wave 2 · Shopaholic** — Step sideways when the bags go up. She rushes straight ahead.
- **Wave 12 · Mascot** — Get clear of the pink circle before the giant rabbit lands.

### Survival: The Last Evacuation

Choose **Survival** or press **S** on the title screen to enter Granny's house. Select **BACK** or press **Esc** to return to the title screen. Walk to a ring and press **E**, or click the furniture or sign. The green door starts **Normal** (**N**) with checkpoints. The red door starts **Hardcore** (**H**) with one life, fewer provisions and more patrols.

<a href=".github/images/survival-house.png"><img src=".github/images/survival-house.png" alt="Granny’s living room with the green Normal door, red Hardcore door, Wardrobe and Field Journal desk" width="800"></a>

Visit the **Wardrobe** (**V**) to preview and switch unlocked outfits. The desk opens the **Field Journal** (**J**). If you've saved a journey, **Resume** (**R**) appears on the TV. Exploring the house doesn't start the clock or use up your save.

Granny starts unarmed. Move the **mouse** to turn her and aim the flashlight. **W/S** move forward and backward relative to where she's facing, **A/D** strafe, and the **arrow keys** move relative to the screen.

1. **Prepare.** Search the pantry or go straight outside. **Shift** runs, **C** toggles sneaking, **E** uses the nearest object, and **F** toggles the flashlight once you pick it up. It never runs out of power, but the beam makes Granny easier to spot. Open amber doors, break sight around corners and hide *before* a zombie sees you enter.
2. **Call for help.** Open the map with **Tab**. North is up-right on screen. Use the police radio, restart the generator and use the tower console, **or** find the portable radio and radio battery and press **R**. You only need one call.
3. **Reach Ravenwood General.** Climb the hospital stairs and use the red rooftop beacon. This starts the **90-second** rescue countdown. The first **five seconds** are yours: walk up to the marked crate or press **E** beside it to collect all four arcade weapons and ammo.
4. **Hold off the hordes!** As in Play, aim with the mouse and hold **left click** to fire, or hold **Space** to auto-aim and fire. Use **1–4** or click a weapon icon to switch. On touch, move with the left stick, aim and fire with the right stick, or hold **AUTO**. Tap an icon to switch. Watch the stairs first, then look for hands gripping the roof edges. Zombies can climb all four walls.
5. **Board alive.** When the helicopter lands, reach the glowing ring and press **E** or tap **Board**. The horde keeps coming until you board. The results screen shows your rooftop kill count.

#### Optional side stories

Press **Tab** or tap **Map** to see all six encounters for this run. Match a gold number on the map to the floating marker in town. Walk up and press **E** or tap the encounter's name to check it off. Complete at least three and escape in the same run to earn **Good neighbor**.

<table>
  <tr>
    <td width="50%">
      <a href=".github/images/survival-missing-cat.png"><img src=".github/images/survival-missing-cat.png" alt="Granny finds Mittens under the gold number 2 beside the park fountain and swings"></a>
      <strong>In town</strong> · Follow marker 2 to find Mittens.
    </td>
    <td width="50%">
      <a href=".github/images/survival-map.png"><img src=".github/images/survival-map.png" alt="The Ravenwood map shows a green 2 in the park and a check beside Missing cat, one of six side stories complete"></a>
      <strong>On the map</strong> · Once Mittens is safe, marker 2 turns green and Missing cat is checked off.
    </td>
  </tr>
</table>

The stranded survivor, missing cat and supply cache each add one water bottle to refuge storage. The substation keeps the park lit during outages. Read the diary and outbreak files for clues.

#### Supplies and safe houses

**B** opens the bag and pauses the world, unlike searching a container. Eat or drink straight from a container when full. Bind supplies to **1** and **2** for quick use before the siege. **Q** selects a distraction. Click to throw a bottle or stone; right-click to cancel. A clock rings after five seconds, and a radio keeps playing until retrieved or drained.

Lose pursuers before entering a **green lantern** refuge. Use the bag to store supplies there. Normal retries restore the entire last checkpoint, or home if you haven't visited a refuge. **Esc → Save & quit** suspends either difficulty for a single resume. The Field Journal tracks Survival records and discoveries separately from Play and Endless. Change outfits at the Wardrobe in Granny's house.

See the [Survival design and testing notes](docs/survival.md).

### Endless Mode

Choose **Endless** or press **E** on the title screen, then gear up and board as usual. Each wave brings a larger randomized horde. Every fifth wave ends with a boss, starting with your district’s boss and rotating through the rest.

The depot shows your best score and highest wave reached for each district. These records are saved locally in `user://endless.cfg`, separately from your shared gear and cash. Return to the title screen to switch modes.

### Storms

On the main menu and in both game modes, rain builds into downpours. Lightning flashes before the thunder rolls in. A nearby strike can knock out streetlights and porch lights for a few seconds. Granny’s light, traffic signals, and fires stay on. On the main menu, the three zombies take turns moaning between thunderclaps.

Watch the wind bend grass and bushes and carry autumn leaves across the street. As the storm builds, puddles spread across roads and parking lots. Forked lightning briefly lights up the rooftops. Turning off lightning flashes in **Settings → Accessibility** also hides the bolts.

### Streets that change during a run

Lightning throws long shadows from different directions. Granny and nearby zombies leave wet footprints, and their steps kick up more spray in a downpour. Zombies that walk through blood leave a red trail that fades over the next few steps. Explosions scatter chunks of asphalt, metal flakes, and splinters that bounce and settle. Defeated zombies recoil and tumble in the direction of the hit. Dogs roll onto their sides, while the biggest zombies take longer to fall.

Cars on the road and in parking lots start smoking when hit and explode on the eighth direct hit. A nearby oil barrel or explosive weapon can destroy a car in one blast, but exploding cars don’t set off other cars. Wrecks still block movement. Wrecks, scorch marks and the Foreman’s cracks stay between waves, but restarting restores the district.

### Soundtrack and voices

The theme picks up a driving rhythm as zombies close in, adds a third layer for bosses, then settles back down when the street clears. Listen for the helicopter at the depot and nighttime sounds in town. Each enemy type has a distinct call.

The Cherry Chainsaw revs up, runs continuously while you hold the button and winds down when you let go.

### Themed waves

From wave five until the boss, every campaign wave has its own theme. The name appears under the wave number.

| Theme | What to expect |
| --- | --- |
| Dog Pack | Dogs from every side. |
| Creepy Crawlers | Spiders at your feet and Burrowers under them. |
| Graveyard Shift | Necromancers bring back the zombies you just beat. |
| Smash and Grab | Thieves, Runners and guard dogs. Watch your cash. |
| Slime Time | Spitters keep you moving. |
| Blackout | The power stays off for the whole wave. A **Lights On** repair brings it back early. |
| Send in the Clowns | Clowns and Mimes. |
| Short Fuse | Exploders, with Firefighters who shrug off the blasts. |
| Dance Fever | Disco zombies speed up the Walkers. |
| Heavy Metal | Armored zombies. Aim for their backs. |
| Surf’s Up | Surfers and Lifeguards. Deadwater Beach only. |
| Black Friday | Shopaholics and Security Guards. Midnight Mall only. |

Willow Park meets its boss on wave five, so it has no themed waves. Endless stays random.

### New enemies

The **Surfer** and **Lifeguard** join the horde at [Deadwater Beach](#deadwater-beach). Open the Zombiepedia with **Z** on the title screen to see each enemy up close.

| First wave | Enemy | What to watch for |
| --- | --- | --- |
| 1 | Surfer | Sidestep the board when the Surfer lines up a charge. |
| 2 | Lifeguard | The whistle speeds up nearby zombies. Watch for the red visor. |
| 2 | Clown | Zigzags, then splits into two little Clowns when defeated. Leave room to back away. |
| 2 | Spider Zombie | Crawls quickly toward Granny. Watch for it under the crowd and keep moving. |
| 3 | Screamer | Takes a deep breath before calling nearby zombies into a rush. Stop it before it shrieks. |
| 3 | Burrower | Dives underground. Move off the orange warning ring before it surfaces near Granny. |
| 3 | Firefighter | Takes only a quarter of normal explosion damage. Direct hits still do full damage. |
| 3 | Thief | Grabs up to $25 on contact and flees. Defeat it within 10 seconds to get the money back. |
| 4 | Medic | Green crosses show which nearby zombies it healed. Separate it from the crowd. |
| 4 | Mime | Casts a temporary invisible wall. Follow the blue markers around either end, or defeat the Mime to drop it. |
| 4 | Magician | Blinks toward Granny. A purple ring marks its landing spot. |
| 4 | Necromancer | A green ring signals a revival. Stop the caster before the zombie rises. Revived zombies give no extra rewards and cannot rise again. |

Every gun has its own firing sound, and its pitch shifts slightly from shot to shot. On iPhone you also feel shots, hits, explosions and Jam Bursts. Heavier weapons kick harder. Turn this off with **Vibration** under **Settings → Accessibility**.

Granny’s synthesized one-liners have on-screen captions. Press **M** to mute or restore all audio. Music, voices, and ambience are bundled with the game and play offline.

### Settings

Click **Settings** or press **F1** on the title or pause screen. Changes take effect immediately. Choose **Done** or press **Esc** to save and return. A paused run stays paused.

| Tab | What you can change |
| --- | --- |
| Audio | Drag the master, music, effects, voices and ambience sliders independently. Set a slider to 0 to silence that group. |
| Graphics | Choose Low for performance, Medium for shorter shadows and glow, or High for full detail and screen-space reflections on wet streets. |
| Controls | Select an action, then press a key or mouse button. Assigning an occupied input swaps the two actions. Esc cancels capture. |
| Accessibility | Disable camera shake or lightning flashes, toggle Granny’s captions, turn off vibration on iPhone, or make the desktop crosshair larger and brighter. Turn on **Ground Indicators** to show circles under Granny and pickups. They’re off by default on all platforms. Turn on **Granny Silhouette** to show her shape in gold whenever zombies cover her. It’s off by default too. |
| Game Data (title screen only) | View cash, career level and achievements, or start over. |

Use **Tab** or **Shift+Tab** to change tabs, the **arrow keys** to move or adjust values, and **Enter** to select. **R** restores defaults for the current settings tab after confirmation. It never resets game progress.

**Reset all progress:** From the title screen, open **Settings → Game Data → Reset All Progress**. Hold the red button or **Enter** for three seconds to confirm. Release early to stop the hold, or press **Esc** to cancel.

This permanently clears your local career, stars, achievements, Endless records, gear, ammo, upgrades, perks, drinks, outfits and companion progress. You start solo with **$200** and the **Preserver**. Audio, graphics, accessibility and control bindings stay in `user://settings.cfg`.

### Street controls

On iOS, see [touch controls for iPhone and iPad](#iphone-and-ipad). These are the desktop defaults. Remaps apply during runs; depot and menu shortcuts stay fixed. The arrow keys, mouse wheel and Esc remain available for screen-relative movement, zoom and pause.

**Granny moves relative to where she's facing.** Point the mouse at a zombie and hold **S** to back away without turning around.

| Input | Action |
| --- | --- |
| Mouse | Face and aim |
| W / S | Move forward / backward |
| A / D | Strafe left / right |
| Arrow keys | Move relative to the screen |
| Left mouse button | Hold to attack |
| Space | Hold to auto-attack the nearest surfaced zombie |
| 1–4 | Switch loadout slots |
| E | Interact with nearby arcade machines, crates, storage, bookcases or garages; otherwise use Jam Burst |
| Right mouse button | Use Jam Burst |
| Mouse wheel | Gameplay starts at the widest view. Scroll up to zoom in, down to zoom out. |
| Esc / P | Pause or resume |
| Q or **BACK TO TITLE** while paused | Save progress and return to the title screen |
| M | Toggle sound |

### Make the most of each wave

- **Walk over drops.** Cash, medkits, ammo, and jam disappear after 20 seconds. Switch slots before grabbing ammo to refill the weapon you want.
- **Keep Granny in sight.** Turn on **Granny Silhouette** in [Settings → Accessibility](#settings) to see her through a crowd.
- **Watch the barrels.** Red drums with yellow warning triangles explode when hit. The open barrels with flames are just scenery.
- **Save Jam Burst for a crowd.** It sends a ring of shots in every direction without spending ammo. A jam pickup clears its cooldown.

The game saves cash, owned weapons, ammo, loadout, and perk upgrades in `user://armory.cfg`.

## Development

[street.tscn](street.tscn) is the main scene. [street.gd](street.gd) runs the game loop, [district.gd](district.gd) builds the maps, and [hud.gd](hud.gd) draws the menus and HUD. The [art](art/) directory contains the Blender scripts for the exported [models](models/).

After importing the project, run the five-wave Willow Park playthrough from the repository root:

```sh
godot --headless --path . -s tests/play.gd
```

Run all [test scripts](tests/) in a POSIX shell:

```sh
for test in tests/*.gd; do
    godot --headless --path . -s "$test" || exit 1
done
```

### Export desktop builds

Install the export templates matching your **Godot 4.8** editor under **Editor → Manage Export Templates**. You only need templates to export, not to play from source. After importing the project, use **Project → Export**. To build all three desktop versions on macOS, run these commands from the repository root with `godot` on your path:

```sh
out=$(mktemp -d)
mkdir "$out/macos" "$out/linux" "$out/windows"
godot --headless --path . --export-release "macOS" "$out/macos/Granny vs Zombies 3D.app"
godot --headless --path . --export-release "Linux" "$out/linux/Granny-vs-Zombies-3D.x86_64"
godot --headless --path . --export-release "Windows Desktop" "$out/windows/Granny-vs-Zombies-3D.exe"
echo "$out"
```

The presets target Apple Silicon on macOS and x86_64 on Linux and Windows. Keep each executable with its companion files. These are local builds, not published releases. For iOS, [export an Xcode project](docs/ios.md) with the same editor and templates.

### Release a macOS build

Godot signs macOS exports ad hoc, and Gatekeeper blocks those. [scripts/release-macos.sh](scripts/release-macos.sh) signs the export with a Developer ID, notarizes it, staples the ticket, zips it and checks the zip with Gatekeeper. It needs an App Store Connect API key with the Developer role.

1. Use the `$out/macos` export folder from the previous step and add the files that ship next to it (`Controls.md`, `LICENSE.txt`, `Godot-LICENSE.txt`, `Godot-COPYRIGHT.txt`). The folder's contents become the root of the zip.
2. Run the script:

   ```sh
   VERSION=1.6.1 \
   ASC_KEY_PATH=~/.private_keys/AuthKey_XXXXXXXXXX.p8 ASC_KEY_ID=XXXXXXXXXX ASC_ISSUER_ID=<issuer-uuid> \
   scripts/release-macos.sh path/to/export
   ```

   `VERSION` must match the app's version. Set `SIGN_IDENTITY` to sign with a different certificate, `ENTITLEMENTS` to pass an entitlements plist (re-signing drops any entitlements the export had), or `OUT_DIR` to write the zip somewhere other than `build/macos` at the repo root. The script checks that the output folder is writable before it starts, and the zip only lands there once every check passed. If notarization fails, the script prints the submission id and how to read Apple's log; rerun it after fixing the cause.
3. Upload `build/macos/Granny-vs-Zombies-3D-v<VERSION>-macos-<arch>.zip` to the GitHub release, and put the checksum line the script prints last into `SHA256SUMS.txt`. The script never publishes anything itself.

## Credits and license

Created by **Juan Casanueva** with [Godot Engine](https://godotengine.org/) and [Blender](https://www.blender.org/). Licensed under the [MIT License](https://opensource.org/license/mit).
