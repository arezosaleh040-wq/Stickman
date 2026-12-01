# Stickman — Global graphics upgrade for Star3D

Target: Star3D Game Engine 0.6.0 Beta (Android)  
Source: original Godot game on `main`  
Status: verified engine capability notes and migration specification; no native Star3D game project, imported assets, runtime test, or APK is claimed.

## Verified Star3D 0.6.0 Beta capabilities

Checked against the engine author's official itch.io release page and the repository's `RELEASE_NOTES.md` for 0.6.0 Beta (29 November 2026).

- 3D scenes and GLB/GLTF model support.
- Built-in World Builder for terrain/land, trees, houses, water and effects.
- World elements can receive box, sphere, capsule or mesh colliders; a 3D World element places the created world into a scene and exported games.
- 57 ready-made shaders, including glass, hologram and fantasy effects; selected shaders are copied into the project and can be edited.
- 3D keyframe/clip animation preview and support for animation clips from another GLB/GLTF/ANIMF file when the skeleton matches.
- Extract animation clips from GLB/GLTF into ANIMF files.
- Sky image/skybox selection.
- Official listing advertises Bullet physics, lighting, shadows and signed APK export directly on Android.

Important compatibility note: the public GitHub README and engine_logic.md still contain older Star2D/2D-focused descriptions. For exact native scene serialization, script APIs and import settings, use the installed 0.6.0 Beta editor and its current examples/docs rather than assuming old 2D APIs are sufficient.

## Visual target

Preserve the original Stickman game's world, layout, gameplay and recognizable character style while raising material, lighting, animation and environmental quality. Prefer coherent, detailed stylized realism over noisy or mismatched assets. Do not silently remove existing systems.

## Global rendering and quality tiers

Create scalable Low / Medium / High / Ultra presets only where the installed Star3D build exposes the relevant controls.

- High/Ultra: highest stable shadow quality, improved texture filtering, anti-aliasing, richer material response, ambient shading and restrained post effects.
- Medium: moderate shadow distance/resolution, sensible texture sizes and reduced secondary effects.
- Low: reduce shadow cost, material complexity, foliage density and distant update rates.
- Apply changes only after confirming Star3D's actual renderer/API. Do not invent unsupported setting names.
- Profile on the target Android device; prioritize stable frame pacing and thermal limits over expensive effects.

## World and geometry

- Retain the existing map footprint, home, streets, buildings, park and forest areas.
- Rebuild the world using Star3D World Builder where practical; preserve recognizable landmarks and traversal routes.
- Improve building silhouettes, roof edges, balconies, windows, doors, trims, facade variation and believable scale.
- Improve road surfaces, curbs, sidewalks, lane markings, intersections and transitions between materials.
- Improve terrain slopes, steps, ground blending and forest floor variation.
- Use level-of-detail or distance-based simplification if supported.
- Avoid excessive tiny geometry and z-fighting.

## Materials and textures

- Use consistent physically plausible or stylized-PBR material response supported by Star3D.
- Create coherent material sets for asphalt, concrete, brick, plaster, glass, metal, wood, soil, grass, bark and foliage.
- Use the 0.6.0 shader library selectively; prefer readable materials over heavy effects.
- Use normal/roughness/metallic maps only when supported and worth their memory cost.
- Ensure texture scale is consistent; avoid obvious stretching, repetition and shimmering.
- Use mipmaps and suitable compression/import settings for Android where supported.

## Lighting, sky and weather

- Build a coherent day-to-night cycle with gradual dawn, daylight, sunset and night transitions, if runtime controls permit.
- Synchronize sky colour, sun direction, ambient light and fog.
- Use the 0.6.0 sky image option for a suitable skybox prototype; investigate runtime sky changes separately.
- Add drifting cloud layers only if the engine's supported scene/shader system allows them efficiently.
- Use soft, stable shadows; avoid detached shadows, flicker and excessive acne.
- Keep night scenes readable for gameplay.
- Keep optional weather hooks separate from the initial clear-weather implementation.

## Vegetation and environment detail

- Use World Builder trees and terrain as a base, then add variety in trunk/branch/leaf silhouettes.
- Add grass, shrubs and ground cover with density scaled by quality preset.
- Animate foliage subtly, not with distracting high-frequency movement.
- Add distant environmental detail only where it improves depth and does not overwhelm mobile GPU/CPU budgets.

## Vehicles and props

- Improve parked vehicle body proportions, wheels, windows, lights, mirrors, handles, bumpers and material separation.
- Use consistent collision shapes and avoid visual meshes protruding through the road.
- Improve street props, fences, lamps, benches and signs while preserving walkable paths.

## Characters and animation

- Use a consistent rig and material style for player and NPCs.
- Import compatible GLB/GLTF character models and verify skeleton/animation compatibility in 0.6.0.
- Use keyframe clips for idle/walk/run/jump/fall/landing and blend or sequence them only through verified engine features.
- Improve face, hair, clothing folds/seams and material variation without changing the intended character identity.
- Keep animation update cost lower for distant NPCs where supported.

## UI and presentation

- Improve menu, loading and HUD visual consistency, typography and touch target clarity.
- Preserve existing functions and control placement logic.
- Avoid excessive glow, tiny text or low-contrast overlays.

## Required verification

1. Confirm the installed engine is Star3D 0.6.0 Beta or newer.
2. Open a sample 3D project and inspect its native scene, world and script formats.
3. Import one representative character and one small environment test scene.
4. Validate materials, shaders, sky, lighting, shadows, animation and collision.
5. Test on-device at multiple quality presets and check thermal/performance stability.
6. Rebuild the original world in small reversible stages while preserving the original gameplay systems.
7. Build an APK and install/test it before claiming delivery.

## Status

- [x] Global visual upgrade plan added to isolated branch `star3d-port`.
- [x] Official Star3D 0.6.0 Beta feature set checked and recorded.
- [x] Inspect the native 0.6.0 project format and official 3D example generator.
- [x] Create a native-format 3D environment starter with material, sky, fog and lighting settings (runtime rendering test still pending).
- [ ] Prepare and import compatible assets.
- [~] Commit the first environment blockout: roads, buildings, home exterior, park, grove, street lights, parked cars and touch controls. Detailed assets and original gameplay systems remain pending.
- [ ] Profile all quality presets on Android.
- [ ] Build, install and verify APK.

The original Godot `main` branch remains preserved.


## Native starter implementation (2026-12-01)

A native Star3D project folder now exists at `STAR3D_PORT/STICKMAN_STAR3D/`. Its `scenes/scene1` contains 487 elements and uses the element defaults from the official Star3D source. Static validation confirms valid JSON, no duplicate element names, all required default fields present, and valid serialized `ThirdPersonController3D` behavior parameters. This is a source-format validation only; the scene has not yet been opened or rendered in the Android editor.
