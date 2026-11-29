# STICKMAN: SHADOW WORLD — UE5 Visual Production Brief

This is the production target for the existing Stickman project. The first district's precise placement is defined in `Unreal/CITY_LAYOUT.md`. This document does not claim that the art assets or playable level already exist.

## Overall target
Build a believable, cinematic open-world city. First complete one dense, polished district with a clean central plaza, a lush signature park to its north-west, and a separate parking lot to its south-east. Expand only after the district runs reliably on the target Android phone.

## 1. City and plaza
- A large central plaza with a clear open pedestrian core, clean stone paving, strong sightlines, and a readable skyline.
- Remove ordinary trees and large planters from the plaza interior, street medians, junction corners, sidewalks, building entrances, and parking spaces. The intentionally dense tree zone is the dedicated park.
- Use a mix of modern mid-rise buildings, homes, shops, balconies, windows, roof details, signs, and believable entrances.
- Streets need aligned curbs, drains, lane markings, crossings, traffic lights, street signs, bus stops, benches, bins, and lamps.
- Avoid clutter, floating props, broken pavement seams, duplicate furniture, black strips, and objects intersecting roads.

## 2. Signature park
- Place the lush park north-west of the plaza, connected by a wide accessible marked crossing.
- Include a loop promenade, central fountain/reflecting-pool court, flower gardens, layered lawns, varied tree groves, shaded seating, picnic tables, play zone, outdoor fitness corner, drinking fountain, bins, bicycle racks, and elegant lighting.
- Keep clear sightlines at entrances, crossings, playground, fountain, and service access. Use proper collision on trunks and structures, not on leaves or grass.
- Animate foliage subtly with a shared wind parameter collection; use LODs, instancing, and culling.

## 3. Dedicated parking lot
- Place the separate parking lot south-east of the plaza, outside the pedestrian core and park.
- Give it distinct entry and exit roads, one-way circulation, angled/marked parking bays, accessible bays, EV charging bays, wheel stops, drainage, signage, and lighting.
- Connect it to the plaza by a protected pedestrian route with curb ramps and marked crossings.
- Keep trees, poles, signs, and props out of bays, door-clearance areas, turning radii, and vehicle swept paths.

## 4. Vehicles
- Use detailed, correctly proportioned vehicle meshes with clean silhouettes, aligned wheels, headlights/taillights, glass, mirrors, tires, and interior silhouettes.
- Physically based paint with controlled clear-coat highlights and environment reflections; metal, glass, rubber, and plastic must have distinct roughness values.
- Use the reflection method supported by the selected Android renderer. Do not assume desktop ray tracing or Lumen works on the target phone.
- Traffic follows a dedicated lane graph, not the pedestrian NavMesh. Validate turns, following gaps, junction occupancy, parking transforms, and stuck recovery.

## 5. People and navigation
- Create varied pedestrian characters with believable proportions, distinct clothing, and clean silhouettes.
- Add properly rigged skeletal meshes and idle, walk, turn, stop, and ambient animations.
- Use a separate pedestrian NavMesh for plaza, park paths, sidewalks, and parking pedestrian routes. Cross roads only at designated smart-link crossings.
- Add obstacle avoidance, repathing, stuck detection, controlled crowd density, and animation LODs. Never spawn NPCs inside vehicles or obstacles.

## 6. Sky, sun, lighting, and weather
- Use Sky Atmosphere, Directional Light, Sky Light, Height Fog, and a compatible volumetric cloud material.
- Create layered clouds, soft sunlit edges, atmospheric depth, controlled exposure, natural colors, and restrained bloom.
- Verify shadows, cloud material, reflection methods, and dynamic effects on the actual Android renderer.

## 7. Materials and surface detail
- Use physically based materials with coherent albedo, roughness, metallic, and normal maps.
- Add subtle variation to asphalt, concrete, plaza stone, painted road lines, brick, glass, roof tiles, foliage, and vehicle paint.
- Prevent texture stretching, visible tiling, z-fighting, and mismatched texel density.

## 8. Mobile performance tiers
- Epic: highest supported mobile settings, not desktop-only features.
- High: improved view distance, shadows, effects, and texture quality.
- Medium: balanced shadows, effects, and foliage density.
- Low: reduced view distance, shadows, particles, and foliage density.
- Validate all tiers on the target Android phone; do not promise a frame rate before measurement.

## 9. Acceptance checklist
- Plaza, roads, medians, sidewalks, and parking spaces are tree-free and have clean rebuilt surfaces.
- The north-west park is lush, detailed, navigable, and has safe sightlines.
- The south-east parking lot has clear entry/exit, marked bays, and unobstructed vehicle paths.
- NPCs and vehicles use separate navigation systems and pass collision, crossing, turning, and stuck-recovery tests.
- A representative district is visually checked in Unreal Editor and on the target phone.

## Important status
The repository contains the UE5 migration scaffold and design specifications. Models, materials, animations, the finished city map, and an Android package still need to be authored and tested in Unreal Editor.

## Ultimate cinematic visual pass

See `Unreal/ULTIMATE_VISUAL_PASS.md` for the full premium production checklist. The quality bar now explicitly requires realistic authored vehicle meshes and clear-coat reflections, rigged human characters with natural locomotion, varied park-only foliage, a complete UE5 sky and volumetric cloud material, detailed modular building facades, and a clean roundabout with safe vehicle sightlines. Remove all placeholder-looking and nonfunctional clutter from the final presentation.

The Epic scalability tier has been raised as a starting target for view distance, shadow resolution/distance, and texture anisotropy. These are not measured performance results and must be profiled on the target Android device before release.
