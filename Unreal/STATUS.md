# Unreal prototype status

## Added
- Initial Unreal project descriptor and C++ runtime module.
- Third-person character base with follow camera, movement, look, and jump.
- Prototype Game Mode.
- HDR-enabled Mobile Deferred rendering configuration and Android scalability overrides.
- Blueprint-callable graphics preset helper (Low / Medium / High / Epic).
- C++ global wind controller that animates shared foliage wind parameters over time.
- Environment art direction covering clean city layout, realistic trees, foliage LODs, and wind-driven leaf movement.

## Editor assets still required
- No Unreal Editor-generated map, tree meshes, foliage instances, Material Parameter Collection, wind-enabled foliage materials, production character mesh, animation set, vehicle, city assets, UI, save system, or Android APK exists yet.
- To see moving leaves, create a Material Parameter Collection with `WindStrength` and `WindDirection`, assign it to `AStickmanWindController`, and connect those parameters to World Position Offset in foliage materials using vertex masks.
- The source scaffold and graphics settings have not been compiled or visually tested in Unreal Editor.

## Required validation
1. Open `Unreal/StickmanUE.uproject` in a compatible Unreal Engine 5 installation.
2. Generate project files and compile the C++ module.
3. Create a test map with real tree meshes, foliage materials, and a wind controller actor.
4. Verify foliage movement and Mobile Deferred rendering on the target Android device.
5. Measure frame pacing, memory, heat, and stability before expanding the scene.
