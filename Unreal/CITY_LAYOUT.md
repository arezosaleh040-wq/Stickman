# Central Plaza, Dedicated Parking Lot & Signature Park — UE5 Layout

This is the authoritative placement brief for the first polished city district. It defines where the new spaces belong and how pedestrians, NPCs, and vehicles must interact. It is not a generated Unreal map or a claim that the meshes already exist.

## Coordinate convention and district arrangement
Use the central plaza as the anchor: plaza center = (0, 0), north = +Y, east = +X. Keep all dimensions in centimeters and use a consistent world scale.

- **Central plaza:** keep the existing central open space as the visual landmark. Preserve its clear central sightline and open pedestrian surface. Remove ordinary street trees, tree planters, and decorative tree props from the plaza interior, road medians, junction corners, sidewalks, and parking stalls.
- **Signature park:** place the park on the **north-west side** of the plaza, across a low-speed local access street. Its main pedestrian entrance faces the plaza and connects to the plaza by a wide, marked, accessible crossing. The park is the one intentionally tree-dense zone.
- **Dedicated parking lot:** place the parking lot on the **south-east side** of the plaza, outside the plaza pedestrian core and outside the park. Give it a separate vehicle entrance from the east-side local road and a separate exit onto the south-side local road. Do not route parking traffic through the plaza.
- **Road hierarchy:** keep the main avenue on the east edge and the secondary local streets around the plaza. The park access street is low-speed. No parking queue may spill into the main avenue or across a pedestrian crossing.

## 1. Remove and relocate existing trees
- Remove trees and large planters from the central plaza, road medians, intersections, sidewalk clear zones, building entrances, parking aisles, and vehicle turning areas.
- Do not leave empty tree pits, broken pavement, black patches, floating soil decals, or visible removal scars. Rebuild the ground surface with continuous paving/asphalt and matching material blends.
- Reuse suitable tree assets inside the park rather than scattering them around the plaza. Keep only low shrubs/flowers in carefully bounded landscape beds where they do not reduce visibility.
- Maintain clear sight triangles at every junction and crossing. No trunk, canopy, sign, or bench may obstruct the driver's or pedestrian's view.

## 2. Signature park — north-west of plaza
Create a premium, inviting urban park with a readable loop path and a calm central focal point:
- A wide main pedestrian promenade from the plaza-facing entrance to a central circular garden/fountain court.
- A continuous accessible loop path around the park; secondary curved paths branch to smaller garden rooms without creating dead ends.
- Dense but art-directed tree groups: varied broadleaf shade trees, a few narrow upright species, flowering trees, and smaller ornamental trees. Avoid identical repeated silhouettes.
- Layer planting in clear zones: canopy trees, mid-height shrubs, flower beds, ground cover, and trimmed lawn. Keep planting out of paths and keep low planting near crossings.
- A central fountain or shallow reflecting pool with safe perimeter paving, subtle water material, controlled highlights, and no slippery-looking oversaturation.
- Children's play area with age-appropriate play structures, soft safety flooring, benches for guardians, and clear visibility from the path.
- Outdoor fitness corner, small open lawn for activities, picnic tables, shaded seating, drinking fountain, waste/recycling bins, bicycle racks, and elegant park lighting.
- A small kiosk/café pavilion and public restroom building can sit on the park's outer edge, with doors facing the path and service access kept away from pedestrian routes.
- Add subtle ambient details: butterflies/birds only if inexpensive, moving leaves, grass variation, flower motion, fountain particles kept low, and warm evening lights.
- Provide at least two clear emergency/service access gaps; do not block them with props, hedges, benches, or tree roots.

### Park planting and collision rules
- Use tree clusters around the outer boundary and selected interior groves; leave open sightlines through the main entrance, across the central court, and around the play area.
- Tree trunks and planter edges need collision that matches their visible geometry. Canopies should not create invisible walls at pedestrian height.
- Use simple collision for distant trees and foliage; disable collision on tiny decorative leaves and grass.
- Use tree LODs, instancing, cull distances, and a shared wind parameter collection. Keep wind sway subtle and vary phase so every tree does not move in sync.

## 3. Dedicated parking lot — south-east of plaza
- Build a clearly bounded, well-lit surface parking lot with a one-way circulation loop.
- Put the entrance on the east-side local road and the exit on the south-side local road. Use separate entry/exit lanes, stop lines, directional arrows, speed signs, and a small gate/booth only if it does not create a queue.
- Use two-way aisle segments only where required; prefer one-way aisles and angled parking bays to reduce reversing conflicts.
- Provide standard car bays, a few accessible bays nearest the pedestrian route, family bays, and EV charging bays. Mark each bay cleanly and keep accessible routes unobstructed.
- Add a pedestrian spine from parking to the plaza sidewalk with raised/painted crossings, curb ramps, tactile paving, bollards, and lighting. Do not let pedestrians walk through the vehicle entrance throat.
- Add wheel stops, curb islands, drainage, payment kiosk/signage, numbered zones, and modest planting only at outer corners where sightlines remain open.
- Do not put trees, lamp posts, signs, kiosks, or bollards inside parking stall footprints or vehicle swept paths. Keep columns and walls outside door-opening clearance.
- Ensure parking aisle width and turning radii are validated against the largest vehicle in the game; no car should need to clip a curb or reverse into a pedestrian path to exit.

