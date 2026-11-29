# Environment art and foliage wind setup

## Art direction
Build a clean, believable city district rather than filling the scene with random props. Remove placeholder geometry, floating objects, duplicate street furniture, broken road markings, harsh black strips, oversized props, and decorative clutter that blocks sidewalks or sightlines. Keep road edges, curbs, sidewalks, crossings, street lights, signs, and building entrances aligned to a consistent real-world scale.

## Trees and foliage
- Use several distinct tree species and silhouettes; avoid repeating one identical tree everywhere.
- Create a layered canopy: trunk, major branches, mid-size branches, and leaf clusters.
- Use high-quality PBR bark and leaf materials with translucency/subsurface only where supported.
- Create LODs for trees and bushes. Use dense close foliage and progressively simpler distant silhouettes.
- Place trees in planned rows, parks, medians, and courtyards; preserve visibility at intersections and crossings.
- Add ground cover and varied grass clumps without covering sidewalks or road markings.

## Wind animation
The C++ actor `AStickmanWindController` drives a Material Parameter Collection:
- Scalar: `WindStrength`
- Vector: `WindDirection`

Create a Material Parameter Collection asset in Unreal Editor with those exact parameter names. Assign it to an instance of `AStickmanWindController` placed in the level. In each foliage material, read the collection values and connect them to World Position Offset. Use vertex color (for example, red channel) to mask the trunk/branch base so leaves move more than the trunk. Use a slow broad sway plus a smaller faster leaf flutter; do not move every vertex equally or trees will look like rubber.

The C++ driver is only the wind signal source. Visible movement requires the collection asset, foliage materials, vertex masks, tree meshes, and a level actor to be created in Unreal Editor.

## High-fidelity scene checklist
- Physically plausible scale and consistent street layout.
- Clean road geometry and markings; no random black planes or intersecting meshes.
- Natural sky and sun, controlled exposure, atmospheric depth.
- Detailed building facades, windows, doors, balconies, and varied materials.
- Realistic curb/sidewalk transitions and clean pedestrian routes.
- Trees with wind-driven leaves, subtle grass movement, and distant foliage LODs.
- Contact between vehicles/characters and the ground; no floating props.
- Cinematic but restrained post-process; preserve readable materials and natural colors.

## Performance and validation
Use the highest quality preset only after checking frame pacing, memory, heat, and stability on the actual phone. High-quality assets and careful composition often look better than simply increasing every graphics slider. This source is not yet compiled or visually tested.
