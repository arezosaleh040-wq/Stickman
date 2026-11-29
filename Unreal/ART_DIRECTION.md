# STICKMAN: SHADOW WORLD — UE5 Visual Production Brief

This is the visual target and implementation checklist for the existing Stickman project. It is a production brief, not a claim that the art assets or a playable level already exist.

## Overall target
Build one cohesive, believable open-world city with a premium third-person adventure presentation. Prioritize a polished, dense city district first; expand the world only after the district runs reliably on the target Android phone.

## 1. City and environment
- A large, readable central plaza as the visual landmark, with a clear skyline and a mix of modern mid-rise buildings, homes, shops, balconies, windows, roof details, signs, street furniture, and believable entrances.
- Layered streets with sidewalks, curbs, drains, lane markings, crosswalks at intersections, traffic lights, street signs, bus stops, benches, bins, and street lamps.
- Strong composition: a clear main avenue, side streets, a small park, and distant building silhouettes to create depth without rendering the entire city at once.
- Use modular building kits, trim sheets, shared materials, instancing, HLODs, occlusion, and LODs to control draw calls and memory.
- Avoid clutter, floating props, broken pavement seams, repeated black strips, and objects intersecting the road.

## 2. Vehicles
- Use detailed, correctly proportioned vehicle meshes with clean silhouettes, wheels aligned to the road, readable headlights/taillights, glass, mirrors, tires, and interior silhouettes.
- Physically based paint with controlled clear-coat highlights and environment reflections; metal, glass, rubber, and plastic must have distinct roughness values.
- Reflections must be chosen for the actual Android renderer and device. Do not promise desktop-quality ray tracing or assume Lumen works on the target phone.
- Vehicle movement should be smooth and stable, with sensible spacing and no sudden snapping or clipping.

## 3. People and animation
- Create varied pedestrian characters with consistent scale, believable proportions, distinct clothing materials, and clean silhouettes.
- Add properly rigged skeletal meshes and animation sets: idle, walk, turn, stop, and simple ambient actions.
- Use animation blending and navigation with conservative crowd counts; pedestrians should stay on sidewalks and avoid vehicles and one another.
- No placeholder primitives in the final visual pass.

## 4. Sky, sun, lighting, and weather
- Create a cinematic sky with a clear sun direction, layered atmospheric depth, soft cloud formations, and a restrained color grade.
- Use Sky Atmosphere, Directional Light, Sky Light, and Exponential Height Fog as the foundation. Add volumetric clouds only after verifying their material and performance on the target device.
- Tune exposure, bloom, and tone mapping to preserve highlights; avoid blown-out white skies and over-saturated colors.
- Use baked or carefully budgeted dynamic lighting where needed. Validate shadow distance, cascade count, and contact shadow cost on Android.
- Day/night changes are optional until the base daytime scene is stable.

## 5. Materials and surface detail
- Use physically based materials with coherent albedo, roughness, metallic, and normal maps.
- Add subtle variation to asphalt, concrete, painted road lines, brick, glass, roof tiles, foliage, and vehicle paint.
- Use decals sparingly for road wear, signs, and surface variation. Avoid excessive texture resolution and material-slot counts.
- Prevent texture stretching, visible tiling, z-fighting, and mismatched texel density.

## 6. Vegetation
- Use varied tree silhouettes, shrubs, and grass clumps with consistent scale and natural placement.
- Wind animation should be subtle and use a shared Material Parameter Collection; do not move trunks unrealistically.
- Use masked foliage materials and LODs. Keep dense foliage away from critical driving and navigation paths.

## 7. Camera and presentation
- Third-person camera should frame the character clearly, avoid clipping into walls, and transition smoothly.
- Keep the horizon and key landmarks readable. Use restrained camera shake only when justified.
- Provide a first-person option only after third-person movement and camera collision are stable.

## 8. Mobile performance tiers
- Epic: highest supported mobile settings, not desktop-only features.
- High: improved view distance, shadows, effects, and texture quality.
- Medium: balanced shadows, effects, and foliage density.
- Low: reduced view distance, shadows, particles, and foliage density.
- All tiers must remain visually coherent. Never enable a feature just because it exists in desktop UE5; verify it on the actual Android GPU and renderer.

## 9. Acceptance checklist
- A complete representative city block exists with no placeholder meshes.
- One vehicle has convincing paint, glass, wheels, lighting, and stable movement.
- Pedestrians have working rigs, locomotion, and navigation.
- Sun, sky, clouds, fog, and exposure look consistent in a real device capture.
- No obvious z-fighting, floating props, broken road markings, texture seams, or camera clipping.
- Profile frame time, memory, thermals, and stability on the target phone at every quality tier.
- Capture matching screenshots from the same camera position for visual regression.

## Important status
The repository currently contains the UE5 migration scaffold and this visual target. Models, materials, animations, a finished city map, and an Android package still need to be authored and tested in Unreal Editor. This brief does not create those assets by itself.
