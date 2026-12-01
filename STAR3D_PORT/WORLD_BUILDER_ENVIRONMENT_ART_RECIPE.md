# STICKMAN — Star3D 0.6.0 Environment Art Direction

Target branch: `star3d-port`  
Target editor: Star3D 0.6.0 Beta  
Purpose: concrete World Builder production recipe for the original Stickman map. This is a build blueprint, not a claim that the world has already been imported or rendered in-game.

## Art direction

**Cinematic stylized realism**: believable scale and lighting, rich but controlled colors, detailed silhouettes, readable paths and mobile-friendly geometry. Keep the original Stickman map layout and gameplay routes recognizable.

Palette:
- City: warm limestone/plaster, muted brick, charcoal asphalt, cool glass, dark painted metal.
- Park: layered greens, warm timber, stone paths, flower accents.
- Forest: deep pine and olive greens, varied bark, mossy rocks, fern/ground-cover tones.
- Lighting: warm late-afternoon sun, cool sky fill, soft atmospheric distance.

## World layout

Keep the existing map footprint and recognizable locations. Rebuild in connected passes:

1. **Terrain foundation** — sculpt gentle height variation; flatten roads, building pads and gameplay routes. Blend grass, dirt and rock instead of using one flat green surface.
2. **Road network** — main road, side streets, intersections, sidewalks and curb transitions. Keep collision/walkable areas clear.
3. **Residential block** — retain the original home location; improve roof silhouette, wall material separation, windows, doors, trim, porch and exterior lights.
4. **City block** — vary building height and facade rhythm; use balconies, window recesses, roof parapets, signs and ground-floor storefronts.
5. **Park** — curved paths, lawn islands, benches, lamps, rocks, shrubs and grouped trees. Keep paths wide enough for player and NPC movement.
6. **Large forest** — create a broad continuous woodland zone, with a readable main trail, smaller clearings, varied tree heights, rocks, shrubs and ground cover. Avoid a uniform grid of trees.
7. **Water feature** — place a pond or stream where it does not block navigation; use the built-in water types and keep collider boundaries clear.
8. **Street props and vehicles** — add lamps, fences, bins, benches, signs and parked cars with consistent scale and collision.

## Star3D World Builder settings and use

- Use the built-in World Builder terrain, tree/house assets, water and effects.
- Use box colliders for buildings and props, mesh colliders only for irregular static shapes where needed, and avoid dense mesh colliders on moving objects.
- Use the engine's terrain paint layers for grass, dirt, rock and sand transitions.
- Set a clear afternoon environment first; tune fog and cloud amount only after the scene reads well without them.
- Use the sky-image option for a high-quality sky panorama. Do not rely on a flat single-color sky.
- Use shadows selectively and verify stability at the target phone's resolution.
- Add shader-library effects sparingly: glass on windows, subtle emissive lamps, restrained water response. Avoid hologram/fantasy shaders on ordinary buildings.

## Asset quality rules

- Prefer GLB/GLTF assets with consistent real-world scale and clean pivots.
- Keep texture dimensions appropriate for mobile; use mipmaps and compressed textures where the importer supports them.
- Use shared materials for repeated props and vegetation.
- Avoid excessive transparent foliage, overlapping surfaces, tiny geometry and high-poly collision meshes.
- Use LOD/distance simplification if the installed build exposes it; otherwise reduce far-away prop density manually.
- Keep the player route, doors, vehicle access and interaction points unobstructed.

## Lighting and atmosphere pass

1. Set sun direction and warm key light for late afternoon.
2. Add cool ambient fill so shaded walls and forest paths remain readable.
3. Tune fog to create depth in the distant skyline without hiding gameplay.
4. Use the sky image/skybox and tune the horizon to meet the terrain naturally.
5. Add subtle emissive windows and street lamps for evening readability.
6. Check shadow acne, detached shadows and flicker while moving the camera.

## Mobile quality tiers

| Tier | World density | Shadows | Effects |
|---|---|---|---|
| Low | Sparse distant props/foliage | Short range / low cost | Water and glow reduced |
| Medium | Normal density | Moderate | Limited particles |
| High | Full intended density | Higher stable quality | Selected shader effects |
| Ultra | Highest density only if stable | Highest stable quality | Full restrained effects |

Do not force a tier that overheats the phone or causes unstable frame pacing.

## Acceptance checklist

- [x] First native scene blockout includes a home, city buildings, roads, park and a large grove (exact original map alignment still needs comparison).
- [ ] Ground material blending and terrain painting still need a dedicated pass.
- [~] Building height variation and window facades are present in the primitive blockout; imported detailed models remain pending.
- [~] A large multi-row tree grove is present; varied imported tree assets, undergrowth and finished trails remain pending.
- [~] Fountain, benches, street lights and parked-car blockouts are present; detailed vehicle meshes and collision review remain pending.
- [x] Warm gradient sky, ambient fill, sun, fog and shadows configured (runtime appearance still needs device/editor verification).
- [ ] Gameplay route and interaction validation remains pending.
- [ ] Mobile quality tiers still need profiling on the target Android device.
- [ ] Exported APK is installed and tested before delivery is claimed.

## Current implementation status

- [x] Verified the relevant Star3D 0.6.0 World Builder features from the engine release notes/source.
- [x] Added this full-map art direction and production recipe to the isolated `star3d-port` branch.
- [x] Added a native-format Star3D starter scene at `STICKMAN_STAR3D/scenes/scene1` (editor import/render verification pending).
- [ ] Integrate and verify all original gameplay systems.
- [ ] Export and test the APK.

The Godot `main` branch is untouched by this Star3D planning work.
