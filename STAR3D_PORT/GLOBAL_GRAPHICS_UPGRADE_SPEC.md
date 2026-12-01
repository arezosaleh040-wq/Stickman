# Stickman — Global graphics upgrade for Star3D

Target: Star3D Game Engine on Android  
Source: original Godot game on `main`  
Status: graphics implementation specification only; no native Star3D scene, imported assets, runtime test, or APK is claimed.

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
- Improve building silhouettes, roof edges, balconies, windows, doors, trims, facade variation and believable scale.
- Improve road surfaces, curbs, sidewalks, lane markings, intersections and transitions between materials.
- Improve terrain slopes, steps, ground blending and forest floor variation.
- Use level-of-detail or distance-based simplification if supported.
- Avoid excessive tiny geometry and z-fighting.

## Materials and textures

- Use consistent physically plausible or stylized-PBR material response supported by Star3D.
- Create coherent material sets for asphalt, concrete, brick, plaster, glass, metal, wood, soil, grass, bark and foliage.
- Use normal/roughness/metallic maps only when supported and worth their memory cost.
- Ensure texture scale is consistent; avoid obvious stretching, repetition and shimmering.
- Use mipmaps and suitable compression/import settings for Android where supported.

## Lighting, sky and weather

- Build a coherent day-to-night cycle with gradual dawn, daylight, sunset and night transitions.
- Synchronize sky colour, sun direction, ambient light and fog.
- Add two or more slowly drifting cloud layers with parallax if supported.
- Use soft, stable shadows; avoid detached shadows, flicker and excessive acne.
- Keep night scenes readable for gameplay.
- Keep optional weather hooks separate from the initial clear-weather implementation.

## Vegetation and environment detail

- Improve tree trunk/branch/leaf silhouettes and variation.
- Add grass, shrubs and ground cover with density scaled by quality preset.
- Animate foliage subtly, not with distracting high-frequency movement.
- Add distant environmental detail only where it improves depth and does not overwhelm mobile GPU/CPU budgets.

## Vehicles and props

- Improve parked vehicle body proportions, wheels, windows, lights, mirrors, handles, bumpers and material separation.
- Use consistent collision shapes and avoid visual meshes protruding through the road.
- Improve street props, fences, lamps, benches and signs while preserving walkable paths.

## Characters and animation

- Use a consistent rig and material style for player and NPCs.
- Improve face, hair, clothing folds/seams and material variation without changing the intended character identity.
- Blend idle/walk/run/jump/fall/landing smoothly.
- Keep animation update cost lower for distant NPCs where supported.

## UI and presentation

- Improve menu, loading and HUD visual consistency, typography and touch target clarity.
- Preserve existing functions and control placement logic.
- Avoid excessive glow, tiny text or low-contrast overlays.

## Required verification

1. Confirm the exact installed Star3D version and supported renderer/features.
2. Import one representative character and one small environment test scene.
3. Validate materials, lighting, shadows, animation and collision.
4. Test on-device at multiple quality presets and check thermal/performance stability.
5. Integrate changes into the full world in small reversible stages.
6. Build an APK and install/test it before claiming delivery.

## Status

- [x] Global visual upgrade plan added to isolated branch `star3d-port`.
- [ ] Inspect actual Star3D editor/version and native project format.
- [ ] Build and test a small renderer/material/lighting prototype.
- [ ] Prepare and import compatible assets.
- [ ] Upgrade world, buildings, roads, vegetation, vehicles, characters and UI.
- [ ] Profile all quality presets on Android.
- [ ] Build, install and verify APK.

The original Godot `main` branch remains preserved.
