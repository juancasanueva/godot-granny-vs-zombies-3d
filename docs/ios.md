# Granny vs Zombies on iPhone and iPad

Use the same **Godot 4.8 stable** editor and matching export templates as desktop. You also need Xcode on macOS.

1. Open `project.godot` and let imports finish. In **Project → Export**, select
   **iOS** and **Export Project** with debug enabled. Choose a new empty directory
   **outside** this repository and name the export `Granny`. The preset exports
   an Xcode project only, not a signed IPA.
2. Open the generated `.xcodeproj`. In the app target's **Signing & Capabilities**,
   check automatic signing, team `Z3S5JK8E38` and bundle ID
   `com.github.juancasanueva.grannyvszombies3d.ios`. Keep signing material local.
3. Confirm **Supported Destinations** includes both iPhone and iPad. If you have
   an older iPhone-only export, regenerate it before testing on iPad.
4. Select a paired device with Developer Mode enabled and choose **Product → Run**.
   On both devices, check that the game fills the screen in both landscape
   orientations. Test touch controls and measure frame time during a Willow Park wave.

The device uses Mobile. The main viewport uses Low even when the saved preference
is High: no MSAA, SSAO, SSR, glow or directional shadows. Desktop still defaults
to Forward+ and High. Compare on hardware before increasing quality.

## After a fresh Godot export

Godot regenerates the local Xcode project. For the current game, check these
settings before building with Xcode 27.2:

- In `Granny/Granny-Info.plist`, remove the **empty** entries for
  `NSCameraUsageDescription`, `NSMicrophoneUsageDescription` and
  `NSPhotoLibraryUsageDescription`. The game doesn't use those APIs.
- In the Granny target's Debug and Release build settings, clear **Objective-C
  Bridging Header** if it points to the empty `Granny/dummy.h`. Keep
  `dummy.swift` in Compile Sources: the engine needs Swift runtime linking.
- Set `LM_SKIP_METADATA_EXTRACTION = YES` in both configurations. This target
  has no App Intents. Remove the setting if you add any.

## Simulator only

Godot 4.8 requires Compatibility for the iOS simulator. In a disposable copy of
this project, change `renderer/rendering_method.ios` under `[rendering]` in
`project.godot` from `"mobile"` to `"gl_compatibility"`. Reimport and export
that copy to a separate empty directory, then run it on iPhone and iPad simulators in
Xcode. Don't commit this override or use that export for device measurements.

## Touch preview

iOS enables touch controls automatically. On desktop, run `godot --path . -- --touch-preview` with a touch display or enable **Emulate Touch From Mouse** in a disposable copy for single-pointer checks.

On iPhone and iPad, **About → More Games** opens Juan Casanueva’s App Store page. Desktop builds keep the MIT License and GitHub links, even in touch preview.

Tap **Play** to enter the depot. Walk up to the Armory, Perks or a kiosk and tap the lower-right button to open the nearest one. Choose a district with the depot arrows and tap **Board** on the helicopter.

Move with the left stick. Drag the right stick to aim and fire in that direction. Center it or lift your thumb to stop manual fire. For assisted play, hold **Auto** above the right stick. Manual aim takes priority until you release the stick. **Use** appears above **Burst** when you can interact with an object. Tap pause to resume or return to the title.

Run the multitouch checks from the project root after import:

```sh
godot --headless --path . -s tests/touch_play_test.gd -- --touch-preview
godot --headless --path . -s tests/touch_districts_test.gd -- --touch-preview
```

The district test repeats this route for every district at 1560×720 (phone) and 1280×960 (4:3 iPad). It checks that pause clears both holds, then holds **Auto** again for up to 30 simulated seconds. Expect 14 reports of reaching wave 2 and returning to title. This checks first-wave survival, not a full campaign or on-device rendering and performance.