## 4. NPC pedestrian navigation — no stuck or crossing bugs
- Create a dedicated NavMesh for plaza, park paths, sidewalks, and parking pedestrian paths. Exclude road lanes, water, fountain basins, planters, tree trunks, parked cars, and building interiors unless explicitly walkable.
- Connect plaza ↔ park and plaza ↔ parking pedestrian routes only through the designated crossings and sidewalks.
- Add NavModifierVolumes for planting beds, fountain, play equipment, inaccessible landscaping, and vehicle-only surfaces.
- Use distinct smart-link crossings at marked crosswalks. Pedestrians wait for a safe crossing window; never allow random mid-block road crossing.
- Give each NPC a stable destination and a timeout/repath rule. If blocked, pause, choose a nearby reachable point, and never repeatedly push into a vehicle, tree, bench, or wall.
- Use capsule collision sized to the character; avoid oversized invisible collision around foliage and decorative props.
- Keep crowd density controlled. Use animation LODs and lower update frequency for distant NPCs. Do not spawn every NPC at the same point or on top of vehicles.

## 5. Vehicle traffic and parking — no clipping or gridlock
- Separate vehicle navigation from pedestrian NavMesh. Use lane spline paths or a traffic graph with explicit lane direction and junction links.
- Add stop/yield logic at the park crossing, plaza crossings, and parking entry/exit. Vehicles must stop before the crosswalk, not on top of it.
- Use vehicle-sized collision and swept-path tests for every turn. Keep lane splines centered and away from curbs, tree trunks, lamp posts, benches, and parked vehicles.
- Parked vehicles must snap to validated parking transforms, align to the bay direction, keep wheel contact with the ground, and leave door/exit clearance.
- Reserve a minimum following gap and a junction occupancy rule; do not let vehicles enter an intersection or narrow aisle if the exit is blocked.
- Add stuck detection: if a vehicle cannot progress, safely despawn/re-route ambient traffic rather than leaving it blocking the road.
- Avoid spawning moving traffic inside the parking lot or inside the park. Parked cars are static obstacles; moving cars use only marked vehicle lanes.

## 6. Premium visual treatment
- Plaza: clean stone paving, subtle roughness variation, elegant benches and lights, crisp edge details, clean sightlines, and a strong view toward the park entrance.
- Park: rich greens, varied canopy silhouettes, layered flower beds, realistic bark/leaf PBR, water reflections where supported, warm path lighting, and natural shadow patterns.
- Parking: premium asphalt, crisp painted bays, clear arrows, concrete wheel stops, reflective but restrained signage, realistic vehicle paint clear-coat, glass and tire materials.
- City: detailed building facades, balconies, storefronts, window reflections, road drains, manholes, curbs, traffic lights, street signs, and distant skyline.
- Lighting: physically plausible sun/sky balance, soft shadowing where supported, restrained bloom, controlled exposure, atmospheric depth, and no blown-out sky.
- Vehicles: clear-coat paint and environment reflections using the method supported by the chosen Android renderer; do not assume ray tracing or desktop Lumen is available on mobile.

## 7. Mobile performance and quality gates
- Build and validate one representative block before expanding the district.
- Use modular meshes, HLOD, LODs, instancing, texture streaming, occlusion, and cull distances.
- Use simple collision for park props and distant objects; avoid per-leaf collision and complex collision on decorative geometry.
- Use scalable foliage density, shadow distance, effects, and crowd count. The densest tree clusters belong in the park, not across the whole city.
- Profile CPU/GPU frame time, memory, thermal behavior, and stability on the target Android phone at Low, Medium, High, and Epic.
- Do not label the scene finished until the Unreal Editor map is built, AI routes are tested, vehicles pass swept-path tests, and a device capture confirms the visual result.

## Acceptance tests
1. Plaza interior, road medians, junction corners, sidewalks, and parking stalls contain no leftover trees or broken ground patches.
2. The north-west park contains the dense tree collection, layered planting, loop paths, fountain court, play zone, seating, and lighting.
3. The south-east parking lot has distinct entry/exit, marked bays, accessible pedestrian connection, and no tree or prop blocking any vehicle path.
4. NPCs can travel between plaza, park, and parking sidewalk routes without entering vehicle lanes except at designated crossings.
5. Vehicles can circulate, park, and exit without clipping, reversing into pedestrians, blocking intersections, or spawning inside obstacles.
6. The scene is visually checked in Unreal Editor and on the target Android device; no claim of successful testing before that occurs.
