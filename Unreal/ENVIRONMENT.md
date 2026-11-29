# Environment art and foliage setup

## District layout authority
Follow `Unreal/CITY_LAYOUT.md` for exact placement. The plaza interior, street medians, junction corners, sidewalks, and parking stalls are intentionally tree-free. The dense tree planting belongs inside the dedicated north-west park only, with small controlled landscape beds at its perimeter.

## Park foliage
- Build several distinct tree species and silhouettes; avoid repeating one identical tree everywhere.
- Create a layered canopy: trunk, major branches, mid-size branches, and leaf clusters.
- Use high-quality PBR bark and leaf materials with translucency/subsurface only where supported.
- Create LODs for trees and bushes. Use dense close foliage and progressively simpler distant silhouettes.
- Place trees in planned groves and perimeter bands inside the park; preserve visibility at the main entrance, paths, fountain court, play area, and service access.
- Add shrubs, flower beds, ground cover, and varied grass only inside bounded park planting beds. Keep all pedestrian paths clear.

## Wind animation
The C++ actor `AStickmanWindController` drives a Material Parameter Collection:
- Scalar: `WindStrength`
- Vector: `WindDirection`

Create a Material Parameter Collection asset in Unreal Editor with those exact parameter names. Assign it to an instance of `AStickmanWindController` placed in the level. In each foliage material, read the collection values and connect them to World Position Offset. Use vertex color (for example, red channel) to mask the trunk/branch base so leaves move more than the trunk. Use a slow broad sway plus a smaller faster leaf flutter; do not move every vertex equally or trees will look like rubber.

The C++ driver is only the wind signal source. Visible movement requires the collection asset, foliage materials, vertex masks, tree meshes, and a level actor to be created in Unreal Editor.

## High-fidelity scene checklist
- Follow the plaza / park / parking positions in `CITY_LAYOUT.md`.
- Clean plaza paving and roads after removing misplaced trees; no empty pits, black patches, or broken ground.
- Park paths, accessible crossings, planting beds, fountain edges, and service gaps remain readable and unobstructed.
- Parking bays, entry/exit lanes, pedestrian spine, and vehicle swept paths remain tree- and prop-free.
- Natural sky and sun, controlled exposure, atmospheric depth.
- Detailed building facades, windows, doors, balconies, and varied materials.
- Trees with wind-driven leaves, subtle grass movement, and distant foliage LODs inside the park.
- Contact between vehicles/characters and the ground; no floating props.
- Cinematic but restrained post-process; preserve readable materials and natural colors.

## Performance and validation
Use the highest quality preset only after checking frame pacing, memory, heat, and stability on the actual phone. High-quality assets and careful composition often look better than simply increasing every graphics slider. This source is not yet compiled or visually tested.
