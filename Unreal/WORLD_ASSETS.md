# Stickman — world asset and visual production brief

This is the target for the Unreal Editor art-production pass. It is not a claim that the assets have already been created.

## 1. Buildings and homes
- Replace primitive placeholder blocks with modular architectural kits: believable facade proportions, roof silhouettes, balconies, doors, frames, window recesses, gutters, drainpipes, vents, exterior lights, and varied roof equipment.
- Use multiple building families and material palettes; avoid copy-pasted identical facades.
- Make selected ground-floor homes and shops enterable. Interior spaces need room-scale proportions, furniture silhouettes, practical lights, doors, and navigation collision.
- Use trim sheets, tileable PBR materials, decals, and mesh variation to get high detail without repeating obvious patterns.
- Build collision and LODs; use HLOD and level streaming for distant blocks.

## 2. People
- Use properly rigged human characters with realistic body proportions, layered clothing, hair, skin and face materials.
- Required animation set: idle variations, walk, jog, run, turn-in-place, start/stop, sit/stand, phone-use, conversation, crossing street, and entering/exiting vehicles.
- Add believable pedestrian routes, sidewalk avoidance, crossing behavior, and simple reactions to traffic.
- Avoid crowds of duplicated clones; vary clothing colors, body shapes, accessories, and animation timing.
- Use animation LODs and crowd density controls.

## 3. Vehicles
- Use distinct vehicle models with detailed body panels, glass, lights, mirrors, wheels, tires, brake discs, interiors visible through windows, and underbody details where visible.
- Use physically based automotive paint, rubber, glass and metal materials; keep reflections plausible rather than mirror-like everywhere.
- Add wheel rotation, steering angle, suspension travel, brake/reverse lights, turn signals, and ground contact.
- Use separate LODs and simple distant traffic representations.

## 4. Roads and street details
- Clean road geometry, consistent lane widths, sidewalks, curbs, crossings, drains, manholes, road patches, lane paint, traffic lights, street signs, poles, benches, bins and storefront props.
- Remove random floating or intersecting props, black strips, duplicated clutter, oversized objects, broken markings, and objects that block walking routes.
- Ensure all props sit on the ground and align to the street grid.

## 5. Sky, clouds and sun
- C++ sky rig: `AStickmanSkyController` creates a directional sun, Sky Atmosphere, Sky Light, height fog and volumetric-cloud component.
- For visible volumetric clouds, create and assign a compatible volumetric cloud material in Unreal Editor to the controller's `CloudMaterial` property.
- Enable the day/night cycle only after tuning exposure, sky light recapture, moon/night lighting, and performance in the level.
- Use a physically plausible sun direction, warm sunrise/sunset, neutral daylight, atmospheric depth, and restrained lens effects.
- A realistic sun is a directional light plus atmospheric scattering, not an oversized glowing sphere pasted into the sky.

## 6. Wind and vegetation
- Use the wind controller and material parameter collection documented in this folder.
- Mask tree trunks and thick branches so leaves move more than the trunk.
- Layer slow canopy sway with faster leaf flutter; vary phase by object position to avoid synchronized movement.
- Use species variation, bushes, grass, flower beds, and distant foliage LODs.

## 7. Final look
Aim for cinematic realism: grounded colors, detailed materials, clean composition, natural contrast, high-quality shadows, controlled reflections, believable scale, and no visual clutter. Do not copy assets or maps from other games.

## 8. Validation
The source repository cannot generate or visually validate Unreal binary assets by itself. All meshes, skeletal rigs, animation blueprints, materials, cloud material, level layout, lighting tuning and screenshots must be produced in Unreal Editor and then committed. Compile and test on the intended device before calling the result finished.
