# Stickman — world asset and visual production brief

Follow `Unreal/CITY_LAYOUT.md` for the exact first-district layout. This brief is an asset target, not a claim that assets already exist.

## 1. Buildings and homes
- Replace primitive placeholder blocks with modular architectural kits: believable facade proportions, roof silhouettes, balconies, doors, frames, window recesses, gutters, drainpipes, vents, exterior lights, and varied roof equipment.
- Use multiple building families and material palettes; avoid copy-pasted identical facades.
- Make selected ground-floor homes and shops enterable. Interior spaces need room-scale proportions, furniture silhouettes, practical lights, doors, and navigation collision.
- Use trim sheets, tileable PBR materials, decals, and mesh variation to get high detail without repeating obvious patterns.
- Build collision and LODs; use HLOD and level streaming for distant blocks.

## 2. People and pedestrian AI
- Use high-quality, realistically proportioned human characters, not blocky, toy-like, or placeholder figures.
- Use clean facial geometry, believable eyes and skin shading, detailed hair, layered clothing, fitted shoes, and natural body proportions.
- Add idle variations, walk, jog, run, turns, start/stop, sit/stand, conversation, crossing, and entering/exiting vehicles.
- Give pedestrians varied outfits, colors, hairstyles, accessories, and animation timing.
- Use the separate pedestrian NavMesh and designated crossing links in `CITY_LAYOUT.md`; never send pedestrians through traffic lanes, tree trunks, fountains, parked cars, or closed landscaping.
- Use stuck detection and repathing; never let an NPC repeatedly push against obstacles. Use animation LODs and crowd density controls.

## 3. Vehicles and parking
- Use detailed vehicle models with accurate proportions, glass, headlights, tail lights, mirrors, wheels, tires, brake discs, interiors, and underbody details where visible.
- Automotive paint needs a convincing clear-coat finish: broad soft highlights, sharper reflections at grazing angles, subtle metallic response, and reflections of sky, clouds, buildings, and nearby lights.
- Use separate PBR materials for painted metal, chrome, glass, rubber, plastic, and interior surfaces.
- Add wheel rotation, steering angle, suspension travel, brake/reverse lights, turn signals, and grounded tire contact.
- Use reflection captures or the supported real-time reflection method for the selected mobile renderer; verify on the target Android device. Do not assume desktop-only screen-space or ray-traced reflections work on mobile.
- Use the parking lot's designated entry, exit, aisle directions, and validated bay transforms from `CITY_LAYOUT.md`. Parked cars must align to bays and leave pedestrian routes and door clearance open.
- Traffic uses a lane graph separate from pedestrian navigation. Add following gaps, junction occupancy checks, crossing yield behavior, swept-path validation, and recovery from stuck states.

## 4. Roads and street details
- Clean road geometry, consistent lane widths, sidewalks, curbs, crossings, drains, manholes, road patches, lane paint, traffic lights, street signs, poles, benches, bins and storefront props.
- Remove random floating/intersecting props, black strips, duplicated clutter, oversized objects, broken markings, and objects that block walking or driving routes.
- Ensure all props sit on the ground and align to the street grid.

## 5. Signature park — north-west district
- Place a dedicated park on the north-west side of the plaza, with a wide entrance facing the plaza and an accessible marked crossing between them.
- Build a loop promenade, curved secondary paths, central fountain/reflecting-pool court, layered gardens, open lawn, shaded seating, picnic tables, drinking fountain, bins, bicycle racks, and elegant path lights.
- Add a visible play zone with safe surfacing and guardian seating; add a small outdoor fitness corner and optional kiosk/restroom at the outer edge.
- Populate the park with varied broadleaf shade trees, upright trees, flowering trees, shrubs, flowers, ground cover, and lawn in intentional clusters.
- Preserve clear sightlines at entrances, around the fountain, playground, crossings, and service access. Tree collision must match trunks; do not use collision on individual leaves or grass.
- Use LODs, instancing, cull distances, and subtle wind-driven foliage.

## 6. Dedicated parking lot — south-east district
- Place a separate surface parking lot south-east of the plaza, outside the park and pedestrian core.
- Provide distinct entry and exit roads, one-way aisle circulation, marked bays, accessible bays near the pedestrian route, EV charging bays, wheel stops, drainage, signage, and lighting.
- Connect the lot to the plaza sidewalk with a protected pedestrian spine, raised/marked crossings, curb ramps, tactile paving, and bollards.
- Keep trees and all fixed props out of parking stalls, turning radii, door-opening zones, and vehicle swept paths. Use only small perimeter planting where sightlines are unaffected.

## 7. Sky, clouds and sun — cinematic atmosphere
- Use Sky Atmosphere, Directional Light, Sky Light, height fog, and a compatible volumetric cloud material authored in Unreal Editor.
- Aim for layered clouds with visible depth, soft sunlit edges, and subtle color variation. Avoid flat cloud cards, blown-out skies, and an oversized glowing sun.
- Tune exposure, sky light, fog, cloud lighting, and post-process together. Enable day/night only after the full lighting setup is stable.

## 8. Final look and mobile validation
Aim for a polished, realistic open-world scene: detailed buildings, a clean open plaza, lush park, functional parking, glossy vehicles, lifelike pedestrians, layered dramatic clouds, beautiful sun, natural color, and stable navigation.
- Choose reflection, shadow, anti-aliasing, cloud and post-process methods supported by the selected Android renderer and target GPU.
- Keep scalable quality tiers; test frame pacing, heat, memory, shader compilation, transparency sorting, and stability on the intended phone.
- All meshes, rigs, animation blueprints, materials, level layout, lighting, and device screenshots must be produced in Unreal Editor and committed before calling the result finished.
