# Unreal prototype status

## Added source and technical briefs
- Initial Unreal project descriptor and C++ runtime module.
- Third-person character base with follow camera, movement, look, and jump.
- Prototype Game Mode.
- HDR-enabled Mobile Deferred rendering configuration and Android scalability overrides.
- Blueprint-callable graphics preset helper (Low / Medium / High / Epic).
- Global foliage wind controller for material parameters.
- Sky controller source with sun, sky atmosphere, sky light, height fog, volumetric cloud component, and optional day/night cycle.
- World asset brief for detailed homes/buildings, pedestrians, vehicles, streets, sky, clouds, sun, and vegetation.
- `Unreal/ART_DIRECTION.md`: detailed premium city, reflective vehicle, pedestrian, sky, lighting, material, foliage, camera, and visual acceptance targets.
- `Unreal/Config/DefaultScalability.ini`: starting Low / Medium / High / Epic scalability values for view distance, anti-aliasing, shadows, textures, effects, foliage, and post-processing.

## Editor assets still required
- No Unreal Editor-generated map, building meshes, interiors, pedestrian skeletal meshes/rigs/animations, vehicle models, foliage meshes, cloud material, wind Material Parameter Collection, production materials, UI, or Android APK exists yet.
- Visible volumetric clouds require a compatible cloud material assigned to the sky controller in Unreal Editor.
- Moving leaves require a Material Parameter Collection with `WindStrength` and `WindDirection`, foliage materials using World Position Offset and vertex masks, and a wind controller placed in the level.
- The sky controller, source scaffold, and graphics settings have not been compiled or visually tested in Unreal Editor.
- The scalability values are starting points only; they are not proof of a specific frame rate or compatibility on the target phone.

## Required validation
1. Open `Unreal/StickmanUE.uproject` in a compatible Unreal Engine 5 installation.
2. Generate project files and compile the C++ module.
3. Create a level, add the sky and wind controllers, and author the required materials/assets using `Unreal/ART_DIRECTION.md`.
4. Build a representative street block with buildings, pedestrians, vehicles, and vegetation.
5. Verify visual quality, frame pacing, memory, heat, and stability on the target Android device at each scalability tier.
