# Unreal prototype status

## Added source and technical briefs
- Initial Unreal project descriptor and C++ runtime module.
- Third-person character base with follow camera, movement, look, and jump.
- Prototype Game Mode.
- HDR-enabled Mobile Deferred rendering configuration and Android scalability overrides.
- Blueprint-callable graphics preset helper (Low / Medium / High / Epic).
- Global foliage wind controller for material parameters.
- Sky controller source with sun, sky atmosphere, sky light, height fog, volumetric cloud component, and optional day/night cycle.
- `Unreal/ART_DIRECTION.md`: premium city, reflective vehicle, pedestrian, sky, lighting, material, foliage, camera, and visual acceptance targets.
- `Unreal/Config/DefaultScalability.ini`: starting Low / Medium / High / Epic mobile scalability values.
- `Unreal/CITY_LAYOUT.md`: exact district arrangement with tree-free plaza/streets, north-west signature park, south-east dedicated parking lot, pedestrian navigation, traffic rules, collision requirements, and acceptance tests.

## Editor assets still required
- No Unreal Editor-generated map, building meshes, interiors, pedestrian skeletal meshes/rigs/animations, vehicle models, foliage meshes, cloud material, wind Material Parameter Collection, production materials, UI, or Android APK exists yet.
- The park, parking lot, and plaza layout in `CITY_LAYOUT.md` is a precise production specification; it has not yet been instantiated as a playable map.
- Visible volumetric clouds require a compatible cloud material assigned to the sky controller in Unreal Editor.
- Moving leaves require a Material Parameter Collection with `WindStrength` and `WindDirection`, foliage materials using World Position Offset and vertex masks, and a wind controller placed in the level.
- The sky controller, source scaffold, and graphics settings have not been compiled or visually tested in Unreal Editor.
- The scalability values are starting points only; they are not proof of a specific frame rate or compatibility on the target phone.

## Required validation
1. Open `Unreal/StickmanUE.uproject` in a compatible Unreal Engine 5 installation.
2. Generate project files and compile the C++ module.
3. Create the plaza / park / parking district using `Unreal/CITY_LAYOUT.md`; add sky and wind controllers and author the required materials/assets.
4. Build and test separate pedestrian NavMesh and vehicle lane graph; run crossing, parking, turning-radius, and stuck-recovery tests.
5. Verify visual quality, frame pacing, memory, heat, and stability on the target Android device at each scalability tier.

## Latest 3D blockout update

- Added `AStickmanCityBlockout` C++ actor under `Unreal/Source/StickmanUE`.
- Replaced the former square center with a circular traffic roundabout: asphalt ring, four approach roads, circular dashed lane markers, raised low central island, and four pedestrian crossings.
- The district still uses Unreal built-in primitive meshes for greyboxing. It has not yet been compiled, placed in a saved map, rendered, or device-tested.
- No final vehicle models, human rigs/animations, production foliage, authored volumetric cloud material, or finished PBR environment assets have been added. Do not interpret the visual brief as proof those assets exist.
- See `Unreal/CITY_BLOCKOUT_SETUP.md` for editor placement steps and `Unreal/GRAPHICS.md` for the premium art requirements.

## Ultimate visual direction update

- Added `Unreal/ULTIMATE_VISUAL_PASS.md` with the complete UE5 cinematic art-quality checklist for roundabout, city, park, vehicles, pedestrians, sky, lighting, PBR materials, and mobile profiling.
- Linked the premium visual pass from `Unreal/ART_DIRECTION.md`.
- Raised Epic scalability starting targets for view distance, shadow resolution/distance, and anisotropic texture filtering in `DefaultScalability.ini`.
- These are source/configuration and production-spec changes only. No final art assets have been generated, no Unreal Editor build has been run, and no Android performance result has been measured.


## Player-owned home prototype

- Added `AStickmanPlayerHome` source actor and `Unreal/PLAYER_HOME_SETUP.md`.
- The planned opening starts inside the player's two-storey home; the layout includes a kitchen, lounge/dining area, upstairs bedroom/study/second room, stairs, exterior porch and front entrance.
- Added a hinged front-door animation method and a bobbing green person-shaped home landmark outside the entrance.
- The actor is a greybox made from Unreal built-in primitive meshes. It still needs Unreal Editor compilation, placement in the persistent city level, PlayerStart setup, player-input interaction wiring, navigation/collision review, replacement PBR assets and device testing. It is not yet a finished photorealistic interior or playable integrated start sequence.
