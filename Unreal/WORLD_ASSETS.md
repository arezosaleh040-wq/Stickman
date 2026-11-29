# Stickman — world asset and visual production brief

This is the target for the Unreal Editor art-production pass. It is not a claim that the assets have already been created.

## 1. Buildings and homes
- Replace primitive placeholder blocks with modular architectural kits: believable facade proportions, roof silhouettes, balconies, doors, frames, window recesses, gutters, drainpipes, vents, exterior lights, and varied roof equipment.
- Use multiple building families and material palettes; avoid copy-pasted identical facades.
- Make selected ground-floor homes and shops enterable. Interior spaces need room-scale proportions, furniture silhouettes, practical lights, doors, and navigation collision.
- Use trim sheets, tileable PBR materials, decals, and mesh variation to get high detail without repeating obvious patterns.
- Build collision and LODs; use HLOD and level streaming for distant blocks.

## 2. People — realistic character quality
- Use high-quality, realistically proportioned human characters, not blocky, toy-like, or placeholder figures.
- Use clean facial geometry, believable eyes and skin shading, detailed hair, layered clothing with fabric response, properly fitted shoes, and natural body proportions.
- Use a complete skeletal rig and natural animation: idle variations, walk, jog, run, turns, start/stop, sit/stand, phone-use, conversation, crossing streets, and entering/exiting vehicles.
- Give pedestrians varied outfits, colors, hairstyles, accessories, body proportions, and animation timing. Avoid visible clone repetition.
- Add believable pedestrian routes, sidewalk avoidance, crossing behavior, and simple reactions to traffic.
- Use animation LODs and crowd density controls so the scene remains performant.

## 3. Vehicles — glossy paint and convincing reflections
- Use detailed, distinct vehicle models with clean body panels, accurate proportions, glass, headlights, tail lights, mirrors, wheels, tires, brake discs, visible interiors, and underbody details where visible.
- Automotive paint must have a convincing clear-coat finish: broad soft highlights, sharper reflections at grazing angles, subtle metallic/flake response, and reflections of the sky, clouds, buildings, and nearby lights.
- Use separate physically based materials for painted metal, chrome, glass, rubber, plastic, and interior surfaces. Tune roughness and metallic values per material; do not make every surface uniformly mirror-like.
- Windows should reflect the environment while retaining appropriate transparency and interior visibility. Headlights and tail lights should have realistic lenses and controlled glow, not flat glowing decals.
- Add wheel rotation, steering angle, suspension travel, brake/reverse lights, turn signals, and grounded tire contact.
- Use reflection captures or the supported real-time reflection method for the selected mobile renderer; verify actual reflection quality on the target Android device. Do not assume desktop-only screen-space or ray-traced reflections work on mobile.
- Create high-quality LODs and simpler distant traffic representations.

## 4. Roads and street details
- Clean road geometry, consistent lane widths, sidewalks, curbs, crossings, drains, manholes, road patches, lane paint, traffic lights, street signs, poles, benches, bins and storefront props.
- Remove random floating or intersecting props, black strips, duplicated clutter, oversized objects, broken markings, and objects that block walking routes.
- Ensure all props sit on the ground and align to the street grid.

## 5. Sky, clouds and sun — cinematic atmosphere
- C++ sky rig: `AStickmanSkyController` creates a directional sun, Sky Atmosphere, Sky Light, height fog and volumetric-cloud component.
- Create and assign a compatible volumetric cloud material in Unreal Editor to the controller's `CloudMaterial` property; without this material, the intended cloud look is not complete.
- Aim for layered, volumetric clouds with visible depth, soft sunlit edges, natural shadowing where supported, and subtle color variation. Avoid flat, repetitive cloud cards.
- Make the sun visually impressive through atmospheric scattering, warm directional light, soft bloom and believable exposure. The sun itself should not be an oversized glowing sphere.
- Include beautiful golden-hour lighting, rich but natural blue daytime sky, atmospheric distance, and a carefully tuned night transition.
- Tune exposure, sky light recapture, moon/night lighting, fog density and cloud lighting together. Avoid blown-out highlights and crushed shadows.
- Enable the day/night cycle only after tuning and testing the complete lighting setup in the level.

## 6. Wind and vegetation
- Use the wind controller and material parameter collection documented in this folder.
- Mask tree trunks and thick branches so leaves move more than the trunk.
- Layer slow canopy sway with faster leaf flutter; vary phase by object position to avoid synchronized movement.
- Use species variation, bushes, grass, flower beds, and distant foliage LODs.

## 7. Final look
Aim for a polished, cinematic, realistic open-world scene: glossy reflective cars, lifelike people, detailed buildings, layered dramatic clouds, a beautiful sun, grounded colors, clean composition, natural contrast, high-quality shadows, believable scale, and no visual clutter. Do not copy assets or maps from other games.

## 8. Mobile rendering and validation
- Choose reflection, shadow, anti-aliasing, cloud and post-processing methods that are actually supported by the selected Android renderer and target GPU.
- Keep scalable quality tiers; test the highest tier on the real target device rather than assuming an Epic desktop setting is suitable.
- Check frame rate, heat, memory use, shader compilation, transparency sorting, and visual artifacts in a representative city scene.
- The source repository cannot generate or visually validate Unreal binary assets by itself. All meshes, skeletal rigs, animation blueprints, materials, cloud material, level layout, lighting tuning and screenshots must be produced in Unreal Editor and then committed. Compile and test on the intended device before calling the result finished.
