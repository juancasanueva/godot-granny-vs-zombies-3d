# Willow Park on iPhone

Use Godot **4.8** with matching export templates and Xcode on macOS for this prototype. Keep desktop on 4.7.2.

1. Open `project.godot` and let imports finish. In **Project → Export**, select
   **iOS** and **Export Project** with debug enabled. Choose a new empty directory
   **outside** this repository and name the export `Granny`. The preset exports
   an Xcode project only, not a signed IPA.
2. Open the generated `.xcodeproj`. In the app target's **Signing & Capabilities**,
   check automatic signing, team `Z3S5JK8E38` and bundle ID
   `com.github.juancasanueva.grannyvszombies3d.ios`. Keep signing material local.
3. Select a paired iPhone with Developer Mode enabled and choose **Product → Run**.
   Check landscape launch and measure frame time during a Willow Park wave.

The device uses Mobile. The main viewport uses Low even when the saved preference
is High: no MSAA, SSAO, SSR, glow or directional shadows. Desktop still defaults
to Forward+ and High. Compare on hardware before increasing quality.

## Simulator only

Godot 4.8 requires Compatibility for the iOS simulator. In a disposable copy of
this project, change `renderer/rendering_method.ios` under `[rendering]` in
`project.godot` from `"mobile"` to `"gl_compatibility"`. Reimport and export
that copy to a separate empty directory, then run it on an iPhone simulator in
Xcode. Don't commit this override or use that export for device measurements.
