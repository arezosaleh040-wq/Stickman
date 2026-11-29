# Stickman — realistic UE5 visual target

The visual direction is grounded, cinematic, and realistic. Build one polished district with a signature plaza, a dedicated park, and a separate parking lot before expanding the open world.

## District composition
- Use `Unreal/CITY_LAYOUT.md` as the placement authority: plaza at the center, tree-dense park to the north-west, dedicated parking to the south-east.
- Remove trees from the plaza interior, road medians, junction corners, sidewalks, and parking spaces. Concentrate dense varied trees and layered planting inside the park.
- Keep roads, crossings, sidewalks, building entrances, park paths, and parking routes visually clear and physically separated.

## Art direction
- Real-world proportions and believable scale for streets, doors, vehicles, sidewalks, street furniture, and buildings.
- PBR materials with carefully authored roughness, metallic, normal, and ambient-occlusion detail.
- Dense but controlled city dressing: road markings, curbs, signs, windows, balconies, cables, drains, traffic lights, benches, bins, and varied storefronts.
- Natural sky, sun angle, atmospheric perspective, distant skyline, and restrained day/night cycle.
- Park-only tree clusters with varied silhouettes, convincing leaf materials, wind animation, and distance-based LOD.
- Vehicles with clean silhouettes, detailed wheels, glass, paint, headlights, brake lights, and believable suspension/handling animation.
- Character models with realistic proportions, layered clothing materials, facial detail, and high-quality locomotion/idle animations.
- Cinematic camera composition and restrained color grading; avoid excessive bloom, oversaturated colors, and fake plastic materials.

## Reference-quality pillars
1. **Environment:** detailed buildings, clean street layout, signature landscaped park, and a visually strong plaza.
2. **Lighting:** strong sun/sky balance, contact shadows where supported, warm/cool contrast, and carefully placed practical lights.
3. **Materials:** physically plausible surfaces, visible micro-detail at close range, and material variation to avoid repetition.
4. **Vehicles:** reflective but controlled paint/glass, detailed wheels, road contact, and readable motion.
5. **Animation and AI:** stable locomotion, clean navigation, safe crossing behavior, and vehicle routes without clipping or deadlocks.
6. **Atmosphere:** layered sky, haze, distant objects, weather variation, and subtle environmental motion.

## Mobile-first quality strategy
The goal is the highest visual quality the target phone can sustain, not blindly enabling every expensive PC/console feature. Maintain separate Low, Medium, High, and Epic tiers. Epic is a development target until real device profiling proves it stable.

- Use Mobile Deferred on supported Vulkan devices for dynamic lighting and decals.
- Keep a Mobile Forward fallback for devices/drivers where Deferred is unavailable or unstable.
- Use LOD/HLOD, occlusion, instancing, texture streaming, and world partition/streaming to manage a city.
- Prefer authored/baked lighting for static areas when it produces a better performance-quality balance.
- Keep shadow distance, dynamic light count, foliage density, crowd count, and transparent effects under strict budgets.
- Test frame pacing, GPU/CPU time, memory, heat, and battery drain on actual Android hardware.

## High-end experimental path
Android Desktop Renderer with Vulkan SM5 and Lumen may be evaluated as a separate experimental build only for compatible high-end devices. It is not the baseline Android configuration. Nanite is not available in the standard Mobile Renderer. Never promise a console/PC-equivalent result on a phone without measured evidence.

## Current implementation status
The repository contains rendering configuration, a C++ scalability helper, and visual/layout briefs. There is not yet a playable Unreal scene, finished character, city, vehicle, production materials, lighting pass, animation set, or Android package. These documents define the target; they do not claim those assets have been created or rendered.

## Premium visual cleanup and roundabout pass

- The central square is replaced by a true 360-degree traffic roundabout: a continuous asphalt ring, four controlled approach arms, broken circular lane markings, a raised low-profile central island, and zebra crossings outside the ring.
- Keep the center island low and uncluttered. No tall trees, oversized sculptures, floating props, decorative objects inside lane envelopes, or props that obstruct sightlines.
- Remove placeholder-looking clutter, duplicate street furniture, random roadside trees, mismatched scale props, and any object that floats, intersects, clips, or blocks vehicle/pedestrian paths.
- Trees belong in the dedicated park only. Use varied real tree meshes with believable trunks, branching silhouettes, leaf translucency, wind response, per-instance variation, collision on trunks only, and distance LODs. Do not use primitive sphere canopies in the final art pass.
- Vehicles must be real vehicle meshes with coherent proportions, wheel/tire geometry, glass, lamps, interior detail, physically based paint and clear coat. Use reflection captures or renderer-supported reflections, never fake bright white strips as reflections. No primitive-box cars in the presentation build.
- Pedestrians must use rigged human meshes, correct skeletons, natural locomotion blend spaces, foot placement, facial/clothing materials and animation LOD. No capsule/primitive people in the presentation build.
- Sky must be built as a coherent UE5 lighting setup: Sky Atmosphere, physically sized Directional Light, Sky Light, Height Fog, and a properly authored Volumetric Cloud material. Tune exposure and cloud lighting together; avoid flat cards, overblown sun discs, neon saturation and excessive bloom.
- Building façades need real modular mesh detail, glass, trims, balconies, recesses and varied rooflines. Do not present grey primitive blocks as final architecture.
- Keep all final art assets aligned to world scale and ground plane. Run collision, navigation, traffic swept-path and camera-framing checks after each dressing pass.

**Important:** the current C++ blockout provides the roundabout and district massing only. These quality requirements are the production target, not a claim that final vehicle, human, foliage or sky assets are already present.
