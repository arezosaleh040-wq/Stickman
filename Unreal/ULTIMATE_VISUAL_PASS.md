# STICKMAN: SHADOW WORLD — Ultimate UE5 Visual Pass

This is the art-direction and implementation checklist for the premium visual pass. It targets Unreal Engine 5 and prioritizes a coherent, realistic image rather than random visual clutter. It is a production specification; it is not a rendered scene or proof of completed assets.

## Visual identity

- Cinematic, grounded modern city with realistic scale, natural color science, rich but controlled contrast, and carefully composed camera views.
- No toy-like proportions, primitive placeholder cars/people/trees, floating props, oversized decorative objects, random neon, excessive bloom, or saturated plastic materials.
- Every visible object must have a clear purpose, believable scale, grounded placement, correct collision, and a material appropriate to its physical surface.

## Hero composition

1. **Roundabout:** preserve the circular 360-degree traffic ring, four legible approaches, lane markings, raised low central island, and unobstructed sightlines. Keep the central island simple and elegant. The car paths must not cross the island or pedestrian refuge areas.
2. **Park:** concentrate all dense trees and layered planting inside the park. Use a mix of species, natural canopy silhouettes, visible trunks and branching, believable leaf translucency, soft wind movement, and layered ground cover. Avoid identical repeated tree silhouettes.
3. **Parking:** keep a separate, clean parking lot with correctly scaled stalls, turning aisles, accessible spaces, and clear pedestrian routes. No props inside the swept paths or door-opening clearance.
4. **Buildings:** replace every blockout with modular architecture: real facade depth, window recesses, balconies, roof silhouettes, trims, glass, doors, signage, and subtle material aging. Avoid repetitive copy-paste facades.
5. **Roads:** continuous asphalt with subtle aggregate, repaired patches, drains, curbs, realistic road paint, manholes, tactile crossings, and consistent lane widths. No black seams, z-fighting, broken strips, or floating markings.

## Vehicle quality bar

- Use authored vehicle meshes with correct proportions and real wheel/tire geometry; detailed headlamps, tail lamps, mirrors, glass, interior, brakes, and underbody where visible.
- Use separate PBR materials for clear-coated paint, glass, chrome, rubber, and plastic. Paint should reflect the environment with broad soft highlights and restrained sharp glints, not white painted-on streaks.
- Add wheel rotation, steering, suspension travel, brake/reverse/turn lights, and correct tire-ground contact.
- Validate vehicle collision, turning radii, lane graph, junction reservation, following distance, parking alignment, and stuck recovery.
- Never spawn a moving vehicle inside the roundabout island, a parked vehicle, a pedestrian, or a fixed prop.

## Human quality bar

- Use properly rigged human skeletal meshes with believable proportions, detailed clothing layers, hair, shoes, skin response, and varied silhouettes.
- Use animation systems for idle, start/stop, walk, jog, turn, sit/stand, and crossing. Add foot placement and avoid foot sliding.
- Keep pedestrian navigation separate from vehicle lanes. Cross only at designated crossings. Validate collision, crowd spacing, repathing, and stuck recovery.
- No capsule people, mannequins, repeated identical outfits, or frozen NPCs in the final presentation.

## Sky and lighting

- Build a complete UE5 sky: Sky Atmosphere, physically sized sun Directional Light, Sky Light, Height Fog, and an authored Volumetric Cloud material.
- Clouds must have layered depth, natural variation, soft illuminated edges, and believable distance fade. Avoid flat cards, noisy procedural blobs, or a giant glowing sun disc.
- Use a consistent exposure workflow and color grade. Preserve highlight detail in clouds, vehicle paint, and windows; avoid crushed shadows and excessive bloom.
- Add local practical lighting with physically plausible intensity and color. Night lights should illuminate nearby surfaces, not appear as floating glowing balls.
- Choose reflection and shadow methods that the selected Android renderer actually supports; test them on the target GPU.

## Rendering and performance strategy

- Treat UE5 desktop/console features as optional experiments, not guaranteed Android features.
- Use Mobile Deferred only on supported Vulkan devices; maintain a Mobile Forward fallback where required.
- Use instanced foliage/props, LODs, HLODs, occlusion, texture streaming, sensible cull distances, and level streaming.
- Prefer baked/static lighting where it improves quality and performance for static architecture.
- Profile GPU time, CPU time, memory, shader compilation, frame pacing, thermal behavior, and battery use on the actual target device.
- Keep Low / Medium / High / Epic tiers. Epic is the highest tested mobile tier, not a promise of PC-equivalent rendering.

## Required final review

Capture consistent screenshots from street level, roundabout height, park entrance, parking entrance, and a wide skyline view. Review for incorrect scale, visual clutter, intersecting geometry, floating assets, broken reflections, shadow artifacts, repeated assets, poor sky exposure, and navigation obstructions. Do not mark the pass complete until the level has been compiled, opened, rendered, and tested in Unreal Engine 5.
